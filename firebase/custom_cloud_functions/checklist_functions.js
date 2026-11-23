const crypto = require("node:crypto");
const functions = require("firebase-functions");
const admin = require("firebase-admin");

const db = admin.firestore();
const allowedSectionFields = ["title", "kind", "sortOrder", "isDeleted"];
const allowedItemFields = [
  "title",
  "sortOrder",
  "isGroup",
  "parentId",
  "isDeleted",
];

exports.initializeEventChecklist = functions.https.onCall(
  async (data, context) => {
    const caller = requireCaller(context);
    const eventRef = eventReference(data && data.eventPath);
    const eventSnapshot = await eventRef.get();
    if (!eventSnapshot.exists) {
      throw new functions.https.HttpsError("not-found", "Event not found.");
    }

    const event = eventSnapshot.data();
    if (!event.ownerRef || event.ownerRef.path !== caller.path) {
      throw new functions.https.HttpsError(
        "permission-denied",
        "Only the event owner can initialize its checklist.",
      );
    }

    const sectionsRef = eventRef.collection("checklistSections");
    const existingSections = await sectionsRef.get();
    const existingIds = new Set(existingSections.docs.map((doc) => doc.id));
    const writer = db.bulkWriter();
    const timestamp = admin.firestore.FieldValue.serverTimestamp();
    let templateSnapshotHash = null;

    if (typeof data.templateId === "string" && data.templateId.length > 0) {
      const templateRef = caller.collection("checklistTemplates").doc(data.templateId);
      const templateSnapshot = await templateRef.get();
      if (!templateSnapshot.exists) {
        throw new functions.https.HttpsError(
          "not-found",
          "Checklist template not found.",
        );
      }

      const templateSections = await templateRef.collection("sections").get();
      const fingerprintSections = [];
      for (const sectionSnapshot of templateSections.docs) {
        const section = sectionSnapshot.data();
        if (section.isDeleted === true) continue;

        const fingerprintSection = {
          id: sectionSnapshot.id,
          title: typeof section.title === "string" ? section.title : "General",
          kind: typeof section.kind === "string" ? section.kind : "general",
          sortOrder: Number.isInteger(section.sortOrder)
            ? section.sortOrder
            : 0,
          items: [],
        };
        fingerprintSections.push(fingerprintSection);
        const targetSection = sectionsRef.doc(sectionSnapshot.id);
        if (!existingIds.has(sectionSnapshot.id)) {
          writer.set(targetSection, {
            title: fingerprintSection.title,
            kind: "general",
            sortOrder: fingerprintSection.sortOrder,
            isDeleted: false,
            sourceTemplateId: data.templateId,
          });
        }

        const templateItems = await sectionSnapshot.ref
          .collection("items")
          .get();
        const existingItems = await targetSection.collection("items").get();
        const existingItemIds = new Set(
          existingItems.docs.map((document) => document.id),
        );
        for (const itemSnapshot of templateItems.docs) {
          const item = itemSnapshot.data();
          if (item.isDeleted === true) continue;
          const fingerprintItem = {
            id: itemSnapshot.id,
            title: typeof item.title === "string" ? item.title : "",
            sortOrder: Number.isInteger(item.sortOrder) ? item.sortOrder : 0,
            isGroup: item.isGroup === true,
            parentId:
              typeof item.parentId === "string" ? item.parentId : null,
          };
          fingerprintSection.items.push(fingerprintItem);
          if (existingItemIds.has(itemSnapshot.id)) continue;
          writer.set(targetSection.collection("items").doc(itemSnapshot.id), {
            title: fingerprintItem.title,
            sortOrder: fingerprintItem.sortOrder,
            isGroup: fingerprintItem.isGroup,
            ...(fingerprintItem.parentId !== null
              ? { parentId: fingerprintItem.parentId }
              : {}),
            isDeleted: false,
          });
        }
      }
      templateSnapshotHash = checklistTemplateFingerprint(fingerprintSections);
    }

    await synchronizeRoutineSections(eventRef, event, caller, writer);
    const hasChecklist =
      !existingSections.empty ||
      typeof data.templateId === "string" ||
      (Array.isArray(event.routineRefs) && event.routineRefs.length > 0);
    if (hasChecklist) {
      const attendeeRefs = uniqueReferences([
        caller,
        ...(Array.isArray(event.attendeeRefs) ? event.attendeeRefs : []),
      ]);
      for (const attendeeRef of attendeeRefs) {
        writer.set(
          eventRef.collection("attendeeChecklists").doc(attendeeRef.id),
          {
            attendeeRef,
            updatedAt: timestamp,
          },
          { merge: true },
        );
      }
    }

    await writer.close();
    if (
      typeof data.templateId === "string" &&
      data.templateId.length > 0 &&
      typeof event.checklistTemplateId !== "string"
    ) {
      await eventRef.update({
        checklistTemplateId: data.templateId,
        checklistTemplateSnapshotHash: templateSnapshotHash,
      });
    }
    return { success: true };
  },
);

exports.applyEventChecklistStructure = functions.https.onCall(
  async (data, context) => {
    const caller = requireCaller(context);
    const eventRef = eventReference(data && data.eventPath);
    const eventSnapshot = await eventRef.get();
    if (!eventSnapshot.exists || !isEventParticipant(eventSnapshot.data(), caller)) {
      throw new functions.https.HttpsError(
        "permission-denied",
        "You must be an event attendee to update its checklist.",
      );
    }

    const scope = data.scope;
    const operation = data.operation;
    const targetType = data.targetType;
    const targetId = validDocumentId(data.targetId);
    if (
      !["personal", "shared"].includes(scope) ||
      !["section", "item"].includes(targetType) ||
      !["upsert", "delete", "swapOrder"].includes(operation)
    ) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Invalid checklist change.",
      );
    }

    const attendeeRef = eventRef.collection("attendeeChecklists").doc(caller.id);
    const sectionsRef = eventRef.collection("checklistSections");
    if (operation === "swapOrder") {
      await swapOrder({
        eventRef,
        attendeeRef,
        scope,
        targetType,
        targetId,
        values: validateSwapValues(targetType, data.values),
      });
      await attendeeRef.set(
        {
          attendeeRef: caller,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        { merge: true },
      );
      return { success: true };
    }

    const values = validateValues(targetType, data.values);
    if (targetType === "section" && operation === "upsert") {
      const currentSection = await eventRef
        .collection("checklistSections")
        .doc(targetId)
        .get();
      if (currentSection.exists && currentSection.data().kind === "routine") {
        throw new functions.https.HttpsError(
          "failed-precondition",
          "Routine section names are synchronized with their routines.",
        );
      }
    }

    if (scope === "personal") {
      const targetIds =
        operation === "delete" && targetType === "item"
          ? await checklistItemSubtreeIds(
              sectionsRef.doc(validDocumentId(values.sectionId)),
              attendeeRef,
              targetId,
            )
          : [targetId];
      const writer = db.bulkWriter();
      for (const id of targetIds) {
        const overrideRef = attendeeRef
          .collection("structureOverrides")
          .doc(
            checklistOverrideDocumentId(targetType, id, values.sectionId),
          );
        writer.set(
          overrideRef,
          {
            targetType,
            targetId: id,
            ...(targetType === "item" ? { sectionId: values.sectionId } : {}),
            ...(operation === "delete"
              ? { isDeleted: true }
              : { ...values, isDeleted: false }),
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          },
          { merge: true },
        );
      }
      await writer.close();
      await attendeeRef.set(
        { attendeeRef: caller, updatedAt: admin.firestore.FieldValue.serverTimestamp() },
        { merge: true },
      );
      return { success: true };
    }

    if (targetType === "item") {
      const sectionId = validDocumentId(values.sectionId);
      const sectionRef = sectionsRef.doc(sectionId);
      const sectionSnapshot = await sectionRef.get();
      const overrideSnapshot = await attendeeRef
        .collection("structureOverrides")
        .doc(`section_${sectionId}`)
        .get();
      if (!sectionSnapshot.exists && !overrideSnapshot.exists) {
        throw new functions.https.HttpsError(
          "not-found",
          "Checklist section not found.",
        );
      }
      if (typeof values.parentId === "string") {
        const [parentItem, parentOverride] = await Promise.all([
          sectionRef.collection("items").doc(values.parentId).get(),
          attendeeRef
            .collection("structureOverrides")
            .doc(
              checklistOverrideDocumentId(
                "item",
                values.parentId,
                sectionId,
              ),
            )
            .get(),
        ]);
        const parentData = parentOverride.exists
          ? parentOverride.data()
          : parentItem.data();
        if (!parentData || parentData.isGroup !== true) {
          throw new functions.https.HttpsError(
            "invalid-argument",
            "Sub-items must belong to a checklist group.",
          );
        }
      }
    }
    const targetRef =
      targetType === "section"
        ? sectionsRef.doc(targetId)
        : sectionsRef
            .doc(validDocumentId(values.sectionId))
            .collection("items")
            .doc(targetId);
    if (operation === "delete") {
      const targetIds =
        targetType === "item"
          ? await checklistItemSubtreeIds(
              sectionsRef.doc(validDocumentId(values.sectionId)),
              null,
              targetId,
            )
          : [targetId];
      const writer = db.bulkWriter();
      for (const id of targetIds) {
        const deleteRef =
          targetType === "section"
            ? sectionsRef.doc(id)
            : sectionsRef
                .doc(validDocumentId(values.sectionId))
                .collection("items")
                .doc(id);
        writer.set(
          deleteRef,
          {
            isDeleted: true,
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          },
          { merge: true },
        );
      }
      await writer.close();
    } else {
      const writeValues = { ...values };
      delete writeValues.sectionId;
      await targetRef.set(
        {
          ...writeValues,
          isDeleted: false,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        { merge: true },
      );
    }
    await attendeeRef.set(
      { attendeeRef: caller, updatedAt: admin.firestore.FieldValue.serverTimestamp() },
      { merge: true },
    );
    return { success: true };
  },
);

exports.saveEventChecklistAsTemplate = functions.https.onCall(
  async (data, context) => {
    const caller = requireCaller(context);
    const eventRef = eventReference(data && data.eventPath);
    const templateRef = templateReference(data && data.templatePath, caller);
    let templateLockToken;
    let expectedTemplateHash;
    await db.runTransaction(async (transaction) => {
      const [eventSnapshot, templateSnapshot] = await Promise.all([
        transaction.get(eventRef),
        transaction.get(templateRef),
      ]);
      if (
        !eventSnapshot.exists ||
        !isEventParticipant(eventSnapshot.data(), caller) ||
        !templateSnapshot.exists
      ) {
        throw new functions.https.HttpsError(
          "permission-denied",
          "The event or template is unavailable.",
        );
      }

      expectedTemplateHash =
        eventSnapshot.data().checklistTemplateSnapshotHash;
      templateLockToken = crypto.randomUUID();
      transaction.update(templateRef, {
        checklistWriteLock: templateLockToken,
        checklistWriteLockExpiresAt: admin.firestore.Timestamp.fromMillis(
          Date.now() + 5 * 60 * 1000,
        ),
      });
    });

    try {
      const currentTemplateHash = checklistTemplateFingerprint(
        await readTemplateStructure(templateRef),
      );
      if (
        typeof expectedTemplateHash !== "string" ||
        expectedTemplateHash !== currentTemplateHash
      ) {
        throw new functions.https.HttpsError(
          "failed-precondition",
          "This template changed since the event checklist was created. Review the current template before saving.",
        );
      }

      const participantRef = eventRef
        .collection("attendeeChecklists")
        .doc(caller.id);
      const [sharedSections, overrides] = await Promise.all([
        eventRef.collection("checklistSections").get(),
        participantRef.collection("structureOverrides").get(),
      ]);
      const overrideMap = new Map(
        overrides.docs.map((doc) => [
          checklistOverrideLookupKey(doc.data()),
          doc.data(),
        ]),
      );
      const sharedTemplateSections = sharedSections.docs.filter(
        (doc) => doc.data().kind !== "routine",
      );
      const sharedSectionIds = new Set(
        sharedTemplateSections.map((doc) => doc.id),
      );
      const writtenSectionIds = new Set();
      const writtenItemKeys = new Set();
      const writtenItemIdsBySection = new Map();
      const writer = db.bulkWriter();

      for (const sectionSnapshot of sharedTemplateSections) {
        const sectionOverride = overrideMap.get(sectionSnapshot.id);
        const section = {
          ...sectionSnapshot.data(),
          ...(sectionOverride || {}),
        };
        if (section.isDeleted === true) continue;
        const templateSectionRef = templateRef
          .collection("sections")
          .doc(sectionSnapshot.id);
        writer.set(templateSectionRef, {
          title: section.title || "General",
          kind: "general",
          sortOrder: Number.isInteger(section.sortOrder)
            ? section.sortOrder
            : 0,
          isDeleted: false,
        });
        writtenSectionIds.add(sectionSnapshot.id);

        const sourceItems = await sectionSnapshot.ref
          .collection("items")
          .get();
        for (const itemSnapshot of sourceItems.docs) {
          const itemOverride = overrideMap.get(
            checklistOverrideLookupKey({
              targetType: "item",
              sectionId: sectionSnapshot.id,
              targetId: itemSnapshot.id,
            }),
          );
          const item = {
            ...itemSnapshot.data(),
            ...(itemOverride || {}),
          };
          if (item.isDeleted === true) continue;
          writer.set(
            templateSectionRef.collection("items").doc(itemSnapshot.id),
            {
              title: item.title || "",
              sortOrder: Number.isInteger(item.sortOrder) ? item.sortOrder : 0,
              isGroup: item.isGroup === true,
              ...(typeof item.parentId === "string"
                ? { parentId: item.parentId }
                : {}),
              isDeleted: false,
            },
          );
          writtenItemKeys.add(
            checklistOverrideLookupKey({
              targetType: "item",
              sectionId: sectionSnapshot.id,
              targetId: itemSnapshot.id,
            }),
          );
          if (!writtenItemIdsBySection.has(sectionSnapshot.id)) {
            writtenItemIdsBySection.set(sectionSnapshot.id, new Set());
          }
          writtenItemIdsBySection.get(sectionSnapshot.id).add(itemSnapshot.id);
        }
      }

      for (const [key, override] of overrideMap.entries()) {
        if (
          override.targetType !== "section" ||
          sharedSectionIds.has(override.targetId) ||
          override.isDeleted === true
        ) {
          continue;
        }
        writer.set(
          templateRef.collection("sections").doc(override.targetId || key),
          {
            title: override.title || "General",
            kind: "general",
            sortOrder: Number.isInteger(override.sortOrder)
              ? override.sortOrder
              : 0,
            isDeleted: false,
          },
        );
        writtenSectionIds.add(override.targetId || key);
      }

      for (const [key, override] of overrideMap.entries()) {
        if (
          override.targetType !== "item" ||
          writtenItemKeys.has(key) ||
          override.isDeleted === true ||
          !writtenSectionIds.has(override.sectionId)
        ) {
          continue;
        }
        writer.set(
          templateRef
            .collection("sections")
            .doc(override.sectionId)
            .collection("items")
            .doc(override.targetId || key),
          {
            title: override.title || "",
            sortOrder: Number.isInteger(override.sortOrder)
              ? override.sortOrder
              : 0,
            isGroup: override.isGroup === true,
            ...(typeof override.parentId === "string"
              ? { parentId: override.parentId }
              : {}),
            isDeleted: false,
          },
        );
        if (!writtenItemIdsBySection.has(override.sectionId)) {
          writtenItemIdsBySection.set(override.sectionId, new Set());
        }
        writtenItemIdsBySection.get(override.sectionId).add(
          override.targetId || key,
        );
      }

      await writer.close();

      const savedSections = await templateRef.collection("sections").get();
      const cleanupWriter = db.bulkWriter();
      const timestamp = admin.firestore.FieldValue.serverTimestamp();
      for (const sectionSnapshot of savedSections.docs) {
        if (!writtenSectionIds.has(sectionSnapshot.id)) {
          cleanupWriter.set(
            sectionSnapshot.ref,
            { isDeleted: true, updatedAt: timestamp },
            { merge: true },
          );
          const staleItems = await sectionSnapshot.ref
            .collection("items")
            .get();
          for (const itemSnapshot of staleItems.docs) {
            cleanupWriter.set(
              itemSnapshot.ref,
              { isDeleted: true, updatedAt: timestamp },
              { merge: true },
            );
          }
          continue;
        }

        const writtenItemIds =
          writtenItemIdsBySection.get(sectionSnapshot.id) || new Set();
        const existingItems = await sectionSnapshot.ref
          .collection("items")
          .get();
        for (const itemSnapshot of existingItems.docs) {
          if (writtenItemIds.has(itemSnapshot.id)) continue;
          cleanupWriter.set(
            itemSnapshot.ref,
            { isDeleted: true, updatedAt: timestamp },
            { merge: true },
          );
        }
      }
      await cleanupWriter.close();
      await templateRef.update({
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      return { success: true };
    } finally {
      if (templateLockToken) {
        await templateRef.update({
          checklistWriteLock: admin.firestore.FieldValue.delete(),
          checklistWriteLockExpiresAt: admin.firestore.FieldValue.delete(),
        });
      }
    }
  },
);

exports.syncChecklistRoutineNames = functions.firestore
  .document("routines/{routineId}")
  .onUpdate(async (change, context) => {
    const before = change.before.data() || {};
    const after = change.after.data() || {};
    if (before.routineName === after.routineName) return null;

    const routineRef = db.doc(`routines/${context.params.routineId}`);
    const sections = await db
      .collectionGroup("checklistSections")
      .where("routineRef", "==", routineRef)
      .get();
    const writer = db.bulkWriter();
    for (const section of sections.docs) {
      writer.update(section.ref, {
        title: after.routineName || "Routine",
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }
    await writer.close();
    return null;
  });

async function synchronizeRoutineSections(eventRef, event, caller, writer) {
  const sectionsRef = eventRef.collection("checklistSections");
  const activeRoutines = uniqueReferences(
    Array.isArray(event.routineRefs) ? event.routineRefs : [],
  );
  const activeRoutineIds = new Set(activeRoutines.map((ref) => ref.id));
  const currentSections = await sectionsRef.where("kind", "==", "routine").get();

  for (const sectionSnapshot of currentSections.docs) {
    const routineRef = sectionSnapshot.data().routineRef;
    if (routineRef && !activeRoutineIds.has(routineRef.id)) {
      writer.set(sectionSnapshot.ref, { isDeleted: true }, { merge: true });
    }
  }

  for (const routineRef of activeRoutines) {
    const routineSnapshot = await routineRef.get();
    if (
      !routineSnapshot.exists ||
      !(await canUseRoutine(routineSnapshot.data(), caller))
    ) {
      throw new functions.https.HttpsError(
        "permission-denied",
        "An associated routine is unavailable.",
      );
    }

    const sectionId = `routine_${routineRef.id}`;
    const sectionRef = sectionsRef.doc(sectionId);
    const sectionSnapshot = await sectionRef.get();
    if (sectionSnapshot.exists) {
      writer.set(
        sectionRef,
        {
          title: routineSnapshot.data().routineName || "Routine",
          isDeleted: false,
        },
        { merge: true },
      );
      const existingItems = await sectionRef.collection("items").get();
      const itemIds = new Set(existingItems.docs.map((item) => item.id));
      for (const [id, title, sortOrder] of [
        ["default_costume", "Costume", 0],
        ["default_accessories", "Accessories", 1],
      ]) {
        if (itemIds.has(id)) continue;
        writer.set(sectionRef.collection("items").doc(id), {
          title,
          sortOrder,
          isGroup: false,
          isDeleted: false,
        });
      }
      continue;
    }

    writer.set(sectionRef, {
      title: routineSnapshot.data().routineName || "Routine",
      kind: "routine",
      routineRef,
      sortOrder: 1000 + activeRoutines.indexOf(routineRef),
      isDeleted: false,
    });
    writer.set(sectionRef.collection("items").doc("default_costume"), {
      title: "Costume",
      sortOrder: 0,
      isGroup: false,
      isDeleted: false,
    });
    writer.set(sectionRef.collection("items").doc("default_accessories"), {
      title: "Accessories",
      sortOrder: 1,
      isGroup: false,
      isDeleted: false,
    });
  }
}

async function canUseRoutine(routine, caller) {
  if (routine.createdBy && routine.createdBy.path === caller.path) return true;
  if (
    Array.isArray(routine.invitedUsers) &&
    routine.invitedUsers.some((reference) => reference.path === caller.path)
  ) {
    return true;
  }

  const userSnapshot = await caller.get();
  const user = userSnapshot.data() || {};
  return (
    (user.isAdmin === true || user.userRole === "admin") &&
    routine.teamRef &&
    user.teamRef &&
    routine.teamRef.path === user.teamRef.path
  );
}

function requireCaller(context) {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "Sign in to manage checklists.",
    );
  }
  return db.collection("users").doc(context.auth.uid);
}

function eventReference(path) {
  if (
    typeof path !== "string" ||
    !/^users\/[^/]+\/timelineEvents\/[^/]+$/.test(path)
  ) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "A valid event path is required.",
    );
  }
  return db.doc(path);
}

function templateReference(path, caller) {
  if (
    typeof path !== "string" ||
    !/^users\/[^/]+\/checklistTemplates\/[^/]+$/.test(path) ||
    path.split("/")[1] !== caller.id
  ) {
    throw new functions.https.HttpsError(
      "permission-denied",
      "Templates can only be saved to your own library.",
    );
  }
  return db.doc(path);
}

async function readTemplateStructure(templateRef) {
  const sectionSnapshots = await templateRef.collection("sections").get();
  const sections = [];
  for (const sectionSnapshot of sectionSnapshots.docs) {
    const section = sectionSnapshot.data();
    if (section.isDeleted === true) continue;

    const itemSnapshots = await sectionSnapshot.ref.collection("items").get();
    sections.push({
      id: sectionSnapshot.id,
      title: typeof section.title === "string" ? section.title : "General",
      kind: typeof section.kind === "string" ? section.kind : "general",
      sortOrder: Number.isInteger(section.sortOrder) ? section.sortOrder : 0,
      items: itemSnapshots.docs
        .filter((itemSnapshot) => itemSnapshot.data().isDeleted !== true)
        .map((itemSnapshot) => {
          const item = itemSnapshot.data();
          return {
            id: itemSnapshot.id,
            title: typeof item.title === "string" ? item.title : "",
            sortOrder: Number.isInteger(item.sortOrder) ? item.sortOrder : 0,
            isGroup: item.isGroup === true,
            parentId:
              typeof item.parentId === "string" ? item.parentId : null,
          };
        }),
    });
  }
  return sections;
}

function checklistTemplateFingerprint(sections) {
  const normalized = sections
    .map((section) => ({
      id: section.id,
      title: typeof section.title === "string" ? section.title : "General",
      kind: typeof section.kind === "string" ? section.kind : "general",
      sortOrder: Number.isInteger(section.sortOrder) ? section.sortOrder : 0,
      items: (section.items || [])
        .map((item) => ({
          id: item.id,
          title: typeof item.title === "string" ? item.title : "",
          sortOrder: Number.isInteger(item.sortOrder) ? item.sortOrder : 0,
          isGroup: item.isGroup === true,
          parentId:
            typeof item.parentId === "string" ? item.parentId : null,
        }))
        .sort(
          (a, b) =>
            a.sortOrder - b.sortOrder || a.id.localeCompare(b.id),
        ),
    }))
    .sort(
      (a, b) => a.sortOrder - b.sortOrder || a.id.localeCompare(b.id),
    );
  return crypto.createHash("sha256").update(JSON.stringify(normalized)).digest("hex");
}

function isEventParticipant(event, caller) {
  return (
    (event.ownerRef && event.ownerRef.path === caller.path) ||
    (Array.isArray(event.attendeeRefs) &&
      event.attendeeRefs.some((reference) => reference.path === caller.path))
  );
}

function uniqueReferences(references) {
  const unique = new Map();
  for (const reference of references) {
    if (reference && typeof reference.path === "string") {
      unique.set(reference.path, reference);
    }
  }
  return Array.from(unique.values());
}

async function checklistItemSubtreeIds(sectionRef, attendeeRef, rootId) {
  const [sharedItems, overrides] = await Promise.all([
    sectionRef.collection("items").get(),
    attendeeRef
      ? attendeeRef.collection("structureOverrides").get()
      : Promise.resolve({ docs: [] }),
  ]);
  const items = new Map(
    sharedItems.docs.map((document) => [
      document.id,
      { id: document.id, ...document.data() },
    ]),
  );
  for (const document of overrides.docs) {
    const override = document.data();
    if (
      override.targetType !== "item" ||
      override.sectionId !== sectionRef.id
    ) {
      continue;
    }
    const id = override.targetId;
    items.set(id, { ...(items.get(id) || {}), ...override, id });
  }

  const childrenByParent = new Map();
  for (const item of items.values()) {
    if (typeof item.parentId !== "string") continue;
    if (!childrenByParent.has(item.parentId)) {
      childrenByParent.set(item.parentId, []);
    }
    childrenByParent.get(item.parentId).push(item.id);
  }

  const result = [rootId];
  const included = new Set(result);
  for (let index = 0; index < result.length; index += 1) {
    for (const childId of childrenByParent.get(result[index]) || []) {
      if (included.has(childId)) continue;
      included.add(childId);
      result.push(childId);
    }
  }
  return result;
}

function validDocumentId(value) {
  if (
    typeof value !== "string" ||
    value.length === 0 ||
    value.includes("/") ||
    value.length > 1500
  ) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Invalid checklist identifier.",
    );
  }
  return value;
}

function validateValues(targetType, values) {
  if (!values || typeof values !== "object" || Array.isArray(values)) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Checklist values must be an object.",
    );
  }

  const allowedFields =
    targetType === "section" ? allowedSectionFields : allowedItemFields;
  const result = {};
  for (const [key, value] of Object.entries(values)) {
    if (key === "sectionId" && targetType === "item") {
      result.sectionId = validDocumentId(value);
      continue;
    }
    if (!allowedFields.includes(key)) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        `Unsupported checklist field: ${key}.`,
      );
    }
    if (key === "title" && (typeof value !== "string" || !value.trim())) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Checklist titles cannot be empty.",
      );
    }
    if (key === "kind" && value !== "general") {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Invalid checklist section kind.",
      );
    }
    if (key === "sortOrder" && !Number.isInteger(value)) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Checklist order must be an integer.",
      );
    }
    if (key === "isGroup" && typeof value !== "boolean") {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Checklist group status must be a boolean.",
      );
    }
    if (key === "isDeleted" && typeof value !== "boolean") {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Checklist deletion status must be a boolean.",
      );
    }
    if (key === "parentId" && value !== null) {
      result.parentId = validDocumentId(value);
      continue;
    }
    result[key] = value;
  }
  if (targetType === "item" && !result.sectionId) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "An item must belong to a section.",
    );
  }
  return result;
}

async function swapOrder({
  eventRef,
  attendeeRef,
  scope,
  targetType,
  targetId,
  values,
}) {
  const sectionsRef = eventRef.collection("checklistSections");
  const sectionId = targetType === "item" ? values.sectionId : null;
  const collection =
    targetType === "section"
      ? sectionsRef
      : sectionsRef.doc(sectionId).collection("items");
  const otherId = values.otherId;
  if (otherId === targetId) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Checklist items must be distinct to reorder.",
    );
  }

  const firstRef = collection.doc(targetId);
  const secondRef = collection.doc(otherId);
  if (scope === "shared") {
    await db.runTransaction(async (transaction) => {
      const [first, second] = await Promise.all([
        transaction.get(firstRef),
        transaction.get(secondRef),
      ]);
      if (!first.exists || !second.exists) {
        throw new functions.https.HttpsError(
          "not-found",
          "Checklist structure changed. Refresh and try again.",
        );
      }
      transaction.update(firstRef, {
        sortOrder: Number.isInteger(second.data().sortOrder)
          ? second.data().sortOrder
          : 0,
      });
      transaction.update(secondRef, {
        sortOrder: Number.isInteger(first.data().sortOrder)
          ? first.data().sortOrder
          : 0,
      });
    });
    return;
  }

  const firstOverride = attendeeRef
    .collection("structureOverrides")
    .doc(checklistOverrideDocumentId(targetType, targetId, sectionId));
  const secondOverride = attendeeRef
    .collection("structureOverrides")
    .doc(checklistOverrideDocumentId(targetType, otherId, sectionId));
  await db.runTransaction(async (transaction) => {
    const [first, second, firstPersonal, secondPersonal] = await Promise.all([
      transaction.get(firstRef),
      transaction.get(secondRef),
      transaction.get(firstOverride),
      transaction.get(secondOverride),
    ]);
    const firstData = firstPersonal.exists
      ? { ...(first.data() || {}), ...firstPersonal.data() }
      : first.data();
    const secondData = secondPersonal.exists
      ? { ...(second.data() || {}), ...secondPersonal.data() }
      : second.data();
    if (!firstData || !secondData) {
      throw new functions.https.HttpsError(
        "not-found",
        "Checklist structure changed. Refresh and try again.",
      );
    }

    const firstOrder = Number.isInteger(firstData.sortOrder)
      ? firstData.sortOrder
      : 0;
    const secondOrder = Number.isInteger(secondData.sortOrder)
      ? secondData.sortOrder
      : 0;
    transaction.set(
      firstOverride,
      {
        targetType,
        targetId,
        ...(sectionId ? { sectionId } : {}),
        sortOrder: secondOrder,
        isDeleted: false,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true },
    );
    transaction.set(
      secondOverride,
      {
        targetType,
        targetId: otherId,
        ...(sectionId ? { sectionId } : {}),
        sortOrder: firstOrder,
        isDeleted: false,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true },
    );
  });
}

function validateSwapValues(targetType, values) {
  if (!values || typeof values !== "object" || Array.isArray(values)) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Reorder values must be an object.",
    );
  }

  const allowedFields =
    targetType === "item" ? ["otherId", "sectionId"] : ["otherId"];
  for (const key of Object.keys(values)) {
    if (!allowedFields.includes(key)) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        `Unsupported reorder field: ${key}.`,
      );
    }
  }

  const otherId = validDocumentId(values.otherId);
  const sectionId =
    targetType === "item" ? validDocumentId(values.sectionId) : null;
  return { otherId, ...(sectionId ? { sectionId } : {}) };
}

function checklistOverrideDocumentId(targetType, targetId, sectionId) {
  if (targetType === "section") return `section_${targetId}`;
  const encoded = Buffer.from(
    JSON.stringify([sectionId, targetId]),
    "utf8",
  ).toString("base64url");
  return `item_${encoded}`;
}

function checklistOverrideLookupKey(override) {
  if (override.targetType === "section") return override.targetId;
  return JSON.stringify([override.sectionId, override.targetId]);
}
