const functions = require("firebase-functions");
const admin = require("firebase-admin");
// To avoid deployment errors, do not call admin.initializeApp() in your code
const db = admin.firestore();

exports.scheduleReminder = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "User must be logged in to set a reminder.",
    );
  }

  const { reminderMessage, reminderTimestamp } = data || {};

  if (
    typeof reminderMessage !== "string" ||
    !reminderMessage.trim() ||
    reminderMessage.length > 500 ||
    typeof reminderTimestamp !== "string"
  ) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "reminderMessage and reminderTimestamp are required.",
    );
  }

  const scheduledTime = new Date(reminderTimestamp);
  const now = new Date();

  if (Number.isNaN(scheduledTime.getTime()) || scheduledTime <= now) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Reminder time must be in the future.",
    );
  }

  const userRef = db.collection("users").doc(context.auth.uid);

  await db.collection("checklistItems").add({
    reminderMessage,
    reminder: admin.firestore.Timestamp.fromDate(scheduledTime),
    reminderIsActive: true,
    createdBy: userRef,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  return { success: true };
});

exports.sendScheduledReminders = functions.pubsub
  .schedule("every 1 minutes")
  .onRun(async (context) => {
    const now = admin.firestore.Timestamp.now();

    const snapshot = await db
      .collection("checklistItems")
      .where("reminderIsActive", "==", true)
      .where("reminder", "<=", now)
      .get();

    if (snapshot.empty) {
      console.log("No due reminders found.");
      return null;
    }

    const promises = snapshot.docs.map(async (doc) => {
      const data = doc.data();
      const { reminderMessage, createdBy } = data;

      await doc.ref.update({ reminderIsActive: false });

      if (!createdBy) {
        console.warn(`Doc ${doc.id} has no createdBy — skipping.`);
        return;
      }

      const userSnap = await createdBy.get();

      if (!userSnap.exists) {
        console.warn(`User doc not found for ${createdBy.path} — skipping.`);
        return;
      }

      const userData = userSnap.data();
      const fcmToken = userData?.fcm_token || userData?.fcmToken;

      if (!fcmToken) {
        console.warn(`No FCM token for user ${createdBy.id} — skipping.`);
        return;
      }

      const message = {
        token: fcmToken,
        notification: {
          title: "danZING Reminder",
          body: reminderMessage || "You have a reminder!",
        },
        data: {
          initialPageName: "calendar",
          parameterData: "{}",
        },
        apns: {
          payload: {
            aps: {
              sound: "default",
              badge: 1,
            },
          },
        },
        android: {
          notification: {
            sound: "default",
          },
        },
      };

      try {
        await admin.messaging().send(message);
        console.log(`Sent reminder to ${createdBy.id}: "${reminderMessage}"`);
      } catch (err) {
        console.error(`FCM send failed for ${createdBy.id}:`, err);
        await doc.ref.update({ reminderIsActive: true });
      }
    });

    await Promise.all(promises);
    return null;
  });
