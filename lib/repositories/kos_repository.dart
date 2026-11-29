import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kos.dart';

/// Repository untuk mengakses data kos pada tabel `public.kos` di Supabase.
class KosRepository {
  KosRepository({this._client});

  static const String _tableName = 'kos';

  final SupabaseClient? _client;

  SupabaseClient get _supabase => _client ?? Supabase.instance.client;

  /// Mengambil daftar kos publik secara berurutan dari yang terbaru.
  Future<List<Kos>> fetchPublicKos() async {
    final rows = await _supabase
        .from(_tableName)
        .select()
        .order('created_at', ascending: false);

    return rows.map<Kos>(Kos.fromJson).toList();
  }

  /// Mengambil kos milik pemilik yang sedang login.
  Future<List<Kos>> fetchKosByOwnerId(String ownerId) async {
    final rows = await _supabase
        .from(_tableName)
        .select()
        .eq('owner_id', ownerId)
        .order('created_at', ascending: false);

    return rows.map<Kos>(Kos.fromJson).toList();
  }

  /// Menambahkan kos milik pemilik yang sedang login.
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
    final row = await _supabase
        .from(_tableName)
        .insert(<String, dynamic>{
          'owner_id': ownerId,
          'nama': nama,
          'area_alamat': areaAlamat,
          'harga_bulanan': hargaBulanan,
          'jenis_kos': jenisKos,
          'sisa_kamar': sisaKamar,
          'fasilitas': fasilitas,
          'catatan': catatan,
          'nomor_hp_wa': nomorHpWa,
        })
        .select()
        .single();

    return Kos.fromJson(row);
  }

  /// Memperbarui kos yang dimiliki [ownerId].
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
    final row = await _supabase
        .from(_tableName)
        .update(<String, dynamic>{
          'nama': nama,
          'area_alamat': areaAlamat,
          'harga_bulanan': hargaBulanan,
          'jenis_kos': jenisKos,
          'sisa_kamar': sisaKamar,
          'fasilitas': fasilitas,
          'catatan': catatan,
          'nomor_hp_wa': nomorHpWa,
        })
        .eq('id', id)
        .eq('owner_id', ownerId)
        .select()
        .single();

    return Kos.fromJson(row);
  }

  /// Menghapus kos milik [ownerId] secara permanen.
  Future<void> deleteKos({required String id, required String ownerId}) async {
    await _supabase
        .from(_tableName)
        .delete()
        .eq('id', id)
        .eq('owner_id', ownerId)
        .select('id')
        .single();
  }

  /// Mengambil detail kos berdasarkan [id], atau `null` jika tidak ditemukan.
  Future<Kos?> fetchKosById(String id) async {
    final row = await _supabase
        .from(_tableName)
        .select()
        .eq('id', id)
        .maybeSingle();

    if (row == null) {
      return null;
    }

    return Kos.fromJson(row);
  }

  /// Mengambil daftar kos publik dengan pencarian dan filter aktif.
  Future<List<Kos>> fetchFilteredKos({
    String? areaAlamat,
    String? area,
    int? maxHarga,
    String? jenisKos,
    List<String>? fasilitas,
  }) async {
    var query = _supabase.from(_tableName).select();
    final areaQuery = areaAlamat?.trim().isNotEmpty == true
        ? areaAlamat!.trim()
        : area?.trim();

    if (areaQuery != null && areaQuery.isNotEmpty) {
      query = query.ilike('area_alamat', '%$areaQuery%');
    }
    if (maxHarga != null) {
      query = query.lte('harga_bulanan', maxHarga);
    }
    if (jenisKos != null && jenisKos.isNotEmpty) {
      query = query.eq('jenis_kos', jenisKos);
    }
    if (fasilitas != null && fasilitas.isNotEmpty) {
      query = query.contains('fasilitas', fasilitas);
    }

    final rows = await query.order('created_at', ascending: false);
    return rows.map<Kos>(Kos.fromJson).toList();
  }
}
