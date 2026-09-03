// ignore_for_file: unnecessary_getters_setters

import 'package:cloud_firestore/cloud_firestore.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class CorrectionStructStruct extends FFFirebaseStruct {
  CorrectionStructStruct({
    String? text,
    List<DocumentReference>? targetUserRefCS,
    List<String>? taggedNameCS,
    int? startMs,
    int? endMs,
    String? classNoteCS,
    FirestoreUtilData firestoreUtilData = const FirestoreUtilData(),
  })  : _text = text,
        _targetUserRefCS = targetUserRefCS,
        _taggedNameCS = taggedNameCS,
        _startMs = startMs,
        _endMs = endMs,
        _classNoteCS = classNoteCS,
        super(firestoreUtilData);

  // "text" field.
  String? _text;
  String get text => _text ?? '';
  set text(String? val) => _text = val;

  bool hasText() => _text != null;

  // "targetUserRefCS" field.
  List<DocumentReference>? _targetUserRefCS;
  List<DocumentReference> get targetUserRefCS => _targetUserRefCS ?? const [];
  set targetUserRefCS(List<DocumentReference>? val) => _targetUserRefCS = val;

  void updateTargetUserRefCS(Function(List<DocumentReference>) updateFn) {
    updateFn(_targetUserRefCS ??= []);
  }

  bool hasTargetUserRefCS() => _targetUserRefCS != null;

  // "taggedNameCS" field.
  List<String>? _taggedNameCS;
  List<String> get taggedNameCS => _taggedNameCS ?? const [];
  set taggedNameCS(List<String>? val) => _taggedNameCS = val;

  void updateTaggedNameCS(Function(List<String>) updateFn) {
    updateFn(_taggedNameCS ??= []);
  }

  bool hasTaggedNameCS() => _taggedNameCS != null;

  // "startMs" field.
  int? _startMs;
  int get startMs => _startMs ?? 0;
  set startMs(int? val) => _startMs = val;

  void incrementStartMs(int amount) => startMs = startMs + amount;

  bool hasStartMs() => _startMs != null;

  // "endMs" field.
  int? _endMs;
  int get endMs => _endMs ?? 0;
  set endMs(int? val) => _endMs = val;

  void incrementEndMs(int amount) => endMs = endMs + amount;

  bool hasEndMs() => _endMs != null;

  // "ClassNoteCS" field.
  String? _classNoteCS;
  String get classNoteCS => _classNoteCS ?? '';
  set classNoteCS(String? val) => _classNoteCS = val;

  bool hasClassNoteCS() => _classNoteCS != null;

  static CorrectionStructStruct fromMap(Map<String, dynamic> data) =>
      CorrectionStructStruct(
        text: data['text'] as String?,
        targetUserRefCS: getDataList(data['targetUserRefCS']),
        taggedNameCS: getDataList(data['taggedNameCS']),
        startMs: castToType<int>(data['startMs']),
        endMs: castToType<int>(data['endMs']),
        classNoteCS: data['ClassNoteCS'] as String?,
      );

  static CorrectionStructStruct? maybeFromMap(dynamic data) => data is Map
      ? CorrectionStructStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'text': _text,
        'targetUserRefCS': _targetUserRefCS,
        'taggedNameCS': _taggedNameCS,
        'startMs': _startMs,
        'endMs': _endMs,
        'ClassNoteCS': _classNoteCS,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'text': serializeParam(
          _text,
          ParamType.String,
        ),
        'targetUserRefCS': serializeParam(
          _targetUserRefCS,
          ParamType.DocumentReference,
          isList: true,
        ),
        'taggedNameCS': serializeParam(
          _taggedNameCS,
          ParamType.String,
          isList: true,
        ),
        'startMs': serializeParam(
          _startMs,
          ParamType.int,
        ),
        'endMs': serializeParam(
          _endMs,
          ParamType.int,
        ),
        'ClassNoteCS': serializeParam(
          _classNoteCS,
          ParamType.String,
        ),
      }.withoutNulls;

  static CorrectionStructStruct fromSerializableMap(
          Map<String, dynamic> data) =>
      CorrectionStructStruct(
        text: deserializeParam(
          data['text'],
          ParamType.String,
          false,
        ),
        targetUserRefCS: deserializeParam<DocumentReference>(
          data['targetUserRefCS'],
          ParamType.DocumentReference,
          true,
          collectionNamePath: ['users'],
        ),
        taggedNameCS: deserializeParam<String>(
          data['taggedNameCS'],
          ParamType.String,
          true,
        ),
        startMs: deserializeParam(
          data['startMs'],
          ParamType.int,
          false,
        ),
        endMs: deserializeParam(
          data['endMs'],
          ParamType.int,
          false,
        ),
        classNoteCS: deserializeParam(
          data['ClassNoteCS'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'CorrectionStructStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    const listEquality = ListEquality();
    return other is CorrectionStructStruct &&
        text == other.text &&
        listEquality.equals(targetUserRefCS, other.targetUserRefCS) &&
        listEquality.equals(taggedNameCS, other.taggedNameCS) &&
        startMs == other.startMs &&
        endMs == other.endMs &&
        classNoteCS == other.classNoteCS;
  }

  @override
  int get hashCode => const ListEquality()
      .hash([text, targetUserRefCS, taggedNameCS, startMs, endMs, classNoteCS]);
}

CorrectionStructStruct createCorrectionStructStruct({
  String? text,
  int? startMs,
  int? endMs,
  String? classNoteCS,
  Map<String, dynamic> fieldValues = const {},
  bool clearUnsetFields = true,
  bool create = false,
  bool delete = false,
}) =>
    CorrectionStructStruct(
      text: text,
      startMs: startMs,
      endMs: endMs,
      classNoteCS: classNoteCS,
      firestoreUtilData: FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
        delete: delete,
        fieldValues: fieldValues,
      ),
    );

CorrectionStructStruct? updateCorrectionStructStruct(
  CorrectionStructStruct? correctionStruct, {
  bool clearUnsetFields = true,
  bool create = false,
}) =>
    correctionStruct
      ?..firestoreUtilData = FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
      );

void addCorrectionStructStructData(
  Map<String, dynamic> firestoreData,
  CorrectionStructStruct? correctionStruct,
  String fieldName, [
  bool forFieldValue = false,
]) {
  firestoreData.remove(fieldName);
  if (correctionStruct == null) {
    return;
  }
  if (correctionStruct.firestoreUtilData.delete) {
    firestoreData[fieldName] = FieldValue.delete();
    return;
  }
  final clearFields =
      !forFieldValue && correctionStruct.firestoreUtilData.clearUnsetFields;
  if (clearFields) {
    firestoreData[fieldName] = <String, dynamic>{};
  }
  final correctionStructData =
      getCorrectionStructFirestoreData(correctionStruct, forFieldValue);
  final nestedData =
      correctionStructData.map((k, v) => MapEntry('$fieldName.$k', v));

  final mergeFields = correctionStruct.firestoreUtilData.create || clearFields;
  firestoreData
      .addAll(mergeFields ? mergeNestedFields(nestedData) : nestedData);
}

Map<String, dynamic> getCorrectionStructFirestoreData(
  CorrectionStructStruct? correctionStruct, [
  bool forFieldValue = false,
]) {
  if (correctionStruct == null) {
    return {};
  }
  final firestoreData = mapToFirestore(correctionStruct.toMap());

  // Add any Firestore field values
  mapToFirestore(correctionStruct.firestoreUtilData.fieldValues)
      .forEach((k, v) => firestoreData[k] = v);

  return forFieldValue ? mergeNestedFields(firestoreData) : firestoreData;
}

List<Map<String, dynamic>> getCorrectionStructListFirestoreData(
  List<CorrectionStructStruct>? correctionStructs,
) =>
    correctionStructs
        ?.map((e) => getCorrectionStructFirestoreData(e, true))
        .toList() ??
    [];
