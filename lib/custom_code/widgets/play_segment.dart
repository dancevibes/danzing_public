// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
import '/components/media_download_button.dart';
import '/flutter_flow/audio_features.dart';
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:just_audio/just_audio.dart';

class PlaySegment extends StatefulWidget {
  const PlaySegment({
    super.key,
    this.width,
    this.height,
    required this.audioUrl,
    required this.startMs,
    required this.endMs,
  });

  final double? width;
  final double? height;
  final String audioUrl;
  final int startMs;
  final int endMs;

  @override
  State<PlaySegment> createState() => _PlaySegmentState();
}

class _PlaySegmentState extends State<PlaySegment> {
  late final AudioPlayer _player;

  bool _isLoading = true;
  bool _hasError = false;
  bool _isPlaying = false;

  // How far through the segment we are (0.0 – 1.0)
  double _segmentProgress = 0.0;

  static const Color _lavender = Color(0xFFB57BFF);
  static const Color _lavenderDim = Color(0x44B57BFF);

  @override
  void initState() {
    super.initState();
    if (!audioFeaturesEnabled) {
      return;
    }
    _player = AudioPlayer();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      await _player.setUrl(widget.audioUrl);

      // Seek to start of segment immediately so it's ready
      await _player.seek(Duration(milliseconds: widget.startMs));

      // Listen to position — update progress bar and auto-stop at endMs
      _player.positionStream.listen((position) {
        if (!mounted) return;

        final segmentDuration = widget.endMs - widget.startMs;
        final elapsed = (position.inMilliseconds - widget.startMs).clamp(
          0,
          segmentDuration,
        );
        final progress = segmentDuration > 0 ? elapsed / segmentDuration : 0.0;

        setState(() => _segmentProgress = progress.toDouble());

        // Auto-stop when we reach endMs
        if (position.inMilliseconds >= widget.endMs) {
          _player.pause();
          _player.seek(Duration(milliseconds: widget.startMs));
          setState(() {
            _isPlaying = false;
            _segmentProgress = 0.0;
          });
        }
      });

      _player.playingStream.listen((playing) {
        if (!mounted) return;
        setState(() => _isPlaying = playing);
      });

      setState(() => _isLoading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  Future<void> _togglePlayPause() async {
    if (_isPlaying) {
      await _player.pause();
    } else {
      // If we're at or past the end, reset to start first
      final pos = _player.position.inMilliseconds;
      if (pos >= widget.endMs || pos < widget.startMs) {
        await _player.seek(Duration(milliseconds: widget.startMs));
      }
      await _player.play();
    }
  }

  @override
  void dispose() {
    if (audioFeaturesEnabled) {
      _player.dispose();
    }
    super.dispose();
  }

  String _formatMs(int ms) {
    final s = (ms / 1000).floor();
    final m = s ~/ 60;
    final sec = s % 60;
    return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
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
    final segmentDurationMs = widget.endMs - widget.startMs;

    // ── Loading ────────────────────────────────────────────────────────────
    if (_isLoading) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: Stack(
          children: [
            const Center(child: CircularProgressIndicator(color: _lavender)),
            Positioned(top: 4, right: 4, child: _downloadButton()),
          ],
        ),
      );
    }

    // ── Error ──────────────────────────────────────────────────────────────
    if (_hasError) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.redAccent,
                    size: 28,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Audio failed to load',
                    style: TextStyle(color: Colors.redAccent),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: _initPlayer,
                    icon: const Icon(Icons.refresh, color: _lavender),
                    label: const Text(
                      'Retry',
                      style: TextStyle(color: _lavender),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(top: 4, right: 4, child: _downloadButton()),
          ],
        ),
      );
    }

    // ── Player UI ──────────────────────────────────────────────────────────
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Segment timestamp label ──────────────────────────────────
                  Text(
                    '${_formatMs(widget.startMs)}  →  ${_formatMs(widget.endMs)}',
                    style: const TextStyle(
                      color: _lavender,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Play / Pause button ──────────────────────────────────────
                  GestureDetector(
                    onTap: _togglePlayPause,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _lavender,
                        boxShadow: [
                          BoxShadow(
                            color: _lavender.withOpacity(
                              _isPlaying ? 0.6 : 0.3,
                            ),
                            blurRadius: _isPlaying ? 20 : 8,
                            spreadRadius: _isPlaying ? 4 : 1,
                          ),
                        ],
                      ),
                      child: Icon(
                        _isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Progress bar ─────────────────────────────────────────────
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _segmentProgress,
                      minHeight: 4,
                      backgroundColor: _lavenderDim,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        _lavender,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // ── Elapsed / total ──────────────────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatMs(
                          widget.startMs +
                              (_segmentProgress * segmentDurationMs).round(),
                        ),
                        style: TextStyle(
                          color: _lavender.withOpacity(0.7),
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        _formatMs(widget.endMs),
                        style: TextStyle(
                          color: _lavender.withOpacity(0.7),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Positioned(top: 4, right: 4, child: _downloadButton()),
        ],
      ),
    );
  }

  Widget _downloadButton() => MediaDownloadButton(
    sourceUrl: widget.audioUrl,
    fileName: 'Audio',
    kind: MediaDownloadKind.audio,
    color: _lavender,
  );
}
// Set your widget name, define your parameter, and then add the
// boilerplate code using the green button on the right!
