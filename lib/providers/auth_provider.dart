import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../repositories/auth_repository.dart';

/// Provider state autentikasi pemilik kos.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final AuthRepository _repository;

  bool _isLoading = false;
  String? _errorMessage;
  User? _currentUser;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  User? get currentUser => _currentUser ?? _repository.currentUser;

  Future<bool> signUp({required String email, required String password}) async {
    return _authenticate(
      () => _repository.signUp(email: email, password: password),
    );
  }

  Future<bool> signIn({required String email, required String password}) async {
    return _authenticate(
      () => _repository.signInWithPassword(email: email, password: password),
    );
  }

  Future<bool> signInWithPassword({
    required String email,
    required String password,
  }) {
    return signIn(email: email, password: password);
  }

  Future<bool> _authenticate(Future<User?> Function() operation) async {
    if (_isLoading) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await operation();
      _currentUser = user;
      if (user == null) {
        _errorMessage = 'Autentikasi gagal. Periksa email dan kata sandi Anda.';
        return false;
      }
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message.isNotEmpty
          ? error.message
          : 'Email atau kata sandi tidak valid.';
      return false;
    } catch (_) {
      _errorMessage = 'Gagal koneksi. Periksa internet Anda lalu coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signOut() async {
    if (_isLoading) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.signOut();
      _currentUser = null;
      return true;
    } catch (_) {
      _errorMessage = 'Gagal koneksi. Periksa internet Anda lalu coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void refreshCurrentUser() {
    _currentUser = _repository.currentUser;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
