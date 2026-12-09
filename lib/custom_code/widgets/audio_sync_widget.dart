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

class AudioSyncWidget extends StatefulWidget {
  const AudioSyncWidget({
    super.key,
    this.width,
    this.height,
    required this.audioUrl,
    required this.startMs,
    required this.endMs,
    required this.onSegmentSelected,
  });

  final double? width;
  final double? height;
  final String audioUrl;
  final int startMs;
  final int endMs;
  final Future Function(int startMs, int endMs) onSegmentSelected;

  @override
  State<AudioSyncWidget> createState() => _AudioSyncWidgetState();
}

class _AudioSyncWidgetState extends State<AudioSyncWidget> {
  late final AudioPlayer _player;

  Duration _total = Duration.zero;
  Duration _position = Duration.zero;
  bool _isPlaying = false;
  bool _isLoading = true;
  bool _hasError = false;

  double _startFraction = 0.0;
  double _endFraction = 0.3;

  static const Color _lavender = Color(0xFFB57BFF);
  static const Color _lavenderDim = Color(0x44B57BFF);
  static const Color _lavenderGlow = Color(0x22B57BFF);
  static const Color _lavenderBright = Color(0xFFD4AAFF);

  @override
  void initState() {
    super.initState();
    if (!audioFeaturesEnabled) {
      return;
    }
    _player = AudioPlayer();
    _initAudio();
  }

  Future<void> _initAudio() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      await _player.setUrl(widget.audioUrl);
      _total = _player.duration ?? Duration.zero;

      if (widget.startMs > 0 && widget.endMs > 0 && _total.inMilliseconds > 0) {
        _startFraction = widget.startMs / _total.inMilliseconds;
        _endFraction = widget.endMs / _total.inMilliseconds;
      }

      _player.positionStream.listen((pos) {
        if (!mounted) return;
        setState(() => _position = pos);
        if (pos.inMilliseconds >= _endMs) {
          _player.pause();
          _player.seek(Duration(milliseconds: _startMs));
          setState(() => _isPlaying = false);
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

  @override
  void dispose() {
    if (audioFeaturesEnabled) {
      _player.dispose();
    }
    super.dispose();
  }

  int get _startMs => (_startFraction * _total.inMilliseconds).round();
  int get _endMs => (_endFraction * _total.inMilliseconds).round();

  String _formatMs(int ms) {
    final s = (ms / 1000).floor();
    final m = s ~/ 60;
    final sec = s % 60;
    return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  Future<void> _togglePreview() async {
    if (_isPlaying) {
      await _player.pause();
    } else {
      await _player.seek(Duration(milliseconds: _startMs));
      await _player.play();
    }
  }

  Future<void> _confirmAndClose() async {
    await _player.pause();
    await widget.onSegmentSelected(_startMs, _endMs);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    if (!audioFeaturesEnabled) {
      return SizedBox(
        width: widget.width,
        height: widget.height ?? 280,
        child: const AudioTemporarilyDisabledNotice(),
      );
    }
    final w = widget.width ?? MediaQuery.of(context).size.width;

    if (_isLoading) {
      return Container(
        width: w,
        height: widget.height ?? 280,
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: _lavender),
                  SizedBox(height: 16),
                  Text(
                    'Loading audio...',
                    style: TextStyle(color: _lavenderDim, fontSize: 13),
                  ),
                ],
              ),
            ),
            Positioned(top: 4, right: 4, child: _downloadButton()),
          ],
        ),
      );
    }

    if (_hasError) {
      return Container(
        width: w,
        height: widget.height ?? 280,
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.redAccent,
                    size: 32,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Could not load audio',
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: _initAudio,
                    icon: const Icon(Icons.refresh, color: _lavender, size: 18),
                    label: const Text(
                      'Retry',
                      style: TextStyle(color: _lavender, fontSize: 13),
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

    return Container(
      width: w,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _lavenderDim, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──────────────────────────────────────────────────────
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: _lavender,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Select music segment',
                style: TextStyle(
                  color: _lavenderBright,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
              ),
              _downloadButton(),
              const Spacer(),
              Text(
                _formatMs(_total.inMilliseconds),
                style: TextStyle(
                  color: _lavender.withOpacity(0.5),
                  fontSize: 11,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ── Track bar with segment highlight + playhead ──────────────────
          LayoutBuilder(
            builder: (context, constraints) {
              final barWidth = constraints.maxWidth;
              final leftPx = _startFraction * barWidth;
              final rightPx = barWidth - (_endFraction * barWidth);
              final playheadPx = _total.inMilliseconds > 0
                  ? (_position.inMilliseconds / _total.inMilliseconds) *
                        barWidth
                  : 0.0;

              return SizedBox(
                height: 24,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Background track
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: _lavenderDim,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    // Segment highlight
                    Positioned(
                      left: leftPx,
                      width: (_endFraction - _startFraction) * barWidth,
                      top: 0,
                      bottom: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: _lavender,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: _lavender.withOpacity(0.5),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Playhead
                    Positioned(
                      left: playheadPx - 1,
                      top: -4,
                      child: Container(
                        width: 2,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.85),
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 16),

          // ── Start slider ─────────────────────────────────────────────────
          _RangeSliderRow(
            label: 'Start',
            time: _formatMs(_startMs),
            value: _startFraction,
            color: _lavender,
            onChanged: (v) {
              if (v >= _endFraction - 0.02) return;
              setState(() => _startFraction = v);
            },
            onChangeEnd: (_) => _player.seek(Duration(milliseconds: _startMs)),
          ),

          const SizedBox(height: 2),

          // ── End slider ───────────────────────────────────────────────────
          _RangeSliderRow(
            label: 'End',
            time: _formatMs(_endMs),
            value: _endFraction,
            color: _lavenderBright,
            onChanged: (v) {
              if (v <= _startFraction + 0.02) return;
              setState(() => _endFraction = v);
            },
            onChangeEnd: (_) {},
          ),

          const SizedBox(height: 16),

          // ── Segment duration badge ───────────────────────────────────────
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: _lavenderGlow,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _lavenderDim),
              ),
              child: Text(
                '${_formatMs(_startMs)}  →  ${_formatMs(_endMs)}',
                style: const TextStyle(
                  color: _lavender,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // ── Preview + Confirm buttons ────────────────────────────────────
          Row(
            children: [
              // Preview
              Expanded(
                child: GestureDetector(
                  onTap: _togglePreview,
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: _lavenderGlow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _lavenderDim),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: _lavender,
                          size: 20,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _isPlaying ? 'Pause' : 'Preview',
                          style: const TextStyle(
                            color: _lavender,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Confirm & close — this is the primary CTA
              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap: _confirmAndClose,
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: _lavender,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: _lavender.withOpacity(0.45),
                          blurRadius: 12,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Confirm segment',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _downloadButton() => MediaDownloadButton(
    sourceUrl: widget.audioUrl,
    fileName: 'Audio',
    kind: MediaDownloadKind.audio,
    color: _lavenderBright,
  );
}

class _RangeSliderRow extends StatelessWidget {
  const _RangeSliderRow({
    required this.label,
    required this.time,
    required this.value,
    required this.color,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final String label;
  final String time;
  final double value;
  final Color color;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 36,
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: color.withOpacity(0.3),
              inactiveTrackColor: const Color(0x22B57BFF),
              thumbColor: color,
              overlayColor: color.withOpacity(0.15),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
              trackHeight: 2,
            ),
            child: Slider(
              value: value.clamp(0.0, 1.0),
              onChanged: onChanged,
              onChangeEnd: onChangeEnd,
            ),
          ),
        ),
        SizedBox(
          width: 44,
          child: Text(
            time,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: color.withOpacity(0.9),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
// Set your widget name, define your parameter, and then add the
// boilerplate code using the green button on the right!
