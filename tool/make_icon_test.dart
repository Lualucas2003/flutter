// Gera o ícone do app a partir do desenho da Hana.
// Rode com: flutter test tool/make_icon_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakura_dash/game/sprites.dart';

void main() {
  test('gera ícone 1024x1024', () async {
    const s = 1024.0;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    final rect = const Offset(0, 0) & const Size(s, s);
    c.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(rect.topCenter, rect.bottomCenter,
              [const Color(0xFF7EC8F2), const Color(0xFFFFD6E7)]));
    c.drawCircle(const Offset(s * 0.5, s * 0.46), s * 0.36,
        Paint()..color = const Color(0x55FFFFFF));
    c.drawRect(Rect.fromLTWH(0, s * 0.86, s, s * 0.14),
        Paint()..color = const Color(0xFF6CCB5F));
    Sprites.heroine(c, s * 0.47, s * 1.32,
        facing: 1, time: 1, runTime: 0, pose: 0, vy: 0, scale: s / 40);
    final img = await rec.endRecording().toImage(s.toInt(), s.toInt());
    final png = await img.toByteData(format: ui.ImageByteFormat.png);
    File('build/icon_1024.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}
