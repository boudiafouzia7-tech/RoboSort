import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Écran d’accueil : un grand engrenage gris au centre. Au toucher, il tourne
/// puis l’écran s’ouvre horizontalement (deux moitiés opaques qui glissent
/// vers l’extérieur) et révèle [child] (l’écran principal de l’application).
class SplashScreen extends StatefulWidget {
  final Widget child;

  const SplashScreen({super.key, required this.child});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const Color _bg = Color(0xFF263238); // fond plein, non transparent

  late final AnimationController _ctrl;
  late final Animation<double> _spin;
  late final Animation<double> _open;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() => _done = true);
        }
      });
    // 0 → 40 % : l’engrenage tourne ; 45 → 100 % : les deux moitiés s’écartent.
    _spin = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.0, 0.4, curve: Curves.easeInOut),
    );
    _open = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.45, 1.0, curve: Curves.easeInOutCubic),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _start() {
    if (_ctrl.value == 0 && !_ctrl.isAnimating) _ctrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (!_done)
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, c) {
                final w = c.maxWidth;
                final h = c.maxHeight;
                return AnimatedBuilder(
                  animation: _ctrl,
                  builder: (context, _) {
                    final dx = _open.value * (w / 2);
                    final angle = _spin.value * math.pi / 2;
                    return Stack(
                      children: [
                        Positioned(
                          left: -dx,
                          top: 0,
                          width: w / 2,
                          height: h,
                          child: _half(left: true, w: w, h: h, angle: angle),
                        ),
                        Positioned(
                          left: w / 2 + dx,
                          top: 0,
                          width: w / 2,
                          height: h,
                          child: _half(left: false, w: w, h: h, angle: angle),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
      ],
    );
  }

  /// Une moitié : on dessine l’écran complet puis on n’en garde que la moitié.
  Widget _half({
    required bool left,
    required double w,
    required double h,
    required double angle,
  }) {
    const seam = BorderSide(color: Colors.black87, width: 2);
    return Container(
      color: _bg,
      foregroundDecoration: BoxDecoration(
        border: left ? const Border(right: seam) : const Border(left: seam),
      ),
      child: ClipRect(
        child: OverflowBox(
          alignment: left ? Alignment.centerLeft : Alignment.centerRight,
          minWidth: w,
          maxWidth: w,
          minHeight: h,
          maxHeight: h,
          child: _Cover(width: w, angle: angle, onTap: _start),
        ),
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  final double width;
  final double angle;
  final VoidCallback onTap;

  const _Cover({
    required this.width,
    required this.angle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final gearSize = math.min(width * 0.75, 320.0);
    return Container(
      color: const Color(0xFF263238),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: onTap,
              child: Transform.rotate(
                angle: angle,
                child: SizedBox(
                  width: gearSize,
                  height: gearSize,
                  child: CustomPaint(painter: _GearPainter()),
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Touchez l’engrenage',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
                letterSpacing: 1,
                decoration: TextDecoration.none,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Engrenage en métal brossé : dents, trous d’allègement, axe, biseau, ombre.
class _GearPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final outer = size.width / 2 * 0.94;
    final root = outer * 0.80;
    const teeth = 12;
    final pitch = 2 * math.pi / teeth;
    final rootHalf = pitch * 0.30;
    final tipHalf = pitch * 0.17;

    Offset p(double r, double a) => c + Offset(math.cos(a), math.sin(a)) * r;

    // 1. Contour avec dents
    final tipRect = Rect.fromCircle(center: c, radius: outer);
    final rootRect = Rect.fromCircle(center: c, radius: root);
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

    // 2. Trous d’allègement + trou d’axe
    final holes = Path();
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3 + math.pi / 6;
      holes.addOval(Rect.fromCircle(center: p(root * 0.62, a), radius: root * 0.16));
    }
    final axle = Path()..addOval(Rect.fromCircle(center: c, radius: root * 0.14));
    final face = Path.combine(
      PathOperation.difference,
      Path.combine(PathOperation.difference, body, holes),
      axle,
    );

    // 3. Ombre portée
    canvas.drawShadow(face, Colors.black, 12, true);

    // 4. Métal brossé (dégradé conique)
    final metal = Paint()
      ..shader = const SweepGradient(
        colors: [
          Color(0xFFE6E6E6),
          Color(0xFF8E8E8E),
          Color(0xFFD8D8D8),
          Color(0xFF7A7A7A),
          Color(0xFFE0E0E0),
          Color(0xFF909090),
          Color(0xFFE6E6E6),
        ],
      ).createShader(Rect.fromCircle(center: c, radius: outer));
    canvas.drawPath(face, metal);

    // 5. Biseau : bord clair en haut à gauche, sombre en bas à droite
    final bevel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white70, Colors.black54],
      ).createShader(Rect.fromCircle(center: c, radius: outer));
    canvas.drawPath(face, bevel);

    // 6. Anneaux gravés (sombre + clair = effet de creux)
    final dark = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.black38;
    final light = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.white54;
    canvas.drawCircle(c, root * 0.90, dark);
    canvas.drawCircle(c, root * 0.90 + 2, light);
    canvas.drawCircle(c, root * 0.32, dark);
    canvas.drawCircle(c, root * 0.32 + 2, light);

    // 7. Bords des trous et de l’axe
    final holeEdge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = Colors.black54;
    canvas.drawPath(holes, holeEdge);
    canvas.drawPath(axle, holeEdge..strokeWidth = 3.5);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}