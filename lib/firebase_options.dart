// Konfigurasi Firebase Glowpedia 3009.
//
// PENTING: nilai di bawah ini masih CONTOH (placeholder), bukan
// konfigurasi proyek sungguhan. Pemilik proyek menggantinya
// dengan menjalankan perintah berikut di folder proyek:
//
//   dart pub global activate flutterfire_cli
//   flutterfire configure
//
// lalu memilih proyek Firebase miliknya. Perintah itu menimpa
// file ini dengan konfigurasi asli. Selama apiKey masih diawali
// 'GANTI', aplikasi menampilkan halaman "Firebase belum
// dikonfigurasi" dan tidak membuka beranda.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        return android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'GANTI_DENGAN_API_KEY_PROYEK_FIREBASE',
    appId: 'GANTI_DENGAN_APP_ID',
    messagingSenderId: 'GANTI_DENGAN_SENDER_ID',
    projectId: 'GANTI_DENGAN_PROJECT_ID',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'GANTI_DENGAN_API_KEY_PROYEK_FIREBASE',
    appId: 'GANTI_DENGAN_APP_ID',
    messagingSenderId: 'GANTI_DENGAN_SENDER_ID',
    projectId: 'GANTI_DENGAN_PROJECT_ID',
    storageBucket: 'GANTI_DENGAN_STORAGE_BUCKET',
  );

  /// True bila file ini sudah diganti konfigurasi asli oleh
  /// `flutterfire configure`.
  static bool get sudahDikonfigurasi =>
      !currentPlatform.apiKey.startsWith('GANTI');
}
