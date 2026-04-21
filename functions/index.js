const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

exports.sendReminder = functions.pubsub
.schedule("every 1 minutes")
.onRun(async () => {

  const now = new Date();
  const future = new Date(now.getTime() + 10 * 60000);

  const sessions = await admin.firestore()
    .collection("sessions")
    .where("notifyStudents", "==", true)
    .get();

  for (const doc of sessions.docs) {
    const data = doc.data();

    if (!data.startTime) continue;

    const start = data.startTime.toDate();

    if (start > now && start <= future) {

      const users = await admin.firestore()
        .collection("users")
        .where("role", "==", "student")
        .get();

      const tokens = [];

      users.forEach(u => {
        if (u.data().fcmToken) tokens.push(u.data().fcmToken);
      });

      if (tokens.length > 0) {
        await admin.messaging().sendMulticast({
          tokens,
          notification: {
            title: "Lecture Reminder 📢",
            body: "Lecture starts in 10 minutes",
          },
        });
      }

      await doc.ref.update({ notifyStudents: false });
    }
  }

  return null;
});