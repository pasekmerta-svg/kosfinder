import 'package:supabase_flutter/supabase_flutter.dart';

/// Repository pembungkus Supabase Auth untuk daftar, masuk, dan keluar.
class AuthRepository {
  AuthRepository({this.client});

  final SupabaseClient? client;

  SupabaseClient get _supabase => client ?? Supabase.instance.client;

  User? get currentUser => _supabase.auth.currentUser;

  Future<User?> signUp({
    required String email,
    required String password,
  }) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
    );
    return response.user;
  }

  Future<User?> signInWithPassword({
    required String email,
    required String password,
  }) async {
    final response = await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return response.user;
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
}
