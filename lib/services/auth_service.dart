// Semua urusan Firebase Authentication dikumpulkan di sini:
// daftar, login, lupa kata sandi, dan logout.

import 'package:firebase_auth/firebase_auth.dart';

/// Layanan autentikasi Glowpedia.
///
/// Dibuat sebagai antarmuka supaya halaman login dan AuthProvider
/// bisa diuji dengan layanan palsu di widget test, tanpa perlu
/// proyek Firebase sungguhan. Implementasi aslinya adalah
/// [FirebaseAuthService] di bawah.
abstract class AuthService {
  /// Aliran email pengguna yang sedang masuk.
  ///
  /// Bernilai null bila belum ada yang masuk. Firebase mengirim
  /// nilai baru setiap kali pengguna masuk atau keluar, jadi
  /// AuthGate cukup mendengarkan aliran ini.
  Stream<String?> get emailPengguna;

  Future<void> masuk({required String email, required String kataSandi});

  Future<void> daftar({required String email, required String kataSandi});

  Future<void> keluar();

  Future<void> kirimEmailAturUlangKataSandi(String email);
}

/// Implementasi [AuthService] memakai Firebase Authentication
/// (metode Email/Password).
class FirebaseAuthService implements AuthService {
  FirebaseAuthService([FirebaseAuth? auth])
      : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  Stream<String?> get emailPengguna =>
      _auth.authStateChanges().map((user) => user?.email);

  @override
  Future<void> masuk({required String email, required String kataSandi}) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: kataSandi,
      );
    // Pesan error Firebase diterjemahkan biar gampang dipahami.
    } on FirebaseAuthException catch (e) {
      throw AuthException(pesanGalat(e.code));
    }
  }

  @override
  Future<void> daftar(
      {required String email, required String kataSandi}) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: kataSandi,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(pesanGalat(e.code));
    }
  }

  @override
  Future<void> keluar() => _auth.signOut();

  @override
  Future<void> kirimEmailAturUlangKataSandi(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(pesanGalat(e.code));
    }
  }

  /// Menerjemahkan kode galat Firebase menjadi kalimat yang
  /// bisa dipahami pengguna.
  static String pesanGalat(String kode) {
    switch (kode) {
      case 'invalid-email':
        return 'Format email tidak benar.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah, minimal 6 karakter.';
      case 'user-disabled':
        return 'Akun ini dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      case 'operation-not-allowed':
        return 'Metode Email/Password belum diaktifkan di Firebase Console.';
      default:
        return 'Terjadi kesalahan ($kode). Coba lagi.';
    }
  }
}

/// Galat autentikasi dengan pesan siap tampil.
class AuthException implements Exception {
  const AuthException(this.pesan);

  final String pesan;

  @override
  String toString() => pesan;
}
