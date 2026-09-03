import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class ChecklistsRecord extends FirestoreRecord {
  ChecklistsRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "listTitle" field.
  String? _listTitle;
  String get listTitle => _listTitle ?? '';
  bool hasListTitle() => _listTitle != null;

  // "isCompleted" field.
  bool? _isCompleted;
  bool get isCompleted => _isCompleted ?? false;
  bool hasIsCompleted() => _isCompleted != null;

  // "sort" field.
  int? _sort;
  int get sort => _sort ?? 0;
  bool hasSort() => _sort != null;

  DocumentReference get parentReference => reference.parent.parent!;

  void _initializeFields() {
    _listTitle = snapshotData['listTitle'] as String?;
    _isCompleted = snapshotData['isCompleted'] as bool?;
    _sort = castToType<int>(snapshotData['sort']);
  }

  static Query<Map<String, dynamic>> collection([DocumentReference? parent]) =>
      parent != null
          ? parent.collection('checklists')
          : FirebaseFirestore.instance.collectionGroup('checklists');

  static DocumentReference createDoc(DocumentReference parent, {String? id}) =>
      parent.collection('checklists').doc(id);

  static Stream<ChecklistsRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => ChecklistsRecord.fromSnapshot(s));

  static Future<ChecklistsRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => ChecklistsRecord.fromSnapshot(s));

  static ChecklistsRecord fromSnapshot(DocumentSnapshot snapshot) =>
      ChecklistsRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static ChecklistsRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      ChecklistsRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'ChecklistsRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is ChecklistsRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createChecklistsRecordData({
  String? listTitle,
  bool? isCompleted,
  int? sort,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'listTitle': listTitle,
      'isCompleted': isCompleted,
      'sort': sort,
    }.withoutNulls,
  );

  return firestoreData;
}

class ChecklistsRecordDocumentEquality implements Equality<ChecklistsRecord> {
  const ChecklistsRecordDocumentEquality();

  @override
  bool equals(ChecklistsRecord? e1, ChecklistsRecord? e2) {
    return e1?.listTitle == e2?.listTitle &&
        e1?.isCompleted == e2?.isCompleted &&
        e1?.sort == e2?.sort;
  }

  @override
  int hash(ChecklistsRecord? e) =>
      const ListEquality().hash([e?.listTitle, e?.isCompleted, e?.sort]);

  @override
  bool isValidKey(Object? o) => o is ChecklistsRecord;
}
