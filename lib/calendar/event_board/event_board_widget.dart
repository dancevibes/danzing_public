import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:mime_type/mime_type.dart';
import 'package:url_launcher/url_launcher.dart';

import '/auth/firebase_auth/auth_util.dart';
import '/backend/firebase_storage/storage.dart';
import '/backend/push_notifications/push_notifications_util.dart';
import '/backend/schema/timeline_events_record.dart';

import 'event_board_permissions.dart';

const _announcementType = 'announcement';
const _questionType = 'question';
const _maxAttachments = 5;
const _maxAttachmentBytes = 20 * 1024 * 1024;

class EventBoardWidget extends StatefulWidget {
  const EventBoardWidget({super.key, required this.event});

  final TimelineEventsRecord event;

  @override
  State<EventBoardWidget> createState() => _EventBoardWidgetState();
}

class _EventBoardWidgetState extends State<EventBoardWidget> {
  bool _composing = false;
  final Set<String> _workingPosts = {};

  CollectionReference<Map<String, dynamic>> get _posts =>
      widget.event.reference.collection('boardPosts');

  bool get _canAnnounce => canManageEventAnnouncementForRole(
        isAdmin: currentUserDocument?.isAdmin == true,
        isIndependent: currentUserDocument?.isIndependent == true,
        userRole: currentUserDocument?.userRole ?? '',
      );
  bool get _canManage => canManageEventBoardForRole(
        isAdmin: currentUserDocument?.isAdmin == true,
        isIndependent: currentUserDocument?.isIndependent == true,
        userRole: currentUserDocument?.userRole ?? '',
      );

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _compose({
    String? postId,
    String? replyId,
    Map<String, dynamic>? editingPost,
    String? replyToPostId,
  }) async {
    final isReply = replyToPostId != null;
    final existingAttachments = _attachmentList(editingPost?['attachments']);
    final availableTypes = _canAnnounce
        ? const [_announcementType, _questionType]
        : const [_questionType];
    final draft = await showModalBottomSheet<_BoardPostDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: _BoardPostComposer(
          availableTypes: availableTypes,
          initialType: editingPost?['type'] as String? ?? _questionType,
          initialContent: editingPost?['content'] as String? ?? '',
          existingAttachments: existingAttachments,
          isReply: isReply,
          isEditing: editingPost != null,
        ),
      ),
    );
    if (draft == null || !mounted) return;

    final user = currentUserReference;
    final userRecord = currentUserDocument;
    if (user == null || userRecord == null) {
      _showMessage('Your account is not ready to post on this event board.');
      return;
    }

    setState(() => _composing = true);
    try {
      if (editingPost != null && (postId != null || replyId != null)) {
        final reference = replyId == null
            ? _posts.doc(postId)
            : _posts.doc(replyToPostId).collection('replies').doc(replyId);
        final newAttachments = await _uploadAttachments(
          reference.id,
          draft.files,
        );
        await reference.update({
          'content': draft.content,
          'attachments': [...existingAttachments, ...newAttachments],
          'editedAt': FieldValue.serverTimestamp(),
          'editedByRef': user,
        });
      } else {
        final isAnnouncement = !isReply && draft.type == _announcementType;
        if (isAnnouncement && !_canAnnounce) {
          throw StateError('Your role cannot create announcements.');
        }

        final reference = isReply
            ? _posts.doc(replyToPostId).collection('replies').doc()
            : _posts.doc();
        final newAttachments = await _uploadAttachments(
          reference.id,
          draft.files,
        );
        final postData = <String, dynamic>{
          'content': draft.content,
          'authorRef': user,
          'authorName': userRecord.displayName.isEmpty
              ? 'Member'
              : userRecord.displayName,
          'authorRole': eventBoardRoleLabelForRole(
            isAdmin: userRecord.isAdmin,
            isIndependent: userRecord.isIndependent,
            userRole: userRecord.userRole,
          ),
          'createdAt': FieldValue.serverTimestamp(),
          'attachments': newAttachments,
        };
        if (isReply) {
          await reference.set(postData);
        } else {
          await reference.set({
            ...postData,
            'type': draft.type,
            'isPinned': false,
          });
          _notifyAttendees(draft.type);
        }
      }
    } on FirebaseException catch (error) {
      _showMessage(
          'Could not save your board post: ${error.message ?? error.code}');
    } on PlatformException catch (error) {
      _showMessage(
          'Could not access the selected attachment: ${error.message}');
    } on StateError catch (error) {
      _showMessage(error.message);
    } finally {
      if (mounted) setState(() => _composing = false);
    }
  }

  Future<List<Map<String, dynamic>>> _uploadAttachments(
    String postId,
    List<PlatformFile> files,
  ) async {
    final user = currentUserReference;
    if (user == null) throw StateError('Sign in to add attachments.');
    final owner = widget.event.parentReference;
    final result = <Map<String, dynamic>>[];
    for (final file in files) {
      final bytes = file.bytes;
      if (bytes == null) {
        throw StateError(
            '${file.name} could not be read. Please select it again.');
      }
      if (bytes.length > _maxAttachmentBytes) {
        throw StateError('${file.name} is larger than the 20 MB limit.');
      }
      final safeName = file.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
      final attachmentId =
          FirebaseFirestore.instance.collection('_boardAttachmentIds').doc().id;
      final path = 'eventBoards/${owner.id}/${widget.event.reference.id}/'
          '${user.id}/$postId/$attachmentId-$safeName';
      final url = await uploadData(path, bytes);
      if (url == null) {
        throw StateError('${file.name} could not be uploaded.');
      }
      result.add({
        'name': file.name,
        'url': url,
        'path': path,
        'contentType': mime(file.name) ?? file.extension?.toLowerCase() ?? '',
        'size': bytes.length,
      });
    }
    return result;
  }

  void _notifyAttendees(String type) {
    final recipients = widget.event.attendeeRefs
        .where((reference) => reference != currentUserReference)
        .toSet()
        .toList();
    if (recipients.isEmpty) return;
    final isAnnouncement = type == _announcementType;
    triggerPushNotification(
      notificationTitle:
          '${isAnnouncement ? 'Announcement' : 'Question'}: ${widget.event.title}',
      notificationText: isAnnouncement
          ? 'A new announcement was posted on the event board.'
          : 'A new question was posted on the event board.',
      notificationSound: 'default',
      userRefs: recipients,
      initialPageName: 'EventDetails',
      parameterData: {'eventR': widget.event},
    );
  }

  Future<void> _togglePin(
    QueryDocumentSnapshot<Map<String, dynamic>> post,
  ) async {
    if (!_canManage) return;
    try {
      await post.reference.update({
        'isPinned': !(post.data()['isPinned'] == true),
        'updatedAt': FieldValue.serverTimestamp(),
        'updatedByRef': currentUserReference,
      });
    } on FirebaseException catch (error) {
      _showMessage(
          'Could not update this post: ${error.message ?? error.code}');
    }
  }

  Future<void> _deletePost(
    QueryDocumentSnapshot<Map<String, dynamic>> post,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this post?'),
        content: const Text(
          'This will also delete its replies and attached files.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _workingPosts.add(post.id));
    try {
      final replies = await post.reference.collection('replies').get();
      for (final reply in replies.docs) {
        await _deleteAttachmentFiles(reply.data()['attachments']);
        await reply.reference.delete();
      }
      await _deleteAttachmentFiles(post.data()['attachments']);
      await post.reference.delete();
    } on FirebaseException catch (error) {
      _showMessage(
          'Could not delete this post: ${error.message ?? error.code}');
    } finally {
      if (mounted) {
        setState(() => _workingPosts.remove(post.id));
      }
    }
  }

  Future<void> _deleteAttachmentFiles(dynamic value) async {
    for (final attachment in _attachmentList(value)) {
      final path = attachment['path'] as String?;
      if (path == null || path.isEmpty) continue;
      await FirebaseStorage.instance.ref().child(path).delete();
    }
  }

  Widget _buildPost(QueryDocumentSnapshot<Map<String, dynamic>> post) {
    final data = post.data();
    final author = data['authorRef'] as DocumentReference?;
    final canEdit = _canManage || author == currentUserReference;
    final isPinned = data['isPinned'] == true;
    final type = data['type'] as String? ?? _questionType;
    final isWorking = _workingPosts.contains(post.id);
    final color = type == _announcementType
        ? const Color(0xFF51477D)
        : const Color(0xFF536F8D);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              isPinned ? color.withValues(alpha: .45) : const Color(0xFFE8E6ED),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x09000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 19,
                  backgroundColor: color.withValues(alpha: .12),
                  child: Text(
                    _initial(data['authorName'] as String?),
                    style: TextStyle(color: color, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['authorName'] as String? ?? 'Member',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF302D37),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${_roleLabel(data['authorRole'] as String?)} · '
                        '${_dateLabel(data['createdAt'])}'
                        '${data['editedAt'] == null ? '' : ' · edited'}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF777381),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isPinned)
                  Padding(
                    padding: const EdgeInsets.only(top: 2, right: 3),
                    child: Icon(Icons.push_pin, size: 17, color: color),
                  ),
                if (canEdit || _canManage)
                  PopupMenuButton<String>(
                    tooltip: 'Post actions',
                    onSelected: (value) {
                      if (value == 'edit') {
                        _compose(
                          postId: post.id,
                          editingPost: data,
                        );
                      } else if (value == 'pin') {
                        _togglePin(post);
                      } else if (value == 'delete') {
                        _deletePost(post);
                      }
                    },
                    itemBuilder: (context) => [
                      if (canEdit)
                        const PopupMenuItem(
                          value: 'edit',
                          child: Text('Edit post'),
                        ),
                      if (_canManage)
                        PopupMenuItem(
                          value: 'pin',
                          child: Text(isPinned ? 'Unpin post' : 'Pin post'),
                        ),
                      if (canEdit || _canManage)
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete post'),
                        ),
                    ],
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.more_horiz, color: Color(0xFF777381)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                type == _announcementType ? 'ANNOUNCEMENT' : 'QUESTION',
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .7,
                ),
              ),
            ),
            const SizedBox(height: 10),
            SelectableText(
              data['content'] as String? ?? '',
              style: const TextStyle(
                color: Color(0xFF393642),
                fontSize: 14,
                height: 1.45,
              ),
            ),
            _buildAttachments(data['attachments']),
            if (isWorking)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: LinearProgressIndicator(minHeight: 2),
              ),
            const Divider(height: 24),
            Row(
              children: [
                const Icon(Icons.chat_bubble_outline,
                    size: 17, color: Color(0xFF777381)),
                const SizedBox(width: 6),
                const Text(
                  'Replies',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF777381),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _composing || isWorking
                      ? null
                      : () => _compose(replyToPostId: post.id),
                  icon: const Icon(Icons.reply, size: 17),
                  label: const Text('Reply'),
                ),
              ],
            ),
            _buildReplies(post.reference),
          ],
        ),
      ),
    );
  }

  Widget _buildReplies(DocumentReference<Map<String, dynamic>> postReference) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream:
          postReference.collection('replies').orderBy('createdAt').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Replies could not be loaded.',
              style: TextStyle(color: Color(0xFF9B3740), fontSize: 12),
            ),
          );
        }
        final replies = snapshot.data?.docs ?? const [];
        if (replies.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Column(
            children: replies.map(_buildReply).toList(),
          ),
        );
      },
    );
  }

  Widget _buildReply(QueryDocumentSnapshot<Map<String, dynamic>> reply) {
    final data = reply.data();
    final author = data['authorRef'] as DocumentReference?;
    final canEdit = _canManage || author == currentUserReference;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 9),
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F6F8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${data['authorName'] as String? ?? 'Member'}  ·  '
                  '${_roleLabel(data['authorRole'] as String?)}  ·  '
                  '${_dateLabel(data['createdAt'])}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF777381),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (canEdit)
                PopupMenuButton<String>(
                  tooltip: 'Reply actions',
                  onSelected: (value) {
                    if (value == 'edit') {
                      _compose(
                        replyToPostId: reply.reference.parent.parent?.id,
                        replyId: reply.id,
                        editingPost: data,
                      );
                    } else if (value == 'delete') {
                      _deleteReply(reply);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit reply')),
                    PopupMenuItem(value: 'delete', child: Text('Delete reply')),
                  ],
                ),
            ],
          ),
          Text(
            data['content'] as String? ?? '',
            style: const TextStyle(
              color: Color(0xFF393642),
              fontSize: 13,
              height: 1.4,
            ),
          ),
          _buildAttachments(data['attachments']),
        ],
      ),
    );
  }

  Future<void> _deleteReply(
    QueryDocumentSnapshot<Map<String, dynamic>> reply,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this reply?'),
        content: const Text('This also deletes its attached files.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _deleteAttachmentFiles(reply.data()['attachments']);
      await reply.reference.delete();
    } on FirebaseException catch (error) {
      _showMessage(
          'Could not delete this reply: ${error.message ?? error.code}');
    }
  }

  Widget _buildAttachments(dynamic value) {
    final attachments = _attachmentList(value);
    if (attachments.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: attachments.map((attachment) {
          final name = attachment['name'] as String? ?? 'Attachment';
          final url = attachment['url'] as String? ?? '';
          final contentType = attachment['contentType'] as String? ?? '';
          final isImage = contentType.startsWith('image/') ||
              const {'jpg', 'jpeg', 'png', 'gif', 'webp'}
                  .contains(contentType.toLowerCase());
          return InkWell(
            onTap: url.isEmpty
                ? null
                : () => launchUrl(Uri.parse(url),
                    mode: LaunchMode.externalApplication),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 250),
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F6F8),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE8E6ED)),
              ),
              child: isImage && url.isNotEmpty
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(7),
                          child: Image.network(
                            url,
                            width: 220,
                            height: 150,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const SizedBox(
                              width: 220,
                              height: 100,
                              child: Center(
                                child: Icon(Icons.broken_image_outlined),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        SizedBox(
                          width: 220,
                          child: Text(name,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.attach_file, size: 17),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.event.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF302D37),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Event Board · announcements, questions, and answers.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF777381),
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: _composing ? null : () => _compose(),
                icon: const Icon(Icons.add, size: 18),
                label: Text(_canAnnounce ? 'New post' : 'Ask a question'),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _posts.orderBy('createdAt').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'The event board could not be loaded. Please try again.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final posts = [...snapshot.data!.docs];
              posts.sort((first, second) {
                final pinOrder = (second.data()['isPinned'] == true ? 1 : 0)
                    .compareTo(first.data()['isPinned'] == true ? 1 : 0);
                if (pinOrder != 0) return pinOrder;
                return _dateTime(second.data()['createdAt'])?.compareTo(
                        _dateTime(first.data()['createdAt']) ??
                            DateTime.fromMillisecondsSinceEpoch(0)) ??
                    0;
              });
              if (posts.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.forum_outlined,
                            size: 38, color: Color(0xFFAAA6B3)),
                        SizedBox(height: 12),
                        Text(
                          'Start the conversation',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF393642),
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Share an announcement or ask a question about this event.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF777381),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: posts.length,
                itemBuilder: (context, index) => _buildPost(posts[index]),
              );
            },
          ),
        ),
      ],
    );
  }

  String _initial(String? name) {
    final value = name?.trim() ?? '';
    return value.isEmpty ? '?' : value.substring(0, 1).toUpperCase();
  }

  String _roleLabel(String? role) {
    final value = role?.trim() ?? '';
    if (value.isEmpty) return 'Member';
    return value[0].toUpperCase() + value.substring(1);
  }

  String _dateLabel(dynamic value) {
    final date = _dateTime(value);
    return date == null
        ? 'Just now'
        : DateFormat('MMM d, yyyy, h:mm a').format(date);
  }
}

DateTime? _dateTime(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return null;
}

List<Map<String, dynamic>> _attachmentList(dynamic value) {
  if (value is! List) return [];
  return value
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList();
}

class _BoardPostDraft {
  const _BoardPostDraft({
    required this.type,
    required this.content,
    required this.files,
  });

  final String type;
  final String content;
  final List<PlatformFile> files;
}

class _BoardPostComposer extends StatefulWidget {
  const _BoardPostComposer({
    required this.availableTypes,
    required this.initialType,
    required this.initialContent,
    required this.existingAttachments,
    required this.isReply,
    required this.isEditing,
  });

  final List<String> availableTypes;
  final String initialType;
  final String initialContent;
  final List<Map<String, dynamic>> existingAttachments;
  final bool isReply;
  final bool isEditing;

  @override
  State<_BoardPostComposer> createState() => _BoardPostComposerState();
}

class _BoardPostComposerState extends State<_BoardPostComposer> {
  late final TextEditingController _contentController;
  late String _type;
  final List<PlatformFile> _files = [];
  bool _pickingFiles = false;

  @override
  void initState() {
    super.initState();
    _contentController = TextEditingController(text: widget.initialContent);
    _type = widget.availableTypes.contains(widget.initialType)
        ? widget.initialType
        : widget.availableTypes.first;
  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickAttachments() async {
    setState(() => _pickingFiles = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        withData: true,
      );
      if (result == null || !mounted) return;
      final maximumAvailable =
          _maxAttachments - widget.existingAttachments.length - _files.length;
      if (result.files.length > maximumAvailable) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('You can attach up to 5 files per post.')),
        );
        return;
      }
      final oversized =
          result.files.where((file) => file.size > _maxAttachmentBytes);
      if (oversized.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Each attachment must be 20 MB or smaller.')),
        );
        return;
      }
      setState(() => _files.addAll(result.files));
    } on PlatformException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not select files: ${error.message}')),
        );
      }
    } finally {
      if (mounted) setState(() => _pickingFiles = false);
    }
  }

  void _save() {
    final content = _contentController.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Write a message before posting.')),
      );
      return;
    }
    Navigator.of(context).pop(
      _BoardPostDraft(type: _type, content: content, files: List.of(_files)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isQuestion = _type == _questionType;
    final heading = widget.isReply
        ? 'Reply to post'
        : widget.isEditing
            ? 'Edit ${isQuestion ? 'question' : 'announcement'}'
            : 'Create a board post';
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .9,
        ),
        child: Material(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  heading,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF302D37),
                  ),
                ),
                if (!widget.isReply && !widget.isEditing) ...[
                  const SizedBox(height: 15),
                  Wrap(
                    spacing: 8,
                    children: widget.availableTypes.map((type) {
                      final selected = _type == type;
                      final announcement = type == _announcementType;
                      final color = announcement
                          ? const Color(0xFF51477D)
                          : const Color(0xFF536F8D);
                      return ChoiceChip(
                        selected: selected,
                        label: Text(
                          announcement ? 'Announcement' : 'Question',
                        ),
                        avatar: Icon(
                          announcement
                              ? Icons.campaign_outlined
                              : Icons.help_outline,
                          size: 17,
                        ),
                        selectedColor: color.withValues(alpha: .15),
                        onSelected: (_) => setState(() => _type = type),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 14),
                TextField(
                  controller: _contentController,
                  autofocus: true,
                  minLines: 4,
                  maxLines: 8,
                  maxLength: 5000,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: isQuestion
                        ? 'What would you like the team to know?'
                        : 'Share official event information...',
                    alignLabelWithHint: true,
                    filled: true,
                    fillColor: const Color(0xFFF7F6F8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                if (widget.existingAttachments.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${widget.existingAttachments.length} existing attachment(s) will be kept.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF777381),
                    ),
                  ),
                ],
                for (final file in _files)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.attach_file, size: 19),
                    title: Text(file.name,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: IconButton(
                      tooltip: 'Remove attachment',
                      onPressed: () => setState(() => _files.remove(file)),
                      icon: const Icon(Icons.close, size: 18),
                    ),
                  ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _pickingFiles ||
                          widget.existingAttachments.length + _files.length >=
                              _maxAttachments
                      ? null
                      : _pickAttachments,
                  icon: _pickingFiles
                      ? const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.attach_file, size: 18),
                  label: const Text('Add images or files'),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: _save,
                  child: Text(widget.isReply
                      ? 'Post reply'
                      : widget.isEditing
                          ? 'Save changes'
                          : 'Post'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
