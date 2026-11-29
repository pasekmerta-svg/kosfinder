import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/providers/kos_list_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/screens/kos_list_screen.dart';
import 'package:kosfinder/screens/owner_auth_screen.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository({this.signUpUser, this.signInUser});

  final User? signUpUser;
  final User? signInUser;
  Object? signUpError;
  Object? signInError;
  String? receivedEmail;
  String? receivedPassword;
  int signUpCount = 0;
  int signInCount = 0;
  User? _currentUser;

  @override
  User? get currentUser => _currentUser;

  @override
  Future<User?> signUp({
    required String email,
    required String password,
  }) async {
    signUpCount++;
    receivedEmail = email;
    receivedPassword = password;
    if (signUpError != null) throw signUpError!;
    _currentUser = signUpUser;
    return signUpUser;
  }

  @override
  Future<User?> signInWithPassword({
    required String email,
    required String password,
  }) async {
    signInCount++;
    receivedEmail = email;
    receivedPassword = password;
    if (signInError != null) throw signInError!;
    _currentUser = signInUser;
    return signInUser;
  }
}

class _EmptyKosRepository extends KosRepository {
  @override
  Future<List<Kos>> fetchPublicKos() async => const <Kos>[];
}

final User _testUser = User(
  id: 'owner-1',
  appMetadata: const <String, dynamic>{},
  userMetadata: const <String, dynamic>{},
  aud: 'authenticated',
  email: 'owner@example.com',
  createdAt: '2026-11-29T10:00:00.000Z',
);

Widget _buildAuthApp(_FakeAuthRepository repository) {
  return ChangeNotifierProvider<AuthProvider>(
    create: (_) => AuthProvider(repository),
    child: const MaterialApp(home: OwnerAuthScreen()),
  );
}

void main() {
  testWidgets('validates email and minimum password length', (tester) async {
    final repository = _FakeAuthRepository();
    await tester.pumpWidget(_buildAuthApp(repository));

    await tester.enterText(find.widgetWithText(TextField, 'Email'), 'invalid');
    await tester.enterText(find.widgetWithText(TextField, 'Kata Sandi'), '123');
    await tester.tap(find.text('Masuk'));
    await tester.pump();

    expect(find.text('Masukkan email yang valid.'), findsOneWidget);
    expect(find.text('Kata sandi minimal 6 karakter.'), findsOneWidget);
    expect(repository.signInCount, 0);
  });

  testWidgets('sign up succeeds and invokes success callback', (tester) async {
    final repository = _FakeAuthRepository(signUpUser: _testUser);
    var successCalled = false;

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => AuthProvider(repository),
        child: MaterialApp(
          home: OwnerAuthScreen(onAuthSuccess: () => successCalled = true),
        ),
      ),
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Email'),
      'owner@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Kata Sandi'),
      'secret1',
    );
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    expect(repository.signUpCount, 1);
    expect(repository.receivedEmail, 'owner@example.com');
    expect(repository.receivedPassword, 'secret1');
    expect(successCalled, isTrue);
  });

  testWidgets('sign in succeeds and invokes success callback', (tester) async {
    final repository = _FakeAuthRepository(signInUser: _testUser);
    var successCalled = false;

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => AuthProvider(repository),
        child: MaterialApp(
          home: OwnerAuthScreen(onAuthSuccess: () => successCalled = true),
        ),
      ),
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Email'),
      'owner@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Kata Sandi'),
      'secret1',
    );
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(repository.signInCount, 1);
    expect(successCalled, isTrue);
  });

  testWidgets('network error is shown and no session is created', (
    tester,
  ) async {
    final repository = _FakeAuthRepository()
      ..signInError = Exception('Network timeout');

    await tester.pumpWidget(_buildAuthApp(repository));
    await tester.enterText(
      find.widgetWithText(TextField, 'Email'),
      'owner@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Kata Sandi'),
      'secret1',
    );
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(repository.signInCount, 1);
    expect(repository.currentUser, isNull);
    expect(find.textContaining('Gagal koneksi'), findsOneWidget);
  });

  testWidgets('Kelola Kos opens owner authentication screen', (tester) async {
    final authRepository = _FakeAuthRepository();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<KosListProvider>(
            create: (_) => KosListProvider(_EmptyKosRepository()),
          ),
          ChangeNotifierProvider<AuthProvider>(
            create: (_) => AuthProvider(authRepository),
          ),
        ],
        child: const MaterialApp(home: KosListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Kelola Kos'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk sebagai Pemilik'), findsOneWidget);
  });
}
