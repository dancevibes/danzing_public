// ignore_for_file: unnecessary_getters_setters

import 'package:cloud_firestore/cloud_firestore.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class AnnotationStruct extends FFFirebaseStruct {
  AnnotationStruct({
    String? id,
    int? timestampMs,
    String? category,
    String? text,
    String? authorName,
    DateTime? createdAt,
    FirestoreUtilData firestoreUtilData = const FirestoreUtilData(),
  })  : _id = id,
        _timestampMs = timestampMs,
        _category = category,
        _text = text,
        _authorName = authorName,
        _createdAt = createdAt,
        super(firestoreUtilData);

  // "id" field.
  String? _id;
  String get id => _id ?? '';
  set id(String? val) => _id = val;

  bool hasId() => _id != null;

  // "timestampMs" field.
  int? _timestampMs;
  int get timestampMs => _timestampMs ?? 0;
  set timestampMs(int? val) => _timestampMs = val;

  void incrementTimestampMs(int amount) => timestampMs = timestampMs + amount;

  bool hasTimestampMs() => _timestampMs != null;

  // "category" field.
  String? _category;
  String get category => _category ?? '';
  set category(String? val) => _category = val;

  bool hasCategory() => _category != null;

  // "text" field.
  String? _text;
  String get text => _text ?? '';
  set text(String? val) => _text = val;

  bool hasText() => _text != null;

  // "authorName" field.
  String? _authorName;
  String get authorName => _authorName ?? '';
  set authorName(String? val) => _authorName = val;

  bool hasAuthorName() => _authorName != null;

  // "createdAt" field.
  DateTime? _createdAt;
  DateTime? get createdAt => _createdAt;
  set createdAt(DateTime? val) => _createdAt = val;

  bool hasCreatedAt() => _createdAt != null;

  static AnnotationStruct fromMap(Map<String, dynamic> data) =>
      AnnotationStruct(
        id: data['id'] as String?,
        timestampMs: castToType<int>(data['timestampMs']),
        category: data['category'] as String?,
        text: data['text'] as String?,
        authorName: data['authorName'] as String?,
        createdAt: data['createdAt'] as DateTime?,
      );

  static AnnotationStruct? maybeFromMap(dynamic data) => data is Map
      ? AnnotationStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'timestampMs': _timestampMs,
        'category': _category,
        'text': _text,
        'authorName': _authorName,
        'createdAt': _createdAt,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'id': serializeParam(
          _id,
          ParamType.String,
        ),
        'timestampMs': serializeParam(
          _timestampMs,
          ParamType.int,
        ),
        'category': serializeParam(
          _category,
          ParamType.String,
        ),
        'text': serializeParam(
          _text,
          ParamType.String,
        ),
        'authorName': serializeParam(
          _authorName,
          ParamType.String,
        ),
        'createdAt': serializeParam(
          _createdAt,
          ParamType.DateTime,
        ),
      }.withoutNulls;

  static AnnotationStruct fromSerializableMap(Map<String, dynamic> data) =>
      AnnotationStruct(
        id: deserializeParam(
          data['id'],
          ParamType.String,
          false,
        ),
        timestampMs: deserializeParam(
          data['timestampMs'],
          ParamType.int,
          false,
        ),
        category: deserializeParam(
          data['category'],
          ParamType.String,
          false,
        ),
        text: deserializeParam(
          data['text'],
          ParamType.String,
          false,
        ),
        authorName: deserializeParam(
          data['authorName'],
          ParamType.String,
          false,
        ),
        createdAt: deserializeParam(
          data['createdAt'],
          ParamType.DateTime,
          false,
        ),
      );

  @override
  String toString() => 'AnnotationStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is AnnotationStruct &&
        id == other.id &&
        timestampMs == other.timestampMs &&
        category == other.category &&
        text == other.text &&
        authorName == other.authorName &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode => const ListEquality()
      .hash([id, timestampMs, category, text, authorName, createdAt]);
}

AnnotationStruct createAnnotationStruct({
  String? id,
  int? timestampMs,
  String? category,
  String? text,
  String? authorName,
  DateTime? createdAt,
  Map<String, dynamic> fieldValues = const {},
  bool clearUnsetFields = true,
  bool create = false,
  bool delete = false,
}) =>
    AnnotationStruct(
      id: id,
      timestampMs: timestampMs,
      category: category,
      text: text,
      authorName: authorName,
      createdAt: createdAt,
      firestoreUtilData: FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
        delete: delete,
        fieldValues: fieldValues,
      ),
    );

AnnotationStruct? updateAnnotationStruct(
  AnnotationStruct? annotation, {
  bool clearUnsetFields = true,
  bool create = false,
}) =>
    annotation
      ?..firestoreUtilData = FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
      );

void addAnnotationStructData(
  Map<String, dynamic> firestoreData,
  AnnotationStruct? annotation,
  String fieldName, [
  bool forFieldValue = false,
]) {
  firestoreData.remove(fieldName);
  if (annotation == null) {
    return;
  }
  if (annotation.firestoreUtilData.delete) {
    firestoreData[fieldName] = FieldValue.delete();
    return;
  }
  final clearFields =
      !forFieldValue && annotation.firestoreUtilData.clearUnsetFields;
  if (clearFields) {
    firestoreData[fieldName] = <String, dynamic>{};
  }
  final annotationData = getAnnotationFirestoreData(annotation, forFieldValue);
  final nestedData = annotationData.map((k, v) => MapEntry('$fieldName.$k', v));

  final mergeFields = annotation.firestoreUtilData.create || clearFields;
  firestoreData
      .addAll(mergeFields ? mergeNestedFields(nestedData) : nestedData);
}

Map<String, dynamic> getAnnotationFirestoreData(
  AnnotationStruct? annotation, [
  bool forFieldValue = false,
]) {
  if (annotation == null) {
    return {};
  }
  final firestoreData = mapToFirestore(annotation.toMap());

  // Add any Firestore field values
  mapToFirestore(annotation.firestoreUtilData.fieldValues)
      .forEach((k, v) => firestoreData[k] = v);

  return forFieldValue ? mergeNestedFields(firestoreData) : firestoreData;
}

List<Map<String, dynamic>> getAnnotationListFirestoreData(
  List<AnnotationStruct>? annotations,
) =>
    annotations?.map((e) => getAnnotationFirestoreData(e, true)).toList() ?? [];
