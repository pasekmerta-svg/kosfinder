import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository({this.user});

  User? user;
  User? signUpResult;
  User? signInResult;
  Object? signUpError;
  Object? signInError;
  Object? signOutError;
  int signUpCount = 0;
  int signInCount = 0;
  int signOutCount = 0;

  @override
  User? get currentUser => user;

  @override
  Future<User?> signUp({
    required String email,
    required String password,
  }) async {
    signUpCount++;
    if (signUpError != null) throw signUpError!;
    user = signUpResult;
    return signUpResult;
  }

  @override
  Future<User?> signInWithPassword({
    required String email,
    required String password,
  }) async {
    signInCount++;
    if (signInError != null) throw signInError!;
    user = signInResult;
    return signInResult;
  }

  @override
  Future<void> signOut() async {
    signOutCount++;
    if (signOutError != null) throw signOutError!;
    user = null;
  }
}

final User _testUser = User(
  id: 'owner-1',
  appMetadata: const <String, dynamic>{},
  userMetadata: const <String, dynamic>{},
  aud: 'authenticated',
  email: 'owner@example.com',
  createdAt: '2026-11-30T10:00:00.000Z',
);

void main() {
  test('signUp stores the authenticated user and clears loading state', () async {
    final repository = _FakeAuthRepository()..signUpResult = _testUser;
    final provider = AuthProvider(repository);

    final result = await provider.signUp(
      email: 'owner@example.com',
      password: 'secret1',
    );

    expect(result, isTrue);
    expect(repository.signUpCount, 1);
    expect(provider.currentUser, _testUser);
    expect(provider.isLoading, isFalse);
    expect(provider.errorMessage, isNull);
  });

  test('signIn reports Supabase authentication errors', () async {
    final repository = _FakeAuthRepository()
      ..signInError = const AuthException('Invalid login credentials');
    final provider = AuthProvider(repository);

    final result = await provider.signIn(
      email: 'owner@example.com',
      password: 'wrong-password',
    );

    expect(result, isFalse);
    expect(provider.currentUser, isNull);
    expect(
      provider.errorMessage,
      'Invalid login credentials',
    );
    expect(provider.isLoading, isFalse);
  });

  test('network failure does not create an authenticated session', () async {
    final repository = _FakeAuthRepository()
      ..signInError = Exception('Network timeout');
    final provider = AuthProvider(repository);

    final result = await provider.signIn(
      email: 'owner@example.com',
      password: 'secret1',
    );

    expect(result, isFalse);
    expect(provider.currentUser, isNull);
    expect(provider.errorMessage, contains('Gagal koneksi'));
    expect(provider.isLoading, isFalse);
  });

  test('signOut clears session and reports failure without clearing user', () async {
    final repository = _FakeAuthRepository(user: _testUser);
    final provider = AuthProvider(repository);

    expect(await provider.signOut(), isTrue);
    expect(repository.signOutCount, 1);
    expect(provider.currentUser, isNull);

    repository.user = _testUser;
    repository.signOutError = Exception('Network timeout');
    provider.refreshCurrentUser();

    expect(await provider.signOut(), isFalse);
    expect(provider.currentUser, _testUser);
    expect(provider.errorMessage, contains('Gagal koneksi'));
    expect(provider.isLoading, isFalse);
  });

  test('refreshCurrentUser and clearError update exposed provider state', () async {
    final repository = _FakeAuthRepository(user: _testUser);
    final provider = AuthProvider(repository);
    provider.refreshCurrentUser();

    expect(provider.currentUser, _testUser);

    repository.signInError = Exception('Network timeout');
    await provider.signIn(email: 'owner@example.com', password: 'secret1');
    expect(provider.errorMessage, isNotNull);

    provider.clearError();
    expect(provider.errorMessage, isNull);
  });
}
