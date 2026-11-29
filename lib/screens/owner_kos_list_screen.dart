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

  Future<void> _editKos(Kos kos) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => KosFormScreen(kos: kos)),
    );
  }

  Future<void> _confirmDelete(Kos kos) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Kos?'),
        content: Text(
          'Kos "${kos.nama}" akan dihapus permanen. Tindakan ini tidak dapat '
          'dibatalkan.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !mounted) return;
    final ownerId = context.read<AuthProvider>().currentUser?.id;
    if (ownerId == null) return;

    await context.read<OwnerKosProvider>().deleteKos(
      id: kos.id,
      ownerId: ownerId,
    );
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

          if (ownerProvider.errorMessage != null &&
              ownerProvider.items.isEmpty) {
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
            child: Column(
              children: <Widget>[
                if (ownerProvider.errorMessage != null)
                  Material(
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(child: Text(ownerProvider.errorMessage!)),
                          TextButton(
                            onPressed: () {
                              if (user != null) {
                                ownerProvider.loadKos(user.id);
                              }
                            },
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: ownerProvider.items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final kos = ownerProvider.items[index];
                      return _OwnerKosCard(
                        kos: kos,
                        onEdit: () => _editKos(kos),
                        onDelete: () => _confirmDelete(kos),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OwnerKosCard extends StatelessWidget {
  const _OwnerKosCard({
    required this.kos,
    required this.onEdit,
    required this.onDelete,
  });

  final Kos kos;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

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
                PopupMenuButton<String>(
                  tooltip: 'Aksi ${kos.nama}',
                  onSelected: (action) {
                    if (action == 'edit') onEdit();
                    if (action == 'delete') onDelete();
                  },
                  itemBuilder: (context) => const <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(value: 'edit', child: Text('Ubah')),
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: Text('Hapus'),
                    ),
                  ],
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
