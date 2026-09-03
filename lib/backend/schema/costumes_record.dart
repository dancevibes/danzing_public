import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class CostumesRecord extends FirestoreRecord {
  CostumesRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "createdBy" field.
  String? _createdBy;
  String get createdBy => _createdBy ?? '';
  bool hasCreatedBy() => _createdBy != null;

  // "createdRef" field.
  DocumentReference? _createdRef;
  DocumentReference? get createdRef => _createdRef;
  bool hasCreatedRef() => _createdRef != null;

  // "routineRef" field.
  DocumentReference? _routineRef;
  DocumentReference? get routineRef => _routineRef;
  bool hasRoutineRef() => _routineRef != null;

  // "notes" field.
  List<String>? _notes;
  List<String> get notes => _notes ?? const [];
  bool hasNotes() => _notes != null;

  // "hair" field.
  List<String>? _hair;
  List<String> get hair => _hair ?? const [];
  bool hasHair() => _hair != null;

  // "makeup" field.
  List<String>? _makeup;
  List<String> get makeup => _makeup ?? const [];
  bool hasMakeup() => _makeup != null;

  // "concept" field.
  String? _concept;
  String get concept => _concept ?? '';
  bool hasConcept() => _concept != null;

  // "costumeLinks" field.
  List<String>? _costumeLinks;
  List<String> get costumeLinks => _costumeLinks ?? const [];
  bool hasCostumeLinks() => _costumeLinks != null;

  // "hairLinks" field.
  List<String>? _hairLinks;
  List<String> get hairLinks => _hairLinks ?? const [];
  bool hasHairLinks() => _hairLinks != null;

  // "makeupLinks" field.
  List<String>? _makeupLinks;
  List<String> get makeupLinks => _makeupLinks ?? const [];
  bool hasMakeupLinks() => _makeupLinks != null;

  // "shoeLinks" field.
  List<String>? _shoeLinks;
  List<String> get shoeLinks => _shoeLinks ?? const [];
  bool hasShoeLinks() => _shoeLinks != null;

  // "accessLinks" field.
  List<String>? _accessLinks;
  List<String> get accessLinks => _accessLinks ?? const [];
  bool hasAccessLinks() => _accessLinks != null;

  // "accessories" field.
  List<String>? _accessories;
  List<String> get accessories => _accessories ?? const [];
  bool hasAccessories() => _accessories != null;

  // "createdTime" field.
  DateTime? _createdTime;
  DateTime? get createdTime => _createdTime;
  bool hasCreatedTime() => _createdTime != null;

  void _initializeFields() {
    _createdBy = snapshotData['createdBy'] as String?;
    _createdRef = snapshotData['createdRef'] as DocumentReference?;
    _routineRef = snapshotData['routineRef'] as DocumentReference?;
    _notes = getDataList(snapshotData['notes']);
    _hair = getDataList(snapshotData['hair']);
    _makeup = getDataList(snapshotData['makeup']);
    _concept = snapshotData['concept'] as String?;
    _costumeLinks = getDataList(snapshotData['costumeLinks']);
    _hairLinks = getDataList(snapshotData['hairLinks']);
    _makeupLinks = getDataList(snapshotData['makeupLinks']);
    _shoeLinks = getDataList(snapshotData['shoeLinks']);
    _accessLinks = getDataList(snapshotData['accessLinks']);
    _accessories = getDataList(snapshotData['accessories']);
    _createdTime = snapshotData['createdTime'] as DateTime?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('costumes');

  static Stream<CostumesRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => CostumesRecord.fromSnapshot(s));

  static Future<CostumesRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => CostumesRecord.fromSnapshot(s));

  static CostumesRecord fromSnapshot(DocumentSnapshot snapshot) =>
      CostumesRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static CostumesRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      CostumesRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'CostumesRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is CostumesRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createCostumesRecordData({
  String? createdBy,
  DocumentReference? createdRef,
  DocumentReference? routineRef,
  String? concept,
  DateTime? createdTime,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'createdBy': createdBy,
      'createdRef': createdRef,
      'routineRef': routineRef,
      'concept': concept,
      'createdTime': createdTime,
    }.withoutNulls,
  );

  return firestoreData;
}

class CostumesRecordDocumentEquality implements Equality<CostumesRecord> {
  const CostumesRecordDocumentEquality();

  @override
  bool equals(CostumesRecord? e1, CostumesRecord? e2) {
    const listEquality = ListEquality();
    return e1?.createdBy == e2?.createdBy &&
        e1?.createdRef == e2?.createdRef &&
        e1?.routineRef == e2?.routineRef &&
        listEquality.equals(e1?.notes, e2?.notes) &&
        listEquality.equals(e1?.hair, e2?.hair) &&
        listEquality.equals(e1?.makeup, e2?.makeup) &&
        e1?.concept == e2?.concept &&
        listEquality.equals(e1?.costumeLinks, e2?.costumeLinks) &&
        listEquality.equals(e1?.hairLinks, e2?.hairLinks) &&
        listEquality.equals(e1?.makeupLinks, e2?.makeupLinks) &&
        listEquality.equals(e1?.shoeLinks, e2?.shoeLinks) &&
        listEquality.equals(e1?.accessLinks, e2?.accessLinks) &&
        listEquality.equals(e1?.accessories, e2?.accessories) &&
        e1?.createdTime == e2?.createdTime;
  }

  @override
  int hash(CostumesRecord? e) => const ListEquality().hash([
        e?.createdBy,
        e?.createdRef,
        e?.routineRef,
        e?.notes,
        e?.hair,
        e?.makeup,
        e?.concept,
        e?.costumeLinks,
        e?.hairLinks,
        e?.makeupLinks,
        e?.shoeLinks,
        e?.accessLinks,
        e?.accessories,
        e?.createdTime
      ]);

  @override
  bool isValidKey(Object? o) => o is CostumesRecord;
}
