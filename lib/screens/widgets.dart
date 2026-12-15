import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../game/level.dart';
import '../game/levels.dart';
import '../game/painter.dart';
import '../game/sprites.dart';

/// Botão que fica "apertado" enquanto o dedo estiver em cima.
/// Cada botão acompanha o próprio dedo, então dá para correr e pular juntos.
class HoldButton extends StatefulWidget {
  const HoldButton({
    super.key,
    required this.icon,
    required this.onChanged,
    this.size = 78,
    this.color = Colors.white,
  });

  final IconData icon;
  final ValueChanged<bool> onChanged;
  final double size;
  final Color color;

  @override
  State<HoldButton> createState() => _HoldButtonState();
}

class _HoldButtonState extends State<HoldButton> {
  final _pointers = <int>{};

  void _set(int pointer, bool down) {
    final was = _pointers.isNotEmpty;
    down ? _pointers.add(pointer) : _pointers.remove(pointer);
    final now = _pointers.isNotEmpty;
    if (was != now) {
      if (now) HapticFeedback.selectionClick();
      widget.onChanged(now);
      setState(() {});
    }
  }

  @override
  void dispose() {
    if (_pointers.isNotEmpty) widget.onChanged(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pressed = _pointers.isNotEmpty;
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) => _set(e.pointer, true),
      onPointerUp: (e) => _set(e.pointer, false),
      onPointerCancel: (e) => _set(e.pointer, false),
      child: AnimatedScale(
        scale: pressed ? 0.9 : 1,
        duration: const Duration(milliseconds: 60),
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color.withValues(alpha: pressed ? 0.55 : 0.28),
            border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 2.5),
          ),
          child: Icon(widget.icon,
              color: Colors.white, size: widget.size * 0.5,
              shadows: const [Shadow(blurRadius: 4, color: Colors.black38)]),
        ),
      ),
    );
  }
}

class RoundIconButton extends StatelessWidget {
  const RoundIconButton({super.key, required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0x66000000),
        ),
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }
}

/// Texto branco com contorno, estilo título de anime.
class OutlinedText extends StatelessWidget {
  const OutlinedText(this.text, {super.key, this.size = 32, this.color = Colors.white});
  final String text;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w900,
      letterSpacing: 1,
      height: 1.1,
    );
    return Stack(
      children: [
        Text(text,
            textAlign: TextAlign.center,
            style: style.copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = size * 0.16
                ..strokeJoin = StrokeJoin.round
                ..color = const Color(0xFFB0306A),
            )),
        Text(text,
            textAlign: TextAlign.center,
            style: style.copyWith(color: color, shadows: const [
              Shadow(offset: Offset(0, 3), blurRadius: 0, color: Color(0x55000000)),
            ])),
      ],
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton(this.label,
      {super.key, required this.onTap, this.secondary = false});
  final String label;
  final VoidCallback onTap;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: SizedBox(
        width: 240,
        height: 50,
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor:
                secondary ? Colors.white : const Color(0xFFFF5C9E),
            foregroundColor:
                secondary ? const Color(0xFFB0306A) : Colors.white,
            textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          ),
          onPressed: onTap,
          child: Text(label),
        ),
      ),
    );
  }
}

class DialogCard extends StatelessWidget {
  const DialogCard(
      {super.key, required this.title, this.subtitle, required this.children});
  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0x88000000),
      alignment: Alignment.center,
      child: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.fromLTRB(28, 20, 28, 18),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF0F6),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFFFF8FC0), width: 4),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedText(title, size: 32),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(subtitle!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Color(0xFF7A3A5A),
                        fontSize: 16,
                        fontWeight: FontWeight.w700)),
              ],
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// Cenário animado usado no menu e na tela de vitória.
class AnimatedBackdrop extends StatefulWidget {
  const AnimatedBackdrop({super.key, this.themeIndex = 0, this.showHeroine = false});
  final int themeIndex;
  final bool showHeroine;

  @override
  State<AnimatedBackdrop> createState() => _AnimatedBackdropState();
}

class _AnimatedBackdropState extends State<AnimatedBackdrop>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _time = ValueNotifier<double>(0);
  late final theme = kLevels[widget.themeIndex]().theme;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((d) => _time.value = d.inMicroseconds / 1e6)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BackdropPainter(_time, theme, widget.showHeroine),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter(this.time, this.theme, this.heroine) : super(repaint: time);
  final ValueNotifier<double> time;
  final LevelTheme theme;
  final bool heroine;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final scrollX = t * 40;
    Backdrop.paint(canvas, size, theme, scrollX, 1, t);
    // Faixa de grama
    final groundY = size.height * 0.86;
    canvas.drawRect(Rect.fromLTWH(0, groundY, size.width, size.height - groundY),
        Paint()..color = theme.dirt);
    canvas.drawRect(Rect.fromLTWH(0, groundY, size.width, 12),
        Paint()..color = theme.grass);
    if (heroine) {
      final s = size.height / 140;
      Sprites.heroine(canvas, size.width * 0.18, groundY,
          facing: 1, time: t, runTime: t, pose: 1, vy: 0, scale: s);
    }
    Backdrop.fallingPetals(canvas, size, t, scrollX, 1, count: 34);
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter oldDelegate) => false;
}
