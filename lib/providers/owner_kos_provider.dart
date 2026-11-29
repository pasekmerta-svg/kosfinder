import 'package:flutter/foundation.dart';

import '../models/kos.dart';
import '../repositories/kos_repository.dart';

/// Provider untuk daftar kos milik pemilik yang sedang login.
class OwnerKosProvider extends ChangeNotifier {
  OwnerKosProvider(this._repository);

  final KosRepository _repository;

  List<Kos> _items = const <Kos>[];
  bool _isLoading = false;
  String? _errorMessage;

  List<Kos> get items => _items;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isEmpty => !_isLoading && _errorMessage == null && _items.isEmpty;

  Future<bool> addKos({
    required String ownerId,
    required String nama,
    required String areaAlamat,
    required int hargaBulanan,
    required String jenisKos,
    required int sisaKamar,
    required List<String> fasilitas,
    required String? catatan,
    required String nomorHpWa,
  }) async {
    if (_isLoading) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.insertKos(
        ownerId: ownerId,
        nama: nama,
        areaAlamat: areaAlamat,
        hargaBulanan: hargaBulanan,
        jenisKos: jenisKos,
        sisaKamar: sisaKamar,
        fasilitas: fasilitas,
        catatan: catatan,
        nomorHpWa: nomorHpWa,
      );
      final result = await _repository.fetchKosByOwnerId(ownerId);
      _items = List<Kos>.unmodifiable(result);
      return true;
    } catch (_) {
      _errorMessage =
          'Gagal menyimpan kos. Periksa koneksi internet Anda lalu coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateKos({
    required String id,
    required String ownerId,
    required String nama,
    required String areaAlamat,
    required int hargaBulanan,
    required String jenisKos,
    required int sisaKamar,
    required List<String> fasilitas,
    required String? catatan,
    required String nomorHpWa,
  }) async {
    if (_isLoading) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedKos = await _repository.updateKos(
        id: id,
        ownerId: ownerId,
        nama: nama,
        areaAlamat: areaAlamat,
        hargaBulanan: hargaBulanan,
        jenisKos: jenisKos,
        sisaKamar: sisaKamar,
        fasilitas: fasilitas,
        catatan: catatan,
        nomorHpWa: nomorHpWa,
      );
      _items = List<Kos>.unmodifiable(
        _items.map((item) => item.id == id ? updatedKos : item).toList(),
      );
      return true;
    } catch (_) {
      _errorMessage = 'Gagal memperbarui kos. Periksa koneksi internet Anda lalu coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteKos({required String id, required String ownerId}) async {
    if (_isLoading) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteKos(id: id, ownerId: ownerId);
      _items = List<Kos>.unmodifiable(_items.where((item) => item.id != id));
      return true;
    } catch (_) {
      _errorMessage =
          'Gagal menghapus kos. Periksa koneksi internet Anda lalu coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadKos(String ownerId) async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.fetchKosByOwnerId(ownerId);
      _items = List<Kos>.unmodifiable(result);
    } catch (_) {
      _errorMessage = 'Gagal memuat data kos. Periksa koneksi internet Anda lalu coba lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _items = const <Kos>[];
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  void clearErrorForForm() {
    _errorMessage =
        'Sesi pemilik tidak tersedia. Masuk kembali untuk menambah kos.';
    notifyListeners();
  }
}
