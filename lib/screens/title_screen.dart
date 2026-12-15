import 'package:material_ui/material_ui.dart';

import '../game/levels.dart';
import 'game_screen.dart';
import 'widgets.dart';

class TitleScreen extends StatefulWidget {
  const TitleScreen({super.key});

  @override
  State<TitleScreen> createState() => _TitleScreenState();
}

class _TitleScreenState extends State<TitleScreen> {
  bool _choosing = false;

  void _play(int level) {
    Navigator.of(context).push(PageRouteBuilder(
      pageBuilder: (_, _, _) => GameScreen(levelIndex: level),
      transitionsBuilder: (_, a, _, child) =>
          FadeTransition(opacity: a, child: child),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AnimatedBackdrop(showHeroine: true),
          SafeArea(
            child: Align(
              alignment: const Alignment(0.35, -0.2),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const OutlinedText('Sakura Dash', size: 54),
                    const SizedBox(height: 2),
                    const OutlinedText('A aventura da Hana', size: 20),
                    const SizedBox(height: 18),
                    if (!_choosing) ...[
                      PrimaryButton('Jogar', onTap: () => _play(0)),
                      PrimaryButton('Escolher fase', secondary: true,
                          onTap: () => setState(() => _choosing = true)),
                    ] else ...[
                      for (var i = 0; i < kLevels.length; i++)
                        PrimaryButton('${i + 1}. ${kLevels[i]().name}',
                            secondary: true, onTap: () => _play(i)),
                      TextButton(
                        onPressed: () => setState(() => _choosing = false),
                        child: const Text('Voltar',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                                shadows: [Shadow(blurRadius: 4)])),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
