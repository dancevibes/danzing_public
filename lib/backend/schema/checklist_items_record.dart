import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class ChecklistItemsRecord extends FirestoreRecord {
  ChecklistItemsRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "isPacked" field.
  bool? _isPacked;
  bool get isPacked => _isPacked ?? false;
  bool hasIsPacked() => _isPacked != null;

  // "item" field.
  String? _item;
  String get item => _item ?? '';
  bool hasItem() => _item != null;

  // "reminderMessage" field.
  String? _reminderMessage;
  String get reminderMessage => _reminderMessage ?? '';
  bool hasReminderMessage() => _reminderMessage != null;

  // "createdBy" field.
  DocumentReference? _createdBy;
  DocumentReference? get createdBy => _createdBy;
  bool hasCreatedBy() => _createdBy != null;

  // "createdAt" field.
  DateTime? _createdAt;
  DateTime? get createdAt => _createdAt;
  bool hasCreatedAt() => _createdAt != null;

  // "reminder" field.
  DateTime? _reminder;
  DateTime? get reminder => _reminder;
  bool hasReminder() => _reminder != null;

  void _initializeFields() {
    _isPacked = snapshotData['isPacked'] as bool?;
    _item = snapshotData['item'] as String?;
    _reminderMessage = snapshotData['reminderMessage'] as String?;
    _createdBy = snapshotData['createdBy'] as DocumentReference?;
    _createdAt = snapshotData['createdAt'] as DateTime?;
    _reminder = snapshotData['reminder'] as DateTime?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('checklistItems');

  static Stream<ChecklistItemsRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => ChecklistItemsRecord.fromSnapshot(s));

  static Future<ChecklistItemsRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => ChecklistItemsRecord.fromSnapshot(s));

  static ChecklistItemsRecord fromSnapshot(DocumentSnapshot snapshot) =>
      ChecklistItemsRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static ChecklistItemsRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      ChecklistItemsRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'ChecklistItemsRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is ChecklistItemsRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createChecklistItemsRecordData({
  bool? isPacked,
  String? item,
  String? reminderMessage,
  DocumentReference? createdBy,
  DateTime? createdAt,
  DateTime? reminder,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'isPacked': isPacked,
      'item': item,
      'reminderMessage': reminderMessage,
      'createdBy': createdBy,
      'createdAt': createdAt,
      'reminder': reminder,
    }.withoutNulls,
  );

  return firestoreData;
}

class ChecklistItemsRecordDocumentEquality
    implements Equality<ChecklistItemsRecord> {
  const ChecklistItemsRecordDocumentEquality();

  @override
  bool equals(ChecklistItemsRecord? e1, ChecklistItemsRecord? e2) {
    return e1?.isPacked == e2?.isPacked &&
        e1?.item == e2?.item &&
        e1?.reminderMessage == e2?.reminderMessage &&
        e1?.createdBy == e2?.createdBy &&
        e1?.createdAt == e2?.createdAt &&
        e1?.reminder == e2?.reminder;
  }

  @override
  int hash(ChecklistItemsRecord? e) => const ListEquality().hash([
        e?.isPacked,
        e?.item,
        e?.reminderMessage,
        e?.createdBy,
        e?.createdAt,
        e?.reminder
      ]);

  @override
  bool isValidKey(Object? o) => o is ChecklistItemsRecord;
}
