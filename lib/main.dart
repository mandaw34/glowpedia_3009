import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/home_page.dart';
import 'providers/favorites_provider.dart';
import 'providers/settings_provider.dart';

void main() {
  runApp(const GlowpediaApp());
}

class GlowpediaApp extends StatelessWidget {
  const GlowpediaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: Builder(
        builder: (context) {
          // context.watch: aplikasi dibangun ulang saat pengaturan berubah.
          final settings = context.watch<SettingsProvider>();
          return MaterialApp(
            title: 'Glowpedia 3009',
            debugShowCheckedModeBanner: false,
            themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFFF7A8C4),
                brightness: Brightness.light,
              ),
              scaffoldBackgroundColor: const Color(0xFFFFFFFF),
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFFF5F5F5),
                foregroundColor: Color(0xFF2B2B2B),
                centerTitle: true,
              ),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFFF7A8C4),
                brightness: Brightness.dark,
              ),
              appBarTheme: const AppBarTheme(centerTitle: true),
            ),
            home: HomePage(),
          );
        },
      ),
    );
  }
}
