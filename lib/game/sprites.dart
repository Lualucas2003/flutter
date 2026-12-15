import 'dart:math' as math;
import 'dart:ui';

/// Desenhos dos personagens e itens. Tudo é feito com formas simples,
/// sem imagens externas.
class Sprites {
  static final _fill = Paint()..isAntiAlias = true;
  static final _stroke = Paint()
    ..isAntiAlias = true
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  static const hairColor = Color(0xFFFF8FC0);
  static const hairShade = Color(0xFFE0609E);
  static const skin = Color(0xFFFFE2D2);
  static const eyeColor = Color(0xFF6A3FB5);
  static const navy = Color(0xFF2E3A7A);
  static const ribbon = Color(0xFFE8344E);

  /// Hana, a heroína. [x] é o centro e [y] a base dos pés.
  /// [pose]: 0 parada, 1 correndo, 2 no ar.
  static void heroine(
    Canvas c,
    double x,
    double y, {
    required int facing,
    required double time,
    required double runTime,
    required int pose,
    required double vy,
    double scale = 1,
  }) {
    c.save();
    c.translate(x, y);
    c.scale(facing * scale, scale);

    final run = pose == 1 ? math.sin(runTime * 16) : 0.0;
    final bob = pose == 1
        ? -math.sin(runTime * 32).abs() * 1.5
        : (pose == 0 ? math.sin(time * 3) * 0.6 : 0.0);
    final air = pose == 2;
    final hairSwing = air
        ? (vy < 0 ? 6.0 : -6.0)
        : (pose == 1 ? 4 + run * 2 : math.sin(time * 2.4) * 1.5);

    c.translate(0, bob);

    // Rabos de cavalo atrás da cabeça
    _fill.color = hairShade;
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.translate(side * 9 - 2, -36);
      c.rotate(side * 0.35 + (-hairSwing * 0.05));
      final tail = Path()
        ..moveTo(0, 0)
        ..cubicTo(side * 10, 4, side * 12 + hairSwing * -0.6, 16,
            side * 4 - hairSwing, 22)
        ..cubicTo(side * 6, 14, side * 2, 6, 0, 0);
      c.drawPath(tail, _fill);
      c.restore();
    }

    // Pernas
    _stroke
      ..color = skin
      ..strokeWidth = 4;
    final legSwing = air ? 0.0 : run * 6;
    final lFoot = Offset(-3 + legSwing, air ? -3 : 0);
    final rFoot = Offset(3 - legSwing, air ? -1 : 0);
    c.drawLine(const Offset(-3, -11), lFoot, _stroke);
    c.drawLine(const Offset(3, -11), rFoot, _stroke);
    // Meias e sapatos
    _stroke
      ..color = const Color(0xFF2B2B3A)
      ..strokeWidth = 4.4;
    c.drawLine(lFoot.translate(0, -4), lFoot, _stroke);
    c.drawLine(rFoot.translate(0, -4), rFoot, _stroke);
    _fill.color = const Color(0xFF7A3B2E);
    c.drawOval(Rect.fromCenter(center: lFoot.translate(1.5, 0.5), width: 7, height: 3.5), _fill);
    c.drawOval(Rect.fromCenter(center: rFoot.translate(1.5, 0.5), width: 7, height: 3.5), _fill);

    // Saia plissada
    final skirtFlare = air ? 3.0 : 0.0;
    final skirt = Path()
      ..moveTo(-6, -17)
      ..lineTo(6, -17)
      ..lineTo(9 + skirtFlare, -9)
      ..lineTo(-9 - skirtFlare, -9)
      ..close();
    _fill.color = navy;
    c.drawPath(skirt, _fill);
    _stroke
      ..color = const Color(0xFF1E2759)
      ..strokeWidth = 0.8;
    for (final px in [-4.0, 0.0, 4.0]) {
      c.drawLine(Offset(px, -16), Offset(px * 1.4, -9.5), _stroke);
    }

    // Braço de trás
    final armSwing = air ? -0.9 : (pose == 1 ? -run * 0.9 : 0.15);
    _drawArm(c, const Offset(-3, -24), armSwing, back: true);

    // Blusa de marinheiro
    final shirt = RRect.fromRectAndCorners(
      const Rect.fromLTWH(-6.5, -27, 13, 11),
      topLeft: const Radius.circular(4),
      topRight: const Radius.circular(4),
    );
    _fill.color = const Color(0xFFFDFDFD);
    c.drawRRect(shirt, _fill);
    final collar = Path()
      ..moveTo(-6.5, -26)
      ..lineTo(-2, -26)
      ..lineTo(0, -21)
      ..lineTo(2, -26)
      ..lineTo(6.5, -26)
      ..lineTo(6.5, -23)
      ..lineTo(0, -19)
      ..lineTo(-6.5, -23)
      ..close();
    _fill.color = navy;
    c.drawPath(collar, _fill);
    // Laço vermelho
    _fill.color = ribbon;
    final bow = Path()
      ..moveTo(0, -20.5)
      ..lineTo(-3.5, -22.5)
      ..lineTo(-3, -18.5)
      ..close()
      ..moveTo(0, -20.5)
      ..lineTo(3.5, -22.5)
      ..lineTo(3, -18.5)
      ..close();
    c.drawPath(bow, _fill);
    c.drawCircle(const Offset(0, -20.5), 1.3, _fill);

    // Braço da frente
    _drawArm(c, const Offset(3, -24), -armSwing, back: false);

    // Cabeça
    const head = Offset(1, -35);
    _fill.color = skin;
    c.drawOval(Rect.fromCenter(center: head, width: 21, height: 20), _fill);

    // Olhos grandes de anime
    final blink = (time % 3.7) < 0.12;
    for (final ex in [2.5, 8.6]) {
      final eye = Offset(ex, -34);
      final far = ex < 5;
      final ew = far ? 3.6 : 4.4;
      if (blink) {
        _stroke
          ..color = const Color(0xFF3A2550)
          ..strokeWidth = 1.2;
        c.drawLine(eye.translate(-ew / 2, 0), eye.translate(ew / 2, 0), _stroke);
        continue;
      }
      final r = Rect.fromCenter(center: eye, width: ew, height: 6.4);
      _fill.color = const Color(0xFF2A1840);
      c.drawOval(r, _fill);
      _fill.shader = Gradient.linear(
        r.topCenter,
        r.bottomCenter,
        [eyeColor, const Color(0xFFC99BFF)],
      );
      c.drawOval(r.deflate(0.7), _fill);
      _fill.shader = null;
      _fill.color = const Color(0xFFFFFFFF);
      c.drawCircle(eye.translate(-0.6, -1.4), 1.1, _fill);
      c.drawCircle(eye.translate(0.8, 1.6), 0.5, _fill);
      // Cílios
      _stroke
        ..color = const Color(0xFF2A1840)
        ..strokeWidth = 1.1;
      c.drawArc(r.inflate(0.3), math.pi * 1.05, math.pi * 0.95, false, _stroke);
    }

    // Bochechas e boca
    _fill.color = const Color(0x66FF6F91);
    c.drawOval(Rect.fromCenter(center: const Offset(10.2, -29.6), width: 3.6, height: 1.8), _fill);
    c.drawOval(Rect.fromCenter(center: const Offset(1.5, -29.6), width: 3, height: 1.6), _fill);
    _stroke
      ..color = const Color(0xFF9E3D57)
      ..strokeWidth = 0.9;
    if (air) {
      _fill.color = const Color(0xFF9E3D57);
      c.drawOval(Rect.fromCenter(center: const Offset(6.6, -28.4), width: 1.8, height: 2), _fill);
    } else {
      c.drawArc(Rect.fromCenter(center: const Offset(6.6, -29.2), width: 2.6, height: 2),
          0.2, 2.6, false, _stroke);
    }

    // Cabelo: topo e franja
    _fill.color = hairColor;
    final hair = Path()
      ..moveTo(-9.5, -32)
      ..cubicTo(-11, -46, 10, -50, 12.4, -38)
      ..lineTo(12, -36.5)
      ..lineTo(9.8, -38.8)
      ..lineTo(8.2, -36)
      ..lineTo(6, -39.2)
      ..lineTo(4.2, -36.4)
      ..lineTo(2, -39.6)
      ..lineTo(0, -36)
      ..lineTo(-2.4, -38)
      ..lineTo(-4, -30)
      ..lineTo(-7, -28)
      ..close();
    c.drawPath(hair, _fill);
    // Mecha lateral
    final lock = Path()
      ..moveTo(11.4, -37)
      ..quadraticBezierTo(13.5, -31, 11.4, -26)
      ..quadraticBezierTo(11, -31, 9.6, -36)
      ..close();
    c.drawPath(lock, _fill);
    // Brilho do cabelo
    _stroke
      ..color = const Color(0xAAFFFFFF)
      ..strokeWidth = 1.2;
    c.drawArc(Rect.fromCenter(center: const Offset(1, -42), width: 12, height: 5),
        3.6, 1.2, false, _stroke);

    // Presilha de flor de cerejeira
    _flower(c, const Offset(-5, -44), 3.2, const Color(0xFFFFFFFF), ribbon);

    c.restore();
  }

  static void _drawArm(Canvas c, Offset shoulder, double swing, {required bool back}) {
    final hand = shoulder + Offset(math.sin(swing) * 8, math.cos(swing) * 8);
    _stroke
      ..color = back ? const Color(0xFFE9E9F2) : const Color(0xFFFDFDFD)
      ..strokeWidth = 3.6;
    final elbow = Offset.lerp(shoulder, hand, 0.5)!;
    c.drawLine(shoulder, elbow, _stroke);
    _stroke.color = back ? const Color(0xFFF2CDBE) : skin;
    c.drawLine(elbow, hand, _stroke);
  }

  /// Flor de sakura de cinco pétalas.
  static void _flower(Canvas c, Offset center, double r, Color petal, Color middle,
      [double rotation = 0]) {
    _fill.color = petal;
    for (var i = 0; i < 5; i++) {
      final a = rotation + i * math.pi * 2 / 5 - math.pi / 2;
      c.drawCircle(center + Offset(math.cos(a), math.sin(a)) * r * 0.75, r * 0.6, _fill);
    }
    _fill.color = middle;
    c.drawCircle(center, r * 0.35, _fill);
  }

  /// Pétala colecionável (flor rosa girando).
  static void petal(Canvas c, double x, double y, double time) {
    final bob = math.sin(time * 3 + x * 0.05) * 2.5;
    final glow = Paint()
      ..color = const Color(0x55FFFFFF)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    c.drawCircle(Offset(x, y + bob), 9, glow);
    _flower(c, Offset(x, y + bob), 8, const Color(0xFFFFA6CB),
        const Color(0xFFFFE066), time * 1.5);
    _fill.color = const Color(0xFFFFD6E7);
    c.drawCircle(Offset(x - 2, y + bob - 3), 1.6, _fill);
  }

  static void heart(Canvas c, double x, double y, double size, Color color) {
    final s = size / 2;
    final p = Path()
      ..moveTo(x, y + s * 0.9)
      ..cubicTo(x - s * 1.6, y - s * 0.1, x - s * 0.8, y - s * 1.4, x, y - s * 0.5)
      ..cubicTo(x + s * 0.8, y - s * 1.4, x + s * 1.6, y - s * 0.1, x, y + s * 0.9)
      ..close();
    _fill.color = color;
    c.drawPath(p, _fill);
    _fill.color = const Color(0x88FFFFFF);
    c.drawCircle(Offset(x - s * 0.55, y - s * 0.45), s * 0.22, _fill);
  }

  /// Mochi-oni: um bolinho de arroz bravo com chifrinhos.
  static void mochi(Canvas c, Rect r, double t, int dir, {double squash = 0}) {
    final sq = math.sin(t * 10) * 1.2 + squash;
    final body = Rect.fromLTRB(r.left - sq, r.top + sq + 2, r.right + sq, r.bottom);
    // Sombra
    _fill.color = const Color(0x33000000);
    c.drawOval(Rect.fromCenter(center: Offset(r.center.dx, r.bottom), width: r.width, height: 4), _fill);
    // Chifres
    _fill.color = const Color(0xFFFFD36B);
    for (final hx in [-6.0, 6.0]) {
      final base = Offset(body.center.dx + hx, body.top + 3);
      c.drawPath(
          Path()
            ..moveTo(base.dx - 2.5, base.dy)
            ..lineTo(base.dx + hx * 0.15, base.dy - 7)
            ..lineTo(base.dx + 2.5, base.dy)
            ..close(),
          _fill);
    }
    _fill.shader = Gradient.linear(body.topCenter, body.bottomCenter,
        [const Color(0xFFF3E6FF), const Color(0xFFB794E8)]);
    c.drawRRect(
        RRect.fromRectAndCorners(body,
            topLeft: Radius.circular(body.width / 2),
            topRight: Radius.circular(body.width / 2),
            bottomLeft: const Radius.circular(6),
            bottomRight: const Radius.circular(6)),
        _fill);
    _fill.shader = null;
    // Olhos bravos
    final ey = body.top + body.height * 0.5;
    final cx = body.center.dx + dir * 2;
    _fill.color = const Color(0xFF2A1840);
    c.drawOval(Rect.fromCenter(center: Offset(cx - 4, ey), width: 3, height: 4), _fill);
    c.drawOval(Rect.fromCenter(center: Offset(cx + 4, ey), width: 3, height: 4), _fill);
    _stroke
      ..color = const Color(0xFF2A1840)
      ..strokeWidth = 1.2;
    c.drawLine(Offset(cx - 6, ey - 4), Offset(cx - 2, ey - 2.5), _stroke);
    c.drawLine(Offset(cx + 6, ey - 4), Offset(cx + 2, ey - 2.5), _stroke);
    _fill.color = const Color(0x55FF6F91);
    c.drawCircle(Offset(cx - 8, ey + 3), 2, _fill);
    c.drawCircle(Offset(cx + 8, ey + 3), 2, _fill);
  }

  /// Hitodama: um espírito de fogo azul que flutua.
  static void wisp(Canvas c, Rect r, double t) {
    final center = r.center;
    final glow = Paint()
      ..color = const Color(0x6648C6FF)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    c.drawCircle(center, 16, glow);
    final flick = math.sin(t * 12) * 2;
    final flame = Path()
      ..moveTo(center.dx, r.top - 10 + flick)
      ..cubicTo(center.dx + 14, center.dy - 4, center.dx + 13, r.bottom,
          center.dx, r.bottom)
      ..cubicTo(center.dx - 13, r.bottom, center.dx - 14, center.dy - 4,
          center.dx, r.top - 10 + flick)
      ..close();
    _fill.shader = Gradient.radial(center.translate(0, 4), 18,
        [const Color(0xFFFFFFFF), const Color(0xFF7FDBFF), const Color(0xFF3A6BFF)],
        [0, 0.4, 1]);
    c.drawPath(flame, _fill);
    _fill.shader = null;
    _fill.color = const Color(0xFF1C2A6B);
    c.drawCircle(center.translate(-4, 3), 2, _fill);
    c.drawCircle(center.translate(4, 3), 2, _fill);
    _stroke
      ..color = const Color(0xFF1C2A6B)
      ..strokeWidth = 1.2;
    c.drawArc(Rect.fromCenter(center: center.translate(0, 7), width: 5, height: 3),
        0, math.pi, false, _stroke);
  }

  /// Portal torii vermelho: a chegada da fase.
  static void torii(Canvas c, double x, double groundY, double t) {
    const red = Color(0xFFE23B3B);
    const dark = Color(0xFF2B1B1B);
    _fill.color = red;
    c.drawRect(Rect.fromLTWH(x - 34, groundY - 110, 9, 110), _fill);
    c.drawRect(Rect.fromLTWH(x + 25, groundY - 110, 9, 110), _fill);
    c.drawRect(Rect.fromLTWH(x - 42, groundY - 92, 84, 8), _fill);
    final top = Path()
      ..moveTo(x - 58, groundY - 118)
      ..quadraticBezierTo(x, groundY - 108, x + 58, groundY - 118)
      ..lineTo(x + 52, groundY - 106)
      ..quadraticBezierTo(x, groundY - 98, x - 52, groundY - 106)
      ..close();
    c.drawPath(top, _fill);
    _fill.color = dark;
    final cap = Path()
      ..moveTo(x - 62, groundY - 124)
      ..quadraticBezierTo(x, groundY - 113, x + 62, groundY - 124)
      ..lineTo(x + 58, groundY - 117)
      ..quadraticBezierTo(x, groundY - 107, x - 58, groundY - 117)
      ..close();
    c.drawPath(cap, _fill);
    c.drawRect(Rect.fromLTWH(x - 36, groundY - 8, 13, 8), _fill);
    c.drawRect(Rect.fromLTWH(x + 23, groundY - 8, 13, 8), _fill);
    // Plaquinha no meio
    _fill.color = dark;
    c.drawRect(Rect.fromLTWH(x - 6, groundY - 106, 12, 16), _fill);
    _fill.color = const Color(0xFFFFD36B);
    c.drawRect(Rect.fromLTWH(x - 4, groundY - 104, 8, 12), _fill);
    // Brilho convidativo
    final glow = Paint()
      ..color = Color.fromARGB((60 + 40 * math.sin(t * 3)).round(), 255, 230, 160)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    c.drawRect(Rect.fromLTWH(x - 24, groundY - 84, 48, 84), glow);
  }

  /// Lanterna de pedra que marca o ponto de retorno.
  static void lantern(Canvas c, double x, double groundY, bool active, double t) {
    _fill.color = const Color(0xFF8E8E9E);
    c.drawRect(Rect.fromLTWH(x - 3, groundY - 30, 6, 30), _fill);
    c.drawRect(Rect.fromLTWH(x - 8, groundY - 4, 16, 4), _fill);
    final box = Rect.fromLTWH(x - 9, groundY - 48, 18, 18);
    if (active) {
      final glow = Paint()
        ..color = Color.fromARGB((150 + 50 * math.sin(t * 5)).round(), 255, 200, 90)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
      c.drawCircle(box.center, 20, glow);
    }
    _fill.color = active ? const Color(0xFFFFE08A) : const Color(0xFF5E5E6E);
    c.drawRect(box, _fill);
    _stroke
      ..color = const Color(0xFF6E6E7E)
      ..strokeWidth = 2;
    c.drawRect(box, _stroke);
    _fill.color = const Color(0xFF6E6E7E);
    c.drawPath(
        Path()
          ..moveTo(x - 14, groundY - 48)
          ..lineTo(x, groundY - 58)
          ..lineTo(x + 14, groundY - 48)
          ..close(),
        _fill);
  }
}
