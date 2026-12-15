import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'level.dart';

enum GameStatus { playing, paused, levelComplete, gameOver }

/// Botões que o jogador está segurando agora.
class InputState {
  bool left = false;
  bool right = false;
  bool jump = false;
}

class Player {
  Player(this.x, this.y);

  static const double w = 18;
  static const double h = 30;

  double x; // canto superior esquerdo da caixa de colisão
  double y;
  double vx = 0;
  double vy = 0;
  bool onGround = false;
  int facing = 1;
  double coyote = 0;
  double jumpBuffer = 0;
  double invulnerable = 0;
  double runTime = 0;
  double time = 0;

  Rect get rect => Rect.fromLTWH(x, y, w, h);
  double get centerX => x + w / 2;
  double get bottom => y + h;
}

class Enemy {
  Enemy(this.kind, this.x, this.y)
      : homeX = x,
        homeY = y;

  final EnemyKind kind;
  double x;
  double y;
  final double homeX;
  final double homeY;
  double vx = -40;
  double vy = 0;
  double t = 0;
  bool alive = true;
  double deadFor = 0;

  double get w => kind == EnemyKind.mochi ? 26 : 22;
  double get h => kind == EnemyKind.mochi ? 20 : 22;
  Rect get rect => Rect.fromLTWH(x, y, w, h);
}

class Pickup {
  Pickup(this.kind, this.x, this.y);
  final PickupKind kind;
  final double x; // centro
  final double y;
  bool taken = false;
  Rect get rect => Rect.fromCenter(center: Offset(x, y), width: 20, height: 20);
}

class Checkpoint {
  Checkpoint(this.x, this.y);
  final double x; // centro da base
  final double y;
  bool active = false;
}

class Particle {
  Particle(this.x, this.y, this.vx, this.vy, this.life, this.color, this.size)
      : maxLife = life;
  double x, y, vx, vy, life;
  final double maxLife;
  final Color color;
  final double size;
}

/// Toda a lógica do jogo. Não sabe nada de desenho: o [GamePainter] lê
/// o estado daqui e o desenha.
class Game extends ChangeNotifier {
  Game(this.level, {this.maxHearts = 3, this.hearts = 3, int totalScore = 0})
      : score = totalScore {
    _reset();
    snapCamera();
  }

  static const double gravity = 1900;
  static const double runSpeed = 210;
  static const double jumpSpeed = 640;
  static const double maxFall = 900;
  static const double stompBounce = 460;
  static const double _step = 1 / 120;

  final LevelData level;
  final int maxHearts;
  final input = InputState();

  late Player player;
  final enemies = <Enemy>[];
  final pickups = <Pickup>[];
  final checkpoints = <Checkpoint>[];
  final particles = <Particle>[];

  int hearts;
  int score;
  int petals = 0;
  int totalPetals = 0;
  double time = 0;
  double cameraX = 0;
  double cameraY = 0;

  /// Quantas linhas de blocos aparecem na altura da tela.
  static const double viewRows = 10.5;
  double get viewHeight => viewRows * kTile;
  double screenShake = 0;
  GameStatus status = GameStatus.playing;

  late double _respawnX;
  late double _respawnY;
  double _accumulator = 0;
  bool _prevJump = false;
  final _rng = math.Random(7);

  /// Largura visível do mundo; o widget do jogo atualiza isso.
  double viewWidth = 800;

  double get goalX => (level.goalCol + 0.5) * kTile;
  double get goalY => (level.goalRow + 1) * kTile;

  void _reset() {
    _respawnX = level.playerCol * kTile + (kTile - Player.w) / 2;
    _respawnY = (level.playerRow + 1) * kTile - Player.h;
    player = Player(_respawnX, _respawnY);

    for (final e in level.enemies) {
      final enemy = Enemy(e.kind, 0, 0);
      enemies.add(Enemy(
        e.kind,
        e.col * kTile + (kTile - enemy.w) / 2,
        (e.row + 1) * kTile - enemy.h,
      ));
    }
    for (final p in level.pickups) {
      pickups.add(Pickup(p.kind, (p.col + 0.5) * kTile, (p.row + 0.5) * kTile));
    }
    totalPetals = pickups.where((p) => p.kind == PickupKind.petal).length;
    for (final c in level.checkpoints) {
      checkpoints.add(Checkpoint((c.col + 0.5) * kTile, (c.row + 1) * kTile));
    }
  }

  void togglePause() {
    if (status == GameStatus.playing) {
      status = GameStatus.paused;
    } else if (status == GameStatus.paused) {
      status = GameStatus.playing;
    }
    notifyListeners();
  }

  /// Avança o jogo [dt] segundos, em passos fixos para a física ficar estável.
  void tick(double dt) {
    if (status == GameStatus.paused) return;
    _accumulator += math.min(dt, 0.1);
    while (_accumulator >= _step) {
      _accumulator -= _step;
      _update(_step);
    }
    notifyListeners();
  }

  void _update(double dt) {
    time += dt;
    _updateParticles(dt);
    if (screenShake > 0) screenShake = math.max(0, screenShake - dt);
    if (status != GameStatus.playing) {
      _updateEnemies(dt);
      return;
    }

    _updatePlayer(dt);
    _updateEnemies(dt);
    _checkPickups();
    _checkEnemyContacts();
    _checkCheckpoints();
    _updateCamera();

    if (player.centerX >= goalX && player.bottom > goalY - kTile * 4) {
      _completeLevel();
    }
  }

  // ---------------------------------------------------------------- jogador

  void _updatePlayer(double dt) {
    final p = player;
    p.time += dt;
    if (p.invulnerable > 0) p.invulnerable -= dt;

    final dir = (input.right ? 1 : 0) - (input.left ? 1 : 0);
    if (dir != 0) p.facing = dir;
    final target = dir * runSpeed;
    final accel = p.onGround ? 2200.0 : 1500.0;
    if (p.vx < target) {
      p.vx = math.min(target, p.vx + accel * dt);
    } else if (p.vx > target) {
      p.vx = math.max(target.toDouble(), p.vx - accel * dt);
    }

    final jumpPressed = input.jump && !_prevJump;
    _prevJump = input.jump;
    if (jumpPressed) p.jumpBuffer = 0.12;
    if (p.jumpBuffer > 0) p.jumpBuffer -= dt;
    if (p.onGround) {
      p.coyote = 0.1;
    } else if (p.coyote > 0) {
      p.coyote -= dt;
    }

    if (p.jumpBuffer > 0 && p.coyote > 0) {
      p.vy = -jumpSpeed;
      p.jumpBuffer = 0;
      p.coyote = 0;
      p.onGround = false;
      _burst(p.centerX, p.bottom, const Color(0xFFFFFFFF), 6, spread: 60);
    }

    // Soltar o botão cedo faz um pulo mais baixo.
    var g = gravity;
    if (p.vy < 0 && !input.jump) g *= 2.4;
    p.vy = math.min(maxFall, p.vy + g * dt);

    p.x += p.vx * dt;
    _collideX(p);
    final prevBottom = p.bottom;
    p.y += p.vy * dt;
    p.onGround = false;
    _collideY(p, prevBottom);

    if (p.onGround && p.vx.abs() > 10) {
      p.runTime += dt;
    } else {
      p.runTime = 0;
    }

    if (_touchesSpikes(p.rect)) _hurt();
    if (p.y > level.heightPx + 60) _fell();
  }

  void _collideX(Player p) {
    final top = (p.y / kTile).floor();
    final bottom = ((p.y + Player.h - 0.01) / kTile).floor();
    if (p.vx > 0) {
      final col = ((p.x + Player.w) / kTile).floor();
      for (var r = top; r <= bottom; r++) {
        if (_solid(level.at(col, r))) {
          p.x = col * kTile - Player.w;
          p.vx = 0;
          return;
        }
      }
    } else if (p.vx < 0) {
      final col = (p.x / kTile).floor();
      for (var r = top; r <= bottom; r++) {
        if (_solid(level.at(col, r))) {
          p.x = (col + 1) * kTile;
          p.vx = 0;
          return;
        }
      }
    }
  }

  void _collideY(Player p, double prevBottom) {
    final left = (p.x / kTile).floor();
    final right = ((p.x + Player.w - 0.01) / kTile).floor();
    if (p.vy > 0) {
      final row = (p.bottom / kTile).floor();
      for (var c = left; c <= right; c++) {
        final t = level.at(c, row);
        final top = row * kTile;
        if (_solid(t) || (t == Tile.plank && prevBottom <= top + 0.5)) {
          p.y = top - Player.h;
          p.vy = 0;
          p.onGround = true;
          return;
        }
      }
    } else if (p.vy < 0) {
      final row = (p.y / kTile).floor();
      for (var c = left; c <= right; c++) {
        if (_solid(level.at(c, row))) {
          p.y = (row + 1) * kTile;
          p.vy = 0;
          return;
        }
      }
    }
  }

  static bool _solid(Tile t) => t == Tile.ground || t == Tile.stone;

  bool _touchesSpikes(Rect r) {
    final c0 = (r.left / kTile).floor();
    final c1 = (r.right / kTile).floor();
    final r0 = (r.top / kTile).floor();
    final r1 = (r.bottom / kTile).floor();
    for (var row = r0; row <= r1; row++) {
      for (var col = c0; col <= c1; col++) {
        if (level.at(col, row) == Tile.spike) {
          final spike = Rect.fromLTWH(
              col * kTile + 5, row * kTile + 16, kTile - 10, kTile - 16);
          if (spike.overlaps(r)) return true;
        }
      }
    }
    return false;
  }

  void _hurt() {
    final p = player;
    if (p.invulnerable > 0 || status != GameStatus.playing) return;
    hearts--;
    screenShake = 0.25;
    _burst(p.centerX, p.y + 10, const Color(0xFFFF6B9A), 14, spread: 160);
    if (hearts <= 0) {
      _gameOver();
      return;
    }
    p.invulnerable = 1.4;
    p.vy = -380;
    p.vx = -p.facing * 220;
  }

  void _fell() {
    hearts--;
    screenShake = 0.25;
    if (hearts <= 0) {
      _gameOver();
      return;
    }
    final p = player;
    p
      ..x = _respawnX
      ..y = _respawnY
      ..vx = 0
      ..vy = 0
      ..invulnerable = 1.4;
  }

  void _gameOver() {
    hearts = 0;
    status = GameStatus.gameOver;
    player.vy = -500;
  }

  void _completeLevel() {
    status = GameStatus.levelComplete;
    score += petals * 10 + hearts * 100 + math.max(0, 300 - time.round()) * 2;
    for (var i = 0; i < 4; i++) {
      _burst(goalX, goalY - 80 - i * 10, const Color(0xFFFFB7D5), 12,
          spread: 220);
    }
  }

  // --------------------------------------------------------------- inimigos

  void _updateEnemies(double dt) {
    for (final e in enemies) {
      e.t += dt;
      if (!e.alive) {
        e.deadFor += dt;
        continue;
      }
      switch (e.kind) {
        case EnemyKind.mochi:
          _updateMochi(e, dt);
        case EnemyKind.wisp:
          e.x = e.homeX + math.sin(e.t * 0.9) * 48;
          e.y = e.homeY + math.sin(e.t * 2.6) * 14;
      }
    }
  }

  void _updateMochi(Enemy e, double dt) {
    e.vy = math.min(maxFall, e.vy + gravity * dt);
    e.y += e.vy * dt;
    final row = ((e.y + e.h) / kTile).floor();
    final cl = (e.x / kTile).floor();
    final cr = ((e.x + e.w - 0.01) / kTile).floor();
    for (var c = cl; c <= cr; c++) {
      final t = level.at(c, row);
      if (_solid(t) || t == Tile.plank) {
        e.y = row * kTile - e.h;
        e.vy = 0;
        break;
      }
    }

    final nx = e.x + e.vx * dt;
    final front = e.vx > 0 ? nx + e.w : nx;
    final col = (front / kTile).floor();
    final midRow = ((e.y + e.h / 2) / kTile).floor();
    final footRow = ((e.y + e.h + 2) / kTile).floor();
    final wall = _solid(level.at(col, midRow));
    final below = level.at(col, footRow);
    final ledge = !(_solid(below) || below == Tile.plank);
    if (wall || (ledge && e.vy == 0)) {
      e.vx = -e.vx;
    } else {
      e.x = nx;
    }
    if (e.y > level.heightPx + 100) e.alive = false;
  }

  void _checkEnemyContacts() {
    final p = player;
    for (final e in enemies) {
      if (!e.alive) continue;
      final r = e.rect.deflate(2);
      if (!r.overlaps(p.rect)) continue;
      final falling = p.vy > 0;
      final fromAbove = p.bottom - p.vy * _step <= e.y + 10;
      if (falling && fromAbove) {
        e.alive = false;
        p.vy = input.jump ? -jumpSpeed * 0.95 : -stompBounce;
        score += 50;
        _burst(e.x + e.w / 2, e.y + e.h / 2,
            e.kind == EnemyKind.mochi
                ? const Color(0xFFE9D7FF)
                : const Color(0xFF8FE3FF),
            16,
            spread: 180);
      } else {
        _hurt();
      }
    }
  }

  // ----------------------------------------------------------------- itens

  void _checkPickups() {
    final r = player.rect.inflate(4);
    for (final it in pickups) {
      if (it.taken || !it.rect.overlaps(r)) continue;
      it.taken = true;
      if (it.kind == PickupKind.petal) {
        petals++;
        score += 10;
        _burst(it.x, it.y, const Color(0xFFFFC4DD), 8, spread: 90);
      } else {
        hearts = math.min(maxHearts, hearts + 1);
        score += 100;
        _burst(it.x, it.y, const Color(0xFFFF5C8A), 12, spread: 120);
      }
    }
  }

  void _checkCheckpoints() {
    for (final c in checkpoints) {
      if (c.active) continue;
      if ((player.centerX - c.x).abs() < 20 && player.bottom > c.y - 64) {
        c.active = true;
        _respawnX = c.x - Player.w / 2;
        _respawnY = c.y - Player.h;
        _burst(c.x, c.y - 50, const Color(0xFFFFD36B), 14, spread: 120);
      }
    }
  }

  // ----------------------------------------------------- câmera e partículas

  void _updateCamera() {
    final target = player.centerX - viewWidth * 0.4;
    final maxX = math.max(0.0, level.widthPx - viewWidth);
    final clamped = target.clamp(0.0, maxX);
    cameraX += (clamped - cameraX) * 0.15;
    final targetY = (player.y - viewHeight * 0.45)
        .clamp(0.0, level.heightPx - viewHeight);
    cameraY += (targetY - cameraY) * 0.08;
  }

  void snapCamera() {
    final maxX = math.max(0.0, level.widthPx - viewWidth);
    cameraX = (player.centerX - viewWidth * 0.4).clamp(0.0, maxX);
    cameraY = (player.y - viewHeight * 0.45)
        .clamp(0.0, level.heightPx - viewHeight);
  }

  void _burst(double x, double y, Color color, int count,
      {double spread = 100}) {
    for (var i = 0; i < count; i++) {
      final a = _rng.nextDouble() * math.pi * 2;
      final s = spread * (0.3 + _rng.nextDouble() * 0.7);
      particles.add(Particle(x, y, math.cos(a) * s, math.sin(a) * s - 40,
          0.35 + _rng.nextDouble() * 0.4, color, 2 + _rng.nextDouble() * 3));
    }
  }

  void _updateParticles(double dt) {
    for (final p in particles) {
      p.life -= dt;
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.vy += 300 * dt;
      p.vx *= 0.98;
    }
    particles.removeWhere((p) => p.life <= 0);
  }
}
