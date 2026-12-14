// Penjaga pintu aplikasi: sudah login masuk beranda,
// belum login diarahkan ke halaman login.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'home_page.dart';
import 'login_page.dart';

/// - Belum masuk: [LoginPage].
/// - Sudah masuk: [HomePage].
///
/// Karena membaca [AuthProvider] 
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.sudahSiap) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (!auth.sudahMasuk) {
      return const LoginPage();
    }
    return HomePage();
  }
}

/// Ditampilkan bila konfigurasi Firebase belum diganti dengan
/// konfigurasi proyek pemilik (lihat lib/firebase_options.dart).
/// Aplikasi sengaja tidak membuka beranda tanpa autentikasi.
class FirebaseBelumDikonfigurasiPage extends StatelessWidget {
  const FirebaseBelumDikonfigurasiPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Glowpedia 3009')),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Text(
            'Firebase belum dikonfigurasi.\n\n'
            'Buat proyek Firebase, aktifkan Authentication '
            'Email/Password, lalu jalankan flutterfire configure '
            'di folder proyek ini dan jalankan ulang aplikasi.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
