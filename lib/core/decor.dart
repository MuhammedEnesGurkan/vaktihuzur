import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Minimal mosque silhouette (same geometry as the app icon, see tool/make_assets.py).
class MosquePainter extends CustomPainter {
  MosquePainter(this.color, {this.crescent = gold});
  final Color color;
  final Color crescent;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    final u = size.width / 10;
    final cx = size.width / 2;
    final base = size.height;
    Rect r(double l, double t, double rr, double b) => Rect.fromLTRB(cx + l * u, base - t * u, cx + rr * u, base - b * u);
    Path tri(double x, double y0, double hw, double h) => Path()
      ..moveTo(cx + (x - hw) * u, base - y0 * u)
      ..lineTo(cx + (x + hw) * u, base - y0 * u)
      ..lineTo(cx + x * u, base - (y0 + h) * u)
      ..close();

    canvas.drawRect(r(-4.2, 1.1, 4.2, 0), p);
    canvas.drawRect(r(-2.6, 3.0, 2.6, 0), p);
    canvas.drawOval(r(-2.2, 5.4, 2.2, 2.2), p);
    canvas.drawPath(tri(0, 5.0, 0.9, 1.1), p);
    for (final s in [-1.0, 1.0]) {
      final x = s * 3.3;
      canvas.drawRect(r(x - 0.9, 1.9, x + 0.9, 0), p);
      canvas.drawOval(r(x - 0.9, 2.7, x + 0.9, 1.1), p);
      canvas.drawPath(tri(x, 2.55, 0.35, 0.55), p);
      final m = s * 4.6;
      canvas.drawRect(r(m - 0.32, 6.6, m + 0.32, 0), p);
      canvas.drawRect(r(m - 0.5, 5.0, m + 0.5, 4.75), p);
      canvas.drawPath(tri(m, 6.6, 0.32, 1.0), p);
    }
    // crescent: circle minus offset circle
    final c = Offset(cx, base - 6.75 * u);
    final moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: c, radius: 0.42 * u)),
      Path()..addOval(Rect.fromCircle(center: c + Offset(0.22 * u, -0.08 * u), radius: 0.42 * u)),
    );
    canvas.drawPath(moon, Paint()..color = crescent);
  }

  @override
  bool shouldRepaint(MosquePainter old) => old.color != color || old.crescent != crescent;
}

/// Very light 8-point-star lattice, the classic girih motif, drawn as outlines.
class PatternPainter extends CustomPainter {
  PatternPainter(this.color, {this.cell = 56});
  final Color color;
  final double cell;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final r = cell * 0.36;
    for (var y = 0.0; y < size.height + cell; y += cell) {
      for (var x = 0.0; x < size.width + cell; x += cell) {
        final c = Offset(x, y);
        for (final a in [0.0, math.pi / 4]) {
          final path = Path();
          for (var i = 0; i < 4; i++) {
            final t = a + i * math.pi / 2;
            final pt = c + Offset(math.cos(t) * r, math.sin(t) * r);
            i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
          }
          canvas.drawPath(path..close(), p);
        }
      }
    }
  }

  @override
  bool shouldRepaint(PatternPainter old) => old.color != color;
}

/// Emerald header used on Home and City screens.
class HeaderBackground extends StatelessWidget {
  const HeaderBackground({super.key, required this.child, this.showMosque = true});
  final Widget child;
  final bool showMosque;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark ? [const Color(0xFF173A2E), const Color(0xFF0E2119)] : [emerald, emeraldDeep],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: PatternPainter(Colors.white.withValues(alpha: 0.05)))),
            if (showMosque)
              Positioned(
                right: -10,
                bottom: 0,
                width: 190,
                height: 120,
                child: CustomPaint(painter: MosquePainter(Colors.white.withValues(alpha: 0.10), crescent: gold.withValues(alpha: 0.7))),
              ),
            child,
          ],
        ),
      ),
    );
  }
}

/// App logo: emerald rounded square, cream arch, mosque.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: emerald, borderRadius: BorderRadius.circular(size * 0.26)),
        alignment: Alignment.bottomCenter,
        padding: EdgeInsets.only(bottom: size * 0.16),
        child: Container(
          width: size * 0.6,
          height: size * 0.68,
          decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.vertical(top: Radius.circular(size * 0.3))),
          padding: EdgeInsets.fromLTRB(size * 0.04, 0, size * 0.04, size * 0.12),
          child: CustomPaint(painter: MosquePainter(emerald)),
        ),
      );
}
