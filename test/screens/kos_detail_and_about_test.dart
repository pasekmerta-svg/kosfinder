import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_list_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/screens/about_screen.dart';
import 'package:kosfinder/screens/kos_detail_screen.dart';
import 'package:kosfinder/screens/kos_list_screen.dart';
import 'package:provider/provider.dart';

class _FakeKosRepository extends KosRepository {
  _FakeKosRepository({
    this.onFetchPublicKos,
    this.onFetchKosById,
  });

  final Future<List<Kos>> Function()? onFetchPublicKos;
  final Future<Kos?> Function(String id)? onFetchKosById;
  int detailFetchCount = 0;

  @override
  Future<List<Kos>> fetchPublicKos() {
    return onFetchPublicKos?.call() ?? Future<List<Kos>>.value(const <Kos>[]);
  }

  @override
  Future<Kos?> fetchKosById(String id) {
    detailFetchCount++;
    return onFetchKosById?.call(id) ?? Future<Kos?>.value(null);
  }
}

Kos _buildKos({
  String id = 'kos-1',
  int sisaKamar = 2,
  List<String> fasilitas = const <String>['Wi-Fi', 'AC'],
  String? catatan = 'Dekat minimarket dan gerbang kampus',
}) {
  return Kos(
    id: id,
    ownerId: 'owner-1',
    nama: 'Kos Sejahtera',
    areaAlamat: 'Jl. Pendidikan No. 8',
    hargaBulanan: 950000,
    jenisKos: 'Putra',
    sisaKamar: sisaKamar,
    fasilitas: fasilitas,
    catatan: catatan,
    nomorHpWa: '081298765432',
    createdAt: DateTime.utc(2026, 11, 29, 10),
    updatedAt: DateTime.utc(2026, 11, 29, 10),
  );
}

void main() {
  group('KosDetailScreen', () {
    testWidgets('displays full kos detail including optional notes and HP/WA', (
      WidgetTester tester,
    ) async {
      final repository = _FakeKosRepository(
        onFetchKosById: (_) async => _buildKos(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: KosDetailScreen(kosId: 'kos-1', repository: repository),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kos Sejahtera'), findsOneWidget);
      expect(find.text('Jl. Pendidikan No. 8'), findsOneWidget);
      expect(find.text('Rp950.000 / bulan'), findsOneWidget);
      expect(find.text('Kos Putra'), findsOneWidget);
      expect(find.text('Sisa 2 kamar'), findsNWidgets(2));
      expect(find.text('Wi-Fi'), findsOneWidget);
      expect(find.text('AC'), findsOneWidget);
      expect(find.text('Catatan'), findsOneWidget);
      expect(find.text('Dekat minimarket dan gerbang kampus'), findsOneWidget);
      expect(find.text('081298765432'), findsOneWidget);
    });

    testWidgets('shows Penuh and omits Catatan when catatan is null', (
      WidgetTester tester,
    ) async {
      final repository = _FakeKosRepository(
        onFetchKosById: (_) async => _buildKos(
          sisaKamar: 0,
          fasilitas: const <String>[],
          catatan: null,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: KosDetailScreen(kosId: 'kos-1', repository: repository),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Penuh'), findsNWidgets(2));
      expect(find.text('Catatan'), findsNothing);
      expect(
        find.text('Tidak ada fasilitas tambahan yang dicantumkan.'),
        findsOneWidget,
      );
    });

    testWidgets('displays not found message when kos was deleted', (
      WidgetTester tester,
    ) async {
      final repository = _FakeKosRepository(
        onFetchKosById: (_) async => null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: KosDetailScreen(kosId: 'kos-deleted', repository: repository),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Data kos tidak ditemukan'), findsOneWidget);
      expect(
        find.text('Kos ini mungkin sudah dihapus oleh pemilik.'),
        findsOneWidget,
      );
    });

    testWidgets('displays connection error and reloads on Muat Ulang tap', (
      WidgetTester tester,
    ) async {
      var shouldFail = true;
      final repository = _FakeKosRepository(
        onFetchKosById: (_) async {
          if (shouldFail) {
            throw Exception('Connection lost');
          }
          return _buildKos();
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          home: KosDetailScreen(kosId: 'kos-1', repository: repository),
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.detailFetchCount, 1);
      expect(find.textContaining('Gagal memuat detail kos'), findsOneWidget);
      expect(find.text('Muat Ulang'), findsOneWidget);

      shouldFail = false;
      await tester.tap(find.text('Muat Ulang'));
      await tester.pumpAndSettle();

      expect(repository.detailFetchCount, 2);
      expect(find.text('Kos Sejahtera'), findsOneWidget);
    });
  });

  group('AboutScreen & KosListScreen navigation', () {
    testWidgets('AboutScreen shows app info and required identity', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: AboutScreen()));

      expect(find.text('Tentang Aplikasi'), findsOneWidget);
      expect(find.text('KosFinder'), findsOneWidget);
      expect(
        find.text('2415051096 - MADE PASEK MERTA SUJATI'),
        findsOneWidget,
      );
    });

    testWidgets('KosListScreen navigates to AboutScreen and KosDetailScreen', (
      WidgetTester tester,
    ) async {
      final repository = _FakeKosRepository(
        onFetchPublicKos: () async => <Kos>[_buildKos()],
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<KosListProvider>(
          create: (_) => KosListProvider(repository),
          child: const MaterialApp(home: KosListScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('About'));
      await tester.pumpAndSettle();

      expect(find.byType(AboutScreen), findsOneWidget);
      expect(
        find.text('2415051096 - MADE PASEK MERTA SUJATI'),
        findsOneWidget,
      );

      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kos Sejahtera'));
      await tester.pumpAndSettle();

      expect(find.byType(KosDetailScreen), findsOneWidget);
      expect(find.text('Detail Kos'), findsOneWidget);
    });
  });
}

