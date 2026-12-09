import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '/auth/firebase_auth/auth_util.dart';
import '/backend/schema/correction_item_record.dart';
import '/backend/schema/feedback_session_record.dart';
import '/backend/schema/routines_record.dart';
import '/components/media_download_button.dart';
import '/flutter_flow/audio_features.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';

class DanzingVideoPlayer extends StatefulWidget {
  const DanzingVideoPlayer({
    super.key,
    required this.videoUrl,
    required this.fileRef,
    required this.routineRef,
    required this.title,
    this.audioUrl,
    this.tags = const [],
  });

  final String videoUrl;
  final DocumentReference? fileRef;
  final DocumentReference? routineRef;
  final String title;
  final String? audioUrl;
  final List<String> tags;

  @override
  State<DanzingVideoPlayer> createState() => _DanzingVideoPlayerState();
}

class _DanzingVideoPlayerState extends State<DanzingVideoPlayer>
    with RouteAware {
  static const _surface = Color(0xFF080D20);
  static const _panel = Color(0xFF101831);
  static const _line = Color(0xFF222E55);
  static const _purple = Color(0xFF843CFF);
  static const _blue = Color(0xFF259BFF);

  VideoPlayerController? _controller;
  String? _playerError;
  double? _dragPosition;
  double _playbackSpeed = 1;
  bool _showPanel = false;
  bool _showNotes = false;
  bool _commentMode = false;
  bool _isFullScreen = false;
  bool _subscribedRoute = false;
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  @override
  void didUpdateWidget(covariant DanzingVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl) {
      _controller?.removeListener(_onVideoChanged);
      _controller?.dispose();
      _controller = null;
      _playerError = null;
      _initializeVideo();
    }
  }

  @override
  void dispose() {
    if (_subscribedRoute) routeObserver.unsubscribe(this);
    _controller?.removeListener(_onVideoChanged);
    _controller?.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (!_subscribedRoute && route is PageRoute) {
      routeObserver.subscribe(this, route);
      _subscribedRoute = true;
    }
  }

  @override
  void didPushNext() {
    if (!_isFullScreen) _controller?.pause();
  }

  Future<void> _initializeVideo() async {
    if (widget.videoUrl.isEmpty) {
      setState(() => _playerError = 'No video URL is available.');
      return;
    }

    final controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.videoUrl),
    );
    _controller = controller;
    try {
      await controller.initialize();
      await controller.setLooping(true);
      if (!audioFeaturesEnabled) {
        await controller.setVolume(0);
      }
      controller.addListener(_onVideoChanged);
      if (mounted) setState(() {});
    } catch (error) {
      if (mounted) {
        setState(() => _playerError = 'Unable to load this video: $error');
      }
    }
  }

  void _onVideoChanged() {
    if (mounted) setState(() {});
  }

  Duration get _position => Duration(
    milliseconds:
        (_dragPosition ??
                _controller?.value.position.inMilliseconds.toDouble() ??
                0)
            .round(),
  );

  Duration get _duration => _controller?.value.duration ?? Duration.zero;

  String _formatDuration(Duration value) {
    final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _seekTo(int milliseconds) async {
    final duration = _duration.inMilliseconds;
    await _controller?.seekTo(
      Duration(milliseconds: milliseconds.clamp(0, duration).toInt()),
    );
  }

  Future<void> _openCorrections() async {
    final wide = MediaQuery.sizeOf(context).width >= 850;
    if (wide) {
      setState(() {
        _showPanel = true;
        _showNotes = false;
        _commentMode = false;
      });
      return;
    }
    setState(() {
      _showNotes = false;
      _commentMode = false;
    });
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _surface,
      builder: (context) => _buildCorrectionsPanel(closeable: true),
    );
  }

  Future<void> _openComments() async {
    setState(() {
      _showNotes = true;
      _commentMode = true;
    });
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _surface,
      builder: (context) => _buildCorrectionsPanel(closeable: true),
    );
  }

  Future<void> _shareVideo() async {
    await Clipboard.setData(ClipboardData(text: widget.videoUrl));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Video link copied to clipboard.')),
    );
  }

  Future<void> _openFullScreen() async {
    final navigator = Navigator.of(context);
    setState(() => _isFullScreen = true);
    try {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      await navigator.push<void>(
        MaterialPageRoute<void>(
          builder: (fullscreenContext) => Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        onPressed: () => Navigator.pop(fullscreenContext),
                        icon: const Icon(
                          Icons.fullscreen_exit_rounded,
                          color: Colors.white,
                        ),
                        tooltip: 'Exit full screen',
                      ),
                    ),
                    Expanded(child: _videoArea()),
                    const SizedBox(height: 12),
                    _playerControls(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    } finally {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
      if (mounted) setState(() => _isFullScreen = false);
    }
  }

  Future<void> _saveNote({String noteType = 'note'}) async {
    final text = _noteController.text.trim();
    final controller = _controller;
    if (text.isEmpty || controller == null || !controller.value.isInitialized) {
      return;
    }
    try {
      final sessions = widget.fileRef == null
          ? <FeedbackSessionRecord>[]
          : (await FeedbackSessionRecord.collection
                    .where('videoRef', isEqualTo: widget.fileRef)
                    .limit(1)
                    .get())
                .docs
                .map(FeedbackSessionRecord.fromSnapshot)
                .toList();
      DocumentReference sessionRef;
      if (sessions.isEmpty) {
        sessionRef = FeedbackSessionRecord.collection.doc();
        await sessionRef.set(
          createFeedbackSessionRecordData(
            routineRef: widget.routineRef,
            videoRef: widget.fileRef,
            sessionDate: getCurrentTimestamp,
            createdBy: currentUserReference,
            correctionCount: 1,
            doneCount: 0,
            totalCount: 1,
            displayName: currentUserDisplayName,
          ),
        );
      } else {
        sessionRef = sessions.first.reference;
        await sessionRef.update({
          'correctionCount': FieldValue.increment(1),
          'totalCount': FieldValue.increment(1),
        });
      }

      final timestamp = controller.value.position.inMilliseconds;
      await CorrectionItemRecord.collection.add({
        ...createCorrectionItemRecordData(
          sessionRef: sessionRef,
          correctionText: text,
          isDone: false,
          createdBy: currentUserReference,
          startMs: timestamp,
          endMs: timestamp,
          createdTime: getCurrentTimestamp,
          noteType: noteType,
        ),
        'targetUserRef': <DocumentReference>[],
        'taggedNames': <String>[],
      });
      _noteController.clear();
      if (mounted) {
        FocusScope.of(context).unfocus();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${noteType == 'comment' ? 'Comment' : 'Note'} saved at ${_formatDuration(Duration(milliseconds: timestamp))}.',
            ),
          ),
        );
        setState(() => _showNotes = noteType != 'correction');
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Unable to save note: $error')));
      }
    }
  }

  Future<void> _linkExistingCorrections() async {
    if (widget.fileRef == null || widget.routineRef == null) {
      _showMessage('This video is not associated with a routine.');
      return;
    }
    try {
      final snapshots = await FeedbackSessionRecord.collection
          .where('routineRef', isEqualTo: widget.routineRef)
          .get();
      final available = snapshots.docs
          .map(FeedbackSessionRecord.fromSnapshot)
          .where((session) => session.videoRef == null)
          .toList();
      if (!mounted) return;
      if (available.isEmpty) {
        _showMessage(
          'There are no unlinked correction sessions for this routine.',
        );
        return;
      }
      final selected = <DocumentReference>{};
      final linked = await showDialog<List<DocumentReference>>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            title: const Text('Link existing corrections'),
            content: SizedBox(
              width: 440,
              child: ListView(
                shrinkWrap: true,
                children: available
                    .map(
                      (session) => CheckboxListTile(
                        value: selected.contains(session.reference),
                        activeColor: _purple,
                        title: Text(
                          session.displayName.isEmpty
                              ? 'Correction session'
                              : session.displayName,
                        ),
                        subtitle: Text(
                          session.sessionDate == null
                              ? 'No date'
                              : dateTimeFormat('yMMMd', session.sessionDate!),
                        ),
                        onChanged: (checked) => setDialogState(() {
                          if (checked == true) {
                            selected.add(session.reference);
                          } else {
                            selected.remove(session.reference);
                          }
                        }),
                      ),
                    )
                    .toList(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () =>
                    Navigator.pop(dialogContext, selected.toList()),
                child: const Text('Link selected'),
              ),
            ],
          ),
        ),
      );
      if (linked == null || linked.isEmpty) return;
      final batch = FirebaseFirestore.instance.batch();
      for (final reference in linked) {
        batch.update(reference, {'videoRef': widget.fileRef});
      }
      await batch.commit();
      if (mounted) _showMessage('Correction sessions linked to this video.');
    } catch (error) {
      if (mounted) _showMessage('Unable to link corrections: $error');
    }
  }

  Future<void> _createLinkedCorrection() async {
    if (widget.routineRef == null) {
      _showMessage('This video is not associated with a routine.');
      return;
    }
    try {
      final routine = await RoutinesRecord.getDocumentOnce(widget.routineRef!);
      if (!mounted) return;
      final audioUrl = widget.audioUrl?.isNotEmpty == true
          ? widget.audioUrl!
          : routine.musicAudio;
      context.pushNamed(
        CreateCorrectionSessionPageWidget.routeName,
        queryParameters: {
          'routineRef': serializeParam(
            widget.routineRef,
            ParamType.DocumentReference,
          ),
          'audioUrl': serializeParam(audioUrl, ParamType.String),
          'fileRef': serializeParam(
            widget.fileRef,
            ParamType.DocumentReference,
          ),
          'videoStartMs': serializeParam(
            _controller?.value.position.inMilliseconds ?? 0,
            ParamType.int,
          ),
        }.withoutNulls,
      );
    } catch (error) {
      if (mounted) {
        _showMessage('Unable to open a linked correction: $error');
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildCorrectionsPanel({
    required bool closeable,
    VoidCallback? onClose,
  }) {
    return StatefulBuilder(
      builder: (context, setPanelState) {
        final showingNotes = _showNotes;
        return Container(
          color: _surface,
          padding: EdgeInsets.fromLTRB(
            16,
            12,
            16,
            MediaQuery.viewInsetsOf(context).bottom + 12,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight:
                  MediaQuery.sizeOf(context).height -
                  MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _panelTab(
                        label: 'Corrections',
                        selected: !showingNotes,
                        onTap: () => setPanelState(() {
                          _showNotes = false;
                          _commentMode = false;
                        }),
                      ),
                    ),
                    Expanded(
                      child: _panelTab(
                        label: 'Notes',
                        selected: showingNotes,
                        onTap: () => setPanelState(() {
                          _showNotes = true;
                          _commentMode = false;
                        }),
                      ),
                    ),
                    if (closeable)
                      IconButton(
                        onPressed: onClose ?? () => Navigator.pop(context),
                        icon: const Icon(Icons.close, color: Colors.white70),
                      ),
                  ],
                ),
                const Divider(color: _line),
                Flexible(child: _correctionItems(showingNotes: showingNotes)),
                if (widget.routineRef != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Wrap(
                      spacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _linkExistingCorrections,
                          icon: const Icon(Icons.link),
                          label: const Text('Link existing'),
                        ),
                        OutlinedButton.icon(
                          onPressed: _createLinkedCorrection,
                          icon: const Icon(Icons.add),
                          label: const Text('New correction'),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                _noteComposer(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _panelTab({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? _purple : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? Colors.white : Colors.white60,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _correctionItems({required bool showingNotes}) {
    if (widget.fileRef == null) {
      return const Center(
        child: Text(
          'Save this video to link corrections and notes.',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }
    return StreamBuilder<QuerySnapshot>(
      stream: FeedbackSessionRecord.collection
          .where('videoRef', isEqualTo: widget.fileRef)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Unable to load corrections: ${snapshot.error}',
              style: const TextStyle(color: Colors.white70),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator(color: _blue));
        }
        final sessions = snapshot.data!.docs
            .map(FeedbackSessionRecord.fromSnapshot)
            .toList();
        if (sessions.isEmpty) {
          return Center(
            child: Text(
              showingNotes
                  ? 'No notes yet. Add one at the current timestamp.'
                  : 'No linked corrections yet.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
          );
        }
        return ListView(
          children: sessions
              .map(
                (session) => _sessionItems(session, showingNotes: showingNotes),
              )
              .toList(),
        );
      },
    );
  }

  Widget _sessionItems(
    FeedbackSessionRecord session, {
    required bool showingNotes,
  }) {
    return StreamBuilder<QuerySnapshot>(
      stream: CorrectionItemRecord.collection
          .where('sessionRef', isEqualTo: session.reference)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Unable to load a correction: ${snapshot.error}',
              style: const TextStyle(color: Colors.white70),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(12),
            child: LinearProgressIndicator(color: _blue),
          );
        }
        final items =
            snapshot.data!.docs
                .map(CorrectionItemRecord.fromSnapshot)
                .where((item) => _isNote(item) == showingNotes)
                .toList()
              ..sort((a, b) => a.startMs.compareTo(b.startMs));
        if (items.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: items.map(_correctionTile).toList(),
        );
      },
    );
  }

  bool _isNote(CorrectionItemRecord item) {
    final type = item.noteType.toLowerCase();
    return type.contains('note') || type.contains('comment');
  }

  Widget _correctionTile(CorrectionItemRecord item) {
    final names = item.taggedNames;
    return InkWell(
      onTap: () => _seekTo(item.startMs),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _panel,
          border: Border.all(color: _line),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 3, right: 10),
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: _blue,
                shape: BoxShape.circle,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0x332C4BFF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _formatDuration(Duration(milliseconds: item.startMs)),
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.correctionText,
                    style: const TextStyle(color: Colors.white, height: 1.35),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    names.isEmpty ? 'No dancers tagged' : names.join(', '),
                    style: const TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Icon(
                        item.isDone
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        size: 15,
                        color: item.isDone ? const Color(0xFF58D3B0) : _blue,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        item.isDone ? 'Complete' : 'Open',
                        style: TextStyle(
                          color: item.isDone
                              ? const Color(0xFF58D3B0)
                              : Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white60),
          ],
        ),
      ),
    );
  }

  Widget _noteComposer() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _noteController,
            style: const TextStyle(color: Colors.white),
            minLines: 1,
            maxLines: 3,
            decoration: InputDecoration(
              hintText:
                  'Add a ${_commentMode
                      ? 'comment'
                      : _showNotes
                      ? 'note'
                      : 'correction'} at ${_formatDuration(_position)}...',
              hintStyle: const TextStyle(color: Colors.white54, fontSize: 13),
              filled: true,
              fillColor: _panel,
              prefixIcon: const Icon(Icons.edit_outlined, color: _blue),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _line),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          onPressed: () => _saveNote(
            noteType: _commentMode
                ? 'comment'
                : _showNotes
                ? 'note'
                : 'correction',
          ),
          style: IconButton.styleFrom(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            foregroundColor: Colors.white,
          ),
          icon: const Icon(Icons.arrow_upward_rounded),
          tooltip: 'Save timestamped note',
        ),
      ],
    );
  }

  Widget _tagChips() {
    if (widget.tags.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: widget.tags
          .where((tag) => tag.trim().isNotEmpty)
          .map(
            (tag) => Chip(
              label: Text(tag),
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              side: const BorderSide(color: _line),
              labelStyle: const TextStyle(color: Colors.white70, fontSize: 12),
              visualDensity: VisualDensity.compact,
            ),
          )
          .toList(),
    );
  }

  Widget _videoArea() {
    final controller = _controller;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF171F35),
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(color: Color(0x331738FF), blurRadius: 18, spreadRadius: 1),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Center(
              child: _playerError != null
                  ? Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        _playerError!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    )
                  : controller == null || !controller.value.isInitialized
                  ? const CircularProgressIndicator(color: _blue)
                  : AspectRatio(
                      aspectRatio: controller.value.aspectRatio,
                      child: Semantics(
                        label: widget.title,
                        child: VideoPlayer(controller),
                      ),
                    ),
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: Color(0x99080D20),
                shape: BoxShape.circle,
              ),
              child: MediaDownloadButton(
                sourceUrl: widget.videoUrl,
                fileName: widget.title,
                kind: MediaDownloadKind.video,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _playerControls() {
    final controller = _controller;
    final duration = _duration.inMilliseconds.toDouble();
    final position = _position.inMilliseconds
        .toDouble()
        .clamp(0, duration > 0 ? duration : 0)
        .toDouble();
    final canControl = controller?.value.isInitialized == true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: _blue,
            inactiveTrackColor: const Color(0xFF39456C),
            thumbColor: const Color(0xFF75C7FF),
            overlayColor: _blue.withValues(alpha: 0.18),
            trackHeight: 4,
          ),
          child: Slider(
            value: duration == 0 ? 0 : position,
            max: duration > 0 ? duration : 1,
            onChanged: canControl
                ? (value) => setState(() => _dragPosition = value)
                : null,
            onChangeEnd: canControl
                ? (value) async {
                    setState(() => _dragPosition = null);
                    await _seekTo(value.round());
                  }
                : null,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Text(
                _formatDuration(_position),
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const Spacer(),
              Text(
                _formatDuration(_duration),
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                color: _surface,
                border: Border.all(color: _line),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: canControl
                        ? () {
                            if (controller == null) return;
                            if (controller.value.isPlaying) {
                              controller.pause();
                            } else {
                              controller.play();
                            }
                          }
                        : null,
                    icon: Icon(
                      controller?.value.isPlaying == true
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: Colors.white,
                    ),
                    tooltip: controller?.value.isPlaying == true
                        ? 'Pause'
                        : 'Play',
                  ),
                  Text(
                    '${_playbackSpeed.toStringAsFixed(_playbackSpeed % 1 == 0 ? 1 : 2)}x',
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 180,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Slider(
                          min: 0.25,
                          max: 2,
                          divisions: 7,
                          value: _playbackSpeed,
                          activeColor: _blue,
                          inactiveColor: const Color(0xFF39456C),
                          onChanged: canControl
                              ? (value) async {
                                  if (controller == null) return;
                                  setState(() => _playbackSpeed = value);
                                  await controller.setPlaybackSpeed(value);
                                }
                              : null,
                        ),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '0.25x',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 10,
                              ),
                            ),
                            Text(
                              '1.0x',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 10,
                              ),
                            ),
                            Text(
                              '2.0x',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (audioFeaturesEnabled)
              IconButton(
                onPressed: canControl
                    ? () async {
                        if (controller == null) return;
                        await controller.setVolume(
                          controller.value.volume == 0 ? 1 : 0,
                        );
                      }
                    : null,
                tooltip: controller?.value.volume == 0 ? 'Unmute' : 'Mute',
                icon: Icon(
                  controller?.value.volume == 0
                      ? Icons.volume_off_rounded
                      : Icons.volume_up_rounded,
                  color: Colors.white70,
                ),
              ),
            OutlinedButton.icon(
              onPressed: _openCorrections,
              icon: const Icon(Icons.menu_book_rounded),
              label: const Text('Open Corrections / Notes'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: _blue),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
            IconButton.filled(
              onPressed: _shareVideo,
              style: IconButton.styleFrom(
                backgroundColor: _surface,
                foregroundColor: Colors.white,
                side: const BorderSide(color: _purple),
              ),
              tooltip: 'Share video link',
              icon: const Icon(Icons.ios_share_rounded),
            ),
            IconButton.filled(
              onPressed: _openComments,
              style: IconButton.styleFrom(
                backgroundColor: _surface,
                foregroundColor: Colors.white,
                side: const BorderSide(color: _line),
              ),
              tooltip: 'Comments',
              icon: const Icon(Icons.chat_bubble_outline_rounded),
            ),
            IconButton(
              onPressed: _openFullScreen,
              tooltip: 'Full screen',
              icon: const Icon(Icons.fullscreen_rounded, color: Colors.white70),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isFullScreen) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final widePanel = constraints.maxWidth >= 850 && _showPanel;
        final playerColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.tags.isNotEmpty) ...[
              _tagChips(),
              const SizedBox(height: 10),
            ],
            Expanded(child: _videoArea()),
            const SizedBox(height: 8),
            _playerControls(),
          ],
        );
        if (widePanel) {
          return Row(
            children: [
              Expanded(child: playerColumn),
              const SizedBox(width: 14),
              Container(width: 1, color: _line),
              const SizedBox(width: 14),
              SizedBox(
                width: (constraints.maxWidth * 0.34).clamp(300, 390).toDouble(),
                child: _buildCorrectionsPanel(
                  closeable: true,
                  onClose: () => setState(() => _showPanel = false),
                ),
              ),
            ],
          );
        }
        return playerColumn;
      },
    );
  }
}
