import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'screens/title_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Jogo de plataforma: tela deitada e sem barra de status.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const SakuraDashApp());
}

class SakuraDashApp extends StatelessWidget {
  const SakuraDashApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sakura Dash',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF5C9E)),
        useMaterial3: true,
      ),
      home: const TitleScreen(),
    );
  }
}
