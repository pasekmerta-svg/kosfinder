import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_list_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/screens/kos_list_screen.dart';
import 'package:provider/provider.dart';

class _FakeKosRepository extends KosRepository {
  _FakeKosRepository({required this.onFetchPublicKos});

  Future<List<Kos>> Function() onFetchPublicKos;
  int fetchCount = 0;

  @override
  Future<List<Kos>> fetchPublicKos() {
    fetchCount++;
    return onFetchPublicKos();
  }
}

Kos _buildKos({
  required String id,
  required String nama,
  required String areaAlamat,
  required int hargaBulanan,
  required String jenisKos,
  required int sisaKamar,
  List<String> fasilitas = const <String>[],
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
    nomorHpWa: '081234567890',
    createdAt: DateTime.utc(2026, 11, 29, 10),
    updatedAt: DateTime.utc(2026, 11, 29, 10),
  );
}

Widget _buildTestApp(KosRepository repository) {
  return ChangeNotifierProvider<KosListProvider>(
    create: (_) => KosListProvider(repository),
    child: const MaterialApp(home: KosListScreen()),
  );
}

void main() {
  testWidgets('displays kos list including Penuh badge when sisaKamar is 0', (
    WidgetTester tester,
  ) async {
    final completer = Completer<List<Kos>>();
    final repository = _FakeKosRepository(
      onFetchPublicKos: () => completer.future,
    );

    await tester.pumpWidget(_buildTestApp(repository));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(<Kos>[
      _buildKos(
        id: 'kos-2',
        nama: 'Kos Mawar',
        areaAlamat: 'Jl. Melati No. 5',
        hargaBulanan: 900000,
        jenisKos: 'Putri',
        sisaKamar: 0,
        fasilitas: const <String>['Wi-Fi', 'AC'],
      ),
      _buildKos(
        id: 'kos-1',
        nama: 'Kos Bintang',
        areaAlamat: 'Jl. Kampus Utara',
        hargaBulanan: 1250000,
        jenisKos: 'Campur',
        sisaKamar: 3,
        fasilitas: const <String>['Parkir Motor'],
      ),
    ]);

    await tester.pumpAndSettle();

    expect(find.text('Kos Mawar'), findsOneWidget);
    expect(find.text('Jl. Melati No. 5'), findsOneWidget);
    expect(find.text('Rp900.000 / bulan'), findsOneWidget);
    expect(find.text('Kos Putri'), findsOneWidget);
    expect(find.text('Penuh'), findsOneWidget);
    expect(find.text('Wi-Fi'), findsOneWidget);
    expect(find.text('AC'), findsOneWidget);

    expect(find.text('Kos Bintang'), findsOneWidget);
    expect(find.text('Jl. Kampus Utara'), findsOneWidget);
    expect(find.text('Rp1.250.000 / bulan'), findsOneWidget);
    expect(find.text('Kos Campur'), findsOneWidget);
    expect(find.text('Sisa 3 kamar'), findsOneWidget);
    expect(find.text('Parkir Motor'), findsOneWidget);
  });

  testWidgets('displays empty message without error when no kos exist', (
    WidgetTester tester,
  ) async {
    final repository = _FakeKosRepository(
      onFetchPublicKos: () async => const <Kos>[],
    );

    await tester.pumpWidget(_buildTestApp(repository));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada data kos'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsNothing);
  });

  testWidgets('displays connection error and retries when Coba Lagi is tapped', (
    WidgetTester tester,
  ) async {
    var shouldFail = true;
    final repository = _FakeKosRepository(
      onFetchPublicKos: () async {
        if (shouldFail) {
          throw Exception('Network timeout');
        }
        return <Kos>[
          _buildKos(
            id: 'kos-1',
            nama: 'Kos Harmoni',
            areaAlamat: 'Jl. Diponegoro',
            hargaBulanan: 750000,
            jenisKos: 'Putra',
            sisaKamar: 2,
          ),
        ];
      },
    );

    await tester.pumpWidget(_buildTestApp(repository));
    await tester.pumpAndSettle();

    expect(repository.fetchCount, 1);
    expect(find.textContaining('Gagal memuat data kos'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();

    expect(repository.fetchCount, 2);
    expect(find.text('Kos Harmoni'), findsOneWidget);
    expect(find.text('Sisa 2 kamar'), findsOneWidget);
  });
}

