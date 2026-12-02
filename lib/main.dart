import 'package:flutter/material.dart';

/// Glowpedia — Digital Makeup & Skincare Encyclopedia.
///
/// Kerangka awal (commit 2): hanya MaterialApp + halaman placeholder.
/// Halaman daftar, detail, provider, service API, dan Firebase Auth
/// ditambahkan di commit-commit berikutnya.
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
          seedColor: const Color(0xFFC2185B),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFFFF8F9),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFC2185B),
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: const GlowpediaHomePage(),
    );
  }
}

class GlowpediaHomePage extends StatelessWidget {
  const GlowpediaHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Glowpedia 3009'),
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Glowpedia\nYour Makeup & Skincare Companion',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }
}
