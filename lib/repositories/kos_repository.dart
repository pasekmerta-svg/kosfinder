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
}

