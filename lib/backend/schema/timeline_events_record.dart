import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class TimelineEventsRecord extends FirestoreRecord {
  TimelineEventsRecord._(DocumentReference reference, Map<String, dynamic> data)
    : super(reference, data) {
    _initializeFields();
  }

  // "title" field.
  String? _title;
  String get title => _title ?? '';
  bool hasTitle() => _title != null;

  // "start" field.
  DateTime? _start;
  DateTime? get start => _start;
  bool hasStart() => _start != null;

  // "end" field.
  DateTime? _end;
  DateTime? get end => _end;
  bool hasEnd() => _end != null;

  // "location" field.
  String? _location;
  String get location => _location ?? '';
  bool hasLocation() => _location != null;

  // "notes" field.
  String? _notes;
  String get notes => _notes ?? '';
  bool hasNotes() => _notes != null;

  // "ownerRef" field.
  DocumentReference? _ownerRef;
  DocumentReference? get ownerRef => _ownerRef;
  bool hasOwnerRef() => _ownerRef != null;

  // "attendeeRefs" field.
  List<DocumentReference>? _attendeeRefs;
  List<DocumentReference> get attendeeRefs => _attendeeRefs ?? const [];
  bool hasAttendeeRefs() => _attendeeRefs != null;

  // "priority" field.
  String? _priority;
  String get priority => _priority ?? '';
  bool hasPriority() => _priority != null;

  // "eventType" field.
  String? _eventType;
  String get eventType => _eventType ?? '';
  bool hasEventType() => _eventType != null;

  // "recurrence" field.
  String? _recurrence;
  String get recurrence => _recurrence ?? '';
  bool hasRecurrence() => _recurrence != null;

  // "eventList" field.
  List<DocumentReference>? _eventList;
  List<DocumentReference> get eventList => _eventList ?? const [];
  bool hasEventList() => _eventList != null;

  // "eventBoardEnabled" field.
  bool? _eventBoardEnabled;
  bool get eventBoardEnabled => _eventBoardEnabled ?? false;

  // "routineRefs" field.
  List<DocumentReference>? _routineRefs;
  List<DocumentReference> get routineRefs => _routineRefs ?? const [];
  bool hasRoutineRefs() => _routineRefs != null;

  // "checklistTemplateId" field.
  String? _checklistTemplateId;
  String get checklistTemplateId => _checklistTemplateId ?? '';
  bool hasChecklistTemplateId() => _checklistTemplateId != null;

  DocumentReference get parentReference => reference.parent.parent!;

  void _initializeFields() {
    _title = snapshotData['title'] as String?;
    _start = snapshotData['start'] as DateTime?;
    _end = snapshotData['end'] as DateTime?;
    _location = snapshotData['location'] as String?;
    _notes = snapshotData['notes'] as String?;
    _ownerRef = snapshotData['ownerRef'] as DocumentReference?;
    _attendeeRefs = getDataList(snapshotData['attendeeRefs']);
    _priority = snapshotData['priority'] as String?;
    _eventType = snapshotData['eventType'] as String?;
    _recurrence = snapshotData['recurrence'] as String?;
    _eventList = getDataList(snapshotData['eventList']);
    _eventBoardEnabled = snapshotData['eventBoardEnabled'] as bool?;
    _routineRefs = getDataList(snapshotData['routineRefs']);
    _checklistTemplateId = snapshotData['checklistTemplateId'] as String?;
  }

  static Query<Map<String, dynamic>> collection([DocumentReference? parent]) =>
      parent != null
      ? parent.collection('timelineEvents')
      : FirebaseFirestore.instance.collectionGroup('timelineEvents');

  static DocumentReference createDoc(DocumentReference parent, {String? id}) =>
      parent.collection('timelineEvents').doc(id);

  static Stream<TimelineEventsRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => TimelineEventsRecord.fromSnapshot(s));

  static Future<TimelineEventsRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => TimelineEventsRecord.fromSnapshot(s));

  static TimelineEventsRecord fromSnapshot(DocumentSnapshot snapshot) =>
      TimelineEventsRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static TimelineEventsRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) => TimelineEventsRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'TimelineEventsRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is TimelineEventsRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createTimelineEventsRecordData({
  String? title,
  DateTime? start,
  DateTime? end,
  String? location,
  String? notes,
  DocumentReference? ownerRef,
  List<DocumentReference>? attendeeRefs,
  String? priority,
  String? eventType,
  String? recurrence,
  bool? eventBoardEnabled,
  List<DocumentReference>? routineRefs,
  String? checklistTemplateId,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'title': title,
      'start': start,
      'end': end,
      'location': location,
      'notes': notes,
      'ownerRef': ownerRef,
      'attendeeRefs': attendeeRefs,
      'priority': priority,
      'eventType': eventType,
      'recurrence': recurrence,
      'eventBoardEnabled': eventBoardEnabled,
      'routineRefs': routineRefs,
      'checklistTemplateId': checklistTemplateId,
    }.withoutNulls,
  );

  return firestoreData;
}

class TimelineEventsRecordDocumentEquality
    implements Equality<TimelineEventsRecord> {
  const TimelineEventsRecordDocumentEquality();

  @override
  bool equals(TimelineEventsRecord? e1, TimelineEventsRecord? e2) {
    const listEquality = ListEquality();
    return e1?.title == e2?.title &&
        e1?.start == e2?.start &&
        e1?.end == e2?.end &&
        e1?.location == e2?.location &&
        e1?.notes == e2?.notes &&
        e1?.ownerRef == e2?.ownerRef &&
        listEquality.equals(e1?.attendeeRefs, e2?.attendeeRefs) &&
        e1?.priority == e2?.priority &&
        e1?.eventType == e2?.eventType &&
        e1?.recurrence == e2?.recurrence &&
        e1?.eventBoardEnabled == e2?.eventBoardEnabled &&
        listEquality.equals(e1?.routineRefs, e2?.routineRefs) &&
        e1?.checklistTemplateId == e2?.checklistTemplateId &&
        listEquality.equals(e1?.eventList, e2?.eventList);
  }

  @override
  int hash(TimelineEventsRecord? e) => const ListEquality().hash([
    e?.title,
    e?.start,
    e?.end,
    e?.location,
    e?.notes,
    e?.ownerRef,
    e?.attendeeRefs,
    e?.priority,
    e?.eventType,
    e?.recurrence,
    e?.eventBoardEnabled,
    e?.routineRefs,
    e?.checklistTemplateId,
    e?.eventList,
  ]);

  @override
  bool isValidKey(Object? o) => o is TimelineEventsRecord;
}
