import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class FilesRecord extends FirestoreRecord {
  FilesRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "fileName" field.
  String? _fileName;
  String get fileName => _fileName ?? '';
  bool hasFileName() => _fileName != null;

  // "filePath" field.
  String? _filePath;
  String get filePath => _filePath ?? '';
  bool hasFilePath() => _filePath != null;

  // "fileType" field.
  String? _fileType;
  String get fileType => _fileType ?? '';
  bool hasFileType() => _fileType != null;

  // "subFolder" field.
  String? _subFolder;
  String get subFolder => _subFolder ?? '';
  bool hasSubFolder() => _subFolder != null;

  // "routineRef" field.
  DocumentReference? _routineRef;
  DocumentReference? get routineRef => _routineRef;
  bool hasRoutineRef() => _routineRef != null;

  // "uploadedBy" field.
  DocumentReference? _uploadedBy;
  DocumentReference? get uploadedBy => _uploadedBy;
  bool hasUploadedBy() => _uploadedBy != null;

  // "createdAt" field.
  DateTime? _createdAt;
  DateTime? get createdAt => _createdAt;
  bool hasCreatedAt() => _createdAt != null;

  // "videoUrl" field.
  String? _videoUrl;
  String get videoUrl => _videoUrl ?? '';
  bool hasVideoUrl() => _videoUrl != null;

  // "audioUrl" field.
  String? _audioUrl;
  String get audioUrl => _audioUrl ?? '';
  bool hasAudioUrl() => _audioUrl != null;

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

  // "display_name" field.
  String? _displayName;
  String get displayName => _displayName ?? '';
  bool hasDisplayName() => _displayName != null;

  // "isRecording" field.
  bool? _isRecording;
  bool get isRecording => _isRecording ?? false;
  bool hasIsRecording() => _isRecording != null;

  // "sharedWith" field.
  List<DocumentReference>? _sharedWith;
  List<DocumentReference> get sharedWith => _sharedWith ?? const [];
  bool hasSharedWith() => _sharedWith != null;

  // "vidClassify" field.
  String? _vidClassify;
  String get vidClassify => _vidClassify ?? '';
  bool hasVidClassify() => _vidClassify != null;

  void _initializeFields() {
    _fileName = snapshotData['fileName'] as String?;
    _filePath = snapshotData['filePath'] as String?;
    _fileType = snapshotData['fileType'] as String?;
    _subFolder = snapshotData['subFolder'] as String?;
    _routineRef = snapshotData['routineRef'] as DocumentReference?;
    _uploadedBy = snapshotData['uploadedBy'] as DocumentReference?;
    _createdAt = snapshotData['createdAt'] as DateTime?;
    _videoUrl = snapshotData['videoUrl'] as String?;
    _audioUrl = snapshotData['audioUrl'] as String?;
    _musicAudio = snapshotData['musicAudio'] as String?;
    _musicName = snapshotData['musicName'] as String?;
    _musicPath = snapshotData['musicPath'] as String?;
    _displayName = snapshotData['display_name'] as String?;
    _isRecording = snapshotData['isRecording'] as bool?;
    _sharedWith = getDataList(snapshotData['sharedWith']);
    _vidClassify = snapshotData['vidClassify'] as String?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('files');

  static Stream<FilesRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => FilesRecord.fromSnapshot(s));

  static Future<FilesRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => FilesRecord.fromSnapshot(s));

  static FilesRecord fromSnapshot(DocumentSnapshot snapshot) => FilesRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static FilesRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      FilesRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'FilesRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is FilesRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createFilesRecordData({
  String? fileName,
  String? filePath,
  String? fileType,
  String? subFolder,
  DocumentReference? routineRef,
  DocumentReference? uploadedBy,
  DateTime? createdAt,
  String? videoUrl,
  String? audioUrl,
  String? musicAudio,
  String? musicName,
  String? musicPath,
  String? displayName,
  bool? isRecording,
  List<DocumentReference>? sharedWith,
  String? vidClassify,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'fileName': fileName,
      'filePath': filePath,
      'fileType': fileType,
      'subFolder': subFolder,
      'routineRef': routineRef,
      'uploadedBy': uploadedBy,
      'createdAt': createdAt,
      'videoUrl': videoUrl,
      'audioUrl': audioUrl,
      'musicAudio': musicAudio,
      'musicName': musicName,
      'musicPath': musicPath,
      'display_name': displayName,
      'isRecording': isRecording,
      'sharedWith': sharedWith,
      'vidClassify': vidClassify,
    }.withoutNulls,
  );

  return firestoreData;
}

class FilesRecordDocumentEquality implements Equality<FilesRecord> {
  const FilesRecordDocumentEquality();

  @override
  bool equals(FilesRecord? e1, FilesRecord? e2) {
    const listEquality = ListEquality();
    return e1?.fileName == e2?.fileName &&
        e1?.filePath == e2?.filePath &&
        e1?.fileType == e2?.fileType &&
        e1?.subFolder == e2?.subFolder &&
        e1?.routineRef == e2?.routineRef &&
        e1?.uploadedBy == e2?.uploadedBy &&
        e1?.createdAt == e2?.createdAt &&
        e1?.videoUrl == e2?.videoUrl &&
        e1?.audioUrl == e2?.audioUrl &&
        e1?.musicAudio == e2?.musicAudio &&
        e1?.musicName == e2?.musicName &&
        e1?.musicPath == e2?.musicPath &&
        e1?.displayName == e2?.displayName &&
        e1?.isRecording == e2?.isRecording &&
        listEquality.equals(e1?.sharedWith, e2?.sharedWith) &&
        e1?.vidClassify == e2?.vidClassify;
  }

  @override
  int hash(FilesRecord? e) => const ListEquality().hash([
        e?.fileName,
        e?.filePath,
        e?.fileType,
        e?.subFolder,
        e?.routineRef,
        e?.uploadedBy,
        e?.createdAt,
        e?.videoUrl,
        e?.audioUrl,
        e?.musicAudio,
        e?.musicName,
        e?.musicPath,
        e?.displayName,
        e?.isRecording,
        e?.sharedWith,
        e?.vidClassify
      ]);

  @override
  bool isValidKey(Object? o) => o is FilesRecord;
}
