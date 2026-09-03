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

// FlutterFlow Custom Widget
// Name: DanzingOgWaveWidget
// Width: double.infinity
// Height: 140
//
// Pubspec dependencies required:
//   flutter_animate: ^4.5.0
//
// This recreates the HTML animated wave banner including:
// - Animated gradient background
// - Layered moving waves
// - Lavender shimmer
// - Diagonal light streak
// - Glowing text
// - Smooth canvas-style animation
//
// Import in FlutterFlow custom widget editor:
//
// import 'dart:math' as math;
// import 'dart:ui' as ui;
// import 'package:flutter/material.dart';

import 'index.dart'; // Imports other custom widgets

import 'dart:math' as math;
import 'dart:ui' as ui;

class DanZingOGWave extends StatefulWidget {
  const DanZingOGWave({
    super.key,
    this.width,
    this.height,
  });

  final double? width;
  final double? height;

  @override
  State<DanZingOGWave> createState() => _DanZingOGWaveState();
}

class _DanZingOGWaveState extends State<DanZingOGWave>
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
              painter: _DanZingOGPainter(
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

class _DanZingOGPainter extends CustomPainter {
  final double t1;
  final double t2;
  final double t3;

  _DanZingOGPainter({
    required this.t1,
    required this.t2,
    required this.t3,
  });

  // Midnight blue → deep purple ombre palette
  static const Color midnightNavy = Color(0xFF050818); // near-black navy
  static const Color deepBlue = Color(0xFF0D1B4B); // midnight blue
  static const Color royalBlue = Color(0xFF1A2980); // rich royal blue
  static const Color indigoPurple = Color(0xFF3B1F8C); // indigo bridge
  static const Color deepPurple = Color(0xFF5B0F8E); // deep purple
  static const Color richViolet = Color(0xFF3D0066); // darkest violet

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // ── Animated background — slowly breathes with t3 ────────────────────
    final lerpT3 = (math.sin(t3 * math.pi * 2) + 1) / 2;
    final angle = math.pi * (0.52 + 0.06 * lerpT3);
    final cosA = math.cos(angle);
    final sinA = math.sin(angle);

    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment(cosA, sinA),
        end: Alignment(-cosA, -sinA),
        colors: [
          midnightNavy,
          deepBlue,
          royalBlue,
          indigoPurple,
          deepPurple,
          richViolet,
        ],
        stops: const [0.0, 0.18, 0.38, 0.58, 0.78, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    // Very subtle dark vignette so text reads cleanly
    final overlayPaint = Paint()..color = Colors.black.withOpacity(0.15);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), overlayPaint);

    // ── Wave 1 — royal blue / indigo swell ───────────────────────────────
    _drawWave(
      canvas: canvas,
      size: size,
      t: t1,
      amplitude: h * 0.35,
      frequency: 1.2,
      phaseOffset: 0.0,
      yBase: h * 0.52,
      color1: royalBlue.withOpacity(0.55),
      color2: indigoPurple.withOpacity(0.45),
      gradientAngle: math.pi * (0.3 + 0.1 * math.sin(t2 * math.pi * 2)),
    );

    // ── Wave 2 — deep purple underbelly ──────────────────────────────────
    _drawWave(
      canvas: canvas,
      size: size,
      t: t2,
      amplitude: h * 0.28,
      frequency: 0.9,
      phaseOffset: math.pi * 0.7,
      yBase: h * 0.65,
      color1: deepPurple.withOpacity(0.48),
      color2: richViolet.withOpacity(0.32),
      gradientAngle: math.pi * (0.15 + 0.08 * math.cos(t1 * math.pi * 2)),
    );

    // ── White/lavender shimmer on top ─────────────────────────────────────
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

    // Lavender-tinted shimmer to complement the purple tones
    final shimmerPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withOpacity(0.0),
          const Color(0xFFCBB8FF).withOpacity(0.50),
          Colors.white.withOpacity(0.65),
          const Color(0xFFCBB8FF).withOpacity(0.50),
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
          const Color(0xFFB39DFF).withOpacity(0.22),
          Colors.white.withOpacity(0.26),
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
      textDirection: ui.TextDirection.ltr,
    )..layout();

    // ── "OG" — smaller line with wide tracking ────────────────────────────
    final smallFontSize = h * 0.18;
    final smallPainter = TextPainter(
      text: TextSpan(
        text: 'OG',
        style: TextStyle(
          color: Colors.white.withOpacity(0.92),
          fontSize: smallFontSize,
          fontWeight: FontWeight.w700,
          fontFamily: 'Garet',
          letterSpacing: smallFontSize * 0.55,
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

    // Draw "OG" centered below
    smallPainter.paint(
      canvas,
      Offset(
        (w - smallPainter.width) / 2,
        startY + bigPainter.height + lineGap,
      ),
    );
  }

  @override
  bool shouldRepaint(_DanZingOGPainter old) =>
      old.t1 != t1 || old.t2 != t2 || old.t3 != t3;
}
// Set your widget name, define your parameter, and then add the
// boilerplate code using the green button on the right!
// Set your widget name, define your parameter, and then add the
// boilerplate code using the green button on the right!
