import 'package:flutter/painting.dart';

/// Tamanho de um bloco do mapa, em unidades do mundo.
const double kTile = 32;

/// Altura de todas as fases, em blocos.
const int kLevelRows = 14;

enum Tile { empty, ground, stone, plank, spike }

enum EnemyKind { mochi, wisp }

enum PickupKind { petal, heart }

class EnemySpawn {
  const EnemySpawn(this.kind, this.col, this.row);
  final EnemyKind kind;
  final int col;
  final int row;
}

class PickupSpawn {
  const PickupSpawn(this.kind, this.col, this.row);
  final PickupKind kind;
  final int col;
  final int row;
}

/// Cores e clima de cada fase.
class LevelTheme {
  const LevelTheme({
    required this.skyTop,
    required this.skyBottom,
    required this.farMountain,
    required this.nearHill,
    required this.celestial,
    required this.isNight,
    required this.grass,
    required this.dirt,
  });

  final Color skyTop;
  final Color skyBottom;
  final Color farMountain;
  final Color nearHill;
  final Color celestial;
  final bool isNight;
  final Color grass;
  final Color dirt;
}

class LevelData {
  LevelData({
    required this.name,
    required this.subtitle,
    required this.theme,
    required this.tiles,
    required this.cols,
    required this.playerCol,
    required this.playerRow,
    required this.goalCol,
    required this.goalRow,
    required this.enemies,
    required this.pickups,
    required this.checkpoints,
  });

  final String name;
  final String subtitle;
  final LevelTheme theme;
  final List<List<Tile>> tiles; // [row][col]
  final int cols;
  final int playerCol;
  final int playerRow;
  final int goalCol;
  final int goalRow;
  final List<EnemySpawn> enemies;
  final List<PickupSpawn> pickups;
  final List<Point> checkpoints;

  double get widthPx => cols * kTile;
  double get heightPx => kLevelRows * kTile;

  Tile at(int col, int row) {
    if (col < 0 || col >= cols) return Tile.stone; // paredes invisíveis nas bordas
    if (row < 0 || row >= kLevelRows) return Tile.empty;
    return tiles[row][col];
  }
}

class Point {
  const Point(this.col, this.row);
  final int col;
  final int row;
}

/// Ajuda a montar fases com comandos simples em vez de desenhar
/// cada linha do mapa à mão.
class LevelBuilder {
  LevelBuilder(this.cols)
      : tiles = List.generate(
            kLevelRows, (_) => List.filled(cols, Tile.empty, growable: false));

  final int cols;
  final List<List<Tile>> tiles;
  final enemies = <EnemySpawn>[];
  final pickups = <PickupSpawn>[];
  final checkpoints = <Point>[];

  /// Chão sólido de [from] até [to] (inclusive), com o topo na linha [top].
  void ground(int from, int to, {int top = 11}) {
    for (var c = from; c <= to; c++) {
      for (var r = top; r < kLevelRows; r++) {
        tiles[r][c] = Tile.ground;
      }
    }
  }

  void stone(int col, int row, [int len = 1]) {
    for (var c = col; c < col + len; c++) {
      tiles[row][c] = Tile.stone;
    }
  }

  /// Pilar de pedra que vai da linha [top] até o fundo.
  void pillar(int col, int top, [int width = 1]) {
    for (var c = col; c < col + width; c++) {
      for (var r = top; r < kLevelRows; r++) {
        tiles[r][c] = Tile.stone;
      }
    }
  }

  /// Plataforma de madeira: dá para subir por baixo.
  void plank(int col, int row, int len) {
    for (var c = col; c < col + len; c++) {
      tiles[row][c] = Tile.plank;
    }
  }

  void spikes(int col, int row, [int len = 1]) {
    for (var c = col; c < col + len; c++) {
      tiles[row][c] = Tile.spike;
    }
  }

  void petals(int col, int row, [int count = 1, int step = 1]) {
    for (var i = 0; i < count; i++) {
      pickups.add(PickupSpawn(PickupKind.petal, col + i * step, row));
    }
  }

  /// Arco de pétalas, bom para indicar um pulo.
  void petalArc(int col, int row, int count) {
    for (var i = 0; i < count; i++) {
      final t = count == 1 ? 0.5 : i / (count - 1);
      final lift = (4 * t * (1 - t) * 2).round();
      pickups.add(PickupSpawn(PickupKind.petal, col + i, row - lift));
    }
  }

  void heart(int col, int row) =>
      pickups.add(PickupSpawn(PickupKind.heart, col, row));

  void mochi(int col, int row) =>
      enemies.add(EnemySpawn(EnemyKind.mochi, col, row));

  void wisp(int col, int row) =>
      enemies.add(EnemySpawn(EnemyKind.wisp, col, row));

  void checkpoint(int col, int row) => checkpoints.add(Point(col, row));

  LevelData build({
    required String name,
    required String subtitle,
    required LevelTheme theme,
    required int playerCol,
    required int playerRow,
    required int goalCol,
    required int goalRow,
  }) {
    return LevelData(
      name: name,
      subtitle: subtitle,
      theme: theme,
      tiles: tiles,
      cols: cols,
      playerCol: playerCol,
      playerRow: playerRow,
      goalCol: goalCol,
      goalRow: goalRow,
      enemies: List.unmodifiable(enemies),
      pickups: List.unmodifiable(pickups),
      checkpoints: List.unmodifiable(checkpoints),
    );
  }
}
