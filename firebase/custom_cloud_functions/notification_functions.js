const functions = require("firebase-functions");
const admin = require("firebase-admin");
const {
  countdownLabel,
  followUpJobOptions,
  hasRelevantEventChange,
  scheduledTimeForOffset,
  stableDocumentId,
} = require("./notification_helpers");

const db = admin.firestore();
const JOBS = "danzing_notification_jobs";
const PROGRESS = "danzing_correction_progress";
const DAY_MS = 24 * 60 * 60 * 1000;
const MAX_ATTEMPTS = 10;
const retryableTrigger = functions.runWith({ failurePolicy: true });

function timestamp(date) {
  return admin.firestore.Timestamp.fromDate(date);
}

function dateFrom(value) {
  if (!value) return null;
  if (typeof value.toDate === "function") return value.toDate();
  const date = new Date(value);
  return Number.isNaN(date.getTime()) ? null : date;
}

function refsToPaths(values) {
  return [...new Set((values || [])
    .filter((value) => value && typeof value.path === "string")
    .map((value) => value.path))];
}

async function userInfo(userRef) {
  if (!userRef) {
    return { displayName: "A dancer", isIndependent: false, isAdmin: false };
  }
  const snapshot = await userRef.get();
  const data = snapshot.exists ? snapshot.data() : {};
  const role = String(data.userRole || "").toLowerCase();
  return {
    displayName:
      data.display_name || data.displayName || data.name || "A dancer",
    isIndependent:
      data.isIndependent === true ||
      role === "independent",
    isAdmin: data.isAdmin === true || role === "admin",
  };
}

function actorName(info) {
  return info.displayName;
}

function actorPayload(info) {
  return info.isIndependent ? {} : { uid: info.displayName };
}

async function routineRecipients(routine, actorRef) {
  const refs = [...(routine.invitedUsers || [])];
  let independentActor = false;
  if (actorRef) {
    independentActor = (await userInfo(actorRef)).isIndependent;
  }
  if (routine.createdBy) {
    const creator = await userInfo(routine.createdBy);
    if (creator.isIndependent) refs.push(routine.createdBy);
  }
  const recipients = refsToPaths(refs);
  const actor = actorRef && actorRef.path;
  const recipientInfo = await Promise.all(
    recipients.map((path) => userInfo(db.doc(path))),
  );
  return recipients.filter(
    (path, index) =>
      !recipientInfo[index].isAdmin &&
      (independentActor || path !== actor),
  );
}

function eventRecipientPaths(event, eventOwnerRef) {
  return refsToPaths([
    ...(event.attendeeRefs || []),
    eventOwnerRef,
  ]);
}

async function eventRecipients(event, excludeRef, eventOwnerRef) {
  return eventRecipientPaths(event, eventOwnerRef).filter(
    (path) => !excludeRef || path !== excludeRef.path,
  );
}

async function createJob({
  dedupeKey,
  notificationId,
  title,
  body,
  recipients,
  destination,
  parameters = {},
  scheduledAt = null,
  contentPath = null,
  eventPath = null,
  reminderOffset = null,
  timeZone = null,
  progressGuard = null,
  recipientKind = null,
  routinePath = null,
  actorPath = null,
  excludeRecipientPath = null,
  relevancePath = null,
  relevanceVersion = null,
}) {
  const recipientPaths = [...new Set(recipients || [])];
  if (!recipientPaths.length || !title || !body) return null;

  const id = stableDocumentId(dedupeKey);
  const ref = db.collection(JOBS).doc(id);
  const scheduledDate = dateFrom(scheduledAt);
  const now = new Date();
  const data = {
    dedupeKey,
    notificationId,
    title,
    body,
    recipients: recipientPaths,
    destination,
    parameterData: JSON.stringify(parameters),
    contentPath,
    eventPath,
    reminderOffset,
    timeZone,
    progressGuard,
    recipientKind,
    routinePath,
    actorPath,
    excludeRecipientPath,
    relevancePath,
    relevanceVersion,
    scheduledAt: scheduledDate ? timestamp(scheduledDate) : null,
    nextAttemptAt: timestamp(scheduledDate || now),
    status: "pending",
    attemptCount: 0,
    sentTokenRefs: [],
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  };

  return db.runTransaction(async (transaction) => {
    const existing = await transaction.get(ref);
    if (existing.exists) return ref;
    transaction.create(ref, data);
    return ref;
  });
}

async function createImmediateAndFollowUp(options) {
  const immediate = await createJob(options);
  if (!immediate) return null;
  const followUp = followUpJobOptions(options);
  if (followUp) await createJob(followUp);
  return immediate;
}

async function cancelPendingJobs(field, value, reason = "content_deleted") {
  if (!value) return;
  const snapshot = await db.collection(JOBS).where(field, "==", value).get();
  const pending = snapshot.docs.filter(
    (doc) => ["pending", "processing"].includes(doc.data().status),
  );
  for (let offset = 0; offset < pending.length; offset += 400) {
    const batch = db.batch();
    pending.slice(offset, offset + 400).forEach((doc) => {
      batch.update(doc.ref, {
        status: "cancelled",
        cancelReason: reason,
        cancelledAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    });
    await batch.commit();
  }
}

function correctionPageParameters(sessionRef, routineRef, audioUrl) {
  return {
    sessionRef: sessionRef.path,
    routineRef: routineRef.path,
    audioUrl: audioUrl || "",
  };
}

function correctionDate(session) {
  const date = dateFrom(session.sessionDate);
  return date
    ? date.toLocaleDateString("en-US", { timeZone: "UTC" })
    : "today";
}

async function correctionContext(sessionRef, actorRef) {
  const sessionSnapshot = await sessionRef.get();
  if (!sessionSnapshot.exists) return null;
  const session = sessionSnapshot.data();
  const routineRef = session.routineRef;
  if (!routineRef) return null;
  const routineSnapshot = await routineRef.get();
  if (!routineSnapshot.exists) return null;
  const routine = routineSnapshot.data();
  return {
    session,
    sessionRef,
    routine,
    routineRef,
    routineName: routine.routineName || "your routine",
    audioUrl: routine.musicAudio || "",
    recipients: await routineRecipients(routine, actorRef || session.createdBy),
    actorRef: actorRef || session.createdBy || null,
  };
}

async function sendCorrectionCreated(context, itemRefs, eventKey) {
  const author = await userInfo(context.actorRef);
  const date = correctionDate(context.session);
  const routineName = context.routineName;
  const recipients = context.recipients;
  const params = correctionPageParameters(
    context.sessionRef,
    context.routineRef,
    context.audioUrl,
  );

  await createImmediateAndFollowUp({
    dedupeKey: `COR0:${eventKey}`,
    notificationId: "COR0",
    title: "🔥NEW CORRECTION",
    body: `${actorName(author)} noted corrections on ${date} for ${routineName}`,
    recipients,
    destination: "ViewCorrectionItemsPage",
    parameters: {
      ...params,
      ...actorPayload(author),
      routineName,
      correctionsDate: date,
    },
    contentPath: context.sessionRef.path,
    recipientKind: "routine",
    routinePath: context.routineRef.path,
    actorPath: context.actorRef?.path || null,
    followUp: true,
  });

  for (const itemRef of itemRefs) {
    const itemSnapshot = await itemRef.get();
    if (!itemSnapshot.exists) continue;
    const item = itemSnapshot.data();
    const targets = refsToPaths(item.targetUserRef);
    const itemAuthor = await userInfo(item.createdBy || context.session.createdBy);
    for (const targetPath of targets) {
      if ((await userInfo(db.doc(targetPath))).isAdmin) continue;
      await createJob({
        dedupeKey: `COR4:${itemRef.path}:${targetPath}`,
        notificationId: "COR4",
        title: "‼️INDIVIDUAL CORRECTION",
        body: `${actorName(itemAuthor)} mentioned you in corrections for ${date}`,
        recipients: [targetPath],
        destination: "ViewCorrectionItemsPage",
        parameters: {
          ...params,
          ...actorPayload(itemAuthor),
          correctionsDate: date,
        },
        contentPath: context.sessionRef.path,
        relevancePath: itemRef.path,
        recipientKind: "tagged",
        routinePath: context.routineRef.path,
        actorPath: item.createdBy?.path || null,
      });
    }
  }
}

function isRoutineMember(userRef, routine) {
  return (
    routine.createdBy?.path === userRef.path ||
    (routine.invitedUsers || []).some((ref) => ref.path === userRef.path)
  );
}

exports.notifyCorrectionCreated = functions.https.onCall(
  async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        "unauthenticated",
        "Sign in before publishing a correction notification.",
      );
    }
    const sessionPath = data && data.sessionPath;
    const itemPaths = Array.isArray(data && data.itemPaths)
      ? [...new Set(data.itemPaths)]
      : [];
    if (
      typeof sessionPath !== "string" ||
      !sessionPath.startsWith("FeedbackSession/") ||
      itemPaths.length === 0 ||
      itemPaths.length > 100
    ) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "A correction session and its completed correction items are required.",
      );
    }

    const sessionRef = db.doc(sessionPath);
    const userRef = db.doc(`users/${context.auth.uid}`);
    const correction = await correctionContext(sessionRef, userRef);
    if (!correction) {
      throw new functions.https.HttpsError(
        "not-found",
        "The correction session or routine no longer exists.",
      );
    }
    const routine = correction.routine;
    const userSnapshot = await userRef.get();
    const user = userSnapshot.exists ? userSnapshot.data() : {};
    const isTeamAdmin =
      (user.isAdmin === true ||
        String(user.userRole || "").toLowerCase() === "admin") &&
      user.teamRef &&
      routine.teamRef &&
      user.teamRef.path === routine.teamRef.path;
    if (!isRoutineMember(userRef, routine) && !isTeamAdmin) {
      throw new functions.https.HttpsError(
        "permission-denied",
        "You are not allowed to publish corrections for this routine.",
      );
    }

    const itemRefs = itemPaths.map((path) => db.doc(path));
    const items = await Promise.all(itemRefs.map((ref) => ref.get()));
    if (
      items.some(
        (item) =>
          !item.exists || item.data().sessionRef?.path !== sessionRef.path,
      )
    ) {
      throw new functions.https.HttpsError(
        "failed-precondition",
        "Every correction item must belong to the requested session.",
      );
    }
    if (
      items.some(
        (item) => item.data().createdBy?.path !== userRef.path,
      )
    ) {
      throw new functions.https.HttpsError(
        "permission-denied",
        "Only the correction author can publish its notification.",
      );
    }
    const eventKey = itemRefs.map((ref) => ref.path).sort().join("|");
    await sendCorrectionCreated(correction, itemRefs, eventKey);
    return { success: true };
  },
);

exports.notifyCorrectionEdited = functions.https.onCall(
  async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        "unauthenticated",
        "Sign in before publishing a correction edit.",
      );
    }
    const itemPath = data && data.itemPath;
    if (typeof itemPath !== "string" || !itemPath.startsWith("CorrectionItem/")) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "A valid correction item is required.",
      );
    }
    const itemRef = db.doc(itemPath);
    const itemSnapshot = await itemRef.get();
    if (!itemSnapshot.exists) {
      throw new functions.https.HttpsError(
        "not-found",
        "The correction item no longer exists.",
      );
    }
    const item = itemSnapshot.data();
    if (item.updatedBy?.path !== `users/${context.auth.uid}`) {
      throw new functions.https.HttpsError(
        "permission-denied",
        "This correction edit was not made by the signed-in user.",
      );
    }
    const actorRef = db.doc(`users/${context.auth.uid}`);
    const contextData = await correctionContext(item.sessionRef, actorRef);
    if (!contextData) {
      throw new functions.https.HttpsError(
        "not-found",
        "The correction session or routine no longer exists.",
      );
    }
    const updatedAt = dateFrom(item.updatedAt);
    const eventKey = updatedAt
      ? updatedAt.getTime()
      : itemSnapshot.updateTime.toMillis();
    const author = await userInfo(actorRef);
    await createImmediateAndFollowUp({
      dedupeKey: `COR3:${itemRef.path}:${eventKey}`,
      notificationId: "COR3",
      title: "✏️CORRECTION CHANGED",
      body: `${actorName(author)} edited corrections from ${correctionDate(
        contextData.session,
      )} for ${contextData.routineName}`,
      recipients: contextData.recipients,
      destination: "ViewCorrectionItemsPage",
      parameters: {
        ...correctionPageParameters(
          contextData.sessionRef,
          contextData.routineRef,
          contextData.audioUrl,
        ),
        ...actorPayload(author),
        routineName: contextData.routineName,
        correctionsDate: correctionDate(contextData.session),
      },
      contentPath: contextData.sessionRef.path,
      recipientKind: "routine",
      routinePath: contextData.routineRef.path,
      actorPath: `users/${context.auth.uid}`,
      relevancePath: itemRef.path,
      relevanceVersion: String(eventKey),
      followUp: true,
    });
    return { success: true };
  },
);

async function updateCorrectionProgress(sessionRef) {
  const context = await correctionContext(sessionRef);
  if (!context) return;
  const itemsSnapshot = await db
    .collection("CorrectionItem")
    .where("sessionRef", "==", sessionRef)
    .get();
  const total = itemsSnapshot.size;
  const stateRef = db.collection(PROGRESS).doc(stableDocumentId(sessionRef.path));
  if (total === 0) {
    await cancelPendingJobs("contentPath", sessionRef.path);
    await stateRef.set(
      {
        sessionPath: sessionRef.path,
        percentage: 0,
        lowSince: null,
        completionNotified: false,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true },
    );
    return;
  }
  const complete = itemsSnapshot.docs.filter(
    (item) => item.data().isDone === true,
  ).length;
  const percentage = Math.floor((complete / total) * 100);
  const now = new Date();
  const progressState = await db.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(stateRef);
    const oldState = snapshot.exists ? snapshot.data() : {};
    const previousLowSince = dateFrom(oldState.lowSince);
    const lowSince =
      percentage >= 50
        ? null
        : previousLowSince || timestamp(now);
    const state = {
      sessionPath: sessionRef.path,
      percentage,
      lowSince,
      completionNotified: oldState.completionNotified === true,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };
    transaction.set(stateRef, state, { merge: true });
    return state;
  });

  if (percentage >= 50) {
    await cancelPendingJobs("progressGuard.sessionPath", sessionRef.path);
  }

  if (percentage < 50 && progressState.lowSince) {
    const lowSinceDate = dateFrom(progressState.lowSince);
    const due = new Date(lowSinceDate.getTime() + 7 * DAY_MS);
    const progressGuard = {
      sessionPath: sessionRef.path,
      lowSinceMillis: lowSinceDate.getTime(),
    };
    const params = correctionPageParameters(
      context.sessionRef,
      context.routineRef,
      context.audioUrl,
    );
    await createJob({
      dedupeKey: `COR1:${sessionRef.path}:${lowSinceDate.getTime()}`,
      notificationId: "COR1",
      title: `🤔Review your corrections for ${context.routineName}!`,
      body: `Current progress: ${percentage}%`,
      recipients: context.recipients,
      destination: "ViewCorrectionItemsPage",
      parameters: {
        ...params,
        routineName: context.routineName,
        progress: percentage,
      },
      scheduledAt: due,
      contentPath: sessionRef.path,
      progressGuard,
      recipientKind: "routine",
      routinePath: context.routineRef.path,
      actorPath: context.session.createdBy?.path || null,
    });
  }

  if (percentage === 100 && !progressState.completionNotified) {
    const completeJob = await createJob({
      dedupeKey: `COR2:${sessionRef.path}`,
      notificationId: "COR2",
      title: "🥳CONGRATS!",
      body: `all corrections retained for ${context.routineName}!`,
      recipients: context.recipients,
      destination: "ViewCorrectionItemsPage",
      parameters: {
        ...correctionPageParameters(
          context.sessionRef,
          context.routineRef,
          context.audioUrl,
        ),
        routineName: context.routineName,
        progress: 100,
      },
      contentPath: sessionRef.path,
      recipientKind: "routine",
      routinePath: context.routineRef.path,
      actorPath: context.session.createdBy?.path || null,
    });
    if (completeJob) {
      await stateRef.update({ completionNotified: true });
    }
  }
}

exports.onCorrectionItemWritten = retryableTrigger.firestore
  .document("CorrectionItem/{itemId}")
  .onWrite(async (change) => {
    const sessionRef =
      change.after.exists
        ? change.after.data().sessionRef
        : change.before.data().sessionRef;
    if (sessionRef) await updateCorrectionProgress(sessionRef);
  });

exports.onFeedbackSessionDeleted = retryableTrigger.firestore
  .document("FeedbackSession/{sessionId}")
  .onDelete(async (snapshot) => {
    await cancelPendingJobs("contentPath", snapshot.ref.path);
    await db
      .collection(PROGRESS)
      .doc(stableDocumentId(snapshot.ref.path))
      .delete();
    return null;
  });

async function fileRecipients(file, actorRef) {
  if (!file.routineRef) return [];
  const routineSnapshot = await file.routineRef.get();
  if (!routineSnapshot.exists) return [];
  const recipients = await routineRecipients(routineSnapshot.data(), actorRef);
  if (file.shareWithRoutineMembers === true) return recipients;
  const sharedWith = new Set(refsToPaths(file.sharedWith));
  return recipients.filter((path) => sharedWith.has(path));
}

exports.onFileCreated = retryableTrigger.firestore
  .document("files/{fileId}")
  .onCreate(async (snapshot) => {
    const file = snapshot.data();
    if (!file.routineRef) return null;
    const recipients = await fileRecipients(file, file.uploadedBy);
    const author = await userInfo(file.uploadedBy);
    const name = file.fileName || "a file";
    const folder = file.subFolder || "Files";
    await createImmediateAndFollowUp({
      dedupeKey: `FIL0:${snapshot.ref.path}`,
      notificationId: "FIL0",
      title: "📂NEW FILE UPLOAD",
      body: `${actorName(author)} uploaded ${name} to ${folder}`,
      recipients,
      destination: "RoutineFilesPage",
      parameters: {
        routineRef: file.routineRef.path,
        filesRef: snapshot.ref.path,
        ...actorPayload(author),
        fileName: name,
        subfolderName: folder,
      },
      contentPath: snapshot.ref.path,
      recipientKind: "file",
      routinePath: file.routineRef.path,
      actorPath: file.uploadedBy?.path || null,
      followUp: true,
    });
    return null;
  });

exports.onFileDeleted = retryableTrigger.firestore
  .document("files/{fileId}")
  .onDelete(async (snapshot) => {
    const file = snapshot.data();
    await cancelPendingJobs("contentPath", snapshot.ref.path);
    const actorRef = file.deletedBy || file.uploadedBy;
    const recipients = await fileRecipients(file, actorRef);
    const author = await userInfo(actorRef);
    await createJob({
      dedupeKey: `FIL1:${snapshot.ref.path}`,
      notificationId: "FIL1",
      title: "📂FILE DELETED",
      body: `${actorName(author)} deleted ${file.fileName || "a file"}`,
      recipients,
      destination: "FileStoragePage",
      parameters: {
        ...actorPayload(author),
        fileName: file.fileName || "",
      },
      routinePath: file.routineRef?.path || null,
      actorPath: actorRef?.path || null,
      recipientKind: "routine_snapshot",
    });
    return null;
  });

function eventDateTimeWithoutZone(start) {
  const date = dateFrom(start);
  return date ? date.toISOString() : "";
}

function eventParams(eventRef) {
  return { eventR: eventRef.path };
}

async function createEventInvitationJob(
  eventRef,
  event,
  recipients,
  dedupeKey,
  recipientKind = "event",
) {
  if (!recipients.length) return;
  const ownerRef = eventRef.parent.parent;
  const author = await userInfo(ownerRef);
  const start = dateFrom(event.start);
  const eventDate = start
    ? start.toLocaleDateString("en-US", { timeZone: "UTC" })
    : "";
  await createJob({
    dedupeKey,
    notificationId: "CAL0",
    title: `📅${actorName(author)} created ${event.title || "an event"}`,
    body: "This event is coming up. Tap to review the event details.",
    recipients,
    destination: "EventDetails",
    parameters: {
      ...eventParams(eventRef),
      ...actorPayload(author),
      eventName: event.title || "",
      eventDate,
      eventTime: eventDateTimeWithoutZone(event.start),
    },
    contentPath: eventRef.path,
    eventPath: eventRef.path,
    recipientKind,
  });
}

function eventStartJobOptions(eventRef, event, recipients, due) {
  const name = event.title || "event";
  return {
    dedupeKey: `CAL3:${eventRef.path}`,
    notificationId: "CAL3",
    title: `⚡${name} STARTED!`,
    body: `${name} is happening now- good luck! 😌`,
    recipients,
    destination: "EventDetails",
    parameters: { ...eventParams(eventRef), eventName: name },
    scheduledAt: due,
    eventPath: eventRef.path,
    contentPath: eventRef.path,
    reminderOffset: "start",
    recipientKind: "event",
  };
}

async function createEventStartJob(eventRef, event) {
  const start = dateFrom(event.start);
  if (!start || start <= new Date()) return;
  const recipients = await eventRecipients(
    event,
    null,
    eventRef.parent.parent,
  );
  await createJob(eventStartJobOptions(eventRef, event, recipients, start));
}

exports.onEventCreated = retryableTrigger.firestore
  .document("users/{ownerUid}/timelineEvents/{eventId}")
  .onCreate(async (snapshot) => {
    const event = snapshot.data();
    const ownerRef = snapshot.ref.parent.parent;
    const recipients = await eventRecipients(event, null, ownerRef);
    await createEventInvitationJob(
      snapshot.ref,
      event,
      recipients,
      `CAL0:${snapshot.ref.path}`,
    );
    await createEventStartJob(snapshot.ref, event);
    return null;
  });

async function rescheduleEventJobs(eventRef, event) {
  const snapshot = await db
    .collection(JOBS)
    .where("eventPath", "==", eventRef.path)
    .get();
  const start = dateFrom(event.start);
  const title = event.title || "event";
  const now = new Date();
  const recipients = await eventRecipients(
    event,
    null,
    eventRef.parent.parent,
  );
  for (const doc of snapshot.docs) {
    const job = doc.data();
    if (!["CAL2", "CAL3"].includes(job.notificationId)) continue;
    if (
      job.status !== "pending" &&
      !(job.status === "cancelled" && job.cancelReason === "past_due")
    ) {
      continue;
    }
    const due =
      job.notificationId === "CAL3"
        ? start
        : start && job.reminderOffset
          ? scheduledTimeForOffset(start, job.reminderOffset, job.timeZone)
          : null;
    if (!due || due <= now) {
      await doc.ref.update({
        status: "cancelled",
        cancelReason: "past_due",
        cancelledAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      continue;
    }
    const isCountdown = job.notificationId === "CAL2";
    const label = countdownLabel(job.reminderOffset);
    const parameters = JSON.parse(job.parameterData || "{}");
    parameters.eventName = title;
    if (isCountdown) parameters.countdown = label;
    await doc.ref.update({
      title: isCountdown
        ? `🚀T-MINUS ${label} TO ${title}`
        : `⚡${title} STARTED!`,
      body: isCountdown
        ? job.reminderOffset === "start"
          ? `It's time for ${title}! Click to review the event details.`
          : `${label[0].toUpperCase()}${label.slice(1)} until ${title}! Click to review the event details.`
        : `${title} is happening now- good luck! 😌`,
      recipients,
      parameterData: JSON.stringify(parameters),
      scheduledAt: timestamp(due),
      nextAttemptAt: timestamp(due),
      status: "pending",
      cancelReason: admin.firestore.FieldValue.delete(),
      cancelledAt: admin.firestore.FieldValue.delete(),
    });
  }
}

exports.onEventUpdated = retryableTrigger.firestore
  .document("users/{ownerUid}/timelineEvents/{eventId}")
  .onUpdate(async (change) => {
    const before = change.before.data();
    const after = change.after.data();
    await rescheduleEventJobs(change.after.ref, after);
    const priorRecipients = new Set(
      eventRecipientPaths(before, change.before.ref.parent.parent),
    );
    const newlyIncluded = eventRecipientPaths(
      after,
      change.after.ref.parent.parent,
    ).filter((path) => !priorRecipients.has(path));
    if (newlyIncluded.length) {
      await createEventInvitationJob(
        change.after.ref,
        after,
        newlyIncluded,
        `CAL0:${change.after.ref.path}:${change.after.updateTime.toMillis()}`,
        "event_addition",
      );
    }
    if (!hasRelevantEventChange(before, after)) return null;

    const changed = [];
    if (
      dateFrom(before.start)?.getTime() !== dateFrom(after.start)?.getTime()
    ) {
      changed.push("date/time");
    }
    if ((before.location || "") !== (after.location || "")) {
      changed.push("location");
    }
    if (!changed.length) return null;

    const recipients = await eventRecipients(
      after,
      null,
      change.after.ref.parent.parent,
    );
    const description =
      changed.length === 1
        ? changed[0]
        : `${changed.slice(0, -1).join(", ")} and ${changed[changed.length - 1]}`;
    const body =
      changed.length === 1 && changed[0] === "location"
        ? `Event location is now ${after.location || "not specified"}.`
        : `The event ${description} changed. Tap to review the event details.`;
    await createJob({
      dedupeKey: `CAL1:${change.after.ref.path}:${change.after.updateTime.toMillis()}`,
      notificationId: "CAL1",
      title: `‼️${after.title || "Event"} UPDATE`,
      body,
      recipients,
      destination: "EventDetails",
      parameters: {
        ...eventParams(change.after.ref),
        eventName: after.title || "",
        changed: description,
      },
      contentPath: change.after.ref.path,
      eventPath: change.after.ref.path,
      recipientKind: "event",
    });
    return null;
  });

exports.onEventDeleted = retryableTrigger.firestore
  .document("users/{ownerUid}/timelineEvents/{eventId}")
  .onDelete(async (snapshot) => {
    const event = snapshot.data();
    await cancelPendingJobs("eventPath", snapshot.ref.path);
    const ownerRef = event.deletedBy || event.ownerRef || snapshot.ref.parent.parent;
    const author = await userInfo(ownerRef);
    const recipients = await eventRecipients(
      event,
      null,
      snapshot.ref.parent.parent,
    );
    await createJob({
      dedupeKey: `CAL4:${snapshot.ref.path}`,
      notificationId: "CAL4",
      title: "‼️EVENT DELETED",
      body: `${actorName(author)} deleted ${event.title || "an event"}`,
      recipients,
      destination: "Calendar",
      parameters: {
        ...actorPayload(author),
        eventName: event.title || "",
      },
    });
    return null;
  });

async function sendAnnouncement(eventRef, postRef, post) {
  if (post.type !== "announcement" || !["reminder", "change"].includes(post.category)) {
    return;
  }
  const eventSnapshot = await eventRef.get();
  if (!eventSnapshot.exists) return;
  const event = eventSnapshot.data();
  const authorRef = post.authorRef;
  const author = await userInfo(authorRef);
  const recipients = await eventRecipients(
    event,
    authorRef,
    eventRef.parent.parent,
  );
  await createJob({
    dedupeKey: `ANN0:${postRef.path}`,
    notificationId: "ANN0",
    title: "📢 NEW ANNOUNCEMENT",
    body: `${actorName(author)} posted a new ${post.category} for ${event.title || "an event"}`,
    recipients,
    destination: "EventDetails",
    parameters: {
      ...eventParams(eventRef),
      ...actorPayload(author),
      eventName: event.title || "",
      announcementCategory: post.category,
      openEventBoard: true,
    },
    contentPath: postRef.path,
    eventPath: eventRef.path,
    recipientKind: "event",
    excludeRecipientPath: authorRef?.path || null,
  });
}

exports.onAnnouncementCreated = retryableTrigger.firestore
  .document("users/{ownerUid}/timelineEvents/{eventId}/boardPosts/{postId}")
  .onCreate(async (snapshot, context) => {
    const eventRef = db.doc(
      `users/${context.params.ownerUid}/timelineEvents/${context.params.eventId}`,
    );
    await sendAnnouncement(eventRef, snapshot.ref, snapshot.data());
    return null;
  });

exports.onAnnouncementUpdated = retryableTrigger.firestore
  .document("users/{ownerUid}/timelineEvents/{eventId}/boardPosts/{postId}")
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const post = change.after.data();
    if (
      before.type !== "announcement" ||
      post.type !== "announcement" ||
      ["category", "title", "content", "attachments"].every(
        (field) =>
          JSON.stringify(before[field] ?? null) ===
          JSON.stringify(post[field] ?? null),
      )
    ) {
      return null;
    }
    const eventRef = db.doc(
      `users/${context.params.ownerUid}/timelineEvents/${context.params.eventId}`,
    );
    const eventSnapshot = await eventRef.get();
    if (!eventSnapshot.exists) return null;
    const event = eventSnapshot.data();
    await createJob({
      dedupeKey: `CAL1:${change.after.ref.path}:${change.after.updateTime.toMillis()}`,
      notificationId: "CAL1",
      title: `‼️${event.title || "Event"} UPDATE`,
      body: "The announcement board changed. Tap to review the event details.",
      recipients: await eventRecipients(
        event,
        null,
        eventRef.parent.parent,
      ),
      destination: "EventDetails",
      parameters: {
        ...eventParams(eventRef),
        eventName: event.title || "",
        changed: "announcement board",
        openEventBoard: true,
      },
      contentPath: eventRef.path,
      eventPath: eventRef.path,
      recipientKind: "event",
    });
    return null;
  });

exports.onAnnouncementDeleted = retryableTrigger.firestore
  .document("users/{ownerUid}/timelineEvents/{eventId}/boardPosts/{postId}")
  .onDelete(async (snapshot, context) => {
    const post = snapshot.data();
    if (post.type !== "announcement") return null;
    const eventRef = db.doc(
      `users/${context.params.ownerUid}/timelineEvents/${context.params.eventId}`,
    );
    const eventSnapshot = await eventRef.get();
    if (!eventSnapshot.exists) return null;
    const event = eventSnapshot.data();
    await createJob({
      dedupeKey: `CAL1:${snapshot.ref.path}:deleted`,
      notificationId: "CAL1",
      title: `‼️${event.title || "Event"} UPDATE`,
      body: "The announcement board changed. Tap to review the event details.",
      recipients: await eventRecipients(
        event,
        null,
        eventRef.parent.parent,
      ),
      destination: "EventDetails",
      parameters: {
        ...eventParams(eventRef),
        eventName: event.title || "",
        changed: "announcement board",
        openEventBoard: true,
      },
      contentPath: eventRef.path,
      eventPath: eventRef.path,
      recipientKind: "event",
    });
    return null;
  });

function validOffsets(offsets) {
  const allowed = new Set(["month", "week", "day", "hour", "start"]);
  return (
    Array.isArray(offsets) &&
    offsets.length <= allowed.size &&
    offsets.every((offset) => allowed.has(offset))
  );
}

async function eventEditAllowed(user, uid, event, eventRef) {
  return eventRef.parent.parent.id === uid;
}

exports.scheduleEventCountdowns = functions.https.onCall(
  async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        "unauthenticated",
        "Sign in before scheduling event notifications.",
      );
    }
    const eventPath = data && data.eventPath;
    const offsets = data && data.offsets;
    const timeZone = data && data.timeZone;
    if (
      typeof eventPath !== "string" ||
      !/^users\/[^/]+\/timelineEvents\/[^/]+$/.test(eventPath) ||
      !validOffsets(offsets) ||
      typeof timeZone !== "string" ||
      timeZone.length > 100
    ) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "A valid event, reminder cadence, and IANA time zone are required.",
      );
    }
    try {
      new Intl.DateTimeFormat("en-US", { timeZone }).format(new Date());
    } catch (error) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "The supplied time zone is not a valid IANA time zone.",
      );
    }
    const eventRef = db.doc(eventPath);
    const eventSnapshot = await eventRef.get();
    if (!eventSnapshot.exists) {
      throw new functions.https.HttpsError("not-found", "The event no longer exists.");
    }
    const event = eventSnapshot.data();
    if (!(await eventEditAllowed(null, context.auth.uid, event, eventRef))) {
      throw new functions.https.HttpsError(
        "permission-denied",
        "Only the event creator can configure its reminders.",
      );
    }

    const start = dateFrom(event.start);
    if (!start) {
      throw new functions.https.HttpsError(
        "failed-precondition",
        "The event does not have a valid start time.",
      );
    }
    const recipients = await eventRecipients(
      event,
      null,
      eventRef.parent.parent,
    );
    const selectedOffsets = new Set(offsets);
    const existingSnapshot = await db
      .collection(JOBS)
      .where("eventPath", "==", eventRef.path)
      .get();
    const existingJobs = new Map(
      existingSnapshot.docs
        .filter((doc) => doc.data().notificationId === "CAL2")
        .map((doc) => [doc.data().reminderOffset, doc]),
    );
    for (const [offset, doc] of existingJobs) {
      if (selectedOffsets.has(offset)) continue;
      await db.runTransaction(async (transaction) => {
        const current = await transaction.get(doc.ref);
        if (
          current.exists &&
          ["pending", "processing"].includes(current.data().status)
        ) {
          transaction.update(doc.ref, {
            status: "cancelled",
            cancelReason: "selection_changed",
            cancelledAt: admin.firestore.FieldValue.serverTimestamp(),
          });
        }
      });
    }

    for (const offset of selectedOffsets) {
      const due = scheduledTimeForOffset(start, offset, timeZone);
      const existing = existingJobs.get(offset);
      if (due <= new Date()) {
        if (existing) {
          await db.runTransaction(async (transaction) => {
            const current = await transaction.get(existing.ref);
            if (
              current.exists &&
              current.data().status !== "delivered" &&
              current.data().status !== "processing"
            ) {
              transaction.update(existing.ref, {
                status: "cancelled",
                cancelReason: "past_due",
                cancelledAt: admin.firestore.FieldValue.serverTimestamp(),
              });
            }
          });
        }
        continue;
      }
      const label = countdownLabel(offset);
      const name = event.title || "event";
      const jobOptions = {
        dedupeKey: `CAL2:${eventRef.path}:${offset}`,
        notificationId: "CAL2",
        title: `🚀T-MINUS ${label.toUpperCase()} TO ${name}`,
        body:
          offset === "start"
            ? `It's time for ${name}! Click to review the event details.`
            : `${label[0].toUpperCase()}${label.slice(1)} until ${name}! Click to review the event details.`,
        recipients,
        destination: "EventDetails",
        parameters: {
          ...eventParams(eventRef),
          eventName: name,
          countdown: label,
        },
        scheduledAt: due,
        contentPath: eventRef.path,
        eventPath: eventRef.path,
        reminderOffset: offset,
        timeZone,
        recipientKind: "event",
      };
      if (!existing) {
        await createJob(jobOptions);
        continue;
      }
      await db.runTransaction(async (transaction) => {
        const current = await transaction.get(existing.ref);
        if (
          !current.exists ||
          current.data().status === "delivered" ||
          current.data().status === "processing"
        ) {
          return;
        }
        const fields = {
          title: jobOptions.title,
          body: jobOptions.body,
          recipients: jobOptions.recipients,
          destination: jobOptions.destination,
          parameterData: JSON.stringify(jobOptions.parameters),
          contentPath: jobOptions.contentPath,
          eventPath: jobOptions.eventPath,
          reminderOffset: jobOptions.reminderOffset,
          timeZone: jobOptions.timeZone,
          recipientKind: jobOptions.recipientKind,
          scheduledAt: timestamp(due),
          nextAttemptAt: timestamp(due),
          status: "pending",
          cancelReason: admin.firestore.FieldValue.delete(),
          cancelledAt: admin.firestore.FieldValue.delete(),
          leaseUntil: admin.firestore.FieldValue.delete(),
        };
        if (current.data().status === "failed") {
          fields.attemptCount = 0;
        }
        transaction.update(existing.ref, fields);
      });
    }
    return { success: true };
  },
);

exports.getEventCountdowns = functions.https.onCall(
  async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        "unauthenticated",
        "Sign in before reading event reminders.",
      );
    }
    const eventPath = data && data.eventPath;
    if (
      typeof eventPath !== "string" ||
      !/^users\/[^/]+\/timelineEvents\/[^/]+$/.test(eventPath)
    ) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "A valid event is required.",
      );
    }
    const eventRef = db.doc(eventPath);
    const eventSnapshot = await eventRef.get();
    if (!eventSnapshot.exists) {
      throw new functions.https.HttpsError("not-found", "The event no longer exists.");
    }
    if (eventRef.parent.parent.id !== context.auth.uid) {
      throw new functions.https.HttpsError(
        "permission-denied",
        "Only the event creator can read its reminders.",
      );
    }
    const jobs = await db
      .collection(JOBS)
      .where("eventPath", "==", eventRef.path)
      .get();
    const offsets = [
      ...new Set(
        jobs.docs
          .map((doc) => doc.data())
          .filter(
            (job) =>
              job.notificationId === "CAL2" &&
              (job.status !== "cancelled" ||
                job.cancelReason === "past_due"),
          )
          .map((job) => job.reminderOffset)
          .filter((offset) => typeof offset === "string"),
      ),
    ];
    return { offsets };
  },
);

async function preflight(job) {
  let contentSnapshot = null;
  if (job.contentPath) {
    contentSnapshot = await db.doc(job.contentPath).get();
    if (!contentSnapshot.exists) return { valid: false };
  }
  let relevanceSnapshot = null;
  if (job.relevancePath) {
    relevanceSnapshot = await db.doc(job.relevancePath).get();
    if (!relevanceSnapshot.exists) return { valid: false };
  }
  let recipients = job.recipients || [];
  if (
    job.recipientKind === "event" ||
    job.recipientKind === "event_addition"
  ) {
    const eventSnapshot =
      contentSnapshot && contentSnapshot.ref.path === job.eventPath
        ? contentSnapshot
        : await db.doc(job.eventPath).get();
    if (!eventSnapshot.exists) return { valid: false };
    if (
      job.notificationId === "ANN0" &&
      eventSnapshot.data().eventBoardEnabled !== true
    ) {
      return { valid: false };
    }
    const excludeRef = job.excludeRecipientPath
      ? db.doc(job.excludeRecipientPath)
      : null;
    if (job.recipientKind === "event_addition") {
      const currentRecipients = new Set(
        eventRecipientPaths(
          eventSnapshot.data(),
          eventSnapshot.ref.parent.parent,
        ),
      );
      recipients = (job.recipients || []).filter(
        (path) =>
          currentRecipients.has(path) &&
          (!excludeRef || path !== excludeRef.path),
      );
    } else {
      recipients = await eventRecipients(
        eventSnapshot.data(),
        excludeRef,
        eventSnapshot.ref.parent.parent,
      );
    }
  } else if (job.recipientKind === "routine") {
    const routineSnapshot = await db.doc(job.routinePath).get();
    if (!routineSnapshot.exists) return { valid: false };
    const actorRef = job.actorPath ? db.doc(job.actorPath) : null;
    recipients = await routineRecipients(routineSnapshot.data(), actorRef);
  } else if (job.recipientKind === "file") {
    if (!contentSnapshot || !job.routinePath) return { valid: false };
    const actorRef = job.actorPath ? db.doc(job.actorPath) : null;
    const authorized = new Set(
      await fileRecipients(contentSnapshot.data(), actorRef),
    );
    recipients = (job.recipients || []).filter((path) =>
      authorized.has(path),
    );
  } else if (job.recipientKind === "routine_snapshot") {
    if (!job.routinePath) return { valid: false };
    const routineSnapshot = await db.doc(job.routinePath).get();
    if (!routineSnapshot.exists) return { valid: false };
    const actorRef = job.actorPath ? db.doc(job.actorPath) : null;
    const currentMembers = new Set(
      await routineRecipients(routineSnapshot.data(), actorRef),
    );
    recipients = (job.recipients || []).filter((path) =>
      currentMembers.has(path),
    );
  } else if (job.recipientKind === "tagged") {
    const routineSnapshot = await db.doc(job.routinePath).get();
    const targetPath = (job.recipients || [])[0];
    if (
      !routineSnapshot.exists ||
      !targetPath ||
      !relevanceSnapshot ||
      !refsToPaths(relevanceSnapshot.data().targetUserRef).includes(targetPath) ||
      !isRoutineMember(db.doc(targetPath), routineSnapshot.data()) ||
      (await userInfo(db.doc(targetPath))).isAdmin
    ) {
      return { valid: false };
    }
    recipients = [targetPath];
  }
  if (job.notificationId === "COR3" && relevanceSnapshot) {
    const currentVersion =
      dateFrom(relevanceSnapshot.data().updatedAt)?.getTime() ??
      relevanceSnapshot.updateTime.toMillis();
    if (String(currentVersion) !== String(job.relevanceVersion)) {
      return { valid: false };
    }
  }
  const existingUsers = await Promise.all(
    recipients.map((path) => db.doc(path).get()),
  );
  recipients = recipients.filter((_, index) => existingUsers[index].exists);
  if (!recipients.length) return { valid: false };

  if (["COR0", "COR2"].includes(job.notificationId)) {
    const items = await db
      .collection("CorrectionItem")
      .where("sessionRef", "==", db.doc(job.contentPath))
      .get();
    if (
      items.empty ||
      (job.notificationId === "COR2" &&
        items.docs.some((item) => item.data().isDone !== true))
    ) {
      return { valid: false };
    }
  }

  let progress = null;
  if (job.progressGuard) {
    const stateRef = db
      .collection(PROGRESS)
      .doc(stableDocumentId(job.progressGuard.sessionPath));
    const state = await stateRef.get();
    const lowSince = state.exists ? dateFrom(state.data().lowSince) : null;
    if (
      !lowSince ||
      lowSince.getTime() !== job.progressGuard.lowSinceMillis ||
      state.data().percentage >= 50
    ) {
      return { valid: false };
    }
    const items = await db
      .collection("CorrectionItem")
      .where("sessionRef", "==", db.doc(job.progressGuard.sessionPath))
      .get();
    if (
      items.empty ||
      items.docs.filter((item) => item.data().isDone === true).length /
        items.size >=
        0.5
    ) {
      return { valid: false };
    }
    progress = Math.floor(
      (items.docs.filter((item) => item.data().isDone === true).length /
        items.size) *
        100,
    );
  }
  return { valid: true, recipients, progress };
}

async function claimJob(jobRef) {
  return db.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(jobRef);
    if (!snapshot.exists) return null;
    const job = snapshot.data();
    const now = new Date();
    if (job.status !== "pending") return null;
    if (dateFrom(job.nextAttemptAt) > now) return null;
    const scheduledAt = dateFrom(job.scheduledAt);
    if (scheduledAt && scheduledAt > now) return null;
    const leaseUntil = new Date(now.getTime() + 5 * 60 * 1000);
    transaction.update(jobRef, {
      status: "processing",
      leaseUntil: timestamp(leaseUntil),
      attemptCount: (job.attemptCount || 0) + 1,
      lastAttemptAt: timestamp(now),
    });
    return { ...job, status: "processing" };
  });
}

async function updateProcessingJob(jobRef, updates) {
  return db.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(jobRef);
    if (!snapshot.exists || snapshot.data().status !== "processing") {
      return false;
    }
    transaction.update(jobRef, updates);
    return true;
  });
}

async function collectTokens(recipients, sentTokenRefs) {
  const sent = new Set(sentTokenRefs || []);
  const tokenMap = new Map();
  for (const path of recipients || []) {
    const snapshot = await db.doc(path).collection("fcm_tokens").get();
    for (const tokenDoc of snapshot.docs) {
      const token = tokenDoc.data().fcm_token;
      if (
        typeof token === "string" &&
        token.length > 0 &&
        !sent.has(tokenDoc.ref.path)
      ) {
        tokenMap.set(token, tokenDoc.ref);
      }
    }
  }
  return [...tokenMap.entries()].map(([token, ref]) => ({ token, ref }));
}

function multicastMessage(job, tokens, jobId) {
  return {
    notification: { title: job.title, body: job.body },
    data: {
      notificationId: String(job.notificationId),
      notificationJobId: String(jobId),
      initialPageName: String(job.destination),
      parameterData: String(job.parameterData || "{}"),
    },
    android: {
      notification: { tag: jobId },
    },
    apns: {
      headers: { "apns-collapse-id": jobId },
      payload: { aps: {} },
    },
    tokens,
  };
}

async function deliverJob(jobRef) {
  const job = await claimJob(jobRef);
  if (!job) return;
  try {
    const check = await preflight(job);
    if (!check.valid) {
      await updateProcessingJob(jobRef, {
        status: "cancelled",
        cancelledAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      return;
    }
    job.recipients = check.recipients;
    if (check.progress != null) {
      job.body = `Current progress: ${check.progress}%`;
      await updateProcessingJob(jobRef, {
        body: job.body,
        recipients: job.recipients,
      });
    } else {
      await updateProcessingJob(jobRef, { recipients: job.recipients });
    }
    const tokens = await collectTokens(job.recipients, job.sentTokenRefs);
    if (!tokens.length) {
      await updateProcessingJob(jobRef, {
        status: "delivered",
        deliveredCount: 0,
        deliveredAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      return;
    }

    const tokenChunks = [];
    for (let offset = 0; offset < tokens.length; offset += 500) {
      tokenChunks.push(tokens.slice(offset, offset + 500));
    }
    const transientFailures = [];
    let deliveredCount = 0;
    for (const chunk of tokenChunks) {
      const currentJob = await jobRef.get();
      if (!currentJob.exists || currentJob.data().status !== "processing") {
        return;
      }
      const latestCheck = await preflight(job);
      if (!latestCheck.valid) {
        await updateProcessingJob(jobRef, {
          status: "cancelled",
          cancelledAt: admin.firestore.FieldValue.serverTimestamp(),
        });
        return;
      }
      const currentRecipients = new Set(latestCheck.recipients);
      const sendChunk = chunk.filter((entry) =>
        currentRecipients.has(entry.ref.parent.parent.path),
      );
      if (!sendChunk.length) continue;
      const response = await admin
        .messaging()
        .sendEachForMulticast(
          multicastMessage(
            job,
            sendChunk.map((entry) => entry.token),
            jobRef.id,
          ),
        );
      const successfulRefs = [];
      response.responses.forEach((result, index) => {
        const entry = sendChunk[index];
        if (result.success) {
          successfulRefs.push(entry.ref.path);
          deliveredCount += 1;
          return;
        }
        const errorCode = result.error && result.error.code;
        if (
          errorCode === "messaging/registration-token-not-registered" ||
          errorCode === "messaging/invalid-registration-token"
        ) {
          entry.ref.delete().catch((error) =>
            console.error("Could not remove invalid FCM token:", error),
          );
        } else {
          transientFailures.push(entry);
        }
      });
      if (successfulRefs.length) {
        const updated = await updateProcessingJob(jobRef, {
          sentTokenRefs: admin.firestore.FieldValue.arrayUnion(
            ...successfulRefs,
          ),
        });
        if (!updated) return;
      }
    }

    if (transientFailures.length && (job.attemptCount || 0) < MAX_ATTEMPTS) {
      const retryMinutes = Math.min(30, 2 ** Math.min(job.attemptCount || 1, 5));
      await updateProcessingJob(jobRef, {
        status: "pending",
        nextAttemptAt: timestamp(new Date(Date.now() + retryMinutes * 60000)),
        leaseUntil: admin.firestore.FieldValue.delete(),
        lastError: `${transientFailures.length} FCM token(s) failed temporarily.`,
      });
      return;
    }
    await updateProcessingJob(jobRef, {
      status: transientFailures.length ? "failed" : "delivered",
      deliveredCount,
      deliveredAt: admin.firestore.FieldValue.serverTimestamp(),
      leaseUntil: admin.firestore.FieldValue.delete(),
      lastError: transientFailures.length
        ? `${transientFailures.length} FCM token(s) failed after retries.`
        : admin.firestore.FieldValue.delete(),
    });
  } catch (error) {
    const attempts = job.attemptCount || 1;
    if (attempts < MAX_ATTEMPTS) {
      const retryMinutes = Math.min(30, 2 ** Math.min(attempts, 5));
      await updateProcessingJob(jobRef, {
        status: "pending",
        nextAttemptAt: timestamp(new Date(Date.now() + retryMinutes * 60000)),
        leaseUntil: admin.firestore.FieldValue.delete(),
        lastError: String(error),
      });
      console.error(`Notification ${jobRef.id} will retry:`, error);
    } else {
      await updateProcessingJob(jobRef, {
        status: "failed",
        leaseUntil: admin.firestore.FieldValue.delete(),
        lastError: String(error),
      });
      console.error(`Notification ${jobRef.id} exhausted retries:`, error);
    }
  }
}

exports.deliverCreatedNotification = retryableTrigger.firestore
  .document(`${JOBS}/{jobId}`)
  .onCreate(async (snapshot) => {
    const job = snapshot.data();
    if (job.scheduledAt) return null;
    await deliverJob(snapshot.ref);
    return null;
  });

exports.sendDueNotifications = functions.pubsub
  .schedule("every 1 minutes")
  .onRun(async () => {
    const now = timestamp(new Date());
    const due = await db
      .collection(JOBS)
      .where("status", "==", "pending")
      .where("nextAttemptAt", "<=", now)
      .orderBy("nextAttemptAt")
      .limit(200)
      .get();
    await Promise.all(due.docs.map((doc) => deliverJob(doc.ref)));

    const expired = await db
      .collection(JOBS)
      .where("status", "==", "processing")
      .where("leaseUntil", "<=", now)
      .orderBy("leaseUntil")
      .limit(200)
      .get();
    for (const doc of expired.docs) {
      await doc.ref.update({
        status: "pending",
        nextAttemptAt: now,
        leaseUntil: admin.firestore.FieldValue.delete(),
      });
    }
    return null;
  });
