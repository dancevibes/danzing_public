import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class CorrectionItemRecord extends FirestoreRecord {
  CorrectionItemRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "sessionRef" field.
  DocumentReference? _sessionRef;
  DocumentReference? get sessionRef => _sessionRef;
  bool hasSessionRef() => _sessionRef != null;

  // "correctionText" field.
  String? _correctionText;
  String get correctionText => _correctionText ?? '';
  bool hasCorrectionText() => _correctionText != null;

  // "isDone" field.
  bool? _isDone;
  bool get isDone => _isDone ?? false;
  bool hasIsDone() => _isDone != null;

  // "createdBy" field.
  DocumentReference? _createdBy;
  DocumentReference? get createdBy => _createdBy;
  bool hasCreatedBy() => _createdBy != null;

  // "targetUserRef" field.
  List<DocumentReference>? _targetUserRef;
  List<DocumentReference> get targetUserRef => _targetUserRef ?? const [];
  bool hasTargetUserRef() => _targetUserRef != null;

  // "taggedNames" field.
  List<String>? _taggedNames;
  List<String> get taggedNames => _taggedNames ?? const [];
  bool hasTaggedNames() => _taggedNames != null;

  // "audioUrl" field.
  String? _audioUrl;
  String get audioUrl => _audioUrl ?? '';
  bool hasAudioUrl() => _audioUrl != null;

  // "startMs" field.
  int? _startMs;
  int get startMs => _startMs ?? 0;
  bool hasStartMs() => _startMs != null;

  // "endMs" field.
  int? _endMs;
  int get endMs => _endMs ?? 0;
  bool hasEndMs() => _endMs != null;

  // "created_time" field.
  DateTime? _createdTime;
  DateTime? get createdTime => _createdTime;
  bool hasCreatedTime() => _createdTime != null;

  // "noteType" field.
  String? _noteType;
  String get noteType => _noteType ?? '';
  bool hasNoteType() => _noteType != null;

  void _initializeFields() {
    _sessionRef = snapshotData['sessionRef'] as DocumentReference?;
    _correctionText = snapshotData['correctionText'] as String?;
    _isDone = snapshotData['isDone'] as bool?;
    _createdBy = snapshotData['createdBy'] as DocumentReference?;
    _targetUserRef = getDataList(snapshotData['targetUserRef']);
    _taggedNames = getDataList(snapshotData['taggedNames']);
    _audioUrl = snapshotData['audioUrl'] as String?;
    _startMs = castToType<int>(snapshotData['startMs']);
    _endMs = castToType<int>(snapshotData['endMs']);
    _createdTime = snapshotData['created_time'] as DateTime?;
    _noteType = snapshotData['noteType'] as String?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('CorrectionItem');

  static Stream<CorrectionItemRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => CorrectionItemRecord.fromSnapshot(s));

  static Future<CorrectionItemRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => CorrectionItemRecord.fromSnapshot(s));

  static CorrectionItemRecord fromSnapshot(DocumentSnapshot snapshot) =>
      CorrectionItemRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static CorrectionItemRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      CorrectionItemRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'CorrectionItemRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is CorrectionItemRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createCorrectionItemRecordData({
  DocumentReference? sessionRef,
  String? correctionText,
  bool? isDone,
  DocumentReference? createdBy,
  String? audioUrl,
  int? startMs,
  int? endMs,
  DateTime? createdTime,
  String? noteType,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'sessionRef': sessionRef,
      'correctionText': correctionText,
      'isDone': isDone,
      'createdBy': createdBy,
      'audioUrl': audioUrl,
      'startMs': startMs,
      'endMs': endMs,
      'created_time': createdTime,
      'noteType': noteType,
    }.withoutNulls,
  );

  return firestoreData;
}

class CorrectionItemRecordDocumentEquality
    implements Equality<CorrectionItemRecord> {
  const CorrectionItemRecordDocumentEquality();

  @override
  bool equals(CorrectionItemRecord? e1, CorrectionItemRecord? e2) {
    const listEquality = ListEquality();
    return e1?.sessionRef == e2?.sessionRef &&
        e1?.correctionText == e2?.correctionText &&
        e1?.isDone == e2?.isDone &&
        e1?.createdBy == e2?.createdBy &&
        listEquality.equals(e1?.targetUserRef, e2?.targetUserRef) &&
        listEquality.equals(e1?.taggedNames, e2?.taggedNames) &&
        e1?.audioUrl == e2?.audioUrl &&
        e1?.startMs == e2?.startMs &&
        e1?.endMs == e2?.endMs &&
        e1?.createdTime == e2?.createdTime &&
        e1?.noteType == e2?.noteType;
  }

  @override
  int hash(CorrectionItemRecord? e) => const ListEquality().hash([
        e?.sessionRef,
        e?.correctionText,
        e?.isDone,
        e?.createdBy,
        e?.targetUserRef,
        e?.taggedNames,
        e?.audioUrl,
        e?.startMs,
        e?.endMs,
        e?.createdTime,
        e?.noteType
      ]);

  @override
  bool isValidKey(Object? o) => o is CorrectionItemRecord;
}
