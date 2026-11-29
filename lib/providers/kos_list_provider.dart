import 'package:flutter/foundation.dart';

import '../models/kos.dart';
import '../repositories/kos_repository.dart';

/// Provider untuk mengelola state daftar kos publik pada halaman beranda.
class KosListProvider extends ChangeNotifier {
  KosListProvider(this._repository);

  final KosRepository _repository;

  List<Kos> _items = const <Kos>[];
  bool _isLoading = false;
  String? _errorMessage;
  String _areaQuery = '';
  int? _maxHarga;
  String? _jenisKos;
  List<String> _selectedFasilitas = const <String>[];

  List<Kos> get items => _items;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isEmpty => !_isLoading && _errorMessage == null && _items.isEmpty;
  String get areaQuery => _areaQuery;
  int? get maxHarga => _maxHarga;
  String? get jenisKos => _jenisKos;
  List<String> get selectedFasilitas =>
      List<String>.unmodifiable(_selectedFasilitas);
  bool get hasActiveFilters =>
      _areaQuery.trim().isNotEmpty ||
      _maxHarga != null ||
      _jenisKos != null ||
      _selectedFasilitas.isNotEmpty;

  void setAreaQuery(String value) {
    _areaQuery = value;
    notifyListeners();
  }

  void setMaxHarga(int? value) {
    _maxHarga = value;
    notifyListeners();
  }

  void setJenisKos(String? value) {
    _jenisKos = value;
    notifyListeners();
  }

  void setFasilitas(List<String> values) {
    _selectedFasilitas = List<String>.unmodifiable(values);
    notifyListeners();
  }

  void toggleFasilitas(String value) {
    final current = List<String>.from(_selectedFasilitas);
    if (current.contains(value)) {
      current.remove(value);
    } else {
      current.add(value);
    }
    _selectedFasilitas = List<String>.unmodifiable(current);
    notifyListeners();
  }

  Future<void> applyFilters() async {
    await loadKos(
      areaAlamat: _areaQuery,
      maxHarga: _maxHarga,
      jenisKos: _jenisKos,
      fasilitas: _selectedFasilitas,
    );
  }

  Future<void> resetFilters() async {
    _areaQuery = '';
    _maxHarga = null;
    _jenisKos = null;
    _selectedFasilitas = const <String>[];
    await loadKos();
  }

  Future<void> clearFilters() async {
    await resetFilters();
  }

  /// Memuat ulang daftar kos publik terbaru dari repository.
  Future<void> loadKos({
    String? areaAlamat,
    int? maxHarga,
    String? jenisKos,
    List<String>? fasilitas,
  }) async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final hasFilters =
          (areaAlamat?.trim().isNotEmpty == true) ||
          maxHarga != null ||
          (jenisKos?.isNotEmpty == true) ||
          (fasilitas?.isNotEmpty == true);
      final result = hasFilters
          ? await _repository.fetchFilteredKos(
              areaAlamat: areaAlamat,
              maxHarga: maxHarga,
              jenisKos: jenisKos,
              fasilitas: fasilitas,
            )
          : await _repository.fetchPublicKos();
      _items = List<Kos>.unmodifiable(result);
    } catch (_) {
      _errorMessage = 'Gagal memuat data kos. Periksa koneksi internet Anda lalu coba lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
