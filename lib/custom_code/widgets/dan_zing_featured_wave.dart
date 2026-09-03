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

import 'dart:math' as math;
import 'dart:ui' as ui;

class DanZingFeaturedWave extends StatefulWidget {
  const DanZingFeaturedWave({
    super.key,
    this.width,
    this.height,
  });

  final double? width;
  final double? height;

  @override
  State<DanZingFeaturedWave> createState() => _DanZingFeaturedWaveState();
}

class _DanZingFeaturedWaveState extends State<DanZingFeaturedWave>
    with TickerProviderStateMixin {
  late AnimationController _controller1;
  late AnimationController _controller2;
  late AnimationController _controller3;

  @override
  void initState() {
    super.initState();
    _controller1 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _controller2 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();

    _controller3 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller1.dispose();
    _controller2.dispose();
    _controller3.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width ?? 300,
      height: widget.height ?? 140,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AnimatedBuilder(
          animation:
              Listenable.merge([_controller1, _controller2, _controller3]),
          builder: (context, _) {
            return CustomPaint(
              painter: _DanZingFeaturedPainter(
                t1: _controller1.value,
                t2: _controller2.value,
                t3: _controller3.value,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DanZingFeaturedPainter extends CustomPainter {
  final double t1;
  final double t2;
  final double t3;

  _DanZingFeaturedPainter({
    required this.t1,
    required this.t2,
    required this.t3,
  });

  // Instagram ombre palette
  // Bottom-left: warm yellow-orange → orange → magenta → purple → top-right: deep blue-purple
  static const Color igYellow = Color(0xFFFEDA77); // #FEDA77
  static const Color igOrange = Color(0xFFF58529); // #F58529
  static const Color igRed = Color(0xFFDD2A7B); // #DD2A7B  (magenta-pink)
  static const Color igPurple = Color(0xFF8134AF); // #8134AF
  static const Color igDeepBlue = Color(0xFF515BD4); // #515BD4

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // ── Animated background — IG ombre shifts slowly with t3 ─────────────
    final lerpT3 = (math.sin(t3 * math.pi * 2) + 1) / 2;

    // Blend the gradient angle gently over time
    final angle = math.pi * (0.55 + 0.08 * lerpT3); // ~bottom-left to top-right
    final cosA = math.cos(angle);
    final sinA = math.sin(angle);

    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment(cosA, sinA),
        end: Alignment(-cosA, -sinA),
        colors: [
          igYellow,
          igOrange,
          igRed,
          igPurple,
          igDeepBlue,
        ],
        stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    // Subtle dark overlay so waves and text read clearly
    final overlayPaint = Paint()..color = Colors.black.withOpacity(0.18);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), overlayPaint);

    // ── Wave 1 — semi-transparent magenta/purple swell ────────────────────
    _drawWave(
      canvas: canvas,
      size: size,
      t: t1,
      amplitude: h * 0.35,
      frequency: 1.2,
      phaseOffset: 0.0,
      yBase: h * 0.52,
      color1: igRed.withOpacity(0.45),
      color2: igPurple.withOpacity(0.38),
      gradientAngle: math.pi * (0.3 + 0.1 * math.sin(t2 * math.pi * 2)),
    );

    // ── Wave 2 — deeper blue/purple underbelly ────────────────────────────
    _drawWave(
      canvas: canvas,
      size: size,
      t: t2,
      amplitude: h * 0.28,
      frequency: 0.9,
      phaseOffset: math.pi * 0.7,
      yBase: h * 0.65,
      color1: igDeepBlue.withOpacity(0.42),
      color2: igPurple.withOpacity(0.30),
      gradientAngle: math.pi * (0.15 + 0.08 * math.cos(t1 * math.pi * 2)),
    );

    // ── White shimmer on top ──────────────────────────────────────────────
    _drawShimmer(canvas: canvas, size: size, t: t1, t2: t2);

    // ── Diagonal light streak ─────────────────────────────────────────────
    _drawLightStreak(canvas: canvas, size: size, t: t3);

    // ── Text overlay ──────────────────────────────────────────────────────
    _drawText(canvas: canvas, size: size);
  }

  void _drawWave({
    required Canvas canvas,
    required Size size,
    required double t,
    required double amplitude,
    required double frequency,
    required double phaseOffset,
    required double yBase,
    required Color color1,
    required Color color2,
    required double gradientAngle,
  }) {
    final w = size.width;
    final h = size.height;
    final path = Path();
    final phase = t * math.pi * 2 + phaseOffset;

    path.moveTo(0, h);

    for (double x = 0; x <= w; x += 1.5) {
      final progress = x / w;
      final y = yBase -
          amplitude *
              math.sin(frequency * math.pi * 2 * progress + phase) *
              math.sin(math.pi * progress * 0.8 + 0.2);
      path.lineTo(x, y);
    }

    path.lineTo(w, h);
    path.close();

    final cx = w * 0.5 + w * 0.3 * math.cos(gradientAngle);
    final cy = h * 0.5 + h * 0.3 * math.sin(gradientAngle);
    final paint = Paint()
      ..shader = RadialGradient(
        center: Alignment(
          (cx / w) * 2 - 1,
          (cy / h) * 2 - 1,
        ),
        radius: 1.2,
        colors: [color1, color2, color1.withOpacity(0.06)],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawPath(path, paint);
  }

  void _drawShimmer({
    required Canvas canvas,
    required Size size,
    required double t,
    required double t2,
  }) {
    final w = size.width;
    final h = size.height;
    final phase = t * math.pi * 2;
    final path = Path();
    final yBase = h * (0.38 + 0.08 * math.sin(t2 * math.pi * 2));

    path.moveTo(0, yBase + 8);
    for (double x = 0; x <= w; x += 1.5) {
      final progress = x / w;
      final y = yBase + 6 * math.sin(3.5 * math.pi * progress + phase);
      path.lineTo(x, y);
    }
    for (double x = w; x >= 0; x -= 1.5) {
      final progress = x / w;
      final y =
          yBase - 2 + 4 * math.sin(3.5 * math.pi * progress + phase + 0.3);
      path.lineTo(x, y);
    }
    path.close();

    final shimmerPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withOpacity(0.0),
          Colors.white.withOpacity(0.50),
          Colors.white.withOpacity(0.65),
          Colors.white.withOpacity(0.50),
          Colors.white.withOpacity(0.0),
        ],
        stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawPath(path, shimmerPaint);
  }

  void _drawLightStreak({
    required Canvas canvas,
    required Size size,
    required double t,
  }) {
    final w = size.width;
    final h = size.height;

    final streakProgress = (t + 0.3) % 1.0;
    final x1 = -w * 0.3 + w * 1.6 * streakProgress;
    final y1 = h * 0.1;
    final x2 = x1 + w * 0.45;
    final y2 = h * 0.95;

    final streakPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withOpacity(0.0),
          Colors.white.withOpacity(0.20),
          Colors.white.withOpacity(0.24),
          Colors.white.withOpacity(0.0),
        ],
        stops: const [0.0, 0.4, 0.6, 1.0],
      ).createShader(Rect.fromLTWH(x1, y1, x2 - x1, y2 - y1))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final path = Path()
      ..moveTo(x1, y1)
      ..lineTo(x1 + 40, y1)
      ..lineTo(x2 + 40, y2)
      ..lineTo(x2, y2)
      ..close();

    canvas.drawPath(path, streakPaint);
  }

  void _drawText({
    required Canvas canvas,
    required Size size,
  }) {
    final w = size.width;
    final h = size.height;

    // Pulsing glow driven by t1
    final glowPulse = (math.sin(t1 * math.pi * 4) + 1) / 2;
    final glowRadius = 8.0 + 6.0 * glowPulse;

    // ── "danZING" — large bold line ───────────────────────────────────────
    final bigFontSize = h * 0.32;
    final bigPainter = TextPainter(
      text: TextSpan(
        // Split into two spans to mix font weights on danZING vs Featured
        children: [
          TextSpan(
            text: 'danZING',
            style: TextStyle(
              color: Colors.white,
              fontSize: bigFontSize,
              fontWeight: FontWeight.w900,
              fontFamily: 'Garet',
              letterSpacing: bigFontSize * 0.02,
              shadows: [
                Shadow(
                  color: Colors.white.withOpacity(0.95),
                  blurRadius: glowRadius,
                ),
                Shadow(
                  color: Colors.white.withOpacity(0.55),
                  blurRadius: glowRadius * 2.8,
                ),
              ],
            ),
          ),
        ],
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();

    // ── "Featured" — smaller line ─────────────────────────────────────────
    final smallFontSize = h * 0.18;
    final smallPainter = TextPainter(
      text: TextSpan(
        text: 'Featured',
        style: TextStyle(
          color: Colors.white.withOpacity(0.92),
          fontSize: smallFontSize,
          fontWeight: FontWeight.w700,
          fontFamily: 'Garet',
          letterSpacing: smallFontSize * 0.18,
          shadows: [
            Shadow(
              color: Colors.white.withOpacity(0.9),
              blurRadius: glowRadius * 0.8,
            ),
            Shadow(
              color: Colors.white.withOpacity(0.45),
              blurRadius: glowRadius * 2.2,
            ),
          ],
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();

    // ── Vertical centering ────────────────────────────────────────────────
    const lineGap = 2.0;
    final totalHeight = bigPainter.height + lineGap + smallPainter.height;
    final startY = (h - totalHeight) / 2;

    // Draw "danZING" centered
    bigPainter.paint(
      canvas,
      Offset((w - bigPainter.width) / 2, startY),
    );

    // Draw "Featured" centered below
    smallPainter.paint(
      canvas,
      Offset(
        (w - smallPainter.width) / 2,
        startY + bigPainter.height + lineGap,
      ),
    );
  }

  @override
  bool shouldRepaint(_DanZingFeaturedPainter old) =>
      old.t1 != t1 || old.t2 != t2 || old.t3 != t3;
}
// Set your widget name, define your parameter, and then add the
// boilerplate code using the green button on the right!
// Set your widget name, define your parameter, and then add the
// boilerplate code using the green button on the right!
