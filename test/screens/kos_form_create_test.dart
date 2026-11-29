import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/providers/owner_kos_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/screens/kos_form_screen.dart';
import 'package:kosfinder/screens/owner_kos_list_screen.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository(this.user);

  final User user;

  @override
  User? get currentUser => user;
}

class _FakeKosRepository extends KosRepository {
  _FakeKosRepository();

  bool failInsert = false;
  Map<String, dynamic>? receivedInsert;
  int insertCount = 0;

  @override
  Future<Kos> insertKos({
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
    insertCount++;
    receivedInsert = <String, dynamic>{
      'owner_id': ownerId,
      'nama': nama,
      'area_alamat': areaAlamat,
      'harga_bulanan': hargaBulanan,
      'jenis_kos': jenisKos,
      'sisa_kamar': sisaKamar,
      'fasilitas': fasilitas,
      'catatan': catatan,
      'nomor_hp_wa': nomorHpWa,
    };
    if (failInsert) throw Exception('Network timeout');

    return Kos(
      id: 'kos-new',
      ownerId: ownerId,
      nama: nama,
      areaAlamat: areaAlamat,
      hargaBulanan: hargaBulanan,
      jenisKos: jenisKos,
      sisaKamar: sisaKamar,
      fasilitas: fasilitas,
      catatan: catatan,
      nomorHpWa: nomorHpWa,
      createdAt: DateTime.utc(2026, 11, 30),
      updatedAt: DateTime.utc(2026, 11, 30),
    );
  }

  @override
  Future<List<Kos>> fetchKosByOwnerId(String ownerId) async {
    if (receivedInsert == null) return const <Kos>[];
    return <Kos>[
      Kos(
        id: 'kos-new',
        ownerId: ownerId,
        nama: receivedInsert!['nama'] as String,
        areaAlamat: receivedInsert!['area_alamat'] as String,
        hargaBulanan: receivedInsert!['harga_bulanan'] as int,
        jenisKos: receivedInsert!['jenis_kos'] as String,
        sisaKamar: receivedInsert!['sisa_kamar'] as int,
        fasilitas: receivedInsert!['fasilitas'] as List<String>,
        catatan: receivedInsert!['catatan'] as String?,
        nomorHpWa: receivedInsert!['nomor_hp_wa'] as String,
        createdAt: DateTime.utc(2026, 11, 30),
        updatedAt: DateTime.utc(2026, 11, 30),
      ),
    ];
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

Widget _buildTestApp(_FakeKosRepository repository) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => AuthProvider(_FakeAuthRepository(_testUser)),
      ),
      ChangeNotifierProvider<OwnerKosProvider>(
        create: (_) => OwnerKosProvider(repository),
      ),
    ],
    child: const MaterialApp(home: KosFormScreen()),
  );
}

Finder _field(String label) {
  const keys = <String, Key>{
    'Nama kos': Key('kos-nama'),
    'Area/alamat': Key('kos-area'),
    'Harga bulanan': Key('kos-harga'),
    'Sisa kamar': Key('kos-sisa'),
    'Nomor HP/WA': Key('kos-hp'),
    'Catatan (opsional)': Key('kos-catatan'),
  };
  return find.byKey(keys[label]!);
}

void main() {
  testWidgets('Tambah Kos button opens create form', (tester) async {
    final repository = _FakeKosRepository();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>(
            create: (_) => AuthProvider(_FakeAuthRepository(_testUser)),
          ),
          ChangeNotifierProvider<OwnerKosProvider>(
            create: (_) => OwnerKosProvider(repository),
          ),
        ],
        child: const MaterialApp(home: OwnerKosListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tambah Kos'));
    await tester.pumpAndSettle();

    expect(find.text('Tambah Kos'), findsOneWidget);
    expect(find.text('Simpan'), findsOneWidget);
  });

  testWidgets('validates required fields and numeric bounds', (tester) async {
    final repository = _FakeKosRepository();
    await tester.pumpWidget(_buildTestApp(repository));

    await tester.enterText(_field('Harga bulanan'), '0');
    await tester.enterText(_field('Sisa kamar'), '-1');
    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pump();

    expect(find.text('Nama kos wajib diisi.'), findsOneWidget);
    expect(find.text('Area/alamat wajib diisi.'), findsOneWidget);
    expect(find.text('Harga bulanan harus lebih dari 0.'), findsOneWidget);
    expect(find.text('Sisa kamar tidak boleh negatif.'), findsOneWidget);
    expect(find.text('Nomor HP/WA wajib diisi.'), findsOneWidget);
    expect(repository.insertCount, 0);
  });

  testWidgets('saves valid kos with owner id and optional fields', (
    tester,
  ) async {
    final repository = _FakeKosRepository();
    await tester.pumpWidget(_buildTestApp(repository));

    await tester.enterText(_field('Nama kos'), 'Kos Melati');
    await tester.enterText(_field('Area/alamat'), 'Jl. Kampus');
    await tester.enterText(_field('Harga bulanan'), '850000');
    await tester.enterText(_field('Sisa kamar'), '2');
    await tester.enterText(_field('Nomor HP/WA'), '081234567890');
    await tester.enterText(_field('Catatan (opsional)'), 'Dekat kampus');
    await tester.ensureVisible(find.widgetWithText(FilterChip, 'Wi-Fi'));
    await tester.tap(find.widgetWithText(FilterChip, 'Wi-Fi'));
    await tester.tap(find.widgetWithText(FilterChip, 'AC'));
    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(repository.insertCount, 1);
    expect(repository.receivedInsert?['owner_id'], 'owner-1');
    expect(repository.receivedInsert?['nama'], 'Kos Melati');
    expect(repository.receivedInsert?['harga_bulanan'], 850000);
    expect(repository.receivedInsert?['sisa_kamar'], 2);
    expect(repository.receivedInsert?['nomor_hp_wa'], '081234567890');
    expect(repository.receivedInsert?['catatan'], 'Dekat kampus');
    expect(repository.receivedInsert?['fasilitas'], <String>['Wi-Fi', 'AC']);
  });

  testWidgets('connection error keeps form input', (tester) async {
    final repository = _FakeKosRepository()..failInsert = true;
    await tester.pumpWidget(_buildTestApp(repository));

    await tester.enterText(_field('Nama kos'), 'Kos Mawar');
    await tester.enterText(_field('Area/alamat'), 'Jl. Melati');
    await tester.enterText(_field('Harga bulanan'), '700000');
    await tester.enterText(_field('Sisa kamar'), '1');
    await tester.enterText(_field('Nomor HP/WA'), '081111111111');
    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Gagal menyimpan kos'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(_field('Nama kos')).controller?.text,
      'Kos Mawar',
    );
    expect(
      tester.widget<TextFormField>(_field('Area/alamat')).controller?.text,
      'Jl. Melati',
    );
  });
}
