import 'package:cloud_firestore/cloud_firestore.dart';

import '/backend/cloud_functions/cloud_functions.dart';
import '/backend/schema/timeline_events_record.dart';
import 'notification_timezone.dart';

Future<void> scheduleEventCountdowns(
  TimelineEventsRecord event,
  Iterable<String> offsets,
) async {
  final selectedOffsets = offsets.toSet().toList();
  final timeZone = await localIanaTimeZone();
  await makeCloudCall('scheduleEventCountdowns', {
    'eventPath': event.reference.path,
    'offsets': selectedOffsets,
    'timeZone': timeZone,
  });
}

Future<Set<String>> getEventCountdownOffsets(
  TimelineEventsRecord event,
) async {
  final result = await makeCloudCall('getEventCountdowns', {
    'eventPath': event.reference.path,
  });
  final offsets = result['offsets'];
  if (offsets is! List) {
    throw StateError('The server returned invalid event reminder offsets.');
  }
  return offsets.whereType<String>().toSet();
}

Future<void> notifyCorrectionCreated({
  required DocumentReference sessionRef,
  required List<DocumentReference> itemRefs,
}) async {
  if (itemRefs.isEmpty) return;
  await makeCloudCall('notifyCorrectionCreated', {
    'sessionPath': sessionRef.path,
    'itemPaths': itemRefs.map((reference) => reference.path).toList(),
  });
}

Future<void> notifyCorrectionEdited(DocumentReference itemRef) async {
  await makeCloudCall('notifyCorrectionEdited', {'itemPath': itemRef.path});
}
