import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/owner_kos_provider.dart';
import 'kos_form_screen.dart';
import 'kos_list_screen.dart';

/// Daftar kos milik pemilik yang sedang login.
class OwnerKosListScreen extends StatefulWidget {
  const OwnerKosListScreen({super.key});

  @override
  State<OwnerKosListScreen> createState() => _OwnerKosListScreenState();
}

class _OwnerKosListScreenState extends State<OwnerKosListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final authProvider = context.read<AuthProvider>();
      final ownerProvider = context.read<OwnerKosProvider>();
      final user = authProvider.currentUser;
      if (user != null) {
        ownerProvider.loadKos(user.id);
      }
    });
  }

  Future<void> _logout() async {
    final authProvider = context.read<AuthProvider>();
    final ownerProvider = context.read<OwnerKosProvider>();
    final success = await authProvider.signOut();
    if (!mounted) return;

    if (success) {
      ownerProvider.clear();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const KosListScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kos Saya'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Tambah Kos',
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const KosFormScreen()),
              );
            },
          ),
          TextButton.icon(
            onPressed: context.watch<AuthProvider>().isLoading ? null : _logout,
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          ),
        ],
      ),
      body: Consumer2<AuthProvider, OwnerKosProvider>(
        builder: (context, authProvider, ownerProvider, _) {
          final user = authProvider.currentUser;
          if (ownerProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (ownerProvider.errorMessage != null) {
            return _OwnerErrorView(
              message: ownerProvider.errorMessage!,
              onRetry: () {
                if (user != null) {
                  ownerProvider.loadKos(user.id);
                }
              },
            );
          }

          if (ownerProvider.isEmpty) {
            return const _OwnerEmptyView();
          }

          return RefreshIndicator(
            onRefresh: () async {
              if (user != null) {
                await ownerProvider.loadKos(user.id);
              }
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: ownerProvider.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return _OwnerKosCard(kos: ownerProvider.items[index]);
              },
            ),
          );
        },
      ),
    );
  }
}

class _OwnerKosCard extends StatelessWidget {
  const _OwnerKosCard({required this.kos});

  final Kos kos;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPenuh = kos.isPenuh;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    kos.nama,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isPenuh
                        ? theme.colorScheme.errorContainer
                        : theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isPenuh ? 'Penuh' : 'Sisa ${kos.sisaKamar} kamar',
                    style: theme.textTheme.labelMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(kos.areaAlamat),
            Text('Rp${_formatRupiah(kos.hargaBulanan)} / bulan'),
            Text('Kos ${kos.jenisKos}'),
          ],
        ),
      ),
    );
  }
}

class _OwnerEmptyView extends StatelessWidget {
  const _OwnerEmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.home_work_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada kos yang Anda daftarkan.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _OwnerErrorView extends StatelessWidget {
  const _OwnerErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.wifi_off, size: 56),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatRupiah(int amount) {
  final digits = amount.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    if (i > 0 && remaining % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
