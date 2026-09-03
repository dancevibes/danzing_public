import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class CorrectionsRecord extends FirestoreRecord {
  CorrectionsRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "correctionTitle" field.
  String? _correctionTitle;
  String get correctionTitle => _correctionTitle ?? '';
  bool hasCorrectionTitle() => _correctionTitle != null;

  // "details" field.
  String? _details;
  String get details => _details ?? '';
  bool hasDetails() => _details != null;

  // "routineRef" field.
  DocumentReference? _routineRef;
  DocumentReference? get routineRef => _routineRef;
  bool hasRoutineRef() => _routineRef != null;

  // "createdAt" field.
  DateTime? _createdAt;
  DateTime? get createdAt => _createdAt;
  bool hasCreatedAt() => _createdAt != null;

  // "createdBy" field.
  DocumentReference? _createdBy;
  DocumentReference? get createdBy => _createdBy;
  bool hasCreatedBy() => _createdBy != null;

  // "isCompleted" field.
  bool? _isCompleted;
  bool get isCompleted => _isCompleted ?? false;
  bool hasIsCompleted() => _isCompleted != null;

  // "display_name" field.
  String? _displayName;
  String get displayName => _displayName ?? '';
  bool hasDisplayName() => _displayName != null;

  void _initializeFields() {
    _correctionTitle = snapshotData['correctionTitle'] as String?;
    _details = snapshotData['details'] as String?;
    _routineRef = snapshotData['routineRef'] as DocumentReference?;
    _createdAt = snapshotData['createdAt'] as DateTime?;
    _createdBy = snapshotData['createdBy'] as DocumentReference?;
    _isCompleted = snapshotData['isCompleted'] as bool?;
    _displayName = snapshotData['display_name'] as String?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('corrections');

  static Stream<CorrectionsRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => CorrectionsRecord.fromSnapshot(s));

  static Future<CorrectionsRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => CorrectionsRecord.fromSnapshot(s));

  static CorrectionsRecord fromSnapshot(DocumentSnapshot snapshot) =>
      CorrectionsRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static CorrectionsRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      CorrectionsRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'CorrectionsRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is CorrectionsRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createCorrectionsRecordData({
  String? correctionTitle,
  String? details,
  DocumentReference? routineRef,
  DateTime? createdAt,
  DocumentReference? createdBy,
  bool? isCompleted,
  String? displayName,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'correctionTitle': correctionTitle,
      'details': details,
      'routineRef': routineRef,
      'createdAt': createdAt,
      'createdBy': createdBy,
      'isCompleted': isCompleted,
      'display_name': displayName,
    }.withoutNulls,
  );

  return firestoreData;
}

class CorrectionsRecordDocumentEquality implements Equality<CorrectionsRecord> {
  const CorrectionsRecordDocumentEquality();

  @override
  bool equals(CorrectionsRecord? e1, CorrectionsRecord? e2) {
    return e1?.correctionTitle == e2?.correctionTitle &&
        e1?.details == e2?.details &&
        e1?.routineRef == e2?.routineRef &&
        e1?.createdAt == e2?.createdAt &&
        e1?.createdBy == e2?.createdBy &&
        e1?.isCompleted == e2?.isCompleted &&
        e1?.displayName == e2?.displayName;
  }

  @override
  int hash(CorrectionsRecord? e) => const ListEquality().hash([
        e?.correctionTitle,
        e?.details,
        e?.routineRef,
        e?.createdAt,
        e?.createdBy,
        e?.isCompleted,
        e?.displayName
      ]);

  @override
  bool isValidKey(Object? o) => o is CorrectionsRecord;
}
