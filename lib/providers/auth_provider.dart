// Provider autentikasi, jembatan antara halaman login dan Firebase.
// Status loading dan pesan error juga diatur dari sini.

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

/// State autentikasi bersama (Provider).
///
/// Mendengarkan [AuthService.emailPengguna]; setiap perubahan
/// masuk/keluar memberi tahu halaman yang mendengarkan lewat
/// notifyListeners, sehingga AuthGate dan Pengaturan selalu
/// menampilkan keadaan terbaru.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service) {
    _langganan = _service.emailPengguna.listen((email) {
      _email = email;
      _sudahSiap = true;
      notifyListeners();
    });
  }

  final AuthService _service;
  late final StreamSubscription<String?> _langganan;

  String? _email;
  bool _sudahSiap = false;

  /// Email pengguna yang sedang masuk, null bila belum masuk.
  String? get email => _email;

  bool get sudahMasuk => _email != null;

  /// False hanya sesaat saat aplikasi baru dibuka, sebelum
  /// Firebase melaporkan sesi yang tersimpan.
  bool get sudahSiap => _sudahSiap;

  Future<void> masuk({required String email, required String kataSandi}) =>
      _service.masuk(email: email, kataSandi: kataSandi);

  Future<void> daftar({required String email, required String kataSandi}) =>
      _service.daftar(email: email, kataSandi: kataSandi);

  Future<void> keluar() => _service.keluar();

  Future<void> kirimEmailAturUlangKataSandi(String email) =>
      _service.kirimEmailAturUlangKataSandi(email);

  @override
  void dispose() {
    _langganan.cancel();
    super.dispose();
  }
}
