import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/owner_kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _FakeKosRepository extends KosRepository {
  _FakeKosRepository({this.fetchResult = const <Kos>[]});

  List<Kos> fetchResult;
  Object? fetchError;
  Object? insertError;
  Object? updateError;
  Object? deleteError;
  int fetchCount = 0;
  int insertCount = 0;
  int updateCount = 0;
  int deleteCount = 0;
  String? receivedOwnerId;
  String? receivedKosId;
  Map<String, Object?>? receivedMutation;

  @override
  Future<List<Kos>> fetchKosByOwnerId(String ownerId) async {
    fetchCount++;
    receivedOwnerId = ownerId;
    if (fetchError != null) throw fetchError!;
    return fetchResult;
  }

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
    receivedMutation = <String, Object?>{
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
    if (insertError != null) throw insertError!;
    return _buildKos(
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
    );
  }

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
    receivedKosId = id;
    receivedOwnerId = ownerId;
    if (updateError != null) throw updateError!;
    return _buildKos(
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
  }

  @override
  Future<void> deleteKos({required String id, required String ownerId}) async {
    deleteCount++;
    receivedKosId = id;
    receivedOwnerId = ownerId;
    if (deleteError != null) throw deleteError!;
  }
}

Kos _buildKos({
  String id = 'kos-1',
  String ownerId = 'owner-1',
  String nama = 'Kos Melati',
  String areaAlamat = 'Jl. Kampus',
  int hargaBulanan = 850000,
  String jenisKos = 'Putri',
  int sisaKamar = 2,
  List<String> fasilitas = const <String>['Wi-Fi'],
  String? catatan,
  String nomorHpWa = '081234567890',
}) {
  return Kos(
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
    createdAt: DateTime.utc(2026, 11, 30, 10),
    updatedAt: DateTime.utc(2026, 11, 30, 10),
  );
}

void main() {
  test('loadKos fetches owner data and exposes empty result', () async {
    final repository = _FakeKosRepository();
    final provider = OwnerKosProvider(repository);

    await provider.loadKos('owner-1');

    expect(repository.receivedOwnerId, 'owner-1');
    expect(repository.fetchCount, 1);
    expect(provider.items, isEmpty);
    expect(provider.isEmpty, isTrue);
    expect(provider.errorMessage, isNull);
  });

  test('loadKos reports failure and can retry', () async {
    final kos = _buildKos();
    final repository = _FakeKosRepository()
      ..fetchError = Exception('Network timeout');
    final provider = OwnerKosProvider(repository);

    await provider.loadKos('owner-1');
    expect(provider.errorMessage, contains('Gagal memuat data kos'));
    expect(provider.isLoading, isFalse);

    repository
      ..fetchError = null
      ..fetchResult = <Kos>[kos];
    await provider.loadKos('owner-1');

    expect(repository.fetchCount, 2);
    expect(provider.items, <Kos>[kos]);
    expect(provider.errorMessage, isNull);
  });

  test('addKos inserts with owner and refreshes owner list', () async {
    final addedKos = _buildKos(id: 'kos-new', nama: 'Kos Baru');
    final repository = _FakeKosRepository()..fetchResult = <Kos>[addedKos];
    final provider = OwnerKosProvider(repository);

    final result = await provider.addKos(
      ownerId: 'owner-1',
      nama: 'Kos Baru',
      areaAlamat: 'Jl. Baru',
      hargaBulanan: 700000,
      jenisKos: 'Campur',
      sisaKamar: 0,
      fasilitas: const <String>['AC', 'Wi-Fi'],
      catatan: 'Dekat kampus',
      nomorHpWa: '081222222222',
    );

    expect(result, isTrue);
    expect(repository.insertCount, 1);
    expect(repository.fetchCount, 1);
    expect(repository.receivedMutation?['owner_id'], 'owner-1');
    expect(repository.receivedMutation?['harga_bulanan'], 700000);
    expect(repository.receivedMutation?['sisa_kamar'], 0);
    expect(repository.receivedMutation?['fasilitas'], <String>['AC', 'Wi-Fi']);
    expect(provider.items, <Kos>[addedKos]);
    expect(provider.errorMessage, isNull);
  });

  test('updateKos replaces item only after successful update', () async {
    final initial = _buildKos();
    final updated = _buildKos(nama: 'Kos Melati Baru', sisaKamar: 0);
    final repository = _FakeKosRepository()
      ..updateError = Exception('Network timeout');
    final provider = OwnerKosProvider(repository);
    repository.fetchResult = <Kos>[initial];
    await provider.loadKos('owner-1');

    final failedResult = await provider.updateKos(
      id: initial.id,
      ownerId: 'owner-1',
      nama: updated.nama,
      areaAlamat: updated.areaAlamat,
      hargaBulanan: updated.hargaBulanan,
      jenisKos: updated.jenisKos,
      sisaKamar: updated.sisaKamar,
      fasilitas: updated.fasilitas,
      catatan: updated.catatan,
      nomorHpWa: updated.nomorHpWa,
    );

    expect(failedResult, isFalse);
    expect(provider.items.single, initial);
    expect(provider.errorMessage, contains('Gagal memperbarui kos'));

    repository.updateError = null;
    final successResult = await provider.updateKos(
      id: initial.id,
      ownerId: 'owner-1',
      nama: updated.nama,
      areaAlamat: updated.areaAlamat,
      hargaBulanan: updated.hargaBulanan,
      jenisKos: updated.jenisKos,
      sisaKamar: updated.sisaKamar,
      fasilitas: updated.fasilitas,
      catatan: updated.catatan,
      nomorHpWa: updated.nomorHpWa,
    );

    expect(successResult, isTrue);
    expect(repository.receivedKosId, initial.id);
    expect(repository.receivedOwnerId, 'owner-1');
    expect(provider.items.single.nama, 'Kos Melati Baru');
    expect(provider.items.single.isPenuh, isTrue);
    expect(provider.errorMessage, isNull);
  });

  test('deleteKos retains item on failure and removes on success', () async {
    final kos = _buildKos();
    final repository = _FakeKosRepository(fetchResult: <Kos>[kos])
      ..deleteError = Exception('Network timeout');
    final provider = OwnerKosProvider(repository);
    await provider.loadKos('owner-1');

    final failedResult = await provider.deleteKos(
      id: kos.id,
      ownerId: 'owner-1',
    );
    expect(failedResult, isFalse);
    expect(provider.items, <Kos>[kos]);
    expect(provider.errorMessage, contains('Gagal menghapus kos'));

    repository.deleteError = null;
    final successResult = await provider.deleteKos(
      id: kos.id,
      ownerId: 'owner-1',
    );

    expect(successResult, isTrue);
    expect(repository.receivedKosId, kos.id);
    expect(repository.receivedOwnerId, 'owner-1');
    expect(provider.items, isEmpty);
    expect(provider.isEmpty, isTrue);
    expect(provider.errorMessage, isNull);
  });

  test('clear removes cached owner data and errors', () async {
    final repository = _FakeKosRepository(fetchResult: <Kos>[_buildKos()]);
    final provider = OwnerKosProvider(repository);
    await provider.loadKos('owner-1');
    provider.clear();

    expect(provider.items, isEmpty);
    expect(provider.errorMessage, isNull);
    expect(provider.isLoading, isFalse);
    expect(provider.isEmpty, isTrue);
  });
}
