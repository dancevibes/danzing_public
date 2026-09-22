import '/backend/schema/users_record.dart';

bool canUsePdfSchedule(UsersRecord? user) =>
    user?.isAdmin == true || user?.isIndependent == true;

bool canModifyCalendarEvent({
  required UsersRecord? user,
  required String? ownerUid,
  required String currentUid,
}) =>
    ownerUid == currentUid || user?.isAdmin == true;
