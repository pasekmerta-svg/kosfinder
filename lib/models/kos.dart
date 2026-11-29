import 'package:flutter/foundation.dart';

/// Representasi data kos pada tabel `public.kos`.
class Kos {
  const Kos({
    required this.id,
    required this.ownerId,
    required this.nama,
    required this.areaAlamat,
    required this.hargaBulanan,
    required this.jenisKos,
    required this.sisaKamar,
    required this.fasilitas,
    this.catatan,
    required this.nomorHpWa,
    required this.createdAt,
    required this.updatedAt,
  });

  static const List<String> jenisKosOptions = <String>[
    'Putra',
    'Putri',
    'Campur',
  ];

  static const List<String> fasilitasOptions = <String>[
    'Wi-Fi',
    'AC',
    'Kamar Mandi Dalam',
    'Parkir Motor',
  ];

  final String id;
  final String ownerId;
  final String nama;
  final String areaAlamat;
  final int hargaBulanan;
  final String jenisKos;
  final int sisaKamar;
  final List<String> fasilitas;
  final String? catatan;
  final String nomorHpWa;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Mengembalikan `true` jika tidak ada kamar tersisa (`sisaKamar == 0`).
  bool get isPenuh => sisaKamar == 0;

  factory Kos.fromJson(Map<String, dynamic> json) {
    final rawFasilitas = json['fasilitas'] as List<dynamic>? ?? const <dynamic>[];

    return Kos(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      nama: json['nama'] as String,
      areaAlamat: json['area_alamat'] as String,
      hargaBulanan: (json['harga_bulanan'] as num).toInt(),
      jenisKos: json['jenis_kos'] as String,
      sisaKamar: (json['sisa_kamar'] as num).toInt(),
      fasilitas: List<String>.unmodifiable(
        rawFasilitas.map((item) => item as String),
      ),
      catatan: json['catatan'] as String?,
      nomorHpWa: json['nomor_hp_wa'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'owner_id': ownerId,
      'nama': nama,
      'area_alamat': areaAlamat,
      'harga_bulanan': hargaBulanan,
      'jenis_kos': jenisKos,
      'sisa_kamar': sisaKamar,
      'fasilitas': List<String>.from(fasilitas),
      'catatan': catatan,
      'nomor_hp_wa': nomorHpWa,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Kos &&
        other.id == id &&
        other.ownerId == ownerId &&
        other.nama == nama &&
        other.areaAlamat == areaAlamat &&
        other.hargaBulanan == hargaBulanan &&
        other.jenisKos == jenisKos &&
        other.sisaKamar == sisaKamar &&
        listEquals(other.fasilitas, fasilitas) &&
        other.catatan == catatan &&
        other.nomorHpWa == nomorHpWa &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    nama,
    areaAlamat,
    hargaBulanan,
    jenisKos,
    sisaKamar,
    Object.hashAll(fasilitas),
    catatan,
    nomorHpWa,
    createdAt,
    updatedAt,
  );
}

