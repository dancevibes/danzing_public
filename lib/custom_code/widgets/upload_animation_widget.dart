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

import 'dart:math';

class UploadAnimationWidget extends StatefulWidget {
  const UploadAnimationWidget({Key? key, this.width, this.height})
      : super(key: key);

  final double? width;
  final double? height;

  @override
  State<UploadAnimationWidget> createState() => _UploadAnimationWidgetState();
}

class _UploadAnimationWidgetState extends State<UploadAnimationWidget>
    with TickerProviderStateMixin {
  late AnimationController _progressController;
  late AnimationController _waveController;
  late AnimationController _sweepController;

  int _currentStep = 0;
  String _label = 'Uploading';
  String _sub = 'Sending your file';
  double _noticeOpacity = 1.0;

  late List<_GeoShape> _shapes;

  final _stages = const [
    {'at': 0.0, 'label': 'Uploading', 'sub': 'Sending your file', 'step': 0},
    {
      'at': 0.55,
      'label': 'Processing',
      'sub': 'Preparing your video',
      'step': 1
    },
    {'at': 0.88, 'label': 'Uploaded', 'sub': 'File is ready', 'step': 2},
  ];

  @override
  void initState() {
    super.initState();

    _shapes = List.generate(22, (_) => _GeoShape(Random()));

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 7000),
    )
      ..addListener(_onTick)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() {
            _noticeOpacity = 0.0;
            _currentStep = 2;
            _label = 'Uploaded';
            _sub = 'File is ready';
          });
        }
      })
      ..forward();

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _sweepController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  void _onTick() {
    final p = _ease(_progressController.value);
    for (int i = _stages.length - 1; i >= 0; i--) {
      final at = _stages[i]['at'] as double;
      final step = _stages[i]['step'] as int;
      if (p >= at && _currentStep < step) {
        setState(() {
          _currentStep = step;
          _label = _stages[i]['label'] as String;
          _sub = _stages[i]['sub'] as String;
        });
        break;
      }
    }
  }

  double _ease(double x) => x < 0.5 ? 2 * x * x : 1 - pow(-2 * x + 2, 2) / 2;

  @override
  void dispose() {
    _progressController.dispose();
    _waveController.dispose();
    _sweepController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 480),
      decoration: BoxDecoration(
        color: const Color(0xFF08040F),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: Listenable.merge([_waveController, _sweepController]),
              builder: (_, __) => CustomPaint(
                painter: _BgPainter(
                    _waveController.value, _sweepController.value, _shapes),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: ShaderMask(
                    key: ValueKey(_label),
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [
                        Color(0xFF7C3AED),
                        Color(0xFFA78BFA),
                        Color(0xFF6366F1)
                      ],
                    ).createShader(bounds),
                    child: Text(
                      _label,
                      style: const TextStyle(
                        fontFamily: 'Syne',
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.0,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _sub,
                  style: TextStyle(
                    fontSize: 11,
                    color: const Color(0xFFA78BFA).withOpacity(0.4),
                    letterSpacing: 2.5,
                  ),
                ),
                const SizedBox(height: 40),
                AnimatedBuilder(
                  animation: _progressController,
                  builder: (_, __) => ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: _ease(_progressController.value),
                      minHeight: 2,
                      backgroundColor:
                          const Color(0xFF6366F1).withOpacity(0.12),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF7C3AED)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    Positioned(
                      left: 4,
                      right: 4,
                      top: 4,
                      child: Container(
                          height: 1,
                          color: const Color(0xFF6366F1).withOpacity(0.12)),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _dot(0, 'Upload'),
                        _dot(1, 'Processing'),
                        _dot(2, 'Uploaded'),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                AnimatedOpacity(
                  opacity: _noticeOpacity,
                  duration: const Duration(milliseconds: 600),
                  child: Text(
                    'Stay on this page until upload completes',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: const Color(0xFFA78BFA).withOpacity(0.25),
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dot(int index, String label) {
    final isActive = _currentStep == index;
    final isDone = _currentStep > index;
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            color: isDone
                ? const Color(0xFF4C1D95)
                : isActive
                    ? const Color(0xFF7C3AED)
                    : const Color(0xFF0D0820),
            border: Border.all(
              color: isDone
                  ? const Color(0xFF6366F1)
                  : isActive
                      ? const Color(0xFFA78BFA)
                      : const Color(0xFF6366F1).withOpacity(0.25),
              width: 1,
            ),
            boxShadow: isActive
                ? [
                    BoxShadow(
                        color: const Color(0xFF7C3AED).withOpacity(0.85),
                        blurRadius: 10,
                        spreadRadius: 1)
                  ]
                : [],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            letterSpacing: 1.0,
            color: isActive
                ? const Color(0xFFC4B5FD).withOpacity(0.85)
                : isDone
                    ? const Color(0xFFA78BFA).withOpacity(0.45)
                    : const Color(0xFFA78BFA).withOpacity(0.22),
          ),
        ),
      ],
    );
  }
}

class _BgPainter extends CustomPainter {
  final double waveT, sweepT;
  final List<_GeoShape> shapes;
  _BgPainter(this.waveT, this.sweepT, this.shapes);

  @override
  void paint(Canvas canvas, Size size) {
    final W = size.width, H = size.height;

    final gridPaint = Paint()
      ..color = const Color(0xFF6366F1).withOpacity(0.04)
      ..strokeWidth = 0.5;
    for (double x = 0; x < W; x += 48)
      canvas.drawLine(Offset(x, 0), Offset(x, H), gridPaint);
    for (double y = 0; y < H; y += 48)
      canvas.drawLine(Offset(0, y), Offset(W, y), gridPaint);

    final diagPaint = Paint()
      ..color = const Color(0xFF7C3AED).withOpacity(0.06)
      ..strokeWidth = 0.5;
    for (double i = -H; i < W + H; i += 96)
      canvas.drawLine(Offset(i, 0), Offset(i + H, H), diagPaint);

    final waveColors = [
      const Color(0xFF7C3AED),
      const Color(0xFF6366F1),
      const Color(0xFFA78BFA)
    ];
    final waveOp = [0.13, 0.09, 0.06];
    for (int w = 0; w < 3; w++) {
      final phase = waveT * 2 * pi + w * 1.2;
      final amp = 22.0 + w * 10;
      final yBase = H * (0.28 + w * 0.16);
      final path = Path()..moveTo(0, yBase);
      for (double x = 0; x <= W; x += 3) {
        path.lineTo(
            x,
            yBase +
                sin(x * 0.013 + phase) * amp +
                sin(x * 0.007 + phase * 0.8) * amp * 0.45);
      }
      canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = waveColors[w].withOpacity(waveOp[w])
            ..strokeWidth = 1.5);
    }

    final sweepX = sweepT * (W + 200) - 100;
    canvas.drawRect(
      Rect.fromLTWH(sweepX - 60, 0, 120, H),
      Paint()
        ..shader = LinearGradient(colors: [
          Colors.transparent,
          const Color(0xFF7C3AED).withOpacity(0.05),
          Colors.transparent
        ]).createShader(Rect.fromLTWH(sweepX - 60, 0, 120, H)),
    );

    for (final s in shapes) {
      s.update(W, H);
      canvas.save();
      canvas.translate(s.x, s.y);
      if (s.isDiamond) canvas.rotate(pi / 4);
      canvas.drawRect(
        Rect.fromCenter(
            center: Offset.zero, width: s.size * 2, height: s.size * 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = const Color(0xFFA78BFA).withOpacity(0.28)
          ..strokeWidth = 0.5,
      );
      canvas.restore();
    }

    const bS = 18.0, bO = 16.0;
    final bPaint = Paint()
      ..color = const Color(0xFF7C3AED).withOpacity(0.18)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
        Path()
          ..moveTo(bO + bS, bO)
          ..lineTo(bO, bO)
          ..lineTo(bO, bO + bS),
        bPaint);
    canvas.drawPath(
        Path()
          ..moveTo(W - bO - bS, bO)
          ..lineTo(W - bO, bO)
          ..lineTo(W - bO, bO + bS),
        bPaint);
    canvas.drawPath(
        Path()
          ..moveTo(bO + bS, H - bO)
          ..lineTo(bO, H - bO)
          ..lineTo(bO, H - bO - bS),
        bPaint);
    canvas.drawPath(
        Path()
          ..moveTo(W - bO - bS, H - bO)
          ..lineTo(W - bO, H - bO)
          ..lineTo(W - bO, H - bO - bS),
        bPaint);
  }

  @override
  bool shouldRepaint(_BgPainter old) => true;
}

class _GeoShape {
  double x, y, size, vx, vy;
  bool isDiamond;

  _GeoShape(Random rng)
      : x = rng.nextDouble() * 800,
        y = rng.nextDouble() * 500,
        size = rng.nextDouble() * 3 + 1,
        vx = (rng.nextDouble() - 0.5) * 0.25,
        vy = (rng.nextDouble() - 0.5) * 0.25,
        isDiamond = rng.nextBool();

  void update(double W, double H) {
    x += vx;
    y += vy;
    if (x < 0 || x > W) vx *= -1;
    if (y < 0 || y > H) vy *= -1;
  }
}
// Set your widget name, define your parameter, and then add the
// boilerplate code using the green button on the right!
