import 'package:flutter_test/flutter_test.dart';
import 'package:sakura_dash/game/game.dart';
import 'package:sakura_dash/game/level.dart';
import 'package:sakura_dash/game/levels.dart';

void run(Game g, double seconds) {
  for (var t = 0.0; t < seconds; t += 1 / 60) {
    g.tick(1 / 60);
  }
}

void main() {
  group('fases', () {
    for (var i = 0; i < kLevels.length; i++) {
      test('fase ${i + 1} é bem formada', () {
        final l = kLevels[i]();
        bool solid(int c, int r) =>
            l.at(c, r) == Tile.ground || l.at(c, r) == Tile.stone;

        expect(solid(l.playerCol, l.playerRow), isFalse);
        expect(solid(l.playerCol, l.playerRow + 1), isTrue,
            reason: 'precisa de chão sob o início');
        expect(solid(l.goalCol, l.goalRow + 1), isTrue,
            reason: 'precisa de chão sob o portal');
        for (final p in l.pickups) {
          expect(l.at(p.col, p.row), Tile.empty,
              reason: 'item dentro de bloco em ${p.col},${p.row}');
        }
        for (final e in l.enemies.where((e) => e.kind == EnemyKind.mochi)) {
          expect(solid(e.col, e.row + 1) || l.at(e.col, e.row + 1) == Tile.plank,
              isTrue,
              reason: 'mochi sem chão em ${e.col}');
        }
        for (final c in l.checkpoints) {
          expect(solid(c.col, c.row + 1), isTrue);
        }
        // Nenhum buraco maior que 4 blocos no chão principal sem apoio.
        var gap = 0;
        for (var c = 0; c < l.cols; c++) {
          var support = false;
          for (var r = 5; r < kLevelRows; r++) {
            final t = l.at(c, r);
            if (t == Tile.ground || t == Tile.stone || t == Tile.plank) {
              support = true;
            }
          }
          gap = support ? 0 : gap + 1;
          expect(gap, lessThanOrEqualTo(4), reason: 'buraco grande na coluna $c');
        }
      });
    }
  });

  group('física', () {
    test('a heroína cai e fica de pé no chão', () {
      final g = Game(kLevels[0]());
      run(g, 1);
      expect(g.player.onGround, isTrue);
      expect(g.player.bottom, 11 * kTile);
    });

    test('pulo alcança cerca de 3 blocos de altura', () {
      final g = Game(kLevels[0]());
      run(g, 0.5);
      final startY = g.player.bottom;
      var top = startY;
      g.input.jump = true;
      for (var i = 0; i < 90; i++) {
        g.tick(1 / 60);
        if (g.player.bottom < top) top = g.player.bottom;
      }
      final height = startY - top;
      expect(height, greaterThan(2.8 * kTile));
      expect(height, lessThan(3.8 * kTile));
    });

    test('correr para a direita move a câmera', () {
      final g = Game(kLevels[0]());
      g.viewWidth = 600;
      g.input.right = true;
      run(g, 2);
      expect(g.player.x, greaterThan(300));
      expect(g.cameraX, greaterThan(0));
    });

    test('pular em cima do mochi derrota ele', () {
      final g = Game(kLevels[0]());
      final e = g.enemies.first;
      g.player
        ..x = e.x + 4
        ..y = e.y - Player.h - 20
        ..vy = 200;
      run(g, 0.2);
      expect(e.alive, isFalse);
      expect(g.hearts, 3);
    });

    test('encostar no mochi tira um coração', () {
      final g = Game(kLevels[0]());
      run(g, 0.5);
      final e = g.enemies.first;
      g.player
        ..x = e.x - Player.w + 4
        ..y = e.y + e.h - Player.h;
      g.tick(1 / 60);
      expect(g.hearts, 2);
    });

    test('pegar pétala soma pontos', () {
      final g = Game(kLevels[0]());
      final p = g.pickups.first;
      g.player
        ..x = p.x - Player.w / 2
        ..y = p.y - Player.h / 2
        ..vy = 0;
      g.tick(1 / 60);
      expect(g.petals, 1);
    });

    test('chegar ao portal termina a fase', () {
      final g = Game(kLevels[0]());
      g.player
        ..x = g.goalX + 2
        ..y = g.goalY - Player.h;
      g.tick(1 / 60);
      expect(g.status, GameStatus.levelComplete);
    });
  });
}
