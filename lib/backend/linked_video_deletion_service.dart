import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '/backend/schema/correction_item_record.dart';
import '/backend/schema/feedback_session_record.dart';

class LinkedVideoDeletionService {
  static Future<void> deleteVideoOnly(DocumentReference fileRef) async {
    await _markFileDeletionActor(fileRef);
    final sessions = await FeedbackSessionRecord.collection
        .where('videoRef', isEqualTo: fileRef)
        .get();
    final batch = FirebaseFirestore.instance.batch();
    for (final session in sessions.docs) {
      batch.update(session.reference, {'videoRef': FieldValue.delete()});
    }
    batch.delete(fileRef);
    _ensureBatchSize(sessions.docs.length + 1);
    await batch.commit();
  }

  static Future<void> deleteVideoAndSessions(DocumentReference fileRef) async {
    await _markFileDeletionActor(fileRef);
    final sessions = await FeedbackSessionRecord.collection
        .where('videoRef', isEqualTo: fileRef)
        .get();
    final items = await _itemsForSessions(
      sessions.docs.map((session) => session.reference),
    );
    _ensureBatchSize(sessions.docs.length + items.length + 1);

    final batch = FirebaseFirestore.instance.batch();
    for (final item in items) {
      batch.delete(item);
    }
    for (final session in sessions.docs) {
      batch.delete(session.reference);
    }
    batch.delete(fileRef);
    await batch.commit();
  }

  static Future<void> deleteSessionOnly(DocumentReference sessionRef) async {
    final items = await _itemsForSessions([sessionRef]);
    _ensureBatchSize(items.length + 1);

    final batch = FirebaseFirestore.instance.batch();
    for (final item in items) {
      batch.delete(item);
    }
    batch.delete(sessionRef);
    await batch.commit();
  }

  static Future<void> deleteSessionAndVideo(
    DocumentReference sessionRef,
    DocumentReference fileRef,
  ) async {
    await _markFileDeletionActor(fileRef);
    final linkedSessions = await FeedbackSessionRecord.collection
        .where('videoRef', isEqualTo: fileRef)
        .get();
    final siblingSessions = linkedSessions.docs
        .where((session) => session.reference.path != sessionRef.path)
        .toList();
    final items = await _itemsForSessions([sessionRef]);
    _ensureBatchSize(items.length + siblingSessions.length + 2);

    final batch = FirebaseFirestore.instance.batch();
    for (final item in items) {
      batch.delete(item);
    }
    for (final sibling in siblingSessions) {
      batch.update(sibling.reference, {'videoRef': FieldValue.delete()});
    }
    batch.delete(sessionRef);
    batch.delete(fileRef);
    await batch.commit();
  }

  static Future<List<DocumentReference>> _itemsForSessions(
    Iterable<DocumentReference> sessionRefs,
  ) async {
    final items = <DocumentReference>[];
    for (final sessionRef in sessionRefs) {
      final snapshot = await CorrectionItemRecord.collection
          .where('sessionRef', isEqualTo: sessionRef)
          .get();
      items.addAll(snapshot.docs.map((item) => item.reference));
    }
    return items;
  }

  static void _ensureBatchSize(int operationCount) {
    if (operationCount > 500) {
      throw StateError(
        'This linked deletion affects more than 500 records and cannot be '
        'completed safely in one Firestore batch.',
      );
    }
  }

  static Future<void> _markFileDeletionActor(DocumentReference fileRef) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await fileRef.update({
      'deletedBy': FirebaseFirestore.instance.doc('users/$uid'),
    });
  }
}
