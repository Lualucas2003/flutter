import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'game.dart';
import 'level.dart';
import 'sprites.dart';

/// Desenha o cenário em camadas com efeito de profundidade (paralaxe).
class Backdrop {
  static final _paint = Paint()..isAntiAlias = true;

  static void paint(Canvas c, Size size, LevelTheme theme, double cameraX,
      double scale, double time) {
    final rect = Offset.zero & size;
    _paint.shader = ui.Gradient.linear(rect.topCenter, rect.bottomCenter,
        [theme.skyTop, theme.skyBottom]);
    c.drawRect(rect, _paint);
    _paint.shader = null;

    final h = size.height;
    final w = size.width;

    if (theme.isNight) {
      final rng = math.Random(3);
      for (var i = 0; i < 70; i++) {
        final sx = (rng.nextDouble() * w * 1.5 - cameraX * scale * 0.02) % w;
        final sy = rng.nextDouble() * h * 0.55;
        final tw = 0.5 + 0.5 * math.sin(time * 2 + i);
        _paint.color = Color.fromARGB((120 + 135 * tw).round(), 255, 255, 240);
        c.drawCircle(Offset(sx, sy), 0.8 + rng.nextDouble() * 1.2, _paint);
      }
    }

    // Sol ou lua
    final sunPos = Offset(w * 0.78, h * 0.22);
    final glow = Paint()
      ..color = theme.celestial.withValues(alpha: 0.5)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, h * 0.06);
    c.drawCircle(sunPos, h * 0.1, glow);
    _paint.color = theme.celestial;
    c.drawCircle(sunPos, h * 0.075, _paint);
    if (theme.isNight) {
      _paint.color = theme.skyTop.withValues(alpha: 0.9);
      c.drawCircle(sunPos.translate(h * 0.03, -h * 0.015), h * 0.065, _paint);
    }

    // Nuvens
    _paint.color = Color.fromARGB(theme.isNight ? 40 : 150, 255, 255, 255);
    for (var i = 0; i < 5; i++) {
      final cx = ((i * 260.0 + time * 8) - cameraX * scale * 0.05) % (w + 300) - 150;
      final cy = h * (0.12 + (i % 3) * 0.08);
      final s = h * 0.05;
      c.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: s * 4, height: s), _paint);
      c.drawOval(Rect.fromCenter(center: Offset(cx + s, cy - s * 0.4), width: s * 2.4, height: s * 1.2), _paint);
    }

    // Montanha grande ao fundo, com neve no topo
    final far = cameraX * scale * 0.08;
    _mountainRow(c, size, far, theme.farMountain, h * 0.62, h * 0.34, 520, snow: true);
    // Colinas mais perto com cerejeiras
    final near = cameraX * scale * 0.25;
    _hills(c, size, near, theme.nearHill, h * 0.78, time, theme.isNight);
  }

  static void _mountainRow(Canvas c, Size size, double offset, Color color,
      double baseY, double peakH, double spacing,
      {bool snow = false}) {
    final start = -(offset % spacing) - spacing;
    for (var x = start; x < size.width + spacing; x += spacing) {
      final idx = ((x + offset) / spacing).round();
      final ph = peakH * (0.75 + 0.25 * ((idx * 37) % 5) / 4);
      final peak = Offset(x + spacing / 2, baseY - ph);
      final path = Path()
        ..moveTo(x - spacing * 0.2, size.height)
        ..lineTo(x - spacing * 0.2, baseY)
        ..lineTo(peak.dx, peak.dy)
        ..lineTo(x + spacing * 1.2, baseY)
        ..lineTo(x + spacing * 1.2, size.height)
        ..close();
      _paint.color = color;
      c.drawPath(path, _paint);
      if (snow) {
        final slopeL = (spacing * 0.7) / ph;
        final capH = ph * 0.22;
        final cap = Path()
          ..moveTo(peak.dx, peak.dy)
          ..lineTo(peak.dx + capH * slopeL, peak.dy + capH)
          ..lineTo(peak.dx + capH * slopeL * 0.4, peak.dy + capH * 0.8)
          ..lineTo(peak.dx, peak.dy + capH * 1.05)
          ..lineTo(peak.dx - capH * slopeL * 0.4, peak.dy + capH * 0.8)
          ..lineTo(peak.dx - capH * slopeL, peak.dy + capH)
          ..close();
        _paint.color = const Color(0xF0FFFFFF);
        c.drawPath(cap, _paint);
      }
    }
  }

  static void _hills(Canvas c, Size size, double offset, Color color,
      double baseY, double time, bool night) {
    const spacing = 300.0;
    final start = -(offset % spacing) - spacing;
    final path = Path()..moveTo(start, size.height);
    for (var x = start; x <= size.width + spacing; x += spacing / 2) {
      final idx = ((x + offset) / (spacing / 2)).round();
      final y = baseY - (idx.isEven ? 30.0 : 8.0);
      path.quadraticBezierTo(x - spacing / 4, y - 20, x, y);
    }
    path
      ..lineTo(size.width + spacing, size.height)
      ..close();
    _paint.color = color;
    c.drawPath(path, _paint);

    // Cerejeiras
    for (var x = start; x < size.width + spacing; x += spacing) {
      final idx = ((x + offset) / spacing).round();
      if (idx % 2 != 0) continue;
      final tx = x + 120;
      final ty = baseY - 20;
      _paint.color = night ? const Color(0xFF3B2A40) : const Color(0xFF7A4A3A);
      c.drawRect(Rect.fromLTWH(tx - 4, ty - 40, 8, 44), _paint);
      final blossom = night ? const Color(0xFFB07AB8) : const Color(0xFFFFB7D5);
      final light = night ? const Color(0xFFD7A3DD) : const Color(0xFFFFD6E7);
      for (final o in const [
        Offset(0, -58), Offset(-22, -46), Offset(22, -46), Offset(-12, -66),
        Offset(14, -68), Offset(0, -40),
      ]) {
        _paint.color = blossom;
        c.drawCircle(Offset(tx, ty) + o, 18, _paint);
      }
      _paint.color = light;
      c.drawCircle(Offset(tx - 8, ty - 70), 9, _paint);
      c.drawCircle(Offset(tx + 16, ty - 58), 7, _paint);
    }
  }

  /// Pétalas caindo na frente da tela.
  static void fallingPetals(Canvas c, Size size, double time, double cameraX,
      double scale, {int count = 26}) {
    final rng = math.Random(11);
    for (var i = 0; i < count; i++) {
      final speed = 20 + rng.nextDouble() * 30;
      final phase = rng.nextDouble() * 100;
      final baseX = rng.nextDouble() * (size.width + 100);
      final y = ((time + phase) * speed) % (size.height + 40) - 20;
      final x = (baseX + math.sin((time + phase) * 1.3) * 30 - cameraX * scale * 0.6) %
              (size.width + 100) - 50;
      final rot = (time + phase) * 2;
      c.save();
      c.translate(x, y);
      c.rotate(rot);
      _paint.color = const Color(0xCCFFC2DA);
      c.drawOval(const Rect.fromLTWH(-4, -2.2, 8, 4.4), _paint);
      c.restore();
    }
  }
}

class GamePainter extends CustomPainter {
  GamePainter(this.game) : super(repaint: game);

  final Game game;
  static final _paint = Paint()..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    final level = game.level;
    final scale = size.height / game.viewHeight;
    game.viewWidth = size.width / scale;
    final theme = level.theme;

    Backdrop.paint(canvas, size, theme, game.cameraX, scale, game.time);

    canvas.save();
    var shakeX = 0.0;
    if (game.screenShake > 0) {
      shakeX = math.sin(game.time * 90) * 4 * game.screenShake / 0.25;
    }
    canvas.translate(shakeX, 0);
    canvas.scale(scale);
    canvas.translate(-game.cameraX, -game.cameraY);

    _paintTiles(canvas, theme);

    for (final cp in game.checkpoints) {
      Sprites.lantern(canvas, cp.x, cp.y, cp.active, game.time);
    }
    Sprites.torii(canvas, game.goalX, game.goalY, game.time);

    for (final it in game.pickups) {
      if (it.taken) continue;
      if (it.kind == PickupKind.petal) {
        Sprites.petal(canvas, it.x, it.y, game.time);
      } else {
        final bob = math.sin(game.time * 4) * 2;
        Sprites.heart(canvas, it.x, it.y + bob, 18, const Color(0xFFFF4D7E));
      }
    }

    for (final e in game.enemies) {
      if (!e.alive) {
        if (e.deadFor > 0.3) continue;
        canvas.save();
        final cx = e.x + e.w / 2;
        final by = e.y + e.h;
        canvas.translate(cx, by);
        canvas.scale(1 + e.deadFor * 2, 1 - e.deadFor * 3);
        canvas.translate(-cx, -by);
        _paintEnemy(canvas, e);
        canvas.restore();
        continue;
      }
      _paintEnemy(canvas, e);
    }

    _paintPlayer(canvas);

    for (final p in game.particles) {
      final a = (p.life / p.maxLife).clamp(0.0, 1.0);
      final paint = Paint()..color = p.color.withValues(alpha: a);
      canvas.drawCircle(Offset(p.x, p.y), p.size * (0.5 + a * 0.5), paint);
    }

    canvas.restore();

    Backdrop.fallingPetals(canvas, size, game.time, game.cameraX, scale);
  }

  void _paintEnemy(Canvas canvas, Enemy e) {
    if (e.kind == EnemyKind.mochi) {
      Sprites.mochi(canvas, e.rect, e.t, e.vx > 0 ? 1 : -1);
    } else {
      Sprites.wisp(canvas, e.rect, e.t);
    }
  }

  void _paintPlayer(Canvas canvas) {
    final p = game.player;
    if (p.invulnerable > 0 && (p.invulnerable * 12).floor().isOdd) return;
    final pose = !p.onGround ? 2 : (p.vx.abs() > 10 ? 1 : 0);
    // Sombra no chão
    if (p.onGround) {
      _paint.color = const Color(0x33000000);
      canvas.drawOval(
          Rect.fromCenter(center: Offset(p.centerX, p.bottom), width: 20, height: 4),
          _paint);
    }
    Sprites.heroine(
      canvas,
      p.centerX,
      p.bottom,
      facing: p.facing,
      time: p.time,
      runTime: p.runTime,
      pose: pose,
      vy: p.vy,
    );
  }

  void _paintTiles(Canvas canvas, LevelTheme theme) {
    final level = game.level;
    final first = (game.cameraX / kTile).floor() - 1;
    final last = ((game.cameraX + game.viewWidth) / kTile).ceil() + 1;
    // Abismos: sombra escura onde não há chão no fundo do mapa.
    final pitTop = (kLevelRows - 3) * kTile;
    final pit = Paint()
      ..shader = ui.Gradient.linear(Offset(0, pitTop), Offset(0, level.heightPx),
          [const Color(0x00000000), const Color(0xDD1A0F24)]);
    int? runStart;
    for (var col = math.max(0, first); col <= math.min(level.cols, last + 1); col++) {
      final empty = col < level.cols &&
          level.tiles[kLevelRows - 1][col] == Tile.empty;
      if (empty) {
        runStart ??= col;
      } else if (runStart != null) {
        canvas.drawRect(
            Rect.fromLTRB(runStart * kTile, pitTop, col * kTile, level.heightPx),
            pit);
        runStart = null;
      }
    }
    for (var row = 0; row < kLevelRows; row++) {
      for (var col = math.max(0, first); col <= math.min(level.cols - 1, last); col++) {
        final t = level.tiles[row][col];
        if (t == Tile.empty) continue;
        final r = Rect.fromLTWH(col * kTile, row * kTile, kTile, kTile);
        switch (t) {
          case Tile.ground:
            _ground(canvas, r, theme, level.at(col, row - 1), col, row);
          case Tile.stone:
            _stone(canvas, r, theme, level.at(col, row - 1) != Tile.stone);
          case Tile.plank:
            _plank(canvas, r);
          case Tile.spike:
            _spike(canvas, r);
          case Tile.empty:
            break;
        }
      }
    }
  }

  void _ground(Canvas c, Rect r, LevelTheme theme, Tile above, int col, int row) {
    _paint.color = theme.dirt;
    c.drawRect(r.inflate(0.5), _paint);
    // Pedrinhas na terra
    _paint.color = Color.lerp(theme.dirt, const Color(0xFF000000), 0.18)!;
    final seed = (col * 7 + row * 13) % 5;
    c.drawCircle(r.topLeft + Offset(8 + seed * 3.0, 18 + seed * 1.5), 2.5, _paint);
    c.drawCircle(r.topLeft + Offset(24 - seed * 2.0, 26), 1.8, _paint);
    final exposed = above == Tile.empty || above == Tile.spike || above == Tile.plank;
    if (exposed) {
      _paint.color = theme.grass;
      c.drawRect(Rect.fromLTWH(r.left - 0.5, r.top, r.width + 1, 9), _paint);
      final tuft = Path()..moveTo(r.left, r.top + 9);
      for (var i = 0; i < 4; i++) {
        tuft
          ..lineTo(r.left + i * 8 + 4, r.top + 13)
          ..lineTo(r.left + i * 8 + 8, r.top + 9);
      }
      c.drawPath(tuft, _paint);
      _paint.color = Color.lerp(theme.grass, const Color(0xFFFFFFFF), 0.35)!;
      c.drawRect(Rect.fromLTWH(r.left - 0.5, r.top, r.width + 1, 2.5), _paint);
      if ((col * 31 + row) % 4 == 0) {
        _paint.color = const Color(0xFFFFFFFF);
        c.drawCircle(r.topLeft + const Offset(12, -2), 2, _paint);
        _paint.color = const Color(0xFFFFD36B);
        c.drawCircle(r.topLeft + const Offset(12, -2), 0.9, _paint);
      }
    }
  }

  void _stone(Canvas c, Rect r, LevelTheme theme, bool top) {
    final base = theme.isNight ? const Color(0xFF6B6F9E) : const Color(0xFFB8B4C8);
    _paint.color = base;
    c.drawRect(r.inflate(0.5), _paint);
    _paint.color = Color.lerp(base, const Color(0xFF000000), 0.2)!;
    c.drawRect(Rect.fromLTWH(r.left, r.bottom - 3, r.width, 3), _paint);
    c.drawRect(Rect.fromLTWH(r.left + 15, r.top, 2, r.height), _paint);
    if (top) {
      _paint.color = Color.lerp(base, const Color(0xFFFFFFFF), 0.35)!;
      c.drawRect(Rect.fromLTWH(r.left, r.top, r.width, 3), _paint);
    }
  }

  void _plank(Canvas c, Rect r) {
    _paint.color = const Color(0xFFC98B4E);
    c.drawRect(Rect.fromLTWH(r.left - 0.5, r.top, r.width + 1, 10), _paint);
    _paint.color = const Color(0xFFE6B07A);
    c.drawRect(Rect.fromLTWH(r.left - 0.5, r.top, r.width + 1, 3), _paint);
    _paint.color = const Color(0xFF8A5A33);
    c.drawRect(Rect.fromLTWH(r.left, r.top + 9, r.width, 2), _paint);
    c.drawRect(Rect.fromLTWH(r.left + 14, r.top, 2, 10), _paint);
    // Cordinhas
    _paint.color = const Color(0x66E23B3B);
    c.drawRect(Rect.fromLTWH(r.left + 4, r.top + 11, 2, 6), _paint);
  }

  void _spike(Canvas c, Rect r) {
    final p = Path();
    for (var i = 0; i < 3; i++) {
      final x = r.left + 2 + i * 9.5;
      p
        ..moveTo(x, r.bottom)
        ..lineTo(x + 4.75, r.top + 12)
        ..lineTo(x + 9.5, r.bottom)
        ..close();
    }
    _paint.color = const Color(0xFFD8D8E8);
    c.drawPath(p, _paint);
    _paint
      ..color = const Color(0xFF6E6E8A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    c.drawPath(p, _paint);
    _paint.style = PaintingStyle.fill;
  }

  @override
  bool shouldRepaint(covariant GamePainter oldDelegate) => oldDelegate.game != game;
}
