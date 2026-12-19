import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../theme/gear_background.dart'; // ADAPTER : chemin réel

/// 0 = Engrenages (votre GearBackground), 1 = Robotique, 2 = Circuits, 3 = Vagues
class AppBackground extends StatelessWidget {
  final Widget child;
  final int? index; // pour les miniatures
  final bool? dark; // pour les miniatures

  const AppBackground({super.key, required this.child, this.index, this.dark});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsProvider>();
    final i = index ?? s.backgroundIndex;
    final isDark = dark ?? s.isDark;

    if (i == 0) {
      return GearBackground(child: child); // ADAPTER si le paramètre diffère
    }

    final top = isDark ? const Color(0xFF2E3A44) : const Color(0xFFEAF1F7);
    final bottom = isDark ? const Color(0xFF1B242B) : const Color(0xFFD5E2EE);
    final line = isDark ? const Color(0xFF9FB0BD) : const Color(0xFF3E5468);

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: i == 3
                  ? [
                      isDark ? const Color(0xFF1D4E7A) : const Color(0xFF9CC4EA),
                      isDark ? const Color(0xFF14324D) : const Color(0xFF4C9BD6),
                    ]
                  : [top, bottom],
            ),
          ),
        ),
        if (i == 1) CustomPaint(painter: _ArmPainter(line.withAlpha(90))),
        if (i == 2) CustomPaint(painter: _CircuitPainter(line.withAlpha(70))),
        if (i == 3) CustomPaint(painter: _WavePainter()),
        child,
      ],
    );
  }
}

class _ArmPainter extends CustomPainter {
  final Color color;
  _ArmPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = max(2.0, size.shortestSide * 0.035);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = color;

    final base = Offset(w * 0.72, h * 0.9);
    final j1 = Offset(w * 0.72, h * 0.6);
    final j2 = Offset(w * 0.5, h * 0.38);
    final tip = Offset(w * 0.42, h * 0.58);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: base, width: w * 0.24, height: h * 0.07),
        Radius.circular(stroke),
      ),
      fill,
    );
    canvas.drawLine(base, j1, p);
    canvas.drawLine(j1, j2, p);
    canvas.drawLine(j2, tip, p);
    canvas.drawCircle(j1, stroke * 1.2, fill);
    canvas.drawCircle(j2, stroke * 1.2, fill);
    canvas.drawLine(tip, tip + Offset(-w * 0.04, h * 0.09), p);
    canvas.drawLine(tip, tip + Offset(w * 0.04, h * 0.09), p);
  }

  @override
  bool shouldRepaint(covariant _ArmPainter old) => old.color != color;
}

class _CircuitPainter extends CustomPainter {
  final Color color;
  _CircuitPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = Random(7);
    final line = Paint()
      ..color = color
      ..strokeWidth = max(1.0, size.shortestSide * 0.012)
      ..style = PaintingStyle.stroke;
    final dot = Paint()..color = color;
    for (var n = 0; n < 22; n++) {
      var x = rnd.nextDouble() * size.width;
      var y = rnd.nextDouble() * size.height;
      final path = Path()..moveTo(x, y);
      for (var k = 0; k < 3; k++) {
        if (k.isEven) {
          x += (rnd.nextDouble() - 0.5) * size.width * 0.4;
        } else {
          y += (rnd.nextDouble() - 0.5) * size.height * 0.2;
        }
        path.lineTo(x, y);
      }
      canvas.drawPath(path, line);
      canvas.drawCircle(Offset(x, y), max(1.5, size.shortestSide * 0.02), dot);
    }
  }

  @override
  bool shouldRepaint(covariant _CircuitPainter old) => old.color != color;
}

class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    for (var k = 0; k < 3; k++) {
      final path = Path()..moveTo(0, size.height);
      final baseY = size.height * (0.5 + 0.14 * k);
      for (double x = 0; x <= size.width; x += 4) {
        final y = baseY +
            sin(x / size.width * 2 * pi * 1.5 + k * 1.2) * size.height * 0.07;
        path.lineTo(x, y);
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(
        path,
        Paint()..color = Colors.white.withAlpha(28 + k * 10),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter old) => false;
}