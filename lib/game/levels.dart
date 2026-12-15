import 'package:flutter/painting.dart';

import 'level.dart';

/// As três fases do jogo. O chão fica na linha 11 (o mapa tem 14 linhas).
/// A heroína pula cerca de 3 blocos de altura e 4 blocos de distância.
final List<LevelData Function()> kLevels = [
  _level1,
  _level2,
  _level3,
];

LevelData _level1() {
  final b = LevelBuilder(120);

  // Começo tranquilo
  b.ground(0, 22);
  b.petals(6, 9, 5);
  b.plank(12, 8, 4);
  b.petals(12, 7, 4);
  b.mochi(18, 10);

  // Primeiro buraco
  b.petalArc(21, 9, 6);
  b.ground(26, 44);
  b.pillar(32, 9, 2);
  b.petals(32, 8, 2);
  b.mochi(38, 10);
  b.plank(39, 8, 5);
  b.heart(41, 7);

  b.ground(48, 70);
  b.checkpoint(50, 10);
  b.plank(54, 8, 4);
  b.petals(54, 7, 4);
  b.plank(59, 6, 4);
  b.petals(59, 5, 4);
  b.mochi(61, 10);
  b.mochi(67, 10);

  b.petalArc(69, 9, 6);
  b.ground(74, 119);
  b.spikes(80, 10);
  b.petalArc(79, 9, 3);
  b.pillar(88, 9);
  b.pillar(89, 8);
  b.pillar(90, 7, 2);
  b.petals(90, 6, 2);
  b.pillar(92, 8);
  b.pillar(93, 9);
  b.mochi(99, 10);
  b.petals(102, 9, 6);

  return b.build(
    name: 'Colinas de Sakura',
    subtitle: 'Fase 1',
    theme: const LevelTheme(
      skyTop: Color(0xFF7EC8F2),
      skyBottom: Color(0xFFFFE3EE),
      farMountain: Color(0xFFA9B8E8),
      nearHill: Color(0xFF8FD18A),
      celestial: Color(0xFFFFF4C2),
      isNight: false,
      grass: Color(0xFF6CCB5F),
      dirt: Color(0xFFB07A4F),
    ),
    playerCol: 2,
    playerRow: 10,
    goalCol: 112,
    goalRow: 10,
  );
}

LevelData _level2() {
  final b = LevelBuilder(140);

  b.ground(0, 16);
  b.petals(5, 9, 4);
  b.mochi(12, 10);

  // Pontes de madeira sobre o vale
  b.plank(19, 9, 3);
  b.petals(19, 8, 3);
  b.plank(24, 8, 3);
  b.petals(24, 7, 3);
  b.wisp(27, 6);
  b.plank(29, 9, 3);
  b.ground(34, 52);
  b.spikes(39, 10, 2);
  b.petalArc(37, 9, 6);
  b.mochi(45, 10);
  b.pillar(48, 9, 2);
  b.heart(49, 6);

  b.checkpoint(54, 10);
  b.ground(54, 60);
  b.wisp(63, 7);
  b.stone(63, 9, 2);
  b.petals(63, 8, 2);
  b.ground(67, 84);
  b.plank(70, 8, 6);
  b.petals(70, 7, 6);
  b.mochi(72, 10);
  b.mochi(78, 10);
  b.spikes(79, 10, 2);

  b.petalArc(84, 9, 6);
  b.ground(89, 105);
  b.pillar(93, 9);
  b.pillar(94, 8);
  b.spikes(95, 10, 3);
  b.pillar(98, 8);
  b.wisp(96, 5);
  b.mochi(102, 10);

  b.checkpoint(108, 10);
  b.ground(108, 139);
  b.plank(113, 8, 3);
  b.plank(117, 6, 3);
  b.petals(117, 5, 3);
  b.mochi(118, 10);
  b.wisp(124, 7);
  b.petals(124, 9, 6);

  return b.build(
    name: 'Vila das Lanternas',
    subtitle: 'Fase 2',
    theme: const LevelTheme(
      skyTop: Color(0xFFFF8A65),
      skyBottom: Color(0xFFFFD59E),
      farMountain: Color(0xFFC77D9B),
      nearHill: Color(0xFF9C6B8E),
      celestial: Color(0xFFFFE08A),
      isNight: false,
      grass: Color(0xFFE0A24A),
      dirt: Color(0xFF8A5A44),
    ),
    playerCol: 2,
    playerRow: 10,
    goalCol: 133,
    goalRow: 10,
  );
}

LevelData _level3() {
  final b = LevelBuilder(160);

  b.ground(0, 12);
  b.petals(5, 9, 4);

  b.stone(15, 9, 2);
  b.stone(19, 8, 2);
  b.wisp(18, 5);
  b.stone(23, 9, 2);
  b.petals(23, 8, 2);
  b.ground(27, 40);
  b.mochi(31, 10);
  b.mochi(35, 10);
  b.spikes(36, 10, 2);
  b.petalArc(35, 9, 4);

  b.plank(43, 9, 2);
  b.plank(47, 7, 2);
  b.petals(47, 6, 2);
  b.plank(51, 9, 2);
  b.wisp(49, 4);
  b.ground(55, 70);
  b.checkpoint(56, 10);
  b.heart(60, 7);
  b.plank(58, 8, 5);
  b.spikes(64, 10, 3);
  b.mochi(68, 10);

  b.pillar(73, 9, 2);
  b.pillar(77, 7, 2);
  b.petals(77, 6, 2);
  b.pillar(81, 9, 2);
  b.wisp(79, 4);
  b.ground(85, 100);
  b.spikes(88, 10);
  b.spikes(92, 10);
  b.mochi(95, 10);
  b.plank(96, 8, 3);
  b.petals(96, 7, 3);

  b.checkpoint(103, 10);
  b.ground(103, 108);
  b.plank(111, 9, 2);
  b.wisp(113, 7);
  b.plank(115, 8, 2);
  b.plank(119, 9, 2);
  b.petals(115, 7, 2);
  b.ground(123, 159);
  b.mochi(128, 10);
  b.pillar(131, 9);
  b.pillar(132, 8);
  b.pillar(133, 7);
  b.spikes(134, 10, 3);
  b.pillar(137, 7);
  b.pillar(138, 8);
  b.wisp(135, 4);
  b.petals(134, 6, 3);
  b.mochi(143, 10);
  b.petals(145, 9, 6);

  return b.build(
    name: 'Santuário ao Luar',
    subtitle: 'Fase 3',
    theme: const LevelTheme(
      skyTop: Color(0xFF1B1F4B),
      skyBottom: Color(0xFF5B4B8A),
      farMountain: Color(0xFF3A3F7A),
      nearHill: Color(0xFF2C2F5E),
      celestial: Color(0xFFFFF7D6),
      isNight: true,
      grass: Color(0xFF6A8FD8),
      dirt: Color(0xFF4A3F6B),
    ),
    playerCol: 2,
    playerRow: 10,
    goalCol: 153,
    goalRow: 10,
  );
}
