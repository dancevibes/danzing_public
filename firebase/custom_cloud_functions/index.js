const admin = require("firebase-admin/app");
admin.initializeApp();

const createTeamUser = require("./create_team_user.js");
exports.createTeamUser = createTeamUser.createTeamUser;
const scheduleReminder = require("./schedule_reminder.js");
exports.scheduleReminder = scheduleReminder.scheduleReminder;
