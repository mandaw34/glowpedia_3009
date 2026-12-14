// Titik mulai aplikasi. Di sini Firebase disiapkan, provider dipasang,
// lalu AuthGate menentukan pengguna masuk ke login atau beranda.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'pages/auth_gate.dart';
import 'pages/home_page.dart';
import 'providers/auth_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/settings_provider.dart';
import 'services/auth_service.dart';

// Provider dibaca dulu sebelum tampilan pertama muncul,
// supaya tema dan favorit langsung benar dari awal.
Future<void> main() async {
  // Wajib sebelum memakai plugin (SQLite, SharedPreferences)
  // di luar runApp.
  WidgetsFlutterBinding.ensureInitialized();

  // Favorit dan pengaturan dimuat dulu sebelum frame pertama,
  // supaya daftar favorit langsung terisi dan tema tidak berkedip
  // dari terang ke gelap saat aplikasi dibuka.
  final favorites = FavoritesProvider();
  final settings = SettingsProvider();
  await Future.wait<void>(<Future<void>>[
    favorites.load(),
    settings.load(),
  ]);

  // Konfigurasi Firebase asli dihasilkan oleh flutterfire configure
  // ke lib/firebase_options.dart, lalu dipakai di sini.
  // Di iOS, GoogleService-Info.plist membuat Firebase terinisialisasi
  // otomatis secara native, jadi inisialisasi Dart hanya dijalankan
  // bila belum ada aplikasi Firebase (misalnya di Android).
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on FirebaseException catch (e) {
    // Di iOS aplikasi Firebase bawaan bisa sudah dibuat native dari
    // GoogleService-Info.plist; itu bukan kegagalan, lanjut saja.
    if (e.code != 'duplicate-app') rethrow;
  }
  final auth = AuthProvider(FirebaseAuthService());

  runApp(GlowpediaApp(
    favorites: favorites,
    settings: settings,
    auth: auth,
    cekFirebase: true,
  ));
}

class GlowpediaApp extends StatelessWidget {
  const GlowpediaApp({
    super.key,
    this.favorites,
    this.settings,
    this.auth,
    this.cekFirebase = false,
  });

  /// Provider yang sudah dimuat di `main()`. Kalau kosong (misalnya
  /// di widget test), provider baru dibuat di dalam aplikasi.
  final FavoritesProvider? favorites;
  final SettingsProvider? settings;

  /// Provider autentikasi dari `main()`. Di widget test boleh
  /// diisi AuthProvider dengan layanan palsu.
  final AuthProvider? auth;

  /// True hanya dari `main()`: bila Firebase belum dikonfigurasi,
  /// tampilkan halaman petunjuk. Widget test membiarkannya false
  /// supaya beranda bisa diuji tanpa Firebase.
  final bool cekFirebase;

  @override
  Widget build(BuildContext context) {
    // MultiProvider memasang state bersama di atas MaterialApp supaya
    // semua halaman di bawahnya bisa membaca provider yang sama.
    return MultiProvider(
      providers: [
        if (favorites != null)
          ChangeNotifierProvider<FavoritesProvider>.value(value: favorites!)
        else
          ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        if (settings != null)
          ChangeNotifierProvider<SettingsProvider>.value(value: settings!)
        else
          ChangeNotifierProvider(create: (_) => SettingsProvider()),
        if (auth != null)
          ChangeNotifierProvider<AuthProvider>.value(value: auth!),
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
              // Font kustom Poppins dari assets/fonts (lihat pubspec.yaml).
              fontFamily: 'Poppins',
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
              fontFamily: 'Poppins',
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFFF7A8C4),
                brightness: Brightness.dark,
              ),
              appBarTheme: const AppBarTheme(centerTitle: true),
            ),
            // Gerbang masuk: belum login -> halaman login,
            // sudah login -> beranda. Tanpa AuthProvider (widget
            // test lama) beranda langsung ditampilkan.
            home: auth != null
                ? const AuthGate()
                : (cekFirebase
                    ? const FirebaseBelumDikonfigurasiPage()
                    : HomePage()),
          );
        },
      ),
    );
  }
}
