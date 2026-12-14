import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glowpedia_3009/main.dart';
import 'package:glowpedia_3009/providers/auth_provider.dart';
import 'package:glowpedia_3009/services/auth_service.dart';

/// Layanan autentikasi palsu untuk test: tidak menyentuh Firebase.
class FakeAuthService implements AuthService {
  final StreamController<String?> _controller =
      StreamController<String?>.broadcast();

  String? emailSaatIni;

  @override
  Stream<String?> get emailPengguna async* {
    yield emailSaatIni;
    yield* _controller.stream;
  }

  @override
  Future<void> masuk({required String email, required String kataSandi}) async {
    if (kataSandi != 'rahasia') {
      throw const AuthException('Email atau kata sandi salah.');
    }
    emailSaatIni = email;
    _controller.add(email);
  }

  @override
  Future<void> daftar(
      {required String email, required String kataSandi}) async {
    emailSaatIni = email;
    _controller.add(email);
  }

  @override
  Future<void> keluar() async {
    emailSaatIni = null;
    _controller.add(null);
  }

  @override
  Future<void> kirimEmailAturUlangKataSandi(String email) async {}
}

void main() {
  testWidgets('belum masuk: gerbang menampilkan halaman login', (tester) async {
    final auth = AuthProvider(FakeAuthService());
    await tester.pumpWidget(GlowpediaApp(auth: auth));
    await tester.pump();

    expect(find.text('Masuk untuk melanjutkan.'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Masuk'), findsOneWidget);
  });

  testWidgets('masuk dengan kata sandi benar membuka beranda', (tester) async {
    final auth = AuthProvider(FakeAuthService());
    await tester.pumpWidget(GlowpediaApp(auth: auth));
    await tester.pump();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'devina@glowpedia.id',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Kata sandi'),
      'rahasia',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Glowpedia 3009'), findsWidgets);
    expect(find.byIcon(Icons.settings), findsOneWidget);
  });

  testWidgets('kata sandi salah menampilkan pesan galat', (tester) async {
    final auth = AuthProvider(FakeAuthService());
    await tester.pumpWidget(GlowpediaApp(auth: auth));
    await tester.pump();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'devina@glowpedia.id',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Kata sandi'),
      'salah',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Email atau kata sandi salah.'), findsOneWidget);
  });

  testWidgets('daftar akun baru langsung membuka beranda', (tester) async {
    final auth = AuthProvider(FakeAuthService());
    await tester.pumpWidget(GlowpediaApp(auth: auth));
    await tester.pump();

    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'baru@glowpedia.id',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Kata sandi'),
      'rahasia',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.settings), findsOneWidget);
  });

  test('pesan galat Firebase diterjemahkan', () {
    expect(
      FirebaseAuthService.pesanGalat('email-already-in-use'),
      contains('sudah terdaftar'),
    );
    expect(
      FirebaseAuthService.pesanGalat('weak-password'),
      contains('minimal 6'),
    );
  });
}
