import 'dart:math' as math;
import 'package:flutter/material.dart';

/// 老式 CRT 电视机动态横纹扫描线 + 滚动刷新亮带 + 微微闪烁滤镜
class CrtScanlineOverlay extends StatefulWidget {
  final Widget child;
  final double scanlineOpacity;
  final double barOpacity;
  final Duration cycleDuration;
  final bool enabled;

  const CrtScanlineOverlay({
    super.key,
    required this.child,
    this.scanlineOpacity = 0.28,
    this.barOpacity = 0.16,
    this.cycleDuration = const Duration(milliseconds: 3600),
    this.enabled = true,
  });

  @override
  State<CrtScanlineOverlay> createState() => _CrtScanlineOverlayState();
}

class _CrtScanlineOverlayState extends State<CrtScanlineOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.cycleDuration);
    if (widget.enabled) {
      _ctrl.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant CrtScanlineOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled && !_ctrl.isAnimating) {
      _ctrl.repeat();
    } else if (!widget.enabled && _ctrl.isAnimating) {
      _ctrl.stop();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (context, _) {
              return CustomPaint(
                painter: _CrtPainter(
                  phase: _ctrl.value,
                  scanlineOpacity: widget.scanlineOpacity,
                  barOpacity: widget.barOpacity,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CrtPainter extends CustomPainter {
  final double phase;
  final double scanlineOpacity;
  final double barOpacity;

  _CrtPainter({
    required this.phase,
    required this.scanlineOpacity,
    required this.barOpacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. 静态缓慢漂移的老式电视水平暗纹（间距 3px，微幅竖向移动）
    final offset = (phase * 12.0) % 3.0;
    final linePaint = Paint()
      ..color = Colors.black.withValues(alpha: scanlineOpacity)
      ..strokeWidth = 1.1;
    for (double y = -3.0 + offset; y < h; y += 3.0) {
      canvas.drawLine(Offset(0, y), Offset(w, y), linePaint);
    }

    // 2. 自上而下移动的 CRT 刷新亮带（主光带 + 次级干扰细线）
    final barY = (phase * (h + 56.0)) - 28.0;
    final barRect = Rect.fromLTWH(0, barY - 22, w, 44);
    final barPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          const Color(0xFFFF2E43).withValues(alpha: barOpacity * 0.65),
          Colors.white.withValues(alpha: barOpacity * 0.48),
          const Color(0xFFFF2E43).withValues(alpha: barOpacity * 0.45),
          Colors.transparent,
        ],
      ).createShader(barRect);
    canvas.drawRect(barRect, barPaint);

    // 3. 偶发水平跟踪干扰线（随相位周期出现）
    final glitchTrigger = math.sin(phase * math.pi * 14);
    if (glitchTrigger > 0.92) {
      final gy = ((phase * 317.0) % 1.0) * h;
      final glitchPaint = Paint()
        ..color = const Color(0xFFFF4D62).withValues(alpha: 0.28)
        ..strokeWidth = 1.4;
      canvas.drawLine(Offset(0, gy), Offset(w, gy), glitchPaint);
    }

    // 4. 微妙的 CRT 弧面暗角
    final vignette = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.85,
        colors: [
          Colors.transparent,
          Colors.black.withValues(alpha: 0.34),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, vignette);
  }

  @override
  bool shouldRepaint(covariant _CrtPainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.scanlineOpacity != scanlineOpacity ||
      oldDelegate.barOpacity != barOpacity;
}
