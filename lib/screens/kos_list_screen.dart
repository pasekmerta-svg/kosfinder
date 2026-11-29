import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_list_provider.dart';
import 'about_screen.dart';
import 'kos_detail_screen.dart';
import 'owner_auth_screen.dart';
import 'owner_kos_list_screen.dart';

/// Halaman beranda publik yang menampilkan daftar kos terbaru tanpa login.
class KosListScreen extends StatefulWidget {
  const KosListScreen({super.key});

  @override
  State<KosListScreen> createState() => _KosListScreenState();
}

class _KosListScreenState extends State<KosListScreen> {
  final TextEditingController _areaController = TextEditingController();
  final TextEditingController _maxHargaController = TextEditingController();
  bool _filterControllersInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<KosListProvider>().loadKos();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_filterControllersInitialized) {
      final provider = context.read<KosListProvider>();
      _areaController.text = provider.areaQuery;
      if (provider.maxHarga != null) {
        _maxHargaController.text = provider.maxHarga.toString();
      }
      _filterControllersInitialized = true;
    }
  }

  @override
  void dispose() {
    _areaController.dispose();
    _maxHargaController.dispose();
    super.dispose();
  }

  void _resetFilters(KosListProvider provider) {
    _areaController.clear();
    _maxHargaController.clear();
    provider.resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KosFinder'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Kelola Kos',
            icon: const Icon(Icons.manage_accounts_outlined),
            onPressed: () {
              final authProvider = context.read<AuthProvider>();
              if (authProvider.currentUser != null) {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const OwnerKosListScreen(),
                  ),
                );
                return;
              }
              Navigator.of(context).push(
                MaterialPageRoute<bool>(
                  builder: (_) => const OwnerAuthScreen(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'About',
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
              );
            },
          ),
        ],
      ),
      body: Consumer<KosListProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.items.isEmpty) {
            return Column(
              children: <Widget>[
                _FilterPanel(
                  areaController: _areaController,
                  maxHargaController: _maxHargaController,
                  provider: provider,
                  onReset: () => _resetFilters(provider),
                ),
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
            );
          }

          if (provider.errorMessage != null && provider.items.isEmpty) {
            return Column(
              children: <Widget>[
                _FilterPanel(
                  areaController: _areaController,
                  maxHargaController: _maxHargaController,
                  provider: provider,
                  onReset: () => _resetFilters(provider),
                ),
                Expanded(
                  child: _ErrorKosView(
                    message: provider.errorMessage!,
                    onRetry: provider.loadKos,
                  ),
                ),
              ],
            );
          }

          if (provider.items.isEmpty) {
            return RefreshIndicator(
              onRefresh: provider.loadKos,
              child: Column(
                children: <Widget>[
                  _FilterPanel(
                    areaController: _areaController,
                    maxHargaController: _maxHargaController,
                    provider: provider,
                    onReset: () => _resetFilters(provider),
                  ),
                  Expanded(
                    child: provider.hasActiveFilters
                        ? const _EmptyFilterView()
                        : const _EmptyKosView(),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.loadKos,
            child: Column(
              children: <Widget>[
                _FilterPanel(
                  areaController: _areaController,
                  maxHargaController: _maxHargaController,
                  provider: provider,
                  onReset: () => _resetFilters(provider),
                ),
                if (provider.errorMessage != null)
                  _InlineErrorBanner(
                    message: provider.errorMessage!,
                    onRetry: provider.loadKos,
                  ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final kos = provider.items[index];
                      return _KosCard(
                        kos: kos,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => KosDetailScreen(kosId: kos.id),
                            ),
                          );
                        },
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

class _FilterPanel extends StatelessWidget {
  const _FilterPanel({
    required this.areaController,
    required this.maxHargaController,
    required this.provider,
    required this.onReset,
  });

  final TextEditingController areaController;
  final TextEditingController maxHargaController;
  final KosListProvider provider;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      child: ExpansionTile(
        initiallyExpanded: false,
        maintainState: true,
        leading: const Icon(Icons.tune),
        title: const Text('Cari & filter kos'),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                TextField(
                  controller: areaController,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    labelText: 'Cari area/alamat',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: provider.setAreaQuery,
                  onSubmitted: (_) => provider.applyFilters(),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: maxHargaController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga maksimal',
                    hintText: 'maks Rp...',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
                    provider.setMaxHarga(
                      digits.isEmpty ? null : int.tryParse(digits),
                    );
                  },
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: provider.jenisKos,
                  decoration: const InputDecoration(
                    labelText: 'Jenis kos',
                    border: OutlineInputBorder(),
                  ),
                  items: <DropdownMenuItem<String>>[
                    const DropdownMenuItem<String>(
                      value: null,
                      child: Text('Semua jenis'),
                    ),
                    ...Kos.jenisKosOptions.map(
                      (jenis) => DropdownMenuItem<String>(
                        value: jenis,
                        child: Text(jenis),
                      ),
                    ),
                  ],
                  onChanged: provider.setJenisKos,
                ),
                const SizedBox(height: 8),
                Text('Fasilitas', style: theme.textTheme.labelLarge),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: Kos.fasilitasOptions.map((fasilitas) {
                    final selected = provider.selectedFasilitas.contains(
                      fasilitas,
                    );
                    return FilterChip(
                      label: Text(fasilitas),
                      selected: selected,
                      onSelected: (_) => provider.toggleFasilitas(fasilitas),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onReset,
                        child: const Text('Reset'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: provider.applyFilters,
                        child: const Text('Terapkan'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KosCard extends StatelessWidget {
  const _KosCard({required this.kos, required this.onTap});

  final Kos kos;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      kos.nama,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusBadge(kos: kos),
                ],
              ),
              const SizedBox(height: 8),
              _InfoRow(icon: Icons.location_on_outlined, text: kos.areaAlamat),
              const SizedBox(height: 4),
              _InfoRow(
                icon: Icons.payments_outlined,
                text: '${_formatRupiah(kos.hargaBulanan)} / bulan',
              ),
              const SizedBox(height: 4),
              _InfoRow(icon: Icons.people_outline, text: 'Kos ${kos.jenisKos}'),
              if (kos.fasilitas.isNotEmpty) ...<Widget>[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: kos.fasilitas
                      .map(
                        (fasilitas) => Chip(
                          label: Text(fasilitas),
                          visualDensity: VisualDensity.compact,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          backgroundColor: colorScheme.surfaceContainerHighest,
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.kos});

  final Kos kos;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isPenuh = kos.isPenuh;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isPenuh
            ? colorScheme.errorContainer
            : colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            isPenuh ? Icons.block : Icons.meeting_room_outlined,
            size: 16,
            color: isPenuh
                ? colorScheme.onErrorContainer
                : colorScheme.onPrimaryContainer,
          ),
          const SizedBox(width: 4),
          Text(
            isPenuh ? 'Penuh' : 'Sisa ${kos.sisaKamar} kamar',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: isPenuh
                  ? colorScheme.onErrorContainer
                  : colorScheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: <Widget>[
        Icon(icon, size: 18, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }
}

class _EmptyKosView extends StatelessWidget {
  const _EmptyKosView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: <Widget>[
        const SizedBox(height: 80),
        Icon(
          Icons.home_work_outlined,
          size: 56,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(height: 16),
        Text(
          'Belum ada data kos',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Saat ini belum ada kos yang terdaftar.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _EmptyFilterView extends StatelessWidget {
  const _EmptyFilterView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.search_off,
            size: 56,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'Tidak ada kos yang sesuai filter',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}

class _ErrorKosView extends StatelessWidget {
  const _ErrorKosView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: <Widget>[
        Icon(Icons.wifi_off, size: 32, color: theme.colorScheme.error),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 8),
        Align(
          child: FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
          ),
        ),
      ],
    );
  }
}

class _InlineErrorBanner extends StatelessWidget {
  const _InlineErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: <Widget>[
            Icon(Icons.wifi_off, size: 18, color: colorScheme.onErrorContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colorScheme.onErrorContainer),
              ),
            ),
            TextButton(onPressed: onRetry, child: const Text('Coba Lagi')),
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
  return 'Rp$buffer';
}
