import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class UsersRecord extends FirestoreRecord {
  UsersRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "email" field.
  String? _email;
  String get email => _email ?? '';
  bool hasEmail() => _email != null;

  // "userRole" field.
  String? _userRole;
  String get userRole => _userRole ?? '';
  bool hasUserRole() => _userRole != null;

  // "teamRef" field.
  DocumentReference? _teamRef;
  DocumentReference? get teamRef => _teamRef;
  bool hasTeamRef() => _teamRef != null;

  // "isIndependent" field.
  bool? _isIndependent;
  bool get isIndependent => _isIndependent ?? false;
  bool hasIsIndependent() => _isIndependent != null;

  // "isCompMode" field.
  bool? _isCompMode;
  bool get isCompMode => _isCompMode ?? false;
  bool hasIsCompMode() => _isCompMode != null;

  // "isEmailVerified" field.
  bool? _isEmailVerified;
  bool get isEmailVerified => _isEmailVerified ?? false;
  bool hasIsEmailVerified() => _isEmailVerified != null;

  // "created_time" field.
  DateTime? _createdTime;
  DateTime? get createdTime => _createdTime;
  bool hasCreatedTime() => _createdTime != null;

  // "display_name" field.
  String? _displayName;
  String get displayName => _displayName ?? '';
  bool hasDisplayName() => _displayName != null;

  // "photo_url" field.
  String? _photoUrl;
  String get photoUrl => _photoUrl ?? '';
  bool hasPhotoUrl() => _photoUrl != null;

  // "uid" field.
  String? _uid;
  String get uid => _uid ?? '';
  bool hasUid() => _uid != null;

  // "phone_number" field.
  String? _phoneNumber;
  String get phoneNumber => _phoneNumber ?? '';
  bool hasPhoneNumber() => _phoneNumber != null;

  // "isAdmin" field.
  bool? _isAdmin;
  bool get isAdmin => _isAdmin ?? false;
  bool hasIsAdmin() => _isAdmin != null;

  // "parentOf" field.
  List<DocumentReference>? _parentOf;
  List<DocumentReference> get parentOf => _parentOf ?? const [];
  bool hasParentOf() => _parentOf != null;

  // "isSetupComplete" field.
  bool? _isSetupComplete;
  bool get isSetupComplete => _isSetupComplete ?? false;
  bool hasIsSetupComplete() => _isSetupComplete != null;

  // "plannerCred" field.
  double? _plannerCred;
  double get plannerCred => _plannerCred ?? 0.0;
  bool hasPlannerCred() => _plannerCred != null;

  // "totalFeedback" field.
  int? _totalFeedback;
  int get totalFeedback => _totalFeedback ?? 0;
  bool hasTotalFeedback() => _totalFeedback != null;

  // "plannerCap" field.
  bool? _plannerCap;
  bool get plannerCap => _plannerCap ?? false;
  bool hasPlannerCap() => _plannerCap != null;

  // "savedChecklist" field.
  List<String>? _savedChecklist;
  List<String> get savedChecklist => _savedChecklist ?? const [];
  bool hasSavedChecklist() => _savedChecklist != null;

  // "ig" field.
  String? _ig;
  String get ig => _ig ?? '';
  bool hasIg() => _ig != null;

  // "studio" field.
  String? _studio;
  String get studio => _studio ?? '';
  bool hasStudio() => _studio != null;

  // "SDC" field.
  bool? _sdc;
  bool get sdc => _sdc ?? false;
  bool hasSdc() => _sdc != null;

  // "CDS" field.
  bool? _cds;
  bool get cds => _cds ?? false;
  bool hasCds() => _cds != null;

  // "customChecklist" field.
  List<String>? _customChecklist;
  List<String> get customChecklist => _customChecklist ?? const [];
  bool hasCustomChecklist() => _customChecklist != null;

  // "customClassChecklist" field.
  List<String>? _customClassChecklist;
  List<String> get customClassChecklist => _customClassChecklist ?? const [];
  bool hasCustomClassChecklist() => _customClassChecklist != null;

  // "customConventionChecklist" field.
  List<String>? _customConventionChecklist;
  List<String> get customConventionChecklist =>
      _customConventionChecklist ?? const [];
  bool hasCustomConventionChecklist() => _customConventionChecklist != null;

  // "customPhotoChecklist" field.
  List<String>? _customPhotoChecklist;
  List<String> get customPhotoChecklist => _customPhotoChecklist ?? const [];
  bool hasCustomPhotoChecklist() => _customPhotoChecklist != null;

  // "onboarding" field.
  bool? _onboarding;
  bool get onboarding => _onboarding ?? false;
  bool hasOnboarding() => _onboarding != null;

  // "onboardingStep" field.
  int? _onboardingStep;
  int get onboardingStep => _onboardingStep ?? 0;
  bool hasOnboardingStep() => _onboardingStep != null;

  // "TDC" field.
  bool? _tdc;
  bool get tdc => _tdc ?? false;
  bool hasTdc() => _tdc != null;

  // "DZO" field.
  bool? _dzo;
  bool get dzo => _dzo ?? false;
  bool hasDzo() => _dzo != null;

  // "DZF" field.
  bool? _dzf;
  bool get dzf => _dzf ?? false;
  bool hasDzf() => _dzf != null;

  // "sharedWith" field.
  int? _sharedWith;
  int get sharedWith => _sharedWith ?? 0;
  bool hasSharedWith() => _sharedWith != null;

  void _initializeFields() {
    _email = snapshotData['email'] as String?;
    _userRole = snapshotData['userRole'] as String?;
    _teamRef = snapshotData['teamRef'] as DocumentReference?;
    _isIndependent = snapshotData['isIndependent'] as bool?;
    _isCompMode = snapshotData['isCompMode'] as bool?;
    _isEmailVerified = snapshotData['isEmailVerified'] as bool?;
    _createdTime = snapshotData['created_time'] as DateTime?;
    _displayName = snapshotData['display_name'] as String?;
    _photoUrl = snapshotData['photo_url'] as String?;
    _uid = snapshotData['uid'] as String?;
    _phoneNumber = snapshotData['phone_number'] as String?;
    _isAdmin = snapshotData['isAdmin'] as bool?;
    _parentOf = getDataList(snapshotData['parentOf']);
    _isSetupComplete = snapshotData['isSetupComplete'] as bool?;
    _plannerCred = castToType<double>(snapshotData['plannerCred']);
    _totalFeedback = castToType<int>(snapshotData['totalFeedback']);
    _plannerCap = snapshotData['plannerCap'] as bool?;
    _savedChecklist = getDataList(snapshotData['savedChecklist']);
    _ig = snapshotData['ig'] as String?;
    _studio = snapshotData['studio'] as String?;
    _sdc = snapshotData['SDC'] as bool?;
    _cds = snapshotData['CDS'] as bool?;
    _customChecklist = getDataList(snapshotData['customChecklist']);
    _customClassChecklist = getDataList(snapshotData['customClassChecklist']);
    _customConventionChecklist =
        getDataList(snapshotData['customConventionChecklist']);
    _customPhotoChecklist = getDataList(snapshotData['customPhotoChecklist']);
    _onboarding = snapshotData['onboarding'] as bool?;
    _onboardingStep = castToType<int>(snapshotData['onboardingStep']);
    _tdc = snapshotData['TDC'] as bool?;
    _dzo = snapshotData['DZO'] as bool?;
    _dzf = snapshotData['DZF'] as bool?;
    _sharedWith = castToType<int>(snapshotData['sharedWith']);
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('users');

  static Stream<UsersRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => UsersRecord.fromSnapshot(s));

  static Future<UsersRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => UsersRecord.fromSnapshot(s));

  static UsersRecord fromSnapshot(DocumentSnapshot snapshot) => UsersRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static UsersRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      UsersRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'UsersRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is UsersRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createUsersRecordData({
  String? email,
  String? userRole,
  DocumentReference? teamRef,
  bool? isIndependent,
  bool? isCompMode,
  bool? isEmailVerified,
  DateTime? createdTime,
  String? displayName,
  String? photoUrl,
  String? uid,
  String? phoneNumber,
  bool? isAdmin,
  bool? isSetupComplete,
  double? plannerCred,
  int? totalFeedback,
  bool? plannerCap,
  String? ig,
  String? studio,
  bool? sdc,
  bool? cds,
  bool? onboarding,
  int? onboardingStep,
  bool? tdc,
  bool? dzo,
  bool? dzf,
  int? sharedWith,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'email': email,
      'userRole': userRole,
      'teamRef': teamRef,
      'isIndependent': isIndependent,
      'isCompMode': isCompMode,
      'isEmailVerified': isEmailVerified,
      'created_time': createdTime,
      'display_name': displayName,
      'photo_url': photoUrl,
      'uid': uid,
      'phone_number': phoneNumber,
      'isAdmin': isAdmin,
      'isSetupComplete': isSetupComplete,
      'plannerCred': plannerCred,
      'totalFeedback': totalFeedback,
      'plannerCap': plannerCap,
      'ig': ig,
      'studio': studio,
      'SDC': sdc,
      'CDS': cds,
      'onboarding': onboarding,
      'onboardingStep': onboardingStep,
      'TDC': tdc,
      'DZO': dzo,
      'DZF': dzf,
      'sharedWith': sharedWith,
    }.withoutNulls,
  );

  return firestoreData;
}

class UsersRecordDocumentEquality implements Equality<UsersRecord> {
  const UsersRecordDocumentEquality();

  @override
  bool equals(UsersRecord? e1, UsersRecord? e2) {
    const listEquality = ListEquality();
    return e1?.email == e2?.email &&
        e1?.userRole == e2?.userRole &&
        e1?.teamRef == e2?.teamRef &&
        e1?.isIndependent == e2?.isIndependent &&
        e1?.isCompMode == e2?.isCompMode &&
        e1?.isEmailVerified == e2?.isEmailVerified &&
        e1?.createdTime == e2?.createdTime &&
        e1?.displayName == e2?.displayName &&
        e1?.photoUrl == e2?.photoUrl &&
        e1?.uid == e2?.uid &&
        e1?.phoneNumber == e2?.phoneNumber &&
        e1?.isAdmin == e2?.isAdmin &&
        listEquality.equals(e1?.parentOf, e2?.parentOf) &&
        e1?.isSetupComplete == e2?.isSetupComplete &&
        e1?.plannerCred == e2?.plannerCred &&
        e1?.totalFeedback == e2?.totalFeedback &&
        e1?.plannerCap == e2?.plannerCap &&
        listEquality.equals(e1?.savedChecklist, e2?.savedChecklist) &&
        e1?.ig == e2?.ig &&
        e1?.studio == e2?.studio &&
        e1?.sdc == e2?.sdc &&
        e1?.cds == e2?.cds &&
        listEquality.equals(e1?.customChecklist, e2?.customChecklist) &&
        listEquality.equals(
            e1?.customClassChecklist, e2?.customClassChecklist) &&
        listEquality.equals(
            e1?.customConventionChecklist, e2?.customConventionChecklist) &&
        listEquality.equals(
            e1?.customPhotoChecklist, e2?.customPhotoChecklist) &&
        e1?.onboarding == e2?.onboarding &&
        e1?.onboardingStep == e2?.onboardingStep &&
        e1?.tdc == e2?.tdc &&
        e1?.dzo == e2?.dzo &&
        e1?.dzf == e2?.dzf &&
        e1?.sharedWith == e2?.sharedWith;
  }

  @override
  int hash(UsersRecord? e) => const ListEquality().hash([
        e?.email,
        e?.userRole,
        e?.teamRef,
        e?.isIndependent,
        e?.isCompMode,
        e?.isEmailVerified,
        e?.createdTime,
        e?.displayName,
        e?.photoUrl,
        e?.uid,
        e?.phoneNumber,
        e?.isAdmin,
        e?.parentOf,
        e?.isSetupComplete,
        e?.plannerCred,
        e?.totalFeedback,
        e?.plannerCap,
        e?.savedChecklist,
        e?.ig,
        e?.studio,
        e?.sdc,
        e?.cds,
        e?.customChecklist,
        e?.customClassChecklist,
        e?.customConventionChecklist,
        e?.customPhotoChecklist,
        e?.onboarding,
        e?.onboardingStep,
        e?.tdc,
        e?.dzo,
        e?.dzf,
        e?.sharedWith
      ]);

  @override
  bool isValidKey(Object? o) => o is UsersRecord;
}
