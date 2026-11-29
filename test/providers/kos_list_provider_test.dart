import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_list_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _FakeKosRepository extends KosRepository {
  _FakeKosRepository({this.fetchResult = const <Kos>[], this.fetchError});

  List<Kos> fetchResult;
  Object? fetchError;
  String? receivedArea;
  int? receivedMaxHarga;
  String? receivedJenisKos;
  List<String>? receivedFasilitas;
  int fetchCount = 0;

  @override
  Future<List<Kos>> fetchPublicKos() async {
    fetchCount++;
    if (fetchError != null) throw fetchError!;
    return fetchResult;
  }

  @override
  Future<List<Kos>> fetchFilteredKos({
    String? areaAlamat,
    String? area,
    int? maxHarga,
    String? jenisKos,
    List<String>? fasilitas,
  }) async {
    fetchCount++;
    receivedArea = areaAlamat ?? area;
    receivedMaxHarga = maxHarga;
    receivedJenisKos = jenisKos;
    receivedFasilitas = fasilitas;
    if (fetchError != null) throw fetchError!;
    return fetchResult;
  }
}

Kos _buildKos({
  required String id,
  String jenisKos = 'Putra',
  int hargaBulanan = 800000,
  List<String> fasilitas = const <String>[],
}) {
  return Kos(
    id: id,
    ownerId: 'owner-1',
    nama: 'Kos $id',
    areaAlamat: 'Jl. Kampus',
    hargaBulanan: hargaBulanan,
    jenisKos: jenisKos,
    sisaKamar: 2,
    fasilitas: fasilitas,
    nomorHpWa: '081234567890',
    createdAt: DateTime.utc(2026, 11, 29, 10),
    updatedAt: DateTime.utc(2026, 11, 29, 10),
  );
}

void main() {
  test('applyFilters forwards all filter parameters', () async {
    final kos = _buildKos(
      id: 'kos-1',
      jenisKos: 'Putri',
      hargaBulanan: 700000,
      fasilitas: const <String>['Wi-Fi', 'AC'],
    );
    final repository = _FakeKosRepository(fetchResult: <Kos>[kos]);
    final provider = KosListProvider(repository);

    provider.setAreaQuery('kampUS');
    provider.setMaxHarga(750000);
    provider.setJenisKos('Putri');
    provider.setFasilitas(const <String>['Wi-Fi', 'AC']);
    await provider.applyFilters();

    expect(repository.receivedArea, 'kampUS');
    expect(repository.receivedMaxHarga, 750000);
    expect(repository.receivedJenisKos, 'Putri');
    expect(repository.receivedFasilitas, <String>['Wi-Fi', 'AC']);
    expect(provider.items, <Kos>[kos]);
  });

  test('empty filtered result exposes empty state', () async {
    final repository = _FakeKosRepository(fetchResult: const <Kos>[]);
    final provider = KosListProvider(repository);

    provider.setJenisKos('Campur');
    await provider.applyFilters();

    expect(provider.isEmpty, isTrue);
    expect(provider.errorMessage, isNull);
  });

  test(
    'connection failure keeps active filters and exposes retry message',
    () async {
      final repository = _FakeKosRepository(
        fetchError: Exception('Network timeout'),
      );
      final provider = KosListProvider(repository);

      provider.setAreaQuery('Melati');
      provider.setMaxHarga(900000);
      provider.setJenisKos('Putri');
      provider.toggleFasilitas('Wi-Fi');
      await provider.applyFilters();

      expect(provider.areaQuery, 'Melati');
      expect(provider.maxHarga, 900000);
      expect(provider.jenisKos, 'Putri');
      expect(provider.selectedFasilitas, <String>['Wi-Fi']);
      expect(provider.errorMessage, contains('Gagal memuat data kos'));

      repository.fetchError = null;
      await provider.applyFilters();
      expect(repository.fetchCount, 2);
    },
  );

  test('resetFilters clears every filter and reloads public data', () async {
    final kos = _buildKos(id: 'kos-1');
    final repository = _FakeKosRepository(fetchResult: <Kos>[kos]);
    final provider = KosListProvider(repository);

    provider.setAreaQuery('Kampus');
    provider.setMaxHarga(700000);
    provider.setJenisKos('Campur');
    provider.toggleFasilitas('AC');
    await provider.resetFilters();

    expect(provider.areaQuery, isEmpty);
    expect(provider.maxHarga, isNull);
    expect(provider.jenisKos, isNull);
    expect(provider.selectedFasilitas, isEmpty);
    expect(provider.items, <Kos>[kos]);
  });
}
