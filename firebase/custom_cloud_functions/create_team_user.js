const functions = require("firebase-functions");
const admin = require("firebase-admin");

// 1. Initialize Admin SDK correctly
if (admin.apps.length === 0) {
  admin.initializeApp();
}

const db = admin.firestore();

exports.createTeamUser = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "The function must be called while authenticated.",
    );
  }

  const { email, password, role, teamRefPath, displayName } = data || {};

  if (
    typeof email !== "string" ||
    typeof password !== "string" ||
    typeof role !== "string" ||
    typeof teamRefPath !== "string" ||
    typeof displayName !== "string" ||
    !displayName.trim() ||
    password.length < 6 ||
    !["dancer", "teacher", "parent"].includes(role)
  ) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Invalid account details.",
    );
  }

  const teamPathParts = teamRefPath.split("/");
  if (
    teamPathParts.length !== 2 ||
    teamPathParts[0] !== "teams" ||
    !teamPathParts[1]
  ) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "teamRefPath must reference a team.",
    );
  }

  try {
    const teamDocRef = db.doc(teamRefPath);
    const teamSnapshot = await teamDocRef.get();
    if (!teamSnapshot.exists) {
      throw new functions.https.HttpsError("not-found", "Team not found.");
    }

    const team = teamSnapshot.data();
    const callerRef = db.collection("users").doc(context.auth.uid);
    const isTeamAdmin =
      team.adminRef && team.adminRef.path === callerRef.path;
    const isStudioOwner =
      team.studioOwnerRef && team.studioOwnerRef.path === callerRef.path;
    const isListedAdmin = (team.adminUsers || []).some(
      (ref) => ref.path === callerRef.path,
    );
    if (!isTeamAdmin && !isStudioOwner && !isListedAdmin) {
      throw new functions.https.HttpsError(
        "permission-denied",
        "Only a team administrator can create members.",
      );
    }

    const userRecord = await admin.auth().createUser({
      email: email,
      password: password,
      displayName: displayName,
    });

    const newUid = userRecord.uid;

    await db
      .collection("users")
      .doc(newUid)
      .set({
        uid: newUid,
        email: email,
        display_name: displayName,
        userRole: role,
        teamRef: teamDocRef,
        isIndependent: false,
        created_time: admin.firestore.FieldValue.serverTimestamp(),
      });

    return {
      success: true,
      message: "User created and added to team successfully.",
    };
  } catch (error) {
    if (error instanceof functions.https.HttpsError) {
      throw error;
    }
    console.error("createTeamUser failed:", error.code || error.name);
    throw new functions.https.HttpsError(
      "internal",
      "Unable to create the team member.",
    );
  }
});
