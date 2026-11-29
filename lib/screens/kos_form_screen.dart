import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/owner_kos_provider.dart';

/// Form tambah kos milik pemilik yang sedang login.
class KosFormScreen extends StatefulWidget {
  const KosFormScreen({super.key});

  @override
  State<KosFormScreen> createState() => _KosFormScreenState();
}

class _KosFormScreenState extends State<KosFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _areaController = TextEditingController();
  final TextEditingController _hargaController = TextEditingController();
  final TextEditingController _sisaController = TextEditingController();
  final TextEditingController _hpController = TextEditingController();
  final TextEditingController _catatanController = TextEditingController();

  String _jenisKos = Kos.jenisKosOptions.first;
  final Set<String> _selectedFasilitas = <String>{};

  @override
  void dispose() {
    _namaController.dispose();
    _areaController.dispose();
    _hargaController.dispose();
    _sisaController.dispose();
    _hpController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  String? _requiredText(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final ownerProvider = context.read<OwnerKosProvider>();
    final user = authProvider.currentUser;
    if (user == null) {
      ownerProvider.clearErrorForForm();
      return;
    }

    final success = await ownerProvider.addKos(
      ownerId: user.id,
      nama: _namaController.text.trim(),
      areaAlamat: _areaController.text.trim(),
      hargaBulanan: int.parse(_hargaController.text.trim()),
      jenisKos: _jenisKos,
      sisaKamar: int.parse(_sisaController.text.trim()),
      fasilitas: _selectedFasilitas.toList(),
      catatan: _catatanController.text.trim().isEmpty
          ? null
          : _catatanController.text.trim(),
      nomorHpWa: _hpController.text.trim(),
    );

    if (!mounted) return;
    if (success) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Kos')),
      body: Consumer<OwnerKosProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  TextFormField(
                    key: const Key('kos-nama'),
                    controller: _namaController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Nama kos',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => _requiredText(value, 'Nama kos'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('kos-area'),
                    controller: _areaController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Area/alamat',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => _requiredText(value, 'Area/alamat'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('kos-harga'),
                    controller: _hargaController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Harga bulanan',
                      prefixText: 'Rp ',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final required = _requiredText(value, 'Harga bulanan');
                      if (required != null) return required;
                      final harga = int.tryParse(value!.trim());
                      if (harga == null || harga <= 0) {
                        return 'Harga bulanan harus lebih dari 0.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _jenisKos,
                    decoration: const InputDecoration(
                      labelText: 'Jenis kos',
                      border: OutlineInputBorder(),
                    ),
                    items: Kos.jenisKosOptions
                        .map(
                          (jenis) => DropdownMenuItem<String>(
                            value: jenis,
                            child: Text(jenis),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _jenisKos = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('kos-sisa'),
                    controller: _sisaController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Sisa kamar',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final required = _requiredText(value, 'Sisa kamar');
                      if (required != null) return required;
                      final sisa = int.tryParse(value!.trim());
                      if (sisa == null || sisa < 0) {
                        return 'Sisa kamar tidak boleh negatif.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('kos-hp'),
                    controller: _hpController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Nomor HP/WA',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => _requiredText(value, 'Nomor HP/WA'),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Fasilitas',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: Kos.fasilitasOptions.map((fasilitas) {
                      return FilterChip(
                        label: Text(fasilitas),
                        selected: _selectedFasilitas.contains(fasilitas),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedFasilitas.add(fasilitas);
                            } else {
                              _selectedFasilitas.remove(fasilitas);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('kos-catatan'),
                    controller: _catatanController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Catatan (opsional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (provider.errorMessage != null) ...<Widget>[
                    const SizedBox(height: 12),
                    Material(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          provider.errorMessage!,
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onErrorContainer,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: provider.isLoading ? null : _submit,
                    child: provider.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Simpan'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
