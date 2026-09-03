import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class TeamsRecord extends FirestoreRecord {
  TeamsRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "teamName" field.
  String? _teamName;
  String get teamName => _teamName ?? '';
  bool hasTeamName() => _teamName != null;

  // "adminRef" field.
  DocumentReference? _adminRef;
  DocumentReference? get adminRef => _adminRef;
  bool hasAdminRef() => _adminRef != null;

  // "teamPassword" field.
  String? _teamPassword;
  String get teamPassword => _teamPassword ?? '';
  bool hasTeamPassword() => _teamPassword != null;

  // "studioOwnerRef" field.
  DocumentReference? _studioOwnerRef;
  DocumentReference? get studioOwnerRef => _studioOwnerRef;
  bool hasStudioOwnerRef() => _studioOwnerRef != null;

  // "studioLogo" field.
  String? _studioLogo;
  String get studioLogo => _studioLogo ?? '';
  bool hasStudioLogo() => _studioLogo != null;

  // "adminUsers" field.
  List<DocumentReference>? _adminUsers;
  List<DocumentReference> get adminUsers => _adminUsers ?? const [];
  bool hasAdminUsers() => _adminUsers != null;

  // "joinCode" field.
  String? _joinCode;
  String get joinCode => _joinCode ?? '';
  bool hasJoinCode() => _joinCode != null;

  void _initializeFields() {
    _teamName = snapshotData['teamName'] as String?;
    _adminRef = snapshotData['adminRef'] as DocumentReference?;
    _teamPassword = snapshotData['teamPassword'] as String?;
    _studioOwnerRef = snapshotData['studioOwnerRef'] as DocumentReference?;
    _studioLogo = snapshotData['studioLogo'] as String?;
    _adminUsers = getDataList(snapshotData['adminUsers']);
    _joinCode = snapshotData['joinCode'] as String?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('teams');

  static Stream<TeamsRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => TeamsRecord.fromSnapshot(s));

  static Future<TeamsRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => TeamsRecord.fromSnapshot(s));

  static TeamsRecord fromSnapshot(DocumentSnapshot snapshot) => TeamsRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static TeamsRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      TeamsRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'TeamsRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is TeamsRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createTeamsRecordData({
  String? teamName,
  DocumentReference? adminRef,
  String? teamPassword,
  DocumentReference? studioOwnerRef,
  String? studioLogo,
  String? joinCode,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'teamName': teamName,
      'adminRef': adminRef,
      'teamPassword': teamPassword,
      'studioOwnerRef': studioOwnerRef,
      'studioLogo': studioLogo,
      'joinCode': joinCode,
    }.withoutNulls,
  );

  return firestoreData;
}

class TeamsRecordDocumentEquality implements Equality<TeamsRecord> {
  const TeamsRecordDocumentEquality();

  @override
  bool equals(TeamsRecord? e1, TeamsRecord? e2) {
    const listEquality = ListEquality();
    return e1?.teamName == e2?.teamName &&
        e1?.adminRef == e2?.adminRef &&
        e1?.teamPassword == e2?.teamPassword &&
        e1?.studioOwnerRef == e2?.studioOwnerRef &&
        e1?.studioLogo == e2?.studioLogo &&
        listEquality.equals(e1?.adminUsers, e2?.adminUsers) &&
        e1?.joinCode == e2?.joinCode;
  }

  @override
  int hash(TeamsRecord? e) => const ListEquality().hash([
        e?.teamName,
        e?.adminRef,
        e?.teamPassword,
        e?.studioOwnerRef,
        e?.studioLogo,
        e?.adminUsers,
        e?.joinCode
      ]);

  @override
  bool isValidKey(Object? o) => o is TeamsRecord;
}
