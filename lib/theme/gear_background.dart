import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'app_theme.dart';

/// Fond commun à toute l'application : dégradé sombre + engrenages discrets.
class GearBackground extends StatelessWidget {
  final Widget child;

  const GearBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.bgTop, AppColors.bgBottom],
            ),
          ),
        ),
        const RepaintBoundary(child: CustomPaint(painter: _GearsPainter())),
        child,
      ],
    );
  }
}

class _GearsPainter extends CustomPainter {
  const _GearsPainter();

  // (x, y, rayon, dents, rotation) : x et y en fraction de l'écran,
  // rayon en fraction du plus petit côté.
  static const _gears = <(double, double, double, int, double)>[
    (0.10, 0.95, 0.30, 14, 0.0),
    (0.36, 1.05, 0.20, 12, 0.15),
    (0.00, 0.60, 0.13, 10, 0.1),
    (1.00, 0.05, 0.17, 12, 0.3),
    (0.97, 0.50, 0.12, 10, 0.0),
    (0.80, 1.02, 0.14, 12, 0.2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final fill = Paint()..color = Colors.white.withAlpha(16);
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Colors.white.withAlpha(22);

    for (final g in _gears) {
      canvas.save();
      canvas.translate(size.width * g.$1, size.height * g.$2);
      canvas.rotate(g.$5);
      final path = _gearPath(s * g.$3, g.$4);
      canvas.drawPath(path, fill);
      canvas.drawPath(path, edge);
      canvas.restore();
    }
  }

  /// Engrenage centré sur l'origine : dents + trou central + 6 trous.
  Path _gearPath(double outer, int teeth) {
    final root = outer * 0.84;
    final pitch = 2 * math.pi / teeth;
    final rootHalf = pitch * 0.28;
    final tipHalf = pitch * 0.15;
    Offset p(double r, double a) => Offset(math.cos(a), math.sin(a)) * r;

    final tipRect = Rect.fromCircle(center: Offset.zero, radius: outer);
    final rootRect = Rect.fromCircle(center: Offset.zero, radius: root);
    final body = Path();
    for (var i = 0; i < teeth; i++) {
      final t = i * pitch;
      final start = p(root, t - rootHalf);
      if (i == 0) body.moveTo(start.dx, start.dy);
      final tipStart = p(outer, t - tipHalf);
      body.lineTo(tipStart.dx, tipStart.dy);
      body.arcTo(tipRect, t - tipHalf, 2 * tipHalf, false);
      final rootEnd = p(root, t + rootHalf);
      body.lineTo(rootEnd.dx, rootEnd.dy);
      body.arcTo(rootRect, t + rootHalf, pitch - 2 * rootHalf, false);
    }
    body.close();

    final holes = Path()
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: root * 0.25));
    for (var i = 0; i < 6; i++) {
      holes.addOval(Rect.fromCircle(
        center: p(root * 0.62, i * math.pi / 3),
        radius: root * 0.13,
      ));
    }
    return Path.combine(PathOperation.difference, body, holes);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}