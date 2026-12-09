// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

// ignore_for_file: use_build_context_synchronously
// FlutterFlow Custom Widget
// Paste this entire file into: Custom Code -> Widgets -> [New Widget]
// Required package dependency (add via Custom Code -> Widgets -> Dependencies):
//   just_audio: ^0.9.40
//
// This widget renders an immersive waveform with timestamped annotation
// markers. It owns audio playback + gestures + the note composer UI.
// It persists nothing itself — all writes go through the two Action
// parameters (onSaveAnnotation / onDeleteAnnotation) so you can wire them
// to any FlutterFlow backend (Firestore, Supabase, REST) from the canvas.

import 'dart:async';
import 'package:flutter/scheduler.dart'; // required for Ticker
import 'package:just_audio/just_audio.dart';
import '/components/media_download_button.dart';
import '/flutter_flow/audio_features.dart';

/// ---------------------------------------------------------------------
/// Category palette — blue/purple family, each visually distinct.
/// ---------------------------------------------------------------------
class NoteCategory {
  final String key;
  final String label;
  final Color color;
  const NoteCategory(this.key, this.label, this.color);
}

const List<NoteCategory> kNoteCategories = [
  NoteCategory('counts', 'Counts', Color(0xFF4F7CFF)),
  NoteCategory('choreography', 'Choreography', Color(0xFF7B61FF)),
  NoteCategory('lyrics', 'Lyrics', Color(0xFF9D4EDD)),
  NoteCategory('corrections', 'Corrections', Color(0xFF3A86FF)),
  NoteCategory('ideas', 'Ideas', Color(0xFFB983FF)),
  NoteCategory('general', 'General Notes', Color(0xFF5E60CE)),
];

NoteCategory categoryFromKey(String key) => kNoteCategories.firstWhere(
  (c) => c.key == key,
  orElse: () => kNoteCategories.last,
);

/// ---------------------------------------------------------------------
/// Simple, widget-local annotation model. Map this to/from your
/// FlutterFlow Custom Data Type ("Annotation") at the call site.
/// ---------------------------------------------------------------------
class WaveformAnnotation {
  final String id;
  final int timestampMs;
  final String category;
  final String text;
  final String authorName;

  const WaveformAnnotation({
    required this.id,
    required this.timestampMs,
    required this.category,
    required this.text,
    required this.authorName,
  });
}

/// --------------------------------------------------------------------- Main
/// widget
/// ---------------------------------------------------------------------
class WaveformAnnotationPlayer extends StatefulWidget {
  const WaveformAnnotationPlayer({
    super.key,
    this.width,
    this.height,
    required this.audioUrl,
    this.amplitudes = const [],
    this.annotations = const [],
    this.autoPauseOnNote = true,
    this.trackTitle,
    this.trackSubtitle,
    required this.onSaveAnnotation,
    this.onDeleteAnnotation,
  });

  final double? width;
  final double? height;

  /// Direct URL to the audio file.
  final String audioUrl;

  /// Precomputed, normalized (0.0-1.0) amplitude samples. Recommend
  /// generating ~250-400 points server-side at upload time.
  final List<double> amplitudes;

  final List<WaveformAnnotation> annotations;

  /// If true, playback pauses automatically while the note composer is open.
  final bool autoPauseOnNote;

  final String? trackTitle;
  final String? trackSubtitle;

  /// Action parameter — wire to a FlutterFlow Backend Query action.
  /// Called with (timestampMs, categoryKey, noteText).
  final Future<dynamic> Function(int timestampMs, String category, String text)
  onSaveAnnotation;

  /// Optional — wire to a delete/backend action.
  final Future<dynamic> Function(String annotationId)? onDeleteAnnotation;

  @override
  State<WaveformAnnotationPlayer> createState() =>
      _WaveformAnnotationPlayerState();
}

class _WaveformAnnotationPlayerState extends State<WaveformAnnotationPlayer>
    with SingleTickerProviderStateMixin {
  late final AudioPlayer _player;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isPlaying = false;
  bool _ready = false;

  // Smooth playhead: interpolate between position-stream updates using a
  // ticker so the line doesn't visibly "step" between ~200ms stream events.
  Ticker? _ticker;
  DateTime _lastTick = DateTime.now();

  String? _expandedAnnotationId;

  @override
  void initState() {
    super.initState();
    if (!audioFeaturesEnabled) {
      return;
    }
    _player = AudioPlayer();
    _init();
    _ticker = createTicker(_onTick)..start();
  }

  Future<void> _init() async {
    try {
      await _player.setUrl(widget.audioUrl);
      _duration = _player.duration ?? Duration.zero;
      _player.positionStream.listen((p) {
        _position = p;
        _lastTick = DateTime.now();
      });
      _player.playerStateStream.listen((s) {
        if (mounted) {
          setState(() => _isPlaying = s.playing);
        }
      });
      if (mounted) setState(() => _ready = true);
    } catch (_) {
      if (mounted) setState(() => _ready = false);
    }
  }

  void _onTick(Duration elapsed) {
    if (!_isPlaying) return;
    final drift = DateTime.now().difference(_lastTick);
    final interpolated = _position + drift;
    if (interpolated <= _duration && mounted) {
      setState(() => _position = interpolated);
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    if (audioFeaturesEnabled) {
      _player.dispose();
    }
    super.dispose();
  }

  double get _progress => _duration.inMilliseconds == 0
      ? 0
      : (_position.inMilliseconds / _duration.inMilliseconds).clamp(0, 1);

  String _formatMs(int ms) {
    final d = Duration(milliseconds: ms);
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _togglePlay() async {
    if (_isPlaying) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  int _dxToMs(double dx, double width) {
    final frac = (dx / width).clamp(0.0, 1.0);
    return (frac * _duration.inMilliseconds).round();
  }

  double _msToDx(int ms, double width) {
    if (_duration.inMilliseconds == 0) return 0;
    return (ms / _duration.inMilliseconds) * width;
  }

  Future<void> _onLongPressWaveform(
    LongPressStartDetails details,
    double width,
  ) async {
    final ms = _dxToMs(details.localPosition.dx, width);
    final wasPlaying = _isPlaying;
    if (widget.autoPauseOnNote && wasPlaying) {
      await _player.pause();
    }
    if (!mounted) return;
    await _openComposer(initialMs: ms);
    if (widget.autoPauseOnNote && wasPlaying) {
      await _player.play();
    }
  }

  Future<void> _openComposer({required int initialMs}) async {
    String selectedCategory = kNoteCategories.first.key;
    final controller = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return _AnnotationComposerSheet(
          timestampLabel: _formatMs(initialMs),
          initialCategory: selectedCategory,
          controller: controller,
          onCancel: () => Navigator.of(ctx).pop(),
          onSave: (category, text) async {
            if (text.trim().isEmpty) return;
            await widget.onSaveAnnotation(initialMs, category, text.trim());
            if (ctx.mounted) Navigator.of(ctx).pop();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!audioFeaturesEnabled) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: const AudioTemporarilyDisabledNotice(),
      );
    }
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0E0B1A),
          borderRadius: BorderRadius.circular(24),
        ),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.trackTitle != null) ...[
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.trackTitle!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (widget.trackSubtitle != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              widget.trackSubtitle!,
                              style: const TextStyle(
                                color: Color(0xFF9B94B8),
                                fontSize: 13,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  _downloadButton(),
                ],
              ),
              const SizedBox(height: 24),
            ] else ...[
              Align(alignment: Alignment.centerRight, child: _downloadButton()),
              const SizedBox(height: 4),
            ],
            // Waveform + markers occupy the majority of the available space.
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Marker row, positioned above the waveform.
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: 40,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: widget.annotations.map((a) {
                            final dx = _msToDx(a.timestampMs, width);
                            return Positioned(
                              left: (dx - 9).clamp(0, width - 18),
                              top: 0,
                              child: _AnnotationMarker(
                                annotation: a,
                                expanded: _expandedAnnotationId == a.id,
                                onTap: () {
                                  setState(() {
                                    _expandedAnnotationId =
                                        _expandedAnnotationId == a.id
                                        ? null
                                        : a.id;
                                  });
                                },
                                onDismiss: () => setState(
                                  () => _expandedAnnotationId = null,
                                ),
                                onDelete: widget.onDeleteAnnotation == null
                                    ? null
                                    : () async {
                                        await widget.onDeleteAnnotation!(a.id);
                                        if (mounted) {
                                          setState(
                                            () => _expandedAnnotationId = null,
                                          );
                                        }
                                      },
                                timeLabel: _formatMs(a.timestampMs),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      // Waveform itself.
                      Positioned(
                        top: 48,
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapUp: (d) async {
                            final ms = _dxToMs(d.localPosition.dx, width);
                            await _player.seek(Duration(milliseconds: ms));
                          },
                          onLongPressStart: (d) =>
                              _onLongPressWaveform(d, width),
                          child: CustomPaint(
                            size: Size(width, double.infinity),
                            painter: _WaveformPainter(
                              amplitudes: widget.amplitudes,
                              progress: _progress,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            _TransportBar(
              isPlaying: _isPlaying,
              position: _position,
              duration: _duration,
              ready: _ready,
              onTogglePlay: _togglePlay,
              formatMs: (ms) => _formatMs(ms),
            ),
          ],
        ),
      ),
    );
  }

  Widget _downloadButton() => MediaDownloadButton(
    sourceUrl: widget.audioUrl,
    fileName: widget.trackTitle ?? 'Audio',
    kind: MediaDownloadKind.audio,
    color: const Color(0xFFD4AAFF),
  );
}

/// ---------------------------------------------------------------------
/// Waveform painter — mirrored bars, gradient "played" portion, playhead.
/// ---------------------------------------------------------------------
class _WaveformPainter extends CustomPainter {
  final List<double> amplitudes;
  final double progress;

  _WaveformPainter({required this.amplitudes, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (amplitudes.isEmpty) return;
    final barCount = amplitudes.length;
    final barWidth = size.width / barCount;
    final playedBars = (progress * barCount).round();

    final unplayedPaint = Paint()..color = const Color(0xFF2C2740);
    final playedGradient = const LinearGradient(
      colors: [Color(0xFF4F7CFF), Color(0xFF9D4EDD)],
    );

    for (var i = 0; i < barCount; i++) {
      final amp = amplitudes[i].clamp(0.05, 1.0);
      final barHeight = amp * size.height;
      final left = i * barWidth;
      final rect = Rect.fromLTWH(
        left,
        (size.height - barHeight) / 2,
        (barWidth * 0.6).clamp(1.0, barWidth),
        barHeight,
      );
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(2));
      final paint = i <= playedBars
          ? (Paint()..shader = playedGradient.createShader(rect))
          : unplayedPaint;
      canvas.drawRRect(rrect, paint);
    }

    // Playhead
    final playheadX = progress * size.width;
    final playheadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(playheadX, 0),
      Offset(playheadX, size.height),
      playheadPaint,
    );
    canvas.drawCircle(
      Offset(playheadX, size.height / 2),
      5,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter old) =>
      old.progress != progress || old.amplitudes != amplitudes;
}

/// ---------------------------------------------------------------------
/// Marker: dot above waveform; tap expands into a chat-style bubble.
/// ---------------------------------------------------------------------
class _AnnotationMarker extends StatelessWidget {
  final WaveformAnnotation annotation;
  final bool expanded;
  final String timeLabel;
  final VoidCallback onTap;
  final VoidCallback onDismiss;
  final Future<void> Function()? onDelete;

  const _AnnotationMarker({
    required this.annotation,
    required this.expanded,
    required this.timeLabel,
    required this.onTap,
    required this.onDismiss,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cat = categoryFromKey(annotation.category);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: cat.color,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(expanded ? 0.9 : 0.3),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: cat.color.withOpacity(0.5),
                  blurRadius: expanded ? 10 : 4,
                ),
              ],
            ),
          ),
          if (expanded)
            Container(
              margin: const EdgeInsets.only(top: 8),
              constraints: const BoxConstraints(maxWidth: 220),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1B1730),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: cat.color.withOpacity(0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: cat.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        cat.label,
                        style: TextStyle(
                          color: cat.color,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        timeLabel,
                        style: const TextStyle(
                          color: Color(0xFF9B94B8),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    annotation.text,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    annotation.authorName,
                    style: const TextStyle(
                      color: Color(0xFF6E6688),
                      fontSize: 10,
                    ),
                  ),
                  if (onDelete != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: onDelete,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(40, 24),
                        ),
                        child: const Text(
                          'Delete',
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// ---------------------------------------------------------------------
/// Bottom-sheet note composer.
/// ---------------------------------------------------------------------
class _AnnotationComposerSheet extends StatefulWidget {
  final String timestampLabel;
  final String initialCategory;
  final TextEditingController controller;
  final VoidCallback onCancel;
  final Future<void> Function(String category, String text) onSave;

  const _AnnotationComposerSheet({
    required this.timestampLabel,
    required this.initialCategory,
    required this.controller,
    required this.onCancel,
    required this.onSave,
  });

  @override
  State<_AnnotationComposerSheet> createState() =>
      _AnnotationComposerSheetState();
}

class _AnnotationComposerSheetState extends State<_AnnotationComposerSheet> {
  late String _category = widget.initialCategory;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        decoration: const BoxDecoration(
          color: Color(0xFF15122A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                const Icon(Icons.schedule, color: Color(0xFF9B94B8), size: 16),
                const SizedBox(width: 6),
                Text(
                  'New note at ${widget.timestampLabel}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kNoteCategories.map((c) {
                final selected = c.key == _category;
                return GestureDetector(
                  onTap: () => setState(() => _category = c.key),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? c.color : c.color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: c.color.withOpacity(selected ? 1 : 0.4),
                      ),
                    ),
                    child: Text(
                      c.label,
                      style: TextStyle(
                        color: selected ? Colors.white : c.color,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: widget.controller,
              autofocus: true,
              maxLines: 3,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Write your note…',
                hintStyle: const TextStyle(color: Color(0xFF6E6688)),
                filled: true,
                fillColor: const Color(0xFF1F1B38),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: widget.onCancel,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF9B94B8),
                      side: const BorderSide(color: Color(0xFF332E52)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saving
                        ? null
                        : () async {
                            setState(() => _saving = true);
                            await widget.onSave(
                              _category,
                              widget.controller.text,
                            );
                            if (mounted) setState(() => _saving = false);
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7B61FF),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Save note'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// ---------------------------------------------------------------------
/// Bottom transport bar (play/pause + elapsed/duration).
/// ---------------------------------------------------------------------
class _TransportBar extends StatelessWidget {
  final bool isPlaying;
  final bool ready;
  final Duration position;
  final Duration duration;
  final VoidCallback onTogglePlay;
  final String Function(int ms) formatMs;

  const _TransportBar({
    required this.isPlaying,
    required this.ready,
    required this.position,
    required this.duration,
    required this.onTogglePlay,
    required this.formatMs,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: ready ? onTogglePlay : null,
          child: Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFF4F7CFF), Color(0xFF9D4EDD)],
              ),
            ),
            child: Icon(
              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Text(
          formatMs(position.inMilliseconds),
          style: const TextStyle(color: Colors.white, fontSize: 13),
        ),
        const Text(' / ', style: TextStyle(color: Color(0xFF6E6688))),
        Text(
          formatMs(duration.inMilliseconds),
          style: const TextStyle(color: Color(0xFF6E6688), fontSize: 13),
        ),
      ],
    );
  }
}
// Set your widget name, define your parameter, and then add the
// boilerplate code using the `</>` button on the right!
