import 'package:supabase_flutter/supabase_flutter.dart';

/// Satu baris tabel `sport_categories`.
class SportCategory {
  final String slug; // sama dengan facilities.category
  final String name;
  final String? iconAsset;

  const SportCategory({required this.slug, required this.name, this.iconAsset});

  factory SportCategory.fromMap(Map<String, dynamic> m) => SportCategory(
        slug: m['slug'] as String,
        name: m['name'] as String,
        iconAsset: m['icon_asset'] as String?,
      );
}

/// Akses Supabase khusus Landing Page (dipisah dari FasorService agar tidak
/// bentrok dengan file milik anggota lain).
class LandingRepository {
  LandingRepository._();

  static final SupabaseClient _db = Supabase.instance.client;

  /// [onlyPopular] true = untuk section "Cabang Populer".
  static Future<List<SportCategory>> getCategories({bool onlyPopular = false}) async {
    var q = _db.from('sport_categories').select();
    if (onlyPopular) q = q.eq('is_popular', true);
    final rows = await q.order('sort_order');
    return rows.map<SportCategory>(SportCategory.fromMap).toList();
  }

  /// Lapangan pada satu cabang olahraga + sisa jam kosong pada [date]
  /// (ditambahkan sebagai key `free_hours`).
  static Future<List<Map<String, dynamic>>> searchFacilities({
    required String category,
    required DateTime date,
  }) async {
    final facilities = List<Map<String, dynamic>>.from(await _db
        .from('facilities')
        .select()
        .eq('category', category)
        .order('rating', ascending: false));
    if (facilities.isEmpty) return [];

    final ids = facilities.map((f) => f['id'] as String).toList();
    final booked = await _db
        .from('booked_slots')
        .select('facility_id')
        .eq('slot_date', _dateOnly(date))
        .inFilter('facility_id', ids);

    final counts = <String, int>{};
    for (final r in booked) {
      final id = r['facility_id'] as String;
      counts[id] = (counts[id] ?? 0) + 1;
    }

    return facilities.map((f) {
      final total = (f['close_hour'] as int) - (f['open_hour'] as int);
      return {...f, 'free_hours': total - (counts[f['id']] ?? 0)};
    }).toList();
  }

  static String _dateOnly(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
