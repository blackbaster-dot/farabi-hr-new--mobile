import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'i18n.dart';
import 'shell.dart';
import 'theme.dart';

/// The Cream preloader: the Farabi building drops in floor by floor.
class Splash extends StatefulWidget {
  const Splash({super.key});
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2300))..forward();
  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) {
        Navigator.of(context).pushReplacement(PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 700),
          pageBuilder: (_, __, ___) => const Shell(),
          transitionsBuilder: (_, a, __, child) {
            final c = CurvedAnimation(parent: a, curve: Curves.easeInOutCubic);
            return AnimatedBuilder(animation: c, builder: (_, __) => ClipPath(clipper: _Circle(c.value), child: child), child: child);
          },
        ));
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lines = isAr(context)
        ? const ['نفتح الطوابق…', 'نعدّ 1,472 موظفًا…', 'نراجع طلباتك…']
        : const ['opening the floors…', 'counting 1,472 people…', 'checking your requests…'];
    return Scaffold(
      backgroundColor: C.canvas,
      body: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          final li = math.min(lines.length - 1, (t * lines.length * 1.05).floor());
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(width: 200, height: 220, child: CustomPaint(painter: BuildingPainter(t))),
              const SizedBox(height: 22),
              Opacity(
                opacity: Curves.easeOut.transform(((t - .15) / .3).clamp(0.0, 1.0)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(gradient: C.darkGradient, borderRadius: BorderRadius.circular(10)),
                    child: const Text('ف', style: TextStyle(fontFamily: 'NaskhArabic', color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700, height: 1)),
                  ),
                  const SizedBox(width: 10),
                  Image.asset('assets/img/logo_ink.png', height: 18),
                ]),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 30,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 380),
                  transitionBuilder: (child, a) => FadeTransition(
                      opacity: a, child: SlideTransition(position: Tween(begin: const Offset(0, .5), end: Offset.zero).animate(a), child: child)),
                  child: Text(lines[li], key: ValueKey(li), style: Ty.hand(context, 24)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: 200,
                child: Row(children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: Stack(children: [
                        Container(height: 3, color: const Color(0xFFE6E2DA)),
                        FractionallySizedBox(
                          widthFactor: Curves.easeOut.transform(t),
                          child: Container(
                            height: 3,
                            decoration: const BoxDecoration(gradient: LinearGradient(colors: [C.orange, C.violet, C.teal, C.blue])),
                          ),
                        ),
                      ]),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(width: 36, child: Text('${(Curves.easeOut.transform(t) * 100).round()}%', textAlign: TextAlign.end, style: Ty.num(12, color: C.ink4))),
                ]),
              ),
            ]),
          );
        },
      ),
    );
  }
}

class _Circle extends CustomClipper<Path> {
  final double t;
  _Circle(this.t);
  @override
  Path getClip(Size s) {
    final r = math.sqrt(s.width * s.width + s.height * s.height) * t;
    return Path()..addOval(Rect.fromCircle(center: Offset(s.width / 2, s.height * .46), radius: math.max(r, 1)));
  }

  @override
  bool shouldReclip(covariant _Circle o) => o.t != t;
}

/// Isometric stack of floors in the four department colours. [t] runs 0 to 1.
class BuildingPainter extends CustomPainter {
  final double t;
  final double explode;
  BuildingPainter(this.t, {this.explode = 0});
  static const cols = [C.orange, C.violet, C.teal, C.blue];

  double _back(double x) {
    const c = 1.5;
    return (1 + (c + 1) * math.pow(x - 1, 3) + c * math.pow(x - 1, 2)).toDouble();
  }

  @override
  void paint(Canvas canvas, Size s) {
    const w = 6.0, d = 4.0, th = .32;
    final h = 1.55 + explode * .5;
    final sc = s.width / 9.2;
    const k = .866;
    final ox = s.width / 2 - (w - d) * k * sc / 2;
    final oy = s.height - (w + d) * .5 * sc - 6;
    Offset pt(double x, double y, double z) => Offset(ox + (x - y) * k * sc, oy + (x + y) * .5 * sc - z * sc);
    Path poly(List<List<double>> a) {
      final p = Path()..moveTo(pt(a[0][0], a[0][1], a[0][2]).dx, pt(a[0][0], a[0][1], a[0][2]).dy);
      for (final q in a.skip(1)) {
        final o = pt(q[0], q[1], q[2]);
        p.lineTo(o.dx, o.dy);
      }
      return p..close();
    }

    // ground shadow
    final g = pt(w / 2, d / 2, 0);
    canvas.drawOval(Rect.fromCenter(center: g.translate(0, 4), width: s.width * .9, height: s.width * .3),
        Paint()..color = C.ink.withOpacity(.08 * ((t - .1) / .4).clamp(0.0, 1.0)));
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8
      ..color = const Color(0xFFE3E0DA);
    for (int i = 0; i < 5; i++) {
      final start = .08 + i * .12;
      final raw = ((t - start) / .3).clamp(0.0, 1.0);
      if (raw <= 0) continue;
      final e = _back(raw);
      final dy = (1 - e) * -s.height * .45;
      final z = i * h;
      canvas.save();
      canvas.translate(0, dy);
      final roof = i == 4;
      final c = roof ? const Color(0xFFCBC6BC) : cols[i];
      final o = raw.clamp(0.0, 1.0);
      final paint = Paint()..isAntiAlias = true;
      if (!roof) {
        paint.color = c.withOpacity(.13 * o);
        canvas.drawPath(poly([[0, 0, z + th], [w, 0, z + th], [w, 0, z + h], [0, 0, z + h]]), paint);
        paint.color = c.withOpacity(.17 * o);
        canvas.drawPath(poly([[0, 0, z + th], [0, d, z + th], [0, d, z + h], [0, 0, z + h]]), paint);
      }
      paint.color = (roof ? const Color(0xFFD9D5CD) : Color.lerp(c, Colors.white, .15)!).withOpacity(o);
      canvas.drawPath(poly([[0, d, z], [w, d, z], [w, d, z + th], [0, d, z + th]]), paint);
      paint.color = c.withOpacity(o);
      canvas.drawPath(poly([[w, 0, z], [w, d, z], [w, d, z + th], [w, 0, z + th]]), paint);
      final top = poly([[0, 0, z + th], [w, 0, z + th], [w, d, z + th], [0, d, z + th]]);
      paint.color = const Color(0xFFFDFCFB).withOpacity(o);
      canvas.drawPath(top, paint);
      canvas.drawPath(top, edge..color = const Color(0xFFE3E0DA).withOpacity(o));
      if (!roof) {
        for (int j = 0; j < 5; j++) {
          final pr = ((t - (start + .25 + j * .03)) / .12).clamp(0.0, 1.0);
          if (pr <= 0) continue;
          final x = .9 + j * 1.1, y = 1.2 + (j % 2) * 1.5;
          final b = pt(x, y, z + th);
          final hh = sc * (.42 + ((j * 3 + i) % 3) * .08);
          final open = (j + i) % 4 == 3;
          final r = RRect.fromRectAndRadius(Rect.fromLTWH(b.dx - sc * .11, b.dy - hh - (1 - pr) * 6, sc * .22, hh), Radius.circular(sc * .11));
          if (open) {
            canvas.drawRRect(
                r,
                Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 1
                  ..color = c.withOpacity(pr));
          } else {
            canvas.drawRRect(r, Paint()..color = c.withOpacity(pr));
            canvas.drawCircle(Offset(b.dx, b.dy - hh - sc * .14 - (1 - pr) * 6), sc * .1, Paint()..color = const Color(0xFF2B2F38).withOpacity(pr));
          }
        }
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant BuildingPainter o) => o.t != t || o.explode != explode;
}
