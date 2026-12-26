import 'package:flutter/material.dart';

/// 四角 L 型准星科技边框，营造冷峻的红色超算终端质感
class HudFrame extends StatelessWidget {
  final Widget child;
  final Color color;
  final double cornerLength;
  final double strokeWidth;

  const HudFrame({
    super.key,
    required this.child,
    required this.color,
    this.cornerLength = 10,
    this.strokeWidth = 1.6,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _HudCornerPainter(
        color: color,
        cornerLength: cornerLength,
        strokeWidth: strokeWidth,
      ),
      child: child,
    );
  }
}

class _HudCornerPainter extends CustomPainter {
  final Color color;
  final double cornerLength;
  final double strokeWidth;

  _HudCornerPainter({
    required this.color,
    required this.cornerLength,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final l = cornerLength;
    final w = size.width;
    final h = size.height;

    // Top-left
    canvas.drawLine(const Offset(0, 0), Offset(l, 0), p);
    canvas.drawLine(const Offset(0, 0), Offset(0, l), p);
    // Top-right
    canvas.drawLine(Offset(w, 0), Offset(w - l, 0), p);
    canvas.drawLine(Offset(w, 0), Offset(w, l), p);
    // Bottom-left
    canvas.drawLine(Offset(0, h), Offset(l, h), p);
    canvas.drawLine(Offset(0, h), Offset(0, h - l), p);
    // Bottom-right
    canvas.drawLine(Offset(w, h), Offset(w - l, h), p);
    canvas.drawLine(Offset(w, h), Offset(w, h - l), p);
  }

  @override
  bool shouldRepaint(covariant _HudCornerPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.cornerLength != cornerLength ||
      oldDelegate.strokeWidth != strokeWidth;
}
