// Halaman masuk dan daftar akun pakai email dan kata sandi.
// Di sini juga ada lupa kata sandi.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _kataSandiController = TextEditingController();

  bool _modeDaftar = false;
  bool _kataSandiTerlihat = false;
  bool _sedangProses = false;

  @override
  void dispose() {
    _emailController.dispose();
    _kataSandiController.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sedangProses = true);
    try {
      final auth = context.read<AuthProvider>();
      if (_modeDaftar) {
        await auth.daftar(
          email: _emailController.text,
          kataSandi: _kataSandiController.text,
        );
      } else {
        await auth.masuk(
          email: _emailController.text,
          kataSandi: _kataSandiController.text,
        );
      }
      // Berhasil: AuthGate yang mengganti halaman.
    } on AuthException catch (e) {
      if (mounted) _tampilkanPesan(e.pesan);
    } finally {
      if (mounted) setState(() => _sedangProses = false);
    }
  }

  Future<void> _lupaKataSandi() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      _tampilkanPesan('Isi email dulu, lalu ketuk Lupa kata sandi.');
      return;
    }
    try {
      await context.read<AuthProvider>().kirimEmailAturUlangKataSandi(email);
      if (mounted) {
        _tampilkanPesan('Email atur ulang kata sandi terkirim ke $email.');
      }
    } on AuthException catch (e) {
      if (mounted) _tampilkanPesan(e.pesan);
    }
  }

  void _tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Image.asset(
                    'assets/images/glowpedia_logo.png',
                    height: 96,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.spa, size: 72),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Glowpedia 3009',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _modeDaftar
                        ? 'Buat akun untuk mulai menjelajah.'
                        : 'Masuk untuk melanjutkan.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const <String>[AutofillHints.email],
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final email = (value ?? '').trim();
                      if (email.isEmpty) return 'Email wajib diisi.';
                      if (!email.contains('@') || !email.contains('.')) {
                        return 'Format email tidak benar.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _kataSandiController,
                    obscureText: !_kataSandiTerlihat,
                    autofillHints: const <String>[AutofillHints.password],
                    decoration: InputDecoration(
                      labelText: 'Kata sandi',
                      prefixIcon: const Icon(Icons.lock_outlined),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _kataSandiTerlihat
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () => setState(
                          () => _kataSandiTerlihat = !_kataSandiTerlihat,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Kata sandi wajib diisi.';
                      }
                      if (_modeDaftar && value.length < 6) {
                        return 'Kata sandi minimal 6 karakter.';
                      }
                      return null;
                    },
                  ),
                  if (!_modeDaftar)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _sedangProses ? null : _lupaKataSandi,
                        child: const Text('Lupa kata sandi?'),
                      ),
                    ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _sedangProses ? null : _kirim,
                    child: _sedangProses
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_modeDaftar ? 'Daftar' : 'Masuk'),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _sedangProses
                        ? null
                        : () => setState(() => _modeDaftar = !_modeDaftar),
                    child: Text(
                      _modeDaftar
                          ? 'Sudah punya akun? Masuk'
                          : 'Belum punya akun? Daftar',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
