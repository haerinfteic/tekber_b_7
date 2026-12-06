import 'package:supabase_flutter/supabase_flutter.dart';

/// Query Supabase khusus screen Detail Lapangan.
///
/// Tabel & fungsi database mengikuti skema tim (supabase/schema.sql milik
/// Fayza): `facilities`, `booked_slots`, RPC `create_booking`, plus tabel
/// `reviews` dari migration 004. Setelah repo tim digabung, isi file ini bisa
/// diganti dengan pemanggilan `FasorService` di lib/services/supabase_service.dart.
class FacilityDetailService {
  FacilityDetailService._();

  static SupabaseClient get _db => Supabase.instance.client;

  static User? get currentUser => _db.auth.currentUser;

  /// Satu lapangan berdasarkan nama (dipakai sementara sebagai halaman awal).
  static Future<Map<String, dynamic>> getFacilityByName(String name) =>
      _db.from('facilities').select().eq('name', name).single();

  /// Lapangan lain untuk bagian "Fasilitas Lainnya".
  static Future<List<Map<String, dynamic>>> getOtherFacilities(
    String excludeId, {
    int limit = 4,
  }) async {
    final rows = await _db
        .from('facilities')
        .select()
        .neq('id', excludeId)
        .order('is_popular', ascending: false)
        .order('rating', ascending: false)
        .limit(limit);
    return List<Map<String, dynamic>>.from(rows);
  }

  /// Ulasan satu lapangan, terbaru dulu.
  static Future<List<Map<String, dynamic>>> getReviews(
    String facilityId,
  ) async {
    final rows = await _db
        .from('reviews')
        .select()
        .eq('facility_id', facilityId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  /// Jam yang sudah dipesan pada [date], diperbarui real-time.
  static Stream<Set<int>> bookedHours(String facilityId, DateTime date) {
    final day = _dateOnly(date);
    return _db
        .from('booked_slots')
        .stream(primaryKey: ['id'])
        .eq('facility_id', facilityId)
        .map(
          (rows) => rows
              .where((r) => r['slot_date'] == day)
              .map<int>((r) => r['start_hour'] as int)
              .toSet(),
        );
  }

  /// Buat pesanan lewat fungsi database (anti double booking).
  /// Melempar [PostgrestException] jika slot sudah diambil orang lain.
  static Future<String> createBooking({
    required String facilityId,
    required DateTime date,
    required List<int> hours,
  }) async {
    final res = await _db.rpc(
      'create_booking',
      params: {
        'p_facility_id': facilityId,
        'p_date': _dateOnly(date),
        'p_hours': hours,
      },
    );
    return res as String;
  }

  static String _dateOnly(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
