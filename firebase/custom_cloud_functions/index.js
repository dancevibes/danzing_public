const admin = require("firebase-admin/app");
admin.initializeApp();

const createTeamUser = require("./create_team_user.js");
exports.createTeamUser = createTeamUser.createTeamUser;
const scheduleReminder = require("./schedule_reminder.js");
exports.scheduleReminder = scheduleReminder.scheduleReminder;
const checklistFunctions = require("./checklist_functions.js");
exports.initializeEventChecklist = checklistFunctions.initializeEventChecklist;
exports.applyEventChecklistStructure =
  checklistFunctions.applyEventChecklistStructure;
exports.saveEventChecklistAsTemplate =
  checklistFunctions.saveEventChecklistAsTemplate;
exports.syncChecklistRoutineNames =
  checklistFunctions.syncChecklistRoutineNames;
const notificationFunctions = require("./notification_functions.js");
Object.assign(exports, notificationFunctions);
