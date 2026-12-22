import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/red_tech_theme.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinished;

  const SplashScreen({super.key, required this.onFinished});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _ringAnim;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _scanAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2500));
    _ringAnim = CurvedAnimation(parent: _ctrl, curve: const Interval(0.05, 0.72, curve: Curves.easeOutCubic));
    _logoScale = Tween<double>(begin: 0.78, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.28, 0.75, curve: Curves.easeOutBack)),
    );
    _logoOpacity = CurvedAnimation(parent: _ctrl, curve: const Interval(0.22, 0.58, curve: Curves.easeIn));
    _scanAnim = CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 1.0, curve: Curves.linear));

    _ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        widget.onFinished();
      }
    });
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _bootLine(double t) {
    if (t < 0.28) return '// INIT CPUPF-CORE  [-273.15°C]';
    if (t < 0.52) return '// HANDSHAKE -> 404 ... RETRYING';
    if (t < 0.78) return '// SIGNAL RESTORED · 东方红中枢在线';
    return '// 欢迎接入 · 长征机 (LOJI)';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RedTechTheme.obsidian,
      body: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final t = _ctrl.value;
          return Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: _RedTechBackdropPainter(progress: _ringAnim.value, scan: _scanAnim.value),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Opacity(
                      opacity: _logoOpacity.value,
                      child: Transform.scale(
                        scale: _logoScale.value,
                        child: Container(
                          width: 122,
                          height: 122,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: RedTechTheme.signalRed.withValues(alpha: 0.45 * _logoOpacity.value),
                                blurRadius: 34,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset('assets/icon/app_icon.jpg', fit: BoxFit.cover),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'THE LONG MARCH',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        letterSpacing: 5,
                        color: RedTechTheme.signalRed.withValues(alpha: math.min(1.0, t * 2.2)),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '长 征 机',
                      style: TextStyle(
                        fontSize: 28,
                        letterSpacing: 10,
                        fontWeight: FontWeight.w700,
                        color: RedTechTheme.textPrimary.withValues(alpha: _logoOpacity.value),
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: 220,
                      child: LinearProgressIndicator(
                        value: t,
                        minHeight: 2.5,
                        backgroundColor: RedTechTheme.borderSoft,
                        valueColor: const AlwaysStoppedAnimation<Color>(RedTechTheme.signalRed),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _bootLine(t),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11.5,
                        color: RedTechTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: 36,
                left: 0,
                right: 0,
                child: Text(
                  'SERVE THE PEOPLE // CPUPF v1.0',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 10.5,
                    letterSpacing: 2.4,
                    color: RedTechTheme.textMuted.withValues(alpha: _logoOpacity.value),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RedTechBackdropPainter extends CustomPainter {
  final double progress;
  final double scan;

  _RedTechBackdropPainter({required this.progress, required this.scan});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 44);
    final gridPaint = Paint()
      ..color = RedTechTheme.crimson.withValues(alpha: 0.06)
      ..strokeWidth = 1;

    const step = 36.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Expanding red orbital rings
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = RedTechTheme.signalRed.withValues(alpha: 0.35 * (1 - progress * 0.45));
    canvas.drawCircle(center, 74 + progress * 90, ringPaint);
    canvas.drawCircle(center, 58 + progress * 140, ringPaint..color = RedTechTheme.crimson.withValues(alpha: 0.18));

    // Rotating orbital arc
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = RedTechTheme.signalRed.withValues(alpha: 0.7);
    final rect = Rect.fromCircle(center: center, radius: 92);
    canvas.drawArc(rect, scan * math.pi * 2, math.pi * 0.48, false, arcPaint);
    canvas.drawArc(rect, scan * math.pi * 2 + math.pi, math.pi * 0.32, false, arcPaint);

    // Moving CRT scan beam
    final scanY = size.height * scan;
    final beamPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          RedTechTheme.signalRed.withValues(alpha: 0.16),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, scanY - 28, size.width, 56));
    canvas.drawRect(Rect.fromLTWH(0, scanY - 28, size.width, 56), beamPaint);
  }

  @override
  bool shouldRepaint(covariant _RedTechBackdropPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.scan != scan;
}
