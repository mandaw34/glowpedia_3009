import 'package:flutter/material.dart';

import 'pages/home_page.dart';

void main() {
  runApp(const GlowpediaApp());
}

class GlowpediaApp extends StatelessWidget {
  const GlowpediaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Glowpedia 3009',
      debugShowCheckedModeBanner: false,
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
      home: HomePage(),
    );
  }
}