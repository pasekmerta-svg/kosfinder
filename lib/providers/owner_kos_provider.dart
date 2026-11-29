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
}
