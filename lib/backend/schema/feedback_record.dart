import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class FeedbackRecord extends FirestoreRecord {
  FeedbackRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "userRef" field.
  DocumentReference? _userRef;
  DocumentReference? get userRef => _userRef;
  bool hasUserRef() => _userRef != null;

  // "message" field.
  String? _message;
  String get message => _message ?? '';
  bool hasMessage() => _message != null;

  // "createdAt" field.
  DateTime? _createdAt;
  DateTime? get createdAt => _createdAt;
  bool hasCreatedAt() => _createdAt != null;

  // "display_name" field.
  String? _displayName;
  String get displayName => _displayName ?? '';
  bool hasDisplayName() => _displayName != null;

  // "notifTitle" field.
  String? _notifTitle;
  String get notifTitle => _notifTitle ?? '';
  bool hasNotifTitle() => _notifTitle != null;

  // "notif" field.
  String? _notif;
  String get notif => _notif ?? '';
  bool hasNotif() => _notif != null;

  // "delete" field.
  String? _delete;
  String get delete => _delete ?? '';
  bool hasDelete() => _delete != null;

  void _initializeFields() {
    _userRef = snapshotData['userRef'] as DocumentReference?;
    _message = snapshotData['message'] as String?;
    _createdAt = snapshotData['createdAt'] as DateTime?;
    _displayName = snapshotData['display_name'] as String?;
    _notifTitle = snapshotData['notifTitle'] as String?;
    _notif = snapshotData['notif'] as String?;
    _delete = snapshotData['delete'] as String?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('feedback');

  static Stream<FeedbackRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => FeedbackRecord.fromSnapshot(s));

  static Future<FeedbackRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => FeedbackRecord.fromSnapshot(s));

  static FeedbackRecord fromSnapshot(DocumentSnapshot snapshot) =>
      FeedbackRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static FeedbackRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      FeedbackRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'FeedbackRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is FeedbackRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createFeedbackRecordData({
  DocumentReference? userRef,
  String? message,
  DateTime? createdAt,
  String? displayName,
  String? notifTitle,
  String? notif,
  String? delete,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'userRef': userRef,
      'message': message,
      'createdAt': createdAt,
      'display_name': displayName,
      'notifTitle': notifTitle,
      'notif': notif,
      'delete': delete,
    }.withoutNulls,
  );

  return firestoreData;
}

class FeedbackRecordDocumentEquality implements Equality<FeedbackRecord> {
  const FeedbackRecordDocumentEquality();

  @override
  bool equals(FeedbackRecord? e1, FeedbackRecord? e2) {
    return e1?.userRef == e2?.userRef &&
        e1?.message == e2?.message &&
        e1?.createdAt == e2?.createdAt &&
        e1?.displayName == e2?.displayName &&
        e1?.notifTitle == e2?.notifTitle &&
        e1?.notif == e2?.notif &&
        e1?.delete == e2?.delete;
  }

  @override
  int hash(FeedbackRecord? e) => const ListEquality().hash([
        e?.userRef,
        e?.message,
        e?.createdAt,
        e?.displayName,
        e?.notifTitle,
        e?.notif,
        e?.delete
      ]);

  @override
  bool isValidKey(Object? o) => o is FeedbackRecord;
}
