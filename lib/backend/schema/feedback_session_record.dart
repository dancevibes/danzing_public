import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class FeedbackSessionRecord extends FirestoreRecord {
  FeedbackSessionRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "routineRef" field.
  DocumentReference? _routineRef;
  DocumentReference? get routineRef => _routineRef;
  bool hasRoutineRef() => _routineRef != null;

  // "sessionDate" field.
  DateTime? _sessionDate;
  DateTime? get sessionDate => _sessionDate;
  bool hasSessionDate() => _sessionDate != null;

  // "createdBy" field.
  DocumentReference? _createdBy;
  DocumentReference? get createdBy => _createdBy;
  bool hasCreatedBy() => _createdBy != null;

  // "doneCount" field.
  double? _doneCount;
  double get doneCount => _doneCount ?? 0.0;
  bool hasDoneCount() => _doneCount != null;

  // "correctionCount" field.
  double? _correctionCount;
  double get correctionCount => _correctionCount ?? 0.0;
  bool hasCorrectionCount() => _correctionCount != null;

  // "updatedBy" field.
  DocumentReference? _updatedBy;
  DocumentReference? get updatedBy => _updatedBy;
  bool hasUpdatedBy() => _updatedBy != null;

  // "display_name" field.
  String? _displayName;
  String get displayName => _displayName ?? '';
  bool hasDisplayName() => _displayName != null;

  // "totalCount" field.
  int? _totalCount;
  int get totalCount => _totalCount ?? 0;
  bool hasTotalCount() => _totalCount != null;

  // "videoRef" field.
  DocumentReference? _videoRef;
  DocumentReference? get videoRef => _videoRef;
  bool hasVideoRef() => _videoRef != null;

  void _initializeFields() {
    _routineRef = snapshotData['routineRef'] as DocumentReference?;
    _sessionDate = snapshotData['sessionDate'] as DateTime?;
    _createdBy = snapshotData['createdBy'] as DocumentReference?;
    _doneCount = castToType<double>(snapshotData['doneCount']);
    _correctionCount = castToType<double>(snapshotData['correctionCount']);
    _updatedBy = snapshotData['updatedBy'] as DocumentReference?;
    _displayName = snapshotData['display_name'] as String?;
    _totalCount = castToType<int>(snapshotData['totalCount']);
    _videoRef = snapshotData['videoRef'] as DocumentReference?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('FeedbackSession');

  static Stream<FeedbackSessionRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => FeedbackSessionRecord.fromSnapshot(s));

  static Future<FeedbackSessionRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => FeedbackSessionRecord.fromSnapshot(s));

  static FeedbackSessionRecord fromSnapshot(DocumentSnapshot snapshot) =>
      FeedbackSessionRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static FeedbackSessionRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      FeedbackSessionRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'FeedbackSessionRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is FeedbackSessionRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createFeedbackSessionRecordData({
  DocumentReference? routineRef,
  DateTime? sessionDate,
  DocumentReference? createdBy,
  double? doneCount,
  double? correctionCount,
  DocumentReference? updatedBy,
  String? displayName,
  int? totalCount,
  DocumentReference? videoRef,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'routineRef': routineRef,
      'sessionDate': sessionDate,
      'createdBy': createdBy,
      'doneCount': doneCount,
      'correctionCount': correctionCount,
      'updatedBy': updatedBy,
      'display_name': displayName,
      'totalCount': totalCount,
      'videoRef': videoRef,
    }.withoutNulls,
  );

  return firestoreData;
}

class FeedbackSessionRecordDocumentEquality
    implements Equality<FeedbackSessionRecord> {
  const FeedbackSessionRecordDocumentEquality();

  @override
  bool equals(FeedbackSessionRecord? e1, FeedbackSessionRecord? e2) {
    return e1?.routineRef == e2?.routineRef &&
        e1?.sessionDate == e2?.sessionDate &&
        e1?.createdBy == e2?.createdBy &&
        e1?.doneCount == e2?.doneCount &&
        e1?.correctionCount == e2?.correctionCount &&
        e1?.updatedBy == e2?.updatedBy &&
        e1?.displayName == e2?.displayName &&
        e1?.totalCount == e2?.totalCount &&
        e1?.videoRef == e2?.videoRef;
  }

  @override
  int hash(FeedbackSessionRecord? e) => const ListEquality().hash([
        e?.routineRef,
        e?.sessionDate,
        e?.createdBy,
        e?.doneCount,
        e?.correctionCount,
        e?.updatedBy,
        e?.displayName,
        e?.totalCount,
        e?.videoRef
      ]);

  @override
  bool isValidKey(Object? o) => o is FeedbackSessionRecord;
}
