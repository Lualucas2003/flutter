import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../game/game.dart';
import '../game/levels.dart';
import '../game/painter.dart';
import '../game/sprites.dart';
import 'widgets.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.levelIndex, this.score = 0});

  final int levelIndex;
  final int score;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late Game game;
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  GameStatus _shownStatus = GameStatus.playing;
  bool _showIntro = true;
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start();
    _ticker = createTicker(_onTick)..start();
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _showIntro = false);
    });
  }

  void _start() {
    game = Game(kLevels[widget.levelIndex](), totalScore: widget.score);
    game.addListener(_onGameChanged);
    _shownStatus = GameStatus.playing;
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    game.tick(dt);
  }

  void _onGameChanged() {
    if (game.status != _shownStatus) {
      setState(() => _shownStatus = game.status);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Pausa sozinho quando o app vai para o fundo.
    if (state != AppLifecycleState.resumed && game.status == GameStatus.playing) {
      game.togglePause();
    }
  }

  void _restart() {
    game.removeListener(_onGameChanged);
    game.dispose();
    setState(_start);
  }

  void _next() {
    final next = widget.levelIndex + 1;
    if (next >= kLevels.length) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => VictoryScreen(score: game.score)));
    } else {
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        pageBuilder: (_, _, _) =>
            GameScreen(levelIndex: next, score: game.score),
        transitionsBuilder: (_, a, _, child) =>
            FadeTransition(opacity: a, child: child),
      ));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    game.removeListener(_onGameChanged);
    game.dispose();
    _focus.dispose();
    super.dispose();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    final down = e is! KeyUpEvent;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.arrowLeft || k == LogicalKeyboardKey.keyA) {
      game.input.left = down;
    } else if (k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.keyD) {
      game.input.right = down;
    } else if (k == LogicalKeyboardKey.space ||
        k == LogicalKeyboardKey.arrowUp ||
        k == LogicalKeyboardKey.keyW) {
      game.input.jump = down;
    } else if ((k == LogicalKeyboardKey.escape || k == LogicalKeyboardKey.keyP) &&
        e is KeyDownEvent) {
      game.togglePause();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final level = game.level;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Focus(
        focusNode: _focus,
        autofocus: true,
        onKeyEvent: _onKey,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: GamePainter(game)),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: Stack(
                  children: [
                    Align(alignment: Alignment.topLeft, child: _Hud(game: game)),
                    Align(
                      alignment: Alignment.topRight,
                      child: RoundIconButton(
                        icon: Icons.pause_rounded,
                        onTap: game.togglePause,
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          HoldButton(
                            icon: Icons.arrow_back_rounded,
                            onChanged: (v) => game.input.left = v,
                          ),
                          const SizedBox(width: 14),
                          HoldButton(
                            icon: Icons.arrow_forward_rounded,
                            onChanged: (v) => game.input.right = v,
                          ),
                        ],
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: HoldButton(
                        icon: Icons.keyboard_double_arrow_up_rounded,
                        size: 92,
                        color: const Color(0xFFFF8FC0),
                        onChanged: (v) => game.input.jump = v,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            IgnorePointer(
              child: AnimatedOpacity(
                opacity: _showIntro ? 1 : 0,
                duration: const Duration(milliseconds: 500),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      OutlinedText(level.subtitle, size: 22),
                      const SizedBox(height: 4),
                      OutlinedText(level.name, size: 40),
                    ],
                  ),
                ),
              ),
            ),
            if (_shownStatus == GameStatus.paused)
              DialogCard(
                title: 'Pausa',
                children: [
                  PrimaryButton('Continuar', onTap: game.togglePause),
                  PrimaryButton('Recomeçar fase', onTap: _restart, secondary: true),
                  PrimaryButton('Menu', secondary: true,
                      onTap: () => Navigator.of(context).pop()),
                ],
              ),
            if (_shownStatus == GameStatus.gameOver)
              DialogCard(
                title: 'Fim de jogo',
                subtitle: 'A Hana precisa de um descanso...',
                children: [
                  PrimaryButton('Tentar de novo', onTap: _restart),
                  PrimaryButton('Menu', secondary: true,
                      onTap: () => Navigator.of(context).pop()),
                ],
              ),
            if (_shownStatus == GameStatus.levelComplete)
              DialogCard(
                title: 'Fase completa!',
                subtitle:
                    'Pétalas: ${game.petals}/${game.totalPetals}    Pontos: ${game.score}',
                children: [
                  PrimaryButton(
                    widget.levelIndex + 1 < kLevels.length ? 'Próxima fase' : 'Ver final',
                    onTap: _next,
                  ),
                  PrimaryButton('Jogar de novo', secondary: true, onTap: _restart),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Hud extends StatelessWidget {
  const _Hud({required this.game});
  final Game game;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0x66000000),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < game.maxHearts; i++)
              Padding(
                padding: const EdgeInsets.only(right: 2),
                child: Icon(
                  i < game.hearts ? Icons.favorite : Icons.favorite_border,
                  color: const Color(0xFFFF4D7E),
                  size: 22,
                ),
              ),
            const SizedBox(width: 12),
            const SizedBox(
              width: 22,
              height: 22,
              child: CustomPaint(painter: _PetalIcon()),
            ),
            const SizedBox(width: 4),
            Text('${game.petals}',
                style: const TextStyle(
                    color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(width: 14),
            Text('${game.score}',
                style: const TextStyle(
                    color: Color(0xFFFFE08A),
                    fontSize: 18,
                    fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

class _PetalIcon extends CustomPainter {
  const _PetalIcon();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.width / 22);
    Sprites.petal(canvas, 0, 0, 0);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class VictoryScreen extends StatelessWidget {
  const VictoryScreen({super.key, required this.score});
  final int score;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AnimatedBackdrop(themeIndex: 2),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const OutlinedText('Você venceu!', size: 46),
                const SizedBox(height: 8),
                OutlinedText('Pontuação final: $score', size: 24),
                const SizedBox(height: 24),
                PrimaryButton('Voltar ao menu',
                    onTap: () => Navigator.of(context).pop()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
