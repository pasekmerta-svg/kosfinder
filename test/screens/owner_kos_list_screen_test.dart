import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/providers/kos_list_provider.dart';
import 'package:kosfinder/providers/owner_kos_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/screens/owner_kos_list_screen.dart';
import 'package:kosfinder/screens/kos_list_screen.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeOwnerKosRepository extends KosRepository {
  _FakeOwnerKosRepository({this.result = const <Kos>[], this.error});

  List<Kos> result;
  Object? error;
  String? receivedOwnerId;
  int fetchCount = 0;

  @override
  Future<List<Kos>> fetchKosByOwnerId(String ownerId) async {
    fetchCount++;
    receivedOwnerId = ownerId;
    if (error != null) throw error!;
    return result;
  }
}

class _FakePublicKosRepository extends KosRepository {
  @override
  Future<List<Kos>> fetchPublicKos() async => const <Kos>[];
}

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository(this.user);

  final User? user;
  bool signOutCalled = false;
  Object? signOutError;
  User? _currentUser;

  @override
  User? get currentUser => _currentUser ?? user;

  @override
  Future<void> signOut() async {
    signOutCalled = true;
    if (signOutError != null) throw signOutError!;
    _currentUser = null;
  }
}

final User _testUser = User(
  id: 'owner-1',
  appMetadata: const <String, dynamic>{},
  userMetadata: const <String, dynamic>{},
  aud: 'authenticated',
  email: 'owner@example.com',
  createdAt: '2026-11-29T10:00:00.000Z',
);

Kos _buildKos({required String id, required int sisaKamar}) {
  return Kos(
    id: id,
    ownerId: 'owner-1',
    nama: 'Kos $id',
    areaAlamat: 'Jl. Kampus',
    hargaBulanan: 850000,
    jenisKos: 'Putri',
    sisaKamar: sisaKamar,
    fasilitas: const <String>['Wi-Fi'],
    nomorHpWa: '081234567890',
    createdAt: DateTime.utc(2026, 11, 29, 10),
    updatedAt: DateTime.utc(2026, 11, 29, 10),
  );
}

Widget _buildTestApp({
  required _FakeOwnerKosRepository kosRepository,
  required _FakeAuthRepository authRepository,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => AuthProvider(authRepository),
      ),
      ChangeNotifierProvider<KosListProvider>(
        create: (_) => KosListProvider(_FakePublicKosRepository()),
      ),
      ChangeNotifierProvider<OwnerKosProvider>(
        create: (_) => OwnerKosProvider(kosRepository),
      ),
    ],
    child: const MaterialApp(home: OwnerKosListScreen()),
  );
}

void main() {
  testWidgets('shows owner kos and Penuh status', (tester) async {
    final kosRepository = _FakeOwnerKosRepository(
      result: <Kos>[
        _buildKos(id: 'kos-a', sisaKamar: 2),
        _buildKos(id: 'kos-b', sisaKamar: 0),
      ],
    );
    final authRepository = _FakeAuthRepository(_testUser);

    await tester.pumpWidget(
      _buildTestApp(
        kosRepository: kosRepository,
        authRepository: authRepository,
      ),
    );
    await tester.pumpAndSettle();

    expect(kosRepository.receivedOwnerId, 'owner-1');
    expect(find.text('Kos kos-a'), findsOneWidget);
    expect(find.text('Sisa 2 kamar'), findsOneWidget);
    expect(find.text('Kos kos-b'), findsOneWidget);
    expect(find.text('Penuh'), findsOneWidget);
  });

  testWidgets('shows empty state for owner without kos', (tester) async {
    final kosRepository = _FakeOwnerKosRepository();
    final authRepository = _FakeAuthRepository(_testUser);

    await tester.pumpWidget(
      _buildTestApp(
        kosRepository: kosRepository,
        authRepository: authRepository,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada kos yang Anda daftarkan.'), findsOneWidget);
  });

  testWidgets('shows connection error and retries', (tester) async {
    final kosRepository = _FakeOwnerKosRepository(
      error: Exception('Network timeout'),
    );
    final authRepository = _FakeAuthRepository(_testUser);

    await tester.pumpWidget(
      _buildTestApp(
        kosRepository: kosRepository,
        authRepository: authRepository,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Gagal memuat data kos'), findsOneWidget);
    expect(kosRepository.fetchCount, 1);

    kosRepository.error = null;
    kosRepository.result = <Kos>[_buildKos(id: 'kos-retry', sisaKamar: 1)];
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();

    expect(kosRepository.fetchCount, 2);
    expect(find.text('Kos kos-retry'), findsOneWidget);
  });

  testWidgets('Kelola Kos opens owner list when already signed in', (
    tester,
  ) async {
    final kosRepository = _FakeOwnerKosRepository(
      result: <Kos>[_buildKos(id: 'kos-a', sisaKamar: 1)],
    );
    final authRepository = _FakeAuthRepository(_testUser);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>(
            create: (_) => AuthProvider(authRepository),
          ),
          ChangeNotifierProvider<KosListProvider>(
            create: (_) => KosListProvider(_FakePublicKosRepository()),
          ),
          ChangeNotifierProvider<OwnerKosProvider>(
            create: (_) => OwnerKosProvider(kosRepository),
          ),
        ],
        child: const MaterialApp(home: KosListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Kelola Kos'));
    await tester.pumpAndSettle();

    expect(find.text('Kos Saya'), findsOneWidget);
    expect(find.text('Kos kos-a'), findsOneWidget);
  });

  testWidgets('logout signs out and returns to public screen', (tester) async {
    final kosRepository = _FakeOwnerKosRepository(
      result: <Kos>[_buildKos(id: 'kos-a', sisaKamar: 1)],
    );
    final authRepository = _FakeAuthRepository(_testUser);

    await tester.pumpWidget(
      _buildTestApp(
        kosRepository: kosRepository,
        authRepository: authRepository,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();

    expect(authRepository.signOutCalled, isTrue);
    expect(find.text('KosFinder'), findsOneWidget);
  });
}
