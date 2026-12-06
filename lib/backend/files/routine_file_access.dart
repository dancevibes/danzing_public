import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rxdart/rxdart.dart';

import '/backend/schema/files_record.dart';

Stream<List<FilesRecord>> queryRoutineFiles(
  DocumentReference routineRef,
  DocumentReference userRef, {
  required String? subFolder,
}) {
  final base = FilesRecord.collection
      .where('routineRef', isEqualTo: routineRef)
      .where('subFolder', isEqualTo: subFolder);
  final routineSharedQuery = base.where(
    'shareWithRoutineMembers',
    isEqualTo: true,
  );
  final explicitlySharedQuery = base.where(
    'sharedWith',
    arrayContains: userRef,
  );
  final uploadedByQuery = base.where('uploadedBy', isEqualTo: userRef);

  return Rx.combineLatest3(
    routineSharedQuery.snapshots(),
    explicitlySharedQuery.snapshots(),
    uploadedByQuery.snapshots(),
    (routineShared, explicitlyShared, uploadedBy) {
      final files = <String, FilesRecord>{};
      for (final snapshot in [routineShared, explicitlyShared, uploadedBy]) {
        for (final document in snapshot.docs) {
          files[document.reference.path] = FilesRecord.fromSnapshot(document);
        }
      }
      return files.values.toList();
    },
  );
}

Map<String, dynamic> shareRoutineFileWithMembers(
  Map<String, dynamic> fileData,
) => {...fileData, 'shareWithRoutineMembers': true};
