import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class RoutinesRecord extends FirestoreRecord {
  RoutinesRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "routineName" field.
  String? _routineName;
  String get routineName => _routineName ?? '';
  bool hasRoutineName() => _routineName != null;

  // "teamRef" field.
  DocumentReference? _teamRef;
  DocumentReference? get teamRef => _teamRef;
  bool hasTeamRef() => _teamRef != null;

  // "createdBy" field.
  DocumentReference? _createdBy;
  DocumentReference? get createdBy => _createdBy;
  bool hasCreatedBy() => _createdBy != null;

  // "invitedUsers" field.
  List<DocumentReference>? _invitedUsers;
  List<DocumentReference> get invitedUsers => _invitedUsers ?? const [];
  bool hasInvitedUsers() => _invitedUsers != null;

  // "color" field.
  Color? _color;
  Color? get color => _color;
  bool hasColor() => _color != null;

  // "created_time" field.
  DateTime? _createdTime;
  DateTime? get createdTime => _createdTime;
  bool hasCreatedTime() => _createdTime != null;

  // "display_name" field.
  String? _displayName;
  String get displayName => _displayName ?? '';
  bool hasDisplayName() => _displayName != null;

  // "musicAudio" field.
  String? _musicAudio;
  String get musicAudio => _musicAudio ?? '';
  bool hasMusicAudio() => _musicAudio != null;

  // "musicName" field.
  String? _musicName;
  String get musicName => _musicName ?? '';
  bool hasMusicName() => _musicName != null;

  // "musicPath" field.
  String? _musicPath;
  String get musicPath => _musicPath ?? '';
  bool hasMusicPath() => _musicPath != null;

  // "routineRef" field.
  DocumentReference? _routineRef;
  DocumentReference? get routineRef => _routineRef;
  bool hasRoutineRef() => _routineRef != null;

  // "isArchive" field.
  bool? _isArchive;
  bool get isArchive => _isArchive ?? false;
  bool hasIsArchive() => _isArchive != null;

  // "season" field.
  String? _season;
  String get season => _season ?? '';
  bool hasSeason() => _season != null;

  // "isClass" field.
  bool? _isClass;
  bool get isClass => _isClass ?? false;
  bool hasIsClass() => _isClass != null;

  // "concept" field.
  String? _concept;
  String get concept => _concept ?? '';
  bool hasConcept() => _concept != null;

  // "hasCostume" field.
  bool? _hasCostume;
  bool get hasCostume => _hasCostume ?? false;
  bool hasHasCostume() => _hasCostume != null;

  void _initializeFields() {
    _routineName = snapshotData['routineName'] as String?;
    _teamRef = snapshotData['teamRef'] as DocumentReference?;
    _createdBy = snapshotData['createdBy'] as DocumentReference?;
    _invitedUsers = getDataList(snapshotData['invitedUsers']);
    _color = getSchemaColor(snapshotData['color']);
    _createdTime = snapshotData['created_time'] as DateTime?;
    _displayName = snapshotData['display_name'] as String?;
    _musicAudio = snapshotData['musicAudio'] as String?;
    _musicName = snapshotData['musicName'] as String?;
    _musicPath = snapshotData['musicPath'] as String?;
    _routineRef = snapshotData['routineRef'] as DocumentReference?;
    _isArchive = snapshotData['isArchive'] as bool?;
    _season = snapshotData['season'] as String?;
    _isClass = snapshotData['isClass'] as bool?;
    _concept = snapshotData['concept'] as String?;
    _hasCostume = snapshotData['hasCostume'] as bool?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('routines');

  static Stream<RoutinesRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => RoutinesRecord.fromSnapshot(s));

  static Future<RoutinesRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => RoutinesRecord.fromSnapshot(s));

  static RoutinesRecord fromSnapshot(DocumentSnapshot snapshot) =>
      RoutinesRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static RoutinesRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      RoutinesRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'RoutinesRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is RoutinesRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createRoutinesRecordData({
  String? routineName,
  DocumentReference? teamRef,
  DocumentReference? createdBy,
  Color? color,
  DateTime? createdTime,
  String? displayName,
  String? musicAudio,
  String? musicName,
  String? musicPath,
  DocumentReference? routineRef,
  bool? isArchive,
  String? season,
  bool? isClass,
  String? concept,
  bool? hasCostume,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'routineName': routineName,
      'teamRef': teamRef,
      'createdBy': createdBy,
      'color': color,
      'created_time': createdTime,
      'display_name': displayName,
      'musicAudio': musicAudio,
      'musicName': musicName,
      'musicPath': musicPath,
      'routineRef': routineRef,
      'isArchive': isArchive,
      'season': season,
      'isClass': isClass,
      'concept': concept,
      'hasCostume': hasCostume,
    }.withoutNulls,
  );

  return firestoreData;
}

class RoutinesRecordDocumentEquality implements Equality<RoutinesRecord> {
  const RoutinesRecordDocumentEquality();

  @override
  bool equals(RoutinesRecord? e1, RoutinesRecord? e2) {
    const listEquality = ListEquality();
    return e1?.routineName == e2?.routineName &&
        e1?.teamRef == e2?.teamRef &&
        e1?.createdBy == e2?.createdBy &&
        listEquality.equals(e1?.invitedUsers, e2?.invitedUsers) &&
        e1?.color == e2?.color &&
        e1?.createdTime == e2?.createdTime &&
        e1?.displayName == e2?.displayName &&
        e1?.musicAudio == e2?.musicAudio &&
        e1?.musicName == e2?.musicName &&
        e1?.musicPath == e2?.musicPath &&
        e1?.routineRef == e2?.routineRef &&
        e1?.isArchive == e2?.isArchive &&
        e1?.season == e2?.season &&
        e1?.isClass == e2?.isClass &&
        e1?.concept == e2?.concept &&
        e1?.hasCostume == e2?.hasCostume;
  }

  @override
  int hash(RoutinesRecord? e) => const ListEquality().hash([
        e?.routineName,
        e?.teamRef,
        e?.createdBy,
        e?.invitedUsers,
        e?.color,
        e?.createdTime,
        e?.displayName,
        e?.musicAudio,
        e?.musicName,
        e?.musicPath,
        e?.routineRef,
        e?.isArchive,
        e?.season,
        e?.isClass,
        e?.concept,
        e?.hasCostume
      ]);

  @override
  bool isValidKey(Object? o) => o is RoutinesRecord;
}
