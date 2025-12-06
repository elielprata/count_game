import 'package:count_game_new/game_page.dart';
import 'package:count_game_new/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models.dart';
import 'tts_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsModel()),
        ChangeNotifierProvider(create: (_) => StatsModel()),
        Provider(create: (_) => TtsService()),
      ],
      child: Consumer<SettingsModel>(
        builder: (context, settings, _) {
          final theme =
              settings.highContrast ? _highContrastTheme() : _defaultTheme();

          context.read<TtsService>().setEnabled(settings.ttsEnabled);
          return MaterialApp(
            title: 'Count Game',
            theme: theme,
            debugShowCheckedModeBanner: false,
            home: const MyHomePage(),
          );
        },
      ),
    );
  }

  ThemeData _defaultTheme() {
    return ThemeData(
      useMaterial3: true,
      colorSchemeSeed: Colors.indigo,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          minimumSize: MaterialStatePropertyAll(const Size(120, 56)),
          textStyle: MaterialStatePropertyAll(const TextStyle(fontSize: 20)),
          padding: MaterialStatePropertyAll(
            const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          ),
        ),
      ),
    );
  }

  ThemeData _highContrastTheme() {
    const white = Colors.white;
    const black = Colors.black;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: black,
      cardColor: black,
      colorScheme: const ColorScheme.dark(
        primary: white,
        onPrimary: black,
        secondary: white,
        onSecondary: black,
        surface: black,
        onSurface: white,
        surfaceTint: black,
        onSurfaceVariant: white,
      ),
      textTheme: const TextTheme(
        bodyMedium: TextStyle(fontSize: 20),
        titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          minimumSize: MaterialStatePropertyAll(const Size(140, 72)),
          textStyle: MaterialStatePropertyAll(
            const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
          padding: MaterialStatePropertyAll(
            const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          ),
        ),
      ),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<StatsModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Count Game"),
        actions: [
          IconButton(
            icon: Icon(Icons.settings),
            tooltip: "Acessibilidade e Níveis",
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => SettingsPage())),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Toque em um número e depois na quantidade correspondente.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Semantics(
                      label: "Acertos",
                      child: Text(
                        '✔ ${stats.correct}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    Semantics(
                      label: 'Tentativas',
                      child: Text(
                        '🎯 ${stats.attempts}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                GamePage(), // ← tire o Expanded daqui!
              ],
            ),
          ),
        ),
      ),
    );
  }
}
