import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  Map<String, dynamic> buildSampleJson({
    String id = 'kos-1',
    int sisaKamar = 3,
    List<String>? fasilitas = const <String>['Wi-Fi', 'AC'],
    String? catatan = 'Dekat gerbang utama kampus',
  }) {
    return <String, dynamic>{
      'id': id,
      'owner_id': 'owner-1',
      'nama': 'Kos Melati',
      'area_alamat': 'Jl. Kampus No. 12',
      'harga_bulanan': 850000,
      'jenis_kos': 'Putri',
      'sisa_kamar': sisaKamar,
      'fasilitas': ?fasilitas,
      'catatan': catatan,
      'nomor_hp_wa': '081234567890',
      'created_at': '2026-11-29T10:00:00.000Z',
      'updated_at': '2026-11-29T11:00:00.000Z',
    };
  }

  group('Kos constants', () {
    test('provides fixed jenis kos and fasilitas options', () {
      expect(Kos.jenisKosOptions, <String>['Putra', 'Putri', 'Campur']);
      expect(Kos.fasilitasOptions, <String>[
        'Wi-Fi',
        'AC',
        'Kamar Mandi Dalam',
        'Parkir Motor',
      ]);
    });
  });

  group('Kos JSON serialization & status', () {
    test('fromJson parses complete data and isPenuh is false when sisaKamar > 0', () {
      final json = buildSampleJson(sisaKamar: 2);
      final kos = Kos.fromJson(json);

      expect(kos.id, 'kos-1');
      expect(kos.ownerId, 'owner-1');
      expect(kos.nama, 'Kos Melati');
      expect(kos.areaAlamat, 'Jl. Kampus No. 12');
      expect(kos.hargaBulanan, 850000);
      expect(kos.jenisKos, 'Putri');
      expect(kos.sisaKamar, 2);
      expect(kos.fasilitas, <String>['Wi-Fi', 'AC']);
      expect(kos.catatan, 'Dekat gerbang utama kampus');
      expect(kos.nomorHpWa, '081234567890');
      expect(kos.createdAt, DateTime.utc(2026, 11, 29, 10));
      expect(kos.updatedAt, DateTime.utc(2026, 11, 29, 11));
      expect(kos.isPenuh, isFalse);
    });

    test('isPenuh is true when sisaKamar == 0', () {
      final kos = Kos.fromJson(buildSampleJson(sisaKamar: 0));

      expect(kos.sisaKamar, 0);
      expect(kos.isPenuh, isTrue);
    });

    test('fromJson handles null catatan and missing fasilitas', () {
      final kos = Kos.fromJson(
        buildSampleJson(fasilitas: null, catatan: null),
      );

      expect(kos.fasilitas, isEmpty);
      expect(kos.catatan, isNull);
    });

    test('toJson produces map that round-trips via fromJson', () {
      final original = Kos.fromJson(buildSampleJson());
      final json = original.toJson();
      final decoded = Kos.fromJson(json);

      expect(decoded, equals(original));
      expect(json['owner_id'], 'owner-1');
      expect(json['area_alamat'], 'Jl. Kampus No. 12');
      expect(json['harga_bulanan'], 850000);
      expect(json['jenis_kos'], 'Putri');
      expect(json['sisa_kamar'], 3);
      expect(json['nomor_hp_wa'], '081234567890');
    });
  });

  group('KosRepository public reads', () {
    late HttpServer server;
    late SupabaseClient client;
    late KosRepository repository;

    setUp(() async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      client = SupabaseClient(
        'http://${server.address.address}:${server.port}',
        'test-anon-key',
      );
      repository = KosRepository(client: client);
    });

    tearDown(() async {
      await client.dispose();
      await server.close(force: true);
    });

    test('fetchPublicKos queries created_at desc and returns parsed list', () async {
      final capturedRequests = <HttpRequest>[];
      server.listen((request) async {
        capturedRequests.add(request);
        request.response.statusCode = HttpStatus.ok;
        request.response.headers.contentType = ContentType.json;
        request.response.write(
          jsonEncode(<Map<String, dynamic>>[
            buildSampleJson(id: 'kos-2', sisaKamar: 0),
            buildSampleJson(id: 'kos-1', sisaKamar: 4),
          ]),
        );
        await request.response.close();
      });

      final result = await repository.fetchPublicKos();

      expect(result, hasLength(2));
      expect(result.first.id, 'kos-2');
      expect(result.first.isPenuh, isTrue);
      expect(result.last.id, 'kos-1');
      expect(result.last.isPenuh, isFalse);

      expect(capturedRequests, hasLength(1));
      final uri = capturedRequests.single.uri;
      expect(uri.path, '/rest/v1/kos');
      expect(uri.queryParameters['order'], 'created_at.desc.nullslast');
    });

    test('fetchKosById returns Kos when found and null when not found', () async {
      server.listen((request) async {
        final idParam = request.uri.queryParameters['id'];
        request.response.statusCode = HttpStatus.ok;
        request.response.headers.contentType = ContentType.json;
        if (idParam == 'eq.kos-1') {
          request.response.write(jsonEncode(buildSampleJson(id: 'kos-1')));
        } else {
          request.response.write('null');
        }
        await request.response.close();
      });

      final found = await repository.fetchKosById('kos-1');
      final missing = await repository.fetchKosById('kos-404');

      expect(found, isNotNull);
      expect(found!.id, 'kos-1');
      expect(missing, isNull);
    });
  });
}

