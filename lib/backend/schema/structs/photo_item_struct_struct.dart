// ignore_for_file: unnecessary_getters_setters

import 'package:cloud_firestore/cloud_firestore.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class PhotoItemStructStruct extends FFFirebaseStruct {
  PhotoItemStructStruct({
    String? photoUrl,
    DateTime? uploadedAt,
    FirestoreUtilData firestoreUtilData = const FirestoreUtilData(),
  })  : _photoUrl = photoUrl,
        _uploadedAt = uploadedAt,
        super(firestoreUtilData);

  // "photoUrl" field.
  String? _photoUrl;
  String get photoUrl => _photoUrl ?? '';
  set photoUrl(String? val) => _photoUrl = val;

  bool hasPhotoUrl() => _photoUrl != null;

  // "uploadedAt" field.
  DateTime? _uploadedAt;
  DateTime? get uploadedAt => _uploadedAt;
  set uploadedAt(DateTime? val) => _uploadedAt = val;

  bool hasUploadedAt() => _uploadedAt != null;

  static PhotoItemStructStruct fromMap(Map<String, dynamic> data) =>
      PhotoItemStructStruct(
        photoUrl: data['photoUrl'] as String?,
        uploadedAt: data['uploadedAt'] as DateTime?,
      );

  static PhotoItemStructStruct? maybeFromMap(dynamic data) => data is Map
      ? PhotoItemStructStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'photoUrl': _photoUrl,
        'uploadedAt': _uploadedAt,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'photoUrl': serializeParam(
          _photoUrl,
          ParamType.String,
        ),
        'uploadedAt': serializeParam(
          _uploadedAt,
          ParamType.DateTime,
        ),
      }.withoutNulls;

  static PhotoItemStructStruct fromSerializableMap(Map<String, dynamic> data) =>
      PhotoItemStructStruct(
        photoUrl: deserializeParam(
          data['photoUrl'],
          ParamType.String,
          false,
        ),
        uploadedAt: deserializeParam(
          data['uploadedAt'],
          ParamType.DateTime,
          false,
        ),
      );

  @override
  String toString() => 'PhotoItemStructStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is PhotoItemStructStruct &&
        photoUrl == other.photoUrl &&
        uploadedAt == other.uploadedAt;
  }

  @override
  int get hashCode => const ListEquality().hash([photoUrl, uploadedAt]);
}

PhotoItemStructStruct createPhotoItemStructStruct({
  String? photoUrl,
  DateTime? uploadedAt,
  Map<String, dynamic> fieldValues = const {},
  bool clearUnsetFields = true,
  bool create = false,
  bool delete = false,
}) =>
    PhotoItemStructStruct(
      photoUrl: photoUrl,
      uploadedAt: uploadedAt,
      firestoreUtilData: FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
        delete: delete,
        fieldValues: fieldValues,
      ),
    );

PhotoItemStructStruct? updatePhotoItemStructStruct(
  PhotoItemStructStruct? photoItemStruct, {
  bool clearUnsetFields = true,
  bool create = false,
}) =>
    photoItemStruct
      ?..firestoreUtilData = FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
      );

void addPhotoItemStructStructData(
  Map<String, dynamic> firestoreData,
  PhotoItemStructStruct? photoItemStruct,
  String fieldName, [
  bool forFieldValue = false,
]) {
  firestoreData.remove(fieldName);
  if (photoItemStruct == null) {
    return;
  }
  if (photoItemStruct.firestoreUtilData.delete) {
    firestoreData[fieldName] = FieldValue.delete();
    return;
  }
  final clearFields =
      !forFieldValue && photoItemStruct.firestoreUtilData.clearUnsetFields;
  if (clearFields) {
    firestoreData[fieldName] = <String, dynamic>{};
  }
  final photoItemStructData =
      getPhotoItemStructFirestoreData(photoItemStruct, forFieldValue);
  final nestedData =
      photoItemStructData.map((k, v) => MapEntry('$fieldName.$k', v));

  final mergeFields = photoItemStruct.firestoreUtilData.create || clearFields;
  firestoreData
      .addAll(mergeFields ? mergeNestedFields(nestedData) : nestedData);
}

Map<String, dynamic> getPhotoItemStructFirestoreData(
  PhotoItemStructStruct? photoItemStruct, [
  bool forFieldValue = false,
]) {
  if (photoItemStruct == null) {
    return {};
  }
  final firestoreData = mapToFirestore(photoItemStruct.toMap());

  // Add any Firestore field values
  mapToFirestore(photoItemStruct.firestoreUtilData.fieldValues)
      .forEach((k, v) => firestoreData[k] = v);

  return forFieldValue ? mergeNestedFields(firestoreData) : firestoreData;
}

List<Map<String, dynamic>> getPhotoItemStructListFirestoreData(
  List<PhotoItemStructStruct>? photoItemStructs,
) =>
    photoItemStructs
        ?.map((e) => getPhotoItemStructFirestoreData(e, true))
        .toList() ??
    [];
