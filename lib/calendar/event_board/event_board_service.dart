import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

Future<void> deleteEventBoardContents(DocumentReference eventReference) async {
  final posts = await eventReference.collection('boardPosts').get();
  for (final post in posts.docs) {
    final replies = await post.reference.collection('replies').get();
    for (final reply in replies.docs) {
      await _deleteAttachments(reply.data()['attachments']);
      await reply.reference.delete();
    }
    await _deleteAttachments(post.data()['attachments']);
    await post.reference.delete();
  }
}

Future<void> _deleteAttachments(dynamic value) async {
  if (value is! List) return;
  for (final item in value.whereType<Map>()) {
    final path = item['path'];
    if (path is String && path.isNotEmpty) {
      await FirebaseStorage.instance.ref().child(path).delete();
    }
  }
}
