import '/backend/schema/structs/index.dart';

class CreateTeamUserCloudFunctionCallResponse {
  CreateTeamUserCloudFunctionCallResponse({
    this.errorCode,
    this.succeeded,
    this.jsonBody,
  });
  String? errorCode;
  bool? succeeded;
  dynamic jsonBody;
}

class ScheduleReminderCloudFunctionCallResponse {
  ScheduleReminderCloudFunctionCallResponse({
    this.errorCode,
    this.succeeded,
    this.jsonBody,
  });
  String? errorCode;
  bool? succeeded;
  dynamic jsonBody;
}
