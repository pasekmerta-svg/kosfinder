import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/providers/owner_kos_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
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
  _FakeKosRepository(this.items);

  List<Kos> items;
  bool failUpdate = false;
  bool failDelete = false;
  int updateCount = 0;
  int deleteCount = 0;
  String? updatedId;
  String? deletedId;
  String? updatedOwnerId;
  String? deletedOwnerId;
  Map<String, Object?>? lastUpdate;

  @override
  Future<List<Kos>> fetchKosByOwnerId(String ownerId) async => items;

  @override
  Future<Kos> updateKos({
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
    updateCount++;
    updatedId = id;
    updatedOwnerId = ownerId;
    lastUpdate = <String, Object?>{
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
    if (failUpdate) throw Exception('Network timeout');

    final updated = _buildKos(
      id: id,
      nama: nama,
      areaAlamat: areaAlamat,
      hargaBulanan: hargaBulanan,
      jenisKos: jenisKos,
      sisaKamar: sisaKamar,
      fasilitas: fasilitas,
      catatan: catatan,
      nomorHpWa: nomorHpWa,
    );
    items = items.map((item) => item.id == id ? updated : item).toList();
    return updated;
  }

  @override
  Future<void> deleteKos({required String id, required String ownerId}) async {
    deleteCount++;
    deletedId = id;
    deletedOwnerId = ownerId;
    if (failDelete) throw Exception('Network timeout');
    items = items.where((item) => item.id != id).toList();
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

Kos _buildKos({
  String id = 'kos-1',
  String nama = 'Kos Melati',
  String areaAlamat = 'Jl. Kampus',
  int hargaBulanan = 850000,
  String jenisKos = 'Putri',
  int sisaKamar = 2,
  List<String> fasilitas = const <String>['Wi-Fi', 'AC'],
  String? catatan = 'Dekat kampus',
  String nomorHpWa = '081234567890',
}) {
  return Kos(
    id: id,
    ownerId: 'owner-1',
    nama: nama,
    areaAlamat: areaAlamat,
    hargaBulanan: hargaBulanan,
    jenisKos: jenisKos,
    sisaKamar: sisaKamar,
    fasilitas: fasilitas,
    catatan: catatan,
    nomorHpWa: nomorHpWa,
    createdAt: DateTime.utc(2026, 11, 30, 10),
    updatedAt: DateTime.utc(2026, 11, 30, 10),
  );
}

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
    child: const MaterialApp(home: OwnerKosListScreen()),
  );
}

Finder _field(String key) => find.byKey(Key(key));

Future<void> _openEdit(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Aksi Kos Melati'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Ubah'));
  await tester.pumpAndSettle();
}

Future<void> _openDeleteDialog(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Aksi Kos Melati'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Hapus'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('edit form is prefilled and update to zero shows Penuh', (
    tester,
  ) async {
    final repository = _FakeKosRepository(<Kos>[_buildKos()]);
    await tester.pumpWidget(_buildTestApp(repository));
    await tester.pumpAndSettle();
    await _openEdit(tester);

    expect(find.text('Ubah Kos'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(_field('kos-nama')).controller?.text,
      'Kos Melati',
    );
    expect(
      tester.widget<TextFormField>(_field('kos-harga')).controller?.text,
      '850000',
    );

    await tester.enterText(_field('kos-sisa'), '0');
    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(repository.updateCount, 1);
    expect(repository.updatedId, 'kos-1');
    expect(repository.updatedOwnerId, 'owner-1');
    expect(repository.lastUpdate?['owner_id'], 'owner-1');
    expect(repository.lastUpdate?['sisa_kamar'], 0);
    expect(find.text('Penuh'), findsOneWidget);
  });

  testWidgets('failed update preserves kos data and edit input', (
    tester,
  ) async {
    final repository = _FakeKosRepository(<Kos>[_buildKos()])
      ..failUpdate = true;
    await tester.pumpWidget(_buildTestApp(repository));
    await tester.pumpAndSettle();
    await _openEdit(tester);

    await tester.enterText(_field('kos-nama'), 'Kos Baru');
    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Gagal memperbarui kos'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(_field('kos-nama')).controller?.text,
      'Kos Baru',
    );
    expect(repository.items.single.nama, 'Kos Melati');
    expect(repository.updateCount, 1);
  });

  testWidgets('cancel delete leaves kos unchanged', (tester) async {
    final repository = _FakeKosRepository(<Kos>[_buildKos()]);
    await tester.pumpWidget(_buildTestApp(repository));
    await tester.pumpAndSettle();
    await _openDeleteDialog(tester);

    expect(find.text('Hapus Kos?'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    expect(repository.deleteCount, 0);
    expect(repository.items.single.nama, 'Kos Melati');
    expect(find.text('Kos Melati'), findsOneWidget);
  });

  testWidgets('confirm delete removes kos from owner list', (tester) async {
    final repository = _FakeKosRepository(<Kos>[_buildKos()]);
    await tester.pumpWidget(_buildTestApp(repository));
    await tester.pumpAndSettle();
    await _openDeleteDialog(tester);

    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(repository.deleteCount, 1);
    expect(repository.deletedId, 'kos-1');
    expect(repository.deletedOwnerId, 'owner-1');
    expect(repository.items, isEmpty);
    expect(find.text('Belum ada kos yang Anda daftarkan.'), findsOneWidget);
  });

  testWidgets('failed delete leaves kos in list and shows error', (
    tester,
  ) async {
    final repository = _FakeKosRepository(<Kos>[_buildKos()])
      ..failDelete = true;
    await tester.pumpWidget(_buildTestApp(repository));
    await tester.pumpAndSettle();
    await _openDeleteDialog(tester);

    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(repository.deleteCount, 1);
    expect(repository.items.single.nama, 'Kos Melati');
    expect(find.text('Kos Melati'), findsOneWidget);
    expect(find.textContaining('Gagal menghapus kos'), findsOneWidget);
  });
}
