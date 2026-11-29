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
