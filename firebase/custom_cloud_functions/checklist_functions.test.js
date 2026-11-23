const assert = require("node:assert/strict");
const crypto = require("node:crypto");
const Module = require("node:module");
const { test } = require("node:test");

const documents = new Map();
const DELETE_FIELD = Symbol("delete-field");
const originalLoad = Module._load;

function documentReference(path) {
  const id = path.split("/").pop();
  return {
    id,
    path,
    collection(name) {
      return collectionReference(`${path}/${name}`);
    },
    async get() {
      const data = documents.get(path);
      return {
        exists: data !== undefined,
        data: () => data,
      };
    },
    async set(data, options = {}) {
      documents.set(
        path,
        options.merge
          ? { ...(documents.get(path) || {}), ...data }
          : { ...data },
      );
    },
    async update(data) {
      if (!documents.has(path)) throw new Error(`Missing document: ${path}`);
      const current = { ...documents.get(path) };
      for (const [field, value] of Object.entries(data)) {
        if (value === DELETE_FIELD) {
          delete current[field];
        } else {
          current[field] = value;
        }
      }
      documents.set(path, current);
    },
  };
}

function collectionReference(path) {
  const directChildren = () =>
    [...documents.entries()]
      .filter(([documentPath]) => {
        const suffix = documentPath.slice(`${path}/`.length);
        return documentPath.startsWith(`${path}/`) && !suffix.includes("/");
      })
      .map(([documentPath, data]) => ({
        id: documentPath.split("/").pop(),
        ref: documentReference(documentPath),
        data: () => data,
      }));

  const query = {
    async get() {
      return { docs: directChildren(), empty: directChildren().length === 0 };
    },
    where(field, operator, value) {
      return {
        async get() {
          const docs = directChildren().filter((document) => {
            const actual = document.data()[field];
            if (operator === "==") {
              return (actual && actual.path) === (value && value.path)
                ? true
                : actual === value;
            }
            return false;
          });
          return { docs, empty: docs.length === 0 };
        },
      };
    },
  };

  return {
    ...query,
    doc(id) {
      return documentReference(`${path}/${id}`);
    },
  };
}

const db = {
  doc: documentReference,
  collection: collectionReference,
  collectionGroup(name) {
    return {
      where() {
        return {
          async get() {
            const suffix = `/${name}/`;
            const docs = [...documents.entries()]
              .filter(([path]) => path.includes(suffix))
              .map(([path, data]) => ({
                ref: documentReference(path),
                data: () => data,
              }));
            return { docs };
          },
        };
      },
    };
  },
  bulkWriter() {
    return {
      set: (reference, data, options) => reference.set(data, options),
      update: (reference, data) => reference.update(data),
      delete: async (reference) => documents.delete(reference.path),
      close: async () => {},
    };
  },
  async runTransaction(callback) {
    return callback({
      get: (reference) => reference.get(),
      set: (reference, data, options) => reference.set(data, options),
      update: (reference, data) => reference.update(data),
    });
  },
};

function firestore() {
  return db;
}

firestore.FieldValue = {
  delete: () => DELETE_FIELD,
  serverTimestamp: () => "server-time",
};
firestore.Timestamp = { fromMillis: (value) => new Date(value) };

const functions = {
  https: {
    onCall: (handler) => handler,
    HttpsError: class HttpsError extends Error {
      constructor(code, message) {
        super(message);
        this.code = code;
      }
    },
  },
  firestore: {
    document: () => ({ onUpdate: (handler) => handler }),
  },
};

Module._load = function (request, parent, isMain) {
  if (request === "firebase-admin") return { firestore };
  if (request === "firebase-functions") return functions;
  return originalLoad.call(this, request, parent, isMain);
};

const handlers = require("./checklist_functions.js");
Module._load = originalLoad;

const eventPath = "users/owner/timelineEvents/event";
const ownerRef = documentReference("users/owner");
const attendeeA = documentReference("users/attendeeA");
const attendeeB = documentReference("users/attendeeB");
const sectionRef = documentReference(`${eventPath}/checklistSections/general`);
const itemRef = documentReference(
  `${eventPath}/checklistSections/general/items/water`,
);

function seedEvent() {
  documents.clear();
  documents.set(eventPath, {
    ownerRef,
    attendeeRefs: [attendeeA, attendeeB],
  });
  documents.set(sectionRef.path, {
    title: "General",
    kind: "general",
    sortOrder: 0,
    isDeleted: false,
  });
  documents.set(itemRef.path, {
    title: "Water",
    sortOrder: 0,
    isGroup: false,
    isDeleted: false,
  });
}

function context(uid) {
  return { auth: { uid } };
}

function templateFingerprint(sections) {
  const normalized = sections
    .map((section) => ({
      id: section.id,
      title: section.title || "General",
      kind: section.kind || "general",
      sortOrder: Number.isInteger(section.sortOrder) ? section.sortOrder : 0,
      items: section.items
        .map((item) => ({
          id: item.id,
          title: item.title || "",
          sortOrder: Number.isInteger(item.sortOrder) ? item.sortOrder : 0,
          isGroup: item.isGroup === true,
          parentId: typeof item.parentId === "string" ? item.parentId : null,
        }))
        .sort((a, b) => a.sortOrder - b.sortOrder || a.id.localeCompare(b.id)),
    }))
    .sort((a, b) => a.sortOrder - b.sortOrder || a.id.localeCompare(b.id));
  return crypto.createHash("sha256").update(JSON.stringify(normalized)).digest("hex");
}

test("personal and shared structure changes preserve attendee progress", async () => {
  seedEvent();
  const progressA = `${eventPath}/attendeeChecklists/attendeeA/progress/water`;
  const progressB = `${eventPath}/attendeeChecklists/attendeeB/progress/water`;
  documents.set(progressA, { completed: true, sectionId: "general", itemId: "water" });
  documents.set(progressB, { completed: false, sectionId: "general", itemId: "water" });

  await handlers.applyEventChecklistStructure(
    {
      eventPath,
      scope: "personal",
      operation: "upsert",
      targetType: "item",
      targetId: "water",
      values: { sectionId: "general", title: "My water", sortOrder: 0 },
    },
    context("attendeeA"),
  );
  assert.equal(documents.get(itemRef.path).title, "Water");
  assert.equal(
    documents.get(
      `${eventPath}/attendeeChecklists/attendeeA/structureOverrides/item_${Buffer.from(
        JSON.stringify(["general", "water"]),
      ).toString("base64url")}`,
    ).title,
    "My water",
  );

  await handlers.applyEventChecklistStructure(
    {
      eventPath,
      scope: "shared",
      operation: "upsert",
      targetType: "item",
      targetId: "water",
      values: { sectionId: "general", title: "Bottled water", sortOrder: 0 },
    },
    context("attendeeB"),
  );
  assert.equal(documents.get(itemRef.path).title, "Bottled water");
  assert.deepEqual(documents.get(progressA), {
    completed: true,
    sectionId: "general",
    itemId: "water",
  });
  assert.deepEqual(documents.get(progressB), {
    completed: false,
    sectionId: "general",
    itemId: "water",
  });
});

test("shared additions and deletions are visible in canonical structure", async () => {
  seedEvent();

  await Promise.all(
    [
      ["snacks", "Snacks", "attendeeA"],
      ["charger", "Phone charger", "attendeeB"],
    ].map(([targetId, title, uid], index) =>
      handlers.applyEventChecklistStructure(
        {
          eventPath,
          scope: "shared",
          operation: "upsert",
          targetType: "item",
          targetId,
          values: {
            sectionId: "general",
            title,
            sortOrder: index + 1,
          },
        },
        context(uid),
      ),
    ),
  );
  assert.equal(documents.get(`${sectionRef.path}/items/snacks`).title, "Snacks");
  assert.equal(
    documents.get(`${sectionRef.path}/items/charger`).title,
    "Phone charger",
  );

  await handlers.applyEventChecklistStructure(
    {
      eventPath,
      scope: "shared",
      operation: "delete",
      targetType: "item",
      targetId: "water",
      values: { sectionId: "general" },
    },
    context("attendeeB"),
  );
  assert.equal(documents.get(itemRef.path).isDeleted, true);
});

test("concurrent edits to one item resolve atomically to one submitted version", async () => {
  seedEvent();
  await Promise.all(
    ["First edit", "Second edit"].map((title, index) =>
      handlers.applyEventChecklistStructure(
        {
          eventPath,
          scope: "shared",
          operation: "upsert",
          targetType: "item",
          targetId: "water",
          values: {
            sectionId: "general",
            title,
            sortOrder: index,
          },
        },
        context(index === 0 ? "attendeeA" : "attendeeB"),
      ),
    ),
  );
  assert.ok(
    ["First edit", "Second edit"].includes(documents.get(itemRef.path).title),
  );
  assert.ok([0, 1].includes(documents.get(itemRef.path).sortOrder));
});

test("shared and personal item reorders stay in their respective scopes", async () => {
  seedEvent();
  const secondItemPath = `${sectionRef.path}/items/snacks`;
  documents.set(secondItemPath, {
    title: "Snacks",
    sortOrder: 1,
    isGroup: false,
    isDeleted: false,
  });

  await handlers.applyEventChecklistStructure(
    {
      eventPath,
      scope: "shared",
      operation: "swapOrder",
      targetType: "item",
      targetId: "water",
      values: { sectionId: "general", otherId: "snacks" },
    },
    context("attendeeB"),
  );
  assert.equal(documents.get(itemRef.path).sortOrder, 1);
  assert.equal(documents.get(secondItemPath).sortOrder, 0);

  await handlers.applyEventChecklistStructure(
    {
      eventPath,
      scope: "personal",
      operation: "swapOrder",
      targetType: "item",
      targetId: "water",
      values: { sectionId: "general", otherId: "snacks" },
    },
    context("attendeeA"),
  );
  const overrideCollection =
    `${eventPath}/attendeeChecklists/attendeeA/structureOverrides`;
  const waterOverride = `${overrideCollection}/item_${Buffer.from(
    JSON.stringify(["general", "water"]),
  ).toString("base64url")}`;
  const snacksOverride = `${overrideCollection}/item_${Buffer.from(
    JSON.stringify(["general", "snacks"]),
  ).toString("base64url")}`;
  assert.equal(documents.get(waterOverride).sortOrder, 0);
  assert.equal(documents.get(snacksOverride).sortOrder, 1);
  assert.equal(documents.get(itemRef.path).sortOrder, 1);
});

test("template initialization copies structure for every attendee", async () => {
  documents.clear();
  documents.set(eventPath, {
    ownerRef,
    attendeeRefs: [attendeeA, attendeeB],
  });
  const templatePath = "users/owner/checklistTemplates/competition";
  const templateSectionPath = `${templatePath}/sections/packing`;
  const templateItemPath = `${templateSectionPath}/items/shoes`;
  documents.set(templatePath, {
    name: "Competition",
    category: "Competition",
  });
  documents.set(templateSectionPath, {
    title: "Packing",
    kind: "general",
    sortOrder: 0,
    isDeleted: false,
  });
  documents.set(templateItemPath, {
    title: "Dance shoes",
    sortOrder: 0,
    isGroup: false,
    isDeleted: false,
  });
  const originalTemplateItem = { ...documents.get(templateItemPath) };

  await handlers.initializeEventChecklist(
    { eventPath, templateId: "competition" },
    context("owner"),
  );

  assert.equal(
    documents.get(`${eventPath}/checklistSections/packing/items/shoes`).title,
    "Dance shoes",
  );
  assert.equal(
    documents.get(`${eventPath}/attendeeChecklists/attendeeA`).attendeeRef.path,
    attendeeA.path,
  );
  assert.equal(
    documents.get(`${eventPath}/attendeeChecklists/attendeeB`).attendeeRef.path,
    attendeeB.path,
  );
  assert.equal(
    documents.get(eventPath).checklistTemplateSnapshotHash,
    templateFingerprint([
      {
        id: "packing",
        title: "Packing",
        kind: "general",
        sortOrder: 0,
        items: [
          {
            id: "shoes",
            title: "Dance shoes",
            sortOrder: 0,
            isGroup: false,
          },
        ],
      },
    ]),
  );

  await handlers.applyEventChecklistStructure(
    {
      eventPath,
      scope: "shared",
      operation: "upsert",
      targetType: "item",
      targetId: "event-only",
      values: {
        sectionId: "packing",
        title: "Event-only item",
        sortOrder: 1,
      },
    },
    context("attendeeA"),
  );
  assert.deepEqual(documents.get(templateItemPath), originalTemplateItem);
});

test("reinitializing a checklist does not advance its template baseline", async () => {
  documents.clear();
  documents.set(eventPath, {
    ownerRef,
    attendeeRefs: [attendeeA],
  });
  const templatePath = "users/owner/checklistTemplates/competition";
  const templateSectionPath = `${templatePath}/sections/general`;
  const templateItemPath = `${templateSectionPath}/items/water`;
  documents.set(templatePath, { name: "Competition" });
  documents.set(templateSectionPath, {
    title: "General",
    kind: "general",
    sortOrder: 0,
    isDeleted: false,
  });
  documents.set(templateItemPath, {
    title: "Water",
    sortOrder: 0,
    isGroup: false,
    isDeleted: false,
  });

  await handlers.initializeEventChecklist(
    { eventPath, templateId: "competition" },
    context("owner"),
  );
  const originalBaseline =
    documents.get(eventPath).checklistTemplateSnapshotHash;
  await documentReference(templateItemPath).update({ title: "Newer water" });

  await handlers.initializeEventChecklist(
    { eventPath, templateId: "competition" },
    context("owner"),
  );

  assert.equal(
    documents.get(eventPath).checklistTemplateSnapshotHash,
    originalBaseline,
  );
  assert.equal(
    documents.get(`${eventPath}/checklistSections/general/items/water`).title,
    "Water",
  );
});

test("saving to an unchanged template updates only the selected user template", async () => {
  seedEvent();
  const selectedTemplatePath =
    "users/attendeeA/checklistTemplates/selected";
  const selectedSectionPath = `${selectedTemplatePath}/sections/general`;
  const unrelatedTemplatePath =
    "users/attendeeA/checklistTemplates/unrelated";
  const unrelatedSectionPath = `${unrelatedTemplatePath}/sections/general`;
  documents.set(selectedTemplatePath, { name: "Selected" });
  documents.set(selectedSectionPath, {
    title: "General",
    kind: "general",
    sortOrder: 0,
    isDeleted: false,
  });
  documents.set(`${selectedSectionPath}/items/water`, {
    title: "Water",
    sortOrder: 0,
    isGroup: false,
    isDeleted: false,
  });
  documents.set(`${sectionRef.path}/items/event-only`, {
    title: "Event-only",
    sortOrder: 1,
    isGroup: false,
    isDeleted: false,
  });
  documents.set(eventPath, {
    ...documents.get(eventPath),
    checklistTemplateSnapshotHash: templateFingerprint([
      {
        id: "general",
        title: "General",
        kind: "general",
        sortOrder: 0,
        items: [
          {
            id: "water",
            title: "Water",
            sortOrder: 0,
            isGroup: false,
          },
        ],
      },
    ]),
  });
  documents.set(unrelatedTemplatePath, { name: "Unrelated" });
  documents.set(unrelatedSectionPath, {
    title: "Keep",
    kind: "general",
    sortOrder: 0,
    isDeleted: false,
  });
  documents.set(`${unrelatedSectionPath}/items/keep`, {
    title: "Keep this customization",
    sortOrder: 0,
    isGroup: false,
    isDeleted: false,
  });

  await handlers.saveEventChecklistAsTemplate(
    {
      eventPath,
      templatePath: selectedTemplatePath,
    },
    context("attendeeA"),
  );

  assert.equal(
    documents.get(`${selectedSectionPath}/items/event-only`).title,
    "Event-only",
  );
  assert.equal(
    documents.get(`${unrelatedSectionPath}/items/keep`).title,
    "Keep this customization",
  );
  assert.equal(
    documents.get(selectedTemplatePath).checklistWriteLock,
    undefined,
  );
});

test("stale template saves fail without changing event or template content", async () => {
  seedEvent();
  const selectedTemplatePath =
    "users/attendeeA/checklistTemplates/selected";
  const selectedSectionPath = `${selectedTemplatePath}/sections/general`;
  documents.set(selectedTemplatePath, { name: "Selected" });
  documents.set(selectedSectionPath, {
    title: "General",
    kind: "general",
    sortOrder: 0,
    isDeleted: false,
  });
  documents.set(`${selectedSectionPath}/items/water`, {
    title: "Water, new template edit",
    sortOrder: 0,
    isGroup: false,
    isDeleted: false,
  });
  documents.set(eventPath, {
    ...documents.get(eventPath),
    checklistTemplateSnapshotHash: templateFingerprint([
      {
        id: "general",
        title: "General",
        kind: "general",
        sortOrder: 0,
        items: [
          {
            id: "water",
            title: "Water",
            sortOrder: 0,
            isGroup: false,
          },
        ],
      },
    ]),
  });
  const eventChecklistBefore = { ...documents.get(itemRef.path) };
  const templateItemBefore = {
    ...documents.get(`${selectedSectionPath}/items/water`),
  };

  await assert.rejects(
    handlers.saveEventChecklistAsTemplate(
      { eventPath, templatePath: selectedTemplatePath },
      context("attendeeA"),
    ),
    (error) => error.code === "failed-precondition",
  );

  assert.deepEqual(documents.get(itemRef.path), eventChecklistBefore);
  assert.deepEqual(
    documents.get(`${selectedSectionPath}/items/water`),
    templateItemBefore,
  );
  assert.equal(documents.get(selectedTemplatePath).checklistWriteLock, undefined);
});

test("legacy event snapshots without a template fingerprint cannot overwrite", async () => {
  seedEvent();
  const selectedTemplatePath =
    "users/attendeeA/checklistTemplates/selected";
  documents.set(selectedTemplatePath, { name: "Selected" });
  documents.set(`${selectedTemplatePath}/sections/general`, {
    title: "General",
    kind: "general",
    sortOrder: 0,
    isDeleted: false,
  });

  await assert.rejects(
    handlers.saveEventChecklistAsTemplate(
      { eventPath, templatePath: selectedTemplatePath },
      context("attendeeA"),
    ),
    (error) => error.code === "failed-precondition",
  );
});

test("deleting a checklist group hides its descendant items", async () => {
  seedEvent();
  for (const [id, data] of [
    ["bag", { title: "Bag", isGroup: true, parentId: null }],
    ["costume", { title: "Costume", isGroup: false, parentId: "bag" }],
    ["accessories", { title: "Accessories", isGroup: true, parentId: "bag" }],
    ["pins", { title: "Pins", isGroup: false, parentId: "accessories" }],
  ]) {
    documents.set(`${sectionRef.path}/items/${id}`, {
      ...data,
      sortOrder: 0,
      isDeleted: false,
    });
  }

  await handlers.applyEventChecklistStructure(
    {
      eventPath,
      scope: "shared",
      operation: "delete",
      targetType: "item",
      targetId: "bag",
      values: { sectionId: "general" },
    },
    context("attendeeA"),
  );

  for (const id of ["bag", "costume", "accessories", "pins"]) {
    assert.equal(
      documents.get(`${sectionRef.path}/items/${id}`).isDeleted,
      true,
    );
  }
});

test("personal group deletion only overrides that attendee's descendants", async () => {
  seedEvent();
  const overrideCollection =
    `${eventPath}/attendeeChecklists/attendeeA/structureOverrides`;
  const groupOverride = `${overrideCollection}/item_${Buffer.from(
    JSON.stringify(["general", "my-group"]),
  ).toString("base64url")}`;
  const childOverride = `${overrideCollection}/item_${Buffer.from(
    JSON.stringify(["general", "my-child"]),
  ).toString("base64url")}`;

  await handlers.applyEventChecklistStructure(
    {
      eventPath,
      scope: "personal",
      operation: "upsert",
      targetType: "item",
      targetId: "my-group",
      values: {
        sectionId: "general",
        title: "My list",
        sortOrder: 1,
        isGroup: true,
        parentId: null,
      },
    },
    context("attendeeA"),
  );
  await handlers.applyEventChecklistStructure(
    {
      eventPath,
      scope: "personal",
      operation: "upsert",
      targetType: "item",
      targetId: "my-child",
      values: {
        sectionId: "general",
        title: "My item",
        sortOrder: 0,
        isGroup: false,
        parentId: "my-group",
      },
    },
    context("attendeeA"),
  );
  await handlers.applyEventChecklistStructure(
    {
      eventPath,
      scope: "personal",
      operation: "delete",
      targetType: "item",
      targetId: "my-group",
      values: { sectionId: "general" },
    },
    context("attendeeA"),
  );

  assert.equal(documents.get(groupOverride).isDeleted, true);
  assert.equal(documents.get(childOverride).isDeleted, true);
  assert.equal(documents.get(itemRef.path).isDeleted, false);
});

test("non-attendees cannot change event checklist structure", async () => {
  seedEvent();

  await assert.rejects(
    handlers.applyEventChecklistStructure(
      {
        eventPath,
        scope: "shared",
        operation: "delete",
        targetType: "item",
        targetId: "water",
        values: { sectionId: "general" },
      },
      context("stranger"),
    ),
    (error) => error.code === "permission-denied",
  );
  assert.equal(documents.get(itemRef.path).isDeleted, false);
});

test("routine sections retain their reference and seed default items", async () => {
  seedEvent();
  const routineRef = documentReference("routines/routine1");
  documents.set(eventPath, {
    ownerRef,
    attendeeRefs: [attendeeA, attendeeB],
    routineRefs: [routineRef],
  });
  documents.set(routineRef.path, {
    routineName: "Jazz",
    createdBy: ownerRef,
  });

  await handlers.initializeEventChecklist(
    { eventPath },
    context("owner"),
  );

  const routineSection = documents.get(
    `${eventPath}/checklistSections/routine_routine1`,
  );
  assert.equal(routineSection.title, "Jazz");
  assert.equal(routineSection.routineRef.path, routineRef.path);
  assert.equal(
    documents.get(
      `${eventPath}/checklistSections/routine_routine1/items/default_costume`,
    ).title,
    "Costume",
  );
  assert.equal(
    documents.get(
      `${eventPath}/checklistSections/routine_routine1/items/default_accessories`,
    ).title,
    "Accessories",
  );
  assert.equal(
    documents.get(`${eventPath}/attendeeChecklists/attendeeA`).attendeeRef.path,
    attendeeA.path,
  );
  assert.equal(
    documents.get(`${eventPath}/attendeeChecklists/attendeeB`).attendeeRef.path,
    attendeeB.path,
  );

  await handlers.syncChecklistRoutineNames(
    {
      before: { data: () => ({ routineName: "Jazz" }) },
      after: { data: () => ({ routineName: "Jazz 2" }) },
    },
    { params: { routineId: "routine1" } },
  );
  assert.equal(
    documents.get(`${eventPath}/checklistSections/routine_routine1`).title,
    "Jazz 2",
  );
});
