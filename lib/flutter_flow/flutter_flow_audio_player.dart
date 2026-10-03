/*
 * Copyright 2019 Florent37
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * The source code used herein has been modified and added to.
 */

import 'dart:math' as math;
import 'package:assets_audio_player/assets_audio_player.dart';
import 'package:flutter/material.dart';

import '/flutter_flow/flutter_flow_util.dart' show routeObserver;
import '/flutter_flow/audio_waveform_loader.dart';

export 'package:assets_audio_player/assets_audio_player.dart';

class FlutterFlowAudioPlayer extends StatefulWidget {
  const FlutterFlowAudioPlayer({
    Key? key,
    required this.audio,
    required this.titleTextStyle,
    required this.playbackDurationTextStyle,
    required this.fillColor,
    required this.playbackButtonColor,
    required this.activeTrackColor,
    this.inactiveTrackColor,
    required this.elevation,
    this.pauseOnNavigate = true,
    required this.playInBackground,
    this.enablePlaybackEnhancements = false,
  }) : super(key: key);

  final Audio audio;
  final TextStyle titleTextStyle;
  final TextStyle playbackDurationTextStyle;
  final Color fillColor;
  final Color playbackButtonColor;
  final Color activeTrackColor;
  final Color? inactiveTrackColor;
  final double elevation;
  final bool pauseOnNavigate;
  final PlayInBackground playInBackground;
  final bool enablePlaybackEnhancements;

  @override
  _FlutterFlowAudioPlayerState createState() => _FlutterFlowAudioPlayerState();
}

class _FlutterFlowAudioPlayerState extends State<FlutterFlowAudioPlayer>
    with RouteAware {
  AssetsAudioPlayer? _assetsAudioPlayer;
  bool _subscribedRoute = false;
  double _playbackSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    openPlayer();
  }

  Future openPlayer() async {
    _assetsAudioPlayer ??=
        AssetsAudioPlayer.withId(generateRandomAlphaNumericString());
    if (_assetsAudioPlayer?.playlist != null) {
      _assetsAudioPlayer!.playlist!.replaceAt(0, (oldAudio) => widget.audio);
    } else {
      await _assetsAudioPlayer!.open(
        Playlist(audios: [widget.audio]),
        autoStart: false,
        playInBackground: widget.playInBackground,
      );
    }
  }

  @override
  void dispose() {
    if (_subscribedRoute) {
      routeObserver.unsubscribe(this);
    }
    _assetsAudioPlayer?.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(FlutterFlowAudioPlayer old) {
    super.didUpdateWidget(old);
    final changed = old.audio.path != widget.audio.path ||
        old.audio.audioType != widget.audio.audioType;
    final isPlaying = _assetsAudioPlayer?.isPlaying.value ?? false;
    if (changed && !isPlaying) {
      openPlayer();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.pauseOnNavigate && ModalRoute.of(context) is PageRoute) {
      _subscribedRoute = true;
      routeObserver.subscribe(this, ModalRoute.of(context)!);
    }
  }

  @override
  void didPushNext() {
    if (widget.pauseOnNavigate) {
      _assetsAudioPlayer?.pause();
    }
  }

  Duration currentPosition(RealtimePlayingInfos infos) =>
      infos.currentPosition.ensureFinite;
  Duration duration(RealtimePlayingInfos infos) => infos.duration.ensureFinite;

  String playbackStateText(RealtimePlayingInfos infos) {
    final currentPositionString = durationToString(currentPosition(infos));
    final durationString = durationToString(duration(infos));
    return '$currentPositionString/$durationString';
  }

  Future<void> _setPlaybackSpeed(double speed) async {
    try {
      await _assetsAudioPlayer!.setPlaySpeed(speed);
      if (mounted) {
        setState(() => _playbackSpeed = speed);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not change playback speed: $error')),
        );
      }
    }
  }

  Widget _buildSpeedMenu() => PopupMenuButton<double>(
        tooltip: 'Playback speed',
        initialValue: _playbackSpeed,
        onSelected: _setPlaybackSpeed,
        itemBuilder: (context) => [
          for (final speed in _playbackSpeeds)
            PopupMenuItem<double>(
              value: speed,
              child: Row(
                children: [
                  SizedBox(
                    width: 52,
                    child: Text(
                      _formatPlaybackSpeed(speed),
                    ),
                  ),
                  if (speed == _playbackSpeed)
                    Icon(Icons.check_rounded,
                        size: 18, color: widget.playbackButtonColor),
                ],
              ),
            ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            _formatPlaybackSpeed(_playbackSpeed),
            style: widget.playbackDurationTextStyle,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) =>
      _assetsAudioPlayer!.builderRealtimePlayingInfos(
          builder: (context, infos) => PlayerBuilder.isPlaying(
              player: _assetsAudioPlayer!,
              builder: (context, isPlaying) {
                final childWidget = Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: widget.fillColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsetsDirectional.fromSTEB(
                                  15, 10, 0, 0),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.audio.metas.title ?? 'Audio Title',
                                    style: widget.titleTextStyle,
                                  ),
                                  Text(
                                    playbackStateText(infos),
                                    style: widget.playbackDurationTextStyle,
                                  )
                                ],
                              ),
                            ),
                          ),
                          if (widget.enablePlaybackEnhancements)
                            _buildSpeedMenu(),
                          if (widget.enablePlaybackEnhancements)
                            IconButton(
                              tooltip: 'Open waveform player',
                              onPressed: () => showDialog<void>(
                                context: context,
                                builder: (dialogContext) =>
                                    _ExpandedAudioWaveformPlayer(
                                  player: _assetsAudioPlayer!,
                                  audioPath: widget.audio.path,
                                  title: widget.audio.metas.title ?? 'Audio',
                                  titleTextStyle: widget.titleTextStyle,
                                  speed: _playbackSpeed,
                                  onSpeedChanged: _setPlaybackSpeed,
                                  fillColor: widget.fillColor,
                                  activeTrackColor: widget.activeTrackColor,
                                  inactiveTrackColor:
                                      widget.inactiveTrackColor ??
                                          const Color(0xFFC9D0D5),
                                  playbackButtonColor:
                                      widget.playbackButtonColor,
                                  durationTextStyle:
                                      widget.playbackDurationTextStyle,
                                ),
                              ),
                              icon: Icon(
                                Icons.open_in_full_rounded,
                                color: widget.playbackButtonColor,
                              ),
                            ),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(34),
                            child: Material(
                              color: Colors.transparent,
                              child: IconButton(
                                tooltip:
                                    isPlaying ? 'Pause audio' : 'Play audio',
                                onPressed: _assetsAudioPlayer!.playOrPause,
                                icon: Icon(
                                  (isPlaying)
                                      ? Icons.pause_circle_filled_rounded
                                      : Icons.play_circle_fill_rounded,
                                  color: widget.playbackButtonColor,
                                  size: 34,
                                ),
                                iconSize: 34,
                              ),
                            ),
                          ),
                        ],
                      ),
                      PositionSeekWidget(
                        currentPosition: currentPosition(infos),
                        duration: duration(infos),
                        seekTo: (to) {
                          _assetsAudioPlayer!.seek(to);
                        },
                        activeTrackColor: widget.activeTrackColor,
                        inactiveTrackColor: widget.inactiveTrackColor,
                      ),
                    ],
                  ),
                );
                return Material(
                    color: Colors.transparent,
                    elevation: widget.elevation,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: childWidget);
              }));
}

const List<double> _playbackSpeeds = [
  0.25,
  0.5,
  0.75,
  1.0,
  1.25,
  1.5,
  1.75,
  2.0,
];

String _formatPlaybackSpeed(double speed) =>
    '${speed.toStringAsFixed(2).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '')}x';

class _ExpandedAudioWaveformPlayer extends StatefulWidget {
  const _ExpandedAudioWaveformPlayer({
    required this.player,
    required this.audioPath,
    required this.title,
    required this.titleTextStyle,
    required this.speed,
    required this.onSpeedChanged,
    required this.fillColor,
    required this.activeTrackColor,
    required this.inactiveTrackColor,
    required this.playbackButtonColor,
    required this.durationTextStyle,
  });

  final AssetsAudioPlayer player;
  final String audioPath;
  final String title;
  final TextStyle titleTextStyle;
  final double speed;
  final ValueChanged<double> onSpeedChanged;
  final Color fillColor;
  final Color activeTrackColor;
  final Color inactiveTrackColor;
  final Color playbackButtonColor;
  final TextStyle durationTextStyle;

  @override
  State<_ExpandedAudioWaveformPlayer> createState() =>
      _ExpandedAudioWaveformPlayerState();
}

class _ExpandedAudioWaveformPlayerState
    extends State<_ExpandedAudioWaveformPlayer> {
  late Future<List<double>> _waveform;
  late double _speed;

  @override
  void initState() {
    super.initState();
    _waveform = loadAudioWaveform(widget.audioPath);
    _speed = widget.speed;
  }

  @override
  Widget build(BuildContext context) => Dialog(
        backgroundColor: widget.fillColor,
        insetPadding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: widget.player.builderRealtimePlayingInfos(
              builder: (context, infos) => PlayerBuilder.isPlaying(
                player: widget.player,
                builder: (context, isPlaying) {
                  final currentPosition = infos.currentPosition.ensureFinite;
                  final duration = infos.duration.ensureFinite;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.graphic_eq_rounded,
                              color: widget.playbackButtonColor, size: 26),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              widget.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: widget.titleTextStyle,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Close waveform player',
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      FutureBuilder<List<double>>(
                        future: _waveform,
                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            return _WaveformTimeline(
                              amplitudes: snapshot.data!,
                              position: currentPosition,
                              duration: duration,
                              activeColor: widget.activeTrackColor,
                              inactiveColor: widget.inactiveTrackColor,
                              onSeek: (position) =>
                                  widget.player.seek(position),
                            );
                          }
                          if (snapshot.hasError) {
                            return Column(
                              children: [
                                const Icon(Icons.graphic_eq_rounded, size: 34),
                                const SizedBox(height: 8),
                                const Text(
                                  'Waveform is unavailable on this device. '
                                  'Use the timeline below to navigate.',
                                  textAlign: TextAlign.center,
                                ),
                                TextButton.icon(
                                  onPressed: () => setState(() => _waveform =
                                      loadAudioWaveform(widget.audioPath)),
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: const Text('Try again'),
                                ),
                              ],
                            );
                          }
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 42),
                            child: Column(
                              children: [
                                CircularProgressIndicator(),
                                SizedBox(height: 12),
                                Text('Preparing waveform…'),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Text(durationToString(currentPosition),
                              style: widget.durationTextStyle),
                          Expanded(
                            child: PositionSeekWidget(
                              currentPosition: currentPosition,
                              duration: duration,
                              seekTo: widget.player.seek,
                              activeTrackColor: widget.activeTrackColor,
                              inactiveTrackColor: widget.inactiveTrackColor,
                            ),
                          ),
                          Text(durationToString(duration),
                              style: widget.durationTextStyle),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          PopupMenuButton<double>(
                            tooltip: 'Playback speed',
                            initialValue: _speed,
                            onSelected: (speed) {
                              widget.onSpeedChanged(speed);
                              if (mounted) setState(() => _speed = speed);
                            },
                            itemBuilder: (context) => [
                              for (final speed in _playbackSpeeds)
                                PopupMenuItem<double>(
                                  value: speed,
                                  child: Text(_formatPlaybackSpeed(speed)),
                                ),
                            ],
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                _formatPlaybackSpeed(_speed),
                                style: widget.durationTextStyle,
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          IconButton.filled(
                            tooltip: isPlaying ? 'Pause audio' : 'Play audio',
                            onPressed: widget.player.playOrPause,
                            icon: Icon(isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded),
                            iconSize: 32,
                            style: IconButton.styleFrom(
                              backgroundColor: widget.playbackButtonColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      );
}

class _WaveformTimeline extends StatefulWidget {
  const _WaveformTimeline({
    required this.amplitudes,
    required this.position,
    required this.duration,
    required this.activeColor,
    required this.inactiveColor,
    required this.onSeek,
  });

  final List<double> amplitudes;
  final Duration position;
  final Duration duration;
  final Color activeColor;
  final Color inactiveColor;
  final ValueChanged<Duration> onSeek;

  @override
  State<_WaveformTimeline> createState() => _WaveformTimelineState();
}

class _WaveformTimelineState extends State<_WaveformTimeline> {
  Duration? _dragPosition;

  Duration _positionAt(double dx, double width) {
    if (width <= 0 || widget.duration <= Duration.zero) return Duration.zero;
    final progress = (dx / width).clamp(0.0, 1.0);
    return Duration(
      milliseconds: (widget.duration.inMilliseconds * progress).round(),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final position = _dragPosition ?? widget.position;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) =>
                widget.onSeek(_positionAt(details.localPosition.dx, width)),
            onHorizontalDragStart: (details) => setState(() {
              _dragPosition = _positionAt(details.localPosition.dx, width);
            }),
            onHorizontalDragUpdate: (details) => setState(() {
              _dragPosition = _positionAt(details.localPosition.dx, width);
            }),
            onHorizontalDragEnd: (_) {
              final seekPosition = _dragPosition;
              setState(() => _dragPosition = null);
              if (seekPosition != null) widget.onSeek(seekPosition);
            },
            child: SizedBox(
              width: width,
              height: 132,
              child: CustomPaint(
                painter: _WaveformTimelinePainter(
                  amplitudes: widget.amplitudes,
                  progress: widget.duration.inMilliseconds == 0
                      ? 0
                      : (position.inMilliseconds /
                              widget.duration.inMilliseconds)
                          .clamp(0.0, 1.0),
                  activeColor: widget.activeColor,
                  inactiveColor: widget.inactiveColor,
                ),
              ),
            ),
          );
        },
      );
}

class _WaveformTimelinePainter extends CustomPainter {
  const _WaveformTimelinePainter({
    required this.amplitudes,
    required this.progress,
    required this.activeColor,
    required this.inactiveColor,
  });

  final List<double> amplitudes;
  final double progress;
  final Color activeColor;
  final Color inactiveColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (amplitudes.isEmpty) return;
    final barStep = size.width / amplitudes.length;
    final playedUntil = size.width * progress;
    final playedPaint = Paint()..color = activeColor;
    final remainingPaint = Paint()
      ..color = inactiveColor.withValues(alpha: 0.68);
    for (var i = 0; i < amplitudes.length; i++) {
      final barHeight = (amplitudes[i].clamp(0.035, 1.0) * size.height)
          .clamp(5.0, size.height);
      final left = i * barStep;
      final barRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          left + barStep * 0.18,
          (size.height - barHeight) / 2,
          math.max(1.0, barStep * 0.62),
          barHeight,
        ),
        const Radius.circular(3),
      );
      canvas.drawRRect(
        barRect,
        left < playedUntil ? playedPaint : remainingPaint,
      );
    }
    final playheadPaint = Paint()
      ..color = activeColor
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(playedUntil, 0),
      Offset(playedUntil, size.height),
      playheadPaint,
    );
    canvas.drawCircle(
      Offset(playedUntil, size.height / 2),
      5,
      Paint()..color = activeColor,
    );
  }

  @override
  bool shouldRepaint(covariant _WaveformTimelinePainter oldDelegate) =>
      oldDelegate.amplitudes != amplitudes ||
      oldDelegate.progress != progress ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.inactiveColor != inactiveColor;
}

class PositionSeekWidget extends StatefulWidget {
  const PositionSeekWidget({
    required this.currentPosition,
    required this.duration,
    required this.seekTo,
    required this.activeTrackColor,
    this.inactiveTrackColor,
  });

  final Duration currentPosition;
  final Duration duration;
  final Function(Duration) seekTo;
  final Color activeTrackColor;
  final Color? inactiveTrackColor;

  @override
  _PositionSeekWidgetState createState() => _PositionSeekWidgetState();
}

class _PositionSeekWidgetState extends State<PositionSeekWidget> {
  late Duration _visibleValue;
  bool listenOnlyUserInteraction = false;
  double get percent => widget.duration.inMilliseconds == 0
      ? 0
      : _visibleValue.inMilliseconds / widget.duration.inMilliseconds;

  @override
  void initState() {
    super.initState();
    _visibleValue = widget.currentPosition;
  }

  @override
  void didUpdateWidget(PositionSeekWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listenOnlyUserInteraction) {
      _visibleValue = widget.currentPosition;
    }
  }

  @override
  Widget build(BuildContext context) => SliderTheme(
        data: SliderTheme.of(context).copyWith(
          activeTrackColor: widget.activeTrackColor,
          inactiveTrackColor:
              widget.inactiveTrackColor ?? const Color(0xFFC9D0D5),
          trackShape: const FlutterFlowRoundedRectSliderTrackShape(),
          trackHeight: 6.0,
          thumbShape: SliderComponentShape.noThumb,
          overlayColor: const Color(0xFF57636C).withAlpha(32),
          overlayShape: const RoundSliderOverlayShape(overlayRadius: 12.0),
        ),
        child: Slider(
          min: 0,
          max: math.max(1.0, widget.duration.inMilliseconds.toDouble()),
          value: widget.duration.inMilliseconds == 0
              ? 0
              : math.min(1.0, percent) *
                  widget.duration.inMilliseconds.toDouble(),
          onChangeEnd: (newValue) => setState(() {
            listenOnlyUserInteraction = false;
            widget.seekTo(_visibleValue);
          }),
          onChanged: widget.duration.inMilliseconds == 0
              ? null
              : (newValue) => setState(() =>
                  _visibleValue = Duration(milliseconds: newValue.floor())),
          onChangeStart: widget.duration.inMilliseconds == 0
              ? null
              : (_) => setState(() => listenOnlyUserInteraction = true),
        ),
      );
}

String durationToString(Duration duration) {
  String twoDigits(int n) => (n >= 10) ? '$n' : '0$n';

  final twoDigitMinutes =
      twoDigits(duration.inMinutes.remainder(Duration.minutesPerHour).toInt());
  final twoDigitSeconds = twoDigits(
      duration.inSeconds.remainder(Duration.secondsPerMinute).toInt());
  return '$twoDigitMinutes:$twoDigitSeconds';
}

class FlutterFlowRoundedRectSliderTrackShape extends SliderTrackShape
    with BaseSliderTrackShape {
  /// Create a slider track that draws two rectangles with rounded outer edges.
  const FlutterFlowRoundedRectSliderTrackShape();

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    Offset? secondaryOffset,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    bool isDiscrete = false,
    bool isEnabled = false,
    double additionalActiveTrackHeight = 0,
  }) {
    assert(context != null);
    assert(offset != null);
    assert(parentBox != null);
    assert(sliderTheme != null);
    assert(sliderTheme.disabledActiveTrackColor != null);
    assert(sliderTheme.disabledInactiveTrackColor != null);
    assert(sliderTheme.activeTrackColor != null);
    assert(sliderTheme.inactiveTrackColor != null);
    assert(sliderTheme.thumbShape != null);
    assert(enableAnimation != null);
    assert(textDirection != null);
    assert(thumbCenter != null);
    // If the slider [SliderThemeData.trackHeight] is less than or equal to 0,
    // then it makes no difference whether the track is painted or not,
    // therefore the painting  can be a no-op.
    if (sliderTheme.trackHeight == null || sliderTheme.trackHeight! <= 0) {
      return;
    }

    // Assign the track segment paints, which are leading: active and
    // trailing: inactive.
    final ColorTween activeTrackColorTween = ColorTween(
        begin: sliderTheme.disabledActiveTrackColor,
        end: sliderTheme.activeTrackColor);
    final ColorTween inactiveTrackColorTween = ColorTween(
        begin: sliderTheme.disabledInactiveTrackColor,
        end: sliderTheme.inactiveTrackColor);
    final Paint activePaint = Paint()
      ..color = activeTrackColorTween.evaluate(enableAnimation)!;
    final Paint inactivePaint = Paint()
      ..color = inactiveTrackColorTween.evaluate(enableAnimation)!;
    final Paint leftTrackPaint = activePaint;
    final Paint rightTrackPaint = inactivePaint;

    final Rect trackRect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    const Radius trackRadius = Radius.circular(2.0);
    const Radius activeTrackRadius = Radius.circular(2.0);

    context.canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        thumbCenter.dx - activeTrackRadius.x,
        trackRect.top,
        trackRect.right,
        trackRect.bottom,
        topRight: trackRadius,
        bottomRight: trackRadius,
        topLeft: activeTrackRadius,
        bottomLeft: activeTrackRadius,
      ),
      rightTrackPaint,
    );
    context.canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        trackRect.left,
        trackRect.top - (additionalActiveTrackHeight / 2),
        thumbCenter.dx,
        trackRect.bottom + (additionalActiveTrackHeight / 2),
        topLeft: activeTrackRadius,
        bottomLeft: activeTrackRadius,
        topRight: trackRadius,
        bottomRight: trackRadius,
      ),
      leftTrackPaint,
    );
  }
}

String generateRandomAlphaNumericString() {
  const chars = 'abcdefghijklmnopqrstuvwxyz1234567890';
  return String.fromCharCodes(Iterable.generate(
      8, (_) => chars.codeUnits[math.Random().nextInt(chars.length)]));
}

extension _AudioPlayerDurationExtensions on Duration {
  Duration get ensureFinite => inMicroseconds.isFinite ? this : Duration.zero;
}
