import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_list_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/screens/kos_list_screen.dart';
import 'package:provider/provider.dart';

class _FakeKosRepository extends KosRepository {
  _FakeKosRepository();

  String? receivedArea;
  int? receivedMaxHarga;
  String? receivedJenisKos;
  List<String>? receivedFasilitas;
  bool failFiltered = false;
  List<Kos> filteredResult = const <Kos>[];

  @override
  Future<List<Kos>> fetchPublicKos() async => const <Kos>[];

  @override
  Future<List<Kos>> fetchFilteredKos({
    String? areaAlamat,
    String? area,
    int? maxHarga,
    String? jenisKos,
    List<String>? fasilitas,
  }) async {
    receivedArea = areaAlamat ?? area;
    receivedMaxHarga = maxHarga;
    receivedJenisKos = jenisKos;
    receivedFasilitas = fasilitas;
    if (failFiltered) {
      throw Exception('Network timeout');
    }
    return filteredResult;
  }
}

Kos _buildKos() {
  return Kos(
    id: 'kos-1',
    ownerId: 'owner-1',
    nama: 'Kos Putri Melati',
    areaAlamat: 'Jl. Melati Kampus',
    hargaBulanan: 700000,
    jenisKos: 'Putri',
    sisaKamar: 2,
    fasilitas: const <String>['Wi-Fi', 'AC'],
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

Finder _findTextField(String label) {
  return find.byWidgetPredicate(
    (widget) => widget is TextField && widget.decoration?.labelText == label,
  );
}

void main() {
  testWidgets('applies search and all filter choices', (tester) async {
    final repository = _FakeKosRepository()
      ..filteredResult = <Kos>[_buildKos()];

    await tester.pumpWidget(_buildTestApp(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cari & filter kos'));
    await tester.pumpAndSettle();
    await tester.enterText(_findTextField('Cari area/alamat'), 'Melati');
    await tester.enterText(_findTextField('Harga maksimal'), '750000');

    await tester.tap(find.text('Semua jenis'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Putri').last);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilterChip, 'Wi-Fi'));
    await tester.tap(find.widgetWithText(FilterChip, 'AC'));
    await tester.tap(find.text('Terapkan'));
    await tester.pumpAndSettle();

    expect(repository.receivedArea, 'Melati');
    expect(repository.receivedMaxHarga, 750000);
    expect(repository.receivedJenisKos, 'Putri');
    expect(repository.receivedFasilitas, <String>['Wi-Fi', 'AC']);
    expect(find.text('Kos Putri Melati'), findsOneWidget);
  });

  testWidgets('shows filtered empty result', (tester) async {
    final repository = _FakeKosRepository();

    await tester.pumpWidget(_buildTestApp(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cari & filter kos'));
    await tester.pumpAndSettle();
    await tester.enterText(_findTextField('Cari area/alamat'), 'Tidak Ada');
    await tester.tap(find.text('Terapkan'));
    await tester.pumpAndSettle();

    expect(find.text('Tidak ada kos yang sesuai filter'), findsOneWidget);
  });

  testWidgets('connection error keeps filter inputs and selections', (
    tester,
  ) async {
    final repository = _FakeKosRepository()..failFiltered = true;

    await tester.pumpWidget(_buildTestApp(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cari & filter kos'));
    await tester.pumpAndSettle();
    await tester.enterText(_findTextField('Cari area/alamat'), 'Melati');
    await tester.enterText(_findTextField('Harga maksimal'), '900000');
    await tester.tap(find.text('Semua jenis'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Campur').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Parkir Motor'));
    await tester.tap(find.text('Terapkan'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Gagal memuat data kos'), findsOneWidget);
    final provider = Provider.of<KosListProvider>(
      tester.element(find.byType(KosListScreen)),
      listen: false,
    );
    expect(provider.areaQuery, 'Melati');
    expect(provider.maxHarga, 900000);
    expect(provider.jenisKos, 'Campur');
    expect(provider.selectedFasilitas, <String>['Parkir Motor']);

    await tester.tap(find.text('Cari & filter kos'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(_findTextField('Cari area/alamat'))
          .controller
          ?.text,
      'Melati',
    );
    expect(
      tester
          .widget<TextField>(_findTextField('Harga maksimal'))
          .controller
          ?.text,
      '900000',
    );
    expect(find.text('Campur'), findsOneWidget);
  });
}
