// Pengaturan mode gelap, tampilan list/grid, info akun, dan logout.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    AuthProvider? auth;
    try {
      auth = context.watch<AuthProvider>();
    } on ProviderNotFoundException {
      auth = null;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: <Widget>[
          SwitchListTile(
            secondary: Icon(
              settings.isDarkMode ? Icons.dark_mode : Icons.light_mode,
            ),
            title: const Text('Mode gelap'),
            subtitle: Text(
              settings.isDarkMode
                  ? 'Tampilan gelap sedang aktif.'
                  : 'Tampilan terang sedang aktif.',
            ),
            value: settings.isDarkMode,
            onChanged: (value) =>
                context.read<SettingsProvider>().setDarkMode(value),
          ),
          const Divider(),
          ListTile(
            leading: Icon(
              settings.isGridView ? Icons.grid_view : Icons.view_list,
            ),
            title: const Text('Tampilan Product Reference'),
            subtitle: Text(
              settings.isGridView
                  ? 'Produk ditampilkan sebagai grid.'
                  : 'Produk ditampilkan sebagai list.',
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SegmentedButton<bool>(
              segments: const <ButtonSegment<bool>>[
                ButtonSegment<bool>(
                  value: false,
                  icon: Icon(Icons.view_list),
                  label: Text('List'),
                ),
                ButtonSegment<bool>(
                  value: true,
                  icon: Icon(Icons.grid_view),
                  label: Text('Grid'),
                ),
              ],
              selected: <bool>{settings.isGridView},
              onSelectionChanged: (selection) =>
                  context.read<SettingsProvider>().setGridView(selection.first),
            ),
          ),
          if (auth != null && auth.sudahMasuk) ...<Widget>[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.account_circle_outlined),
              title: const Text('Akun'),
              subtitle: Text(auth.email ?? ''),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Keluar'),
              onTap: () async {
                await auth!.keluar();
                if (context.mounted) {
                  // Kembali ke halaman login tampil lagi.
                  Navigator.of(context).popUntil((route) => route.isFirst);
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}
