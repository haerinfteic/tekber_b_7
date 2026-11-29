class FacilitySpec {
  const FacilitySpec({required this.label, required this.value});

  final String label;
  final String value;
}

class OtherFacility {
  const OtherFacility({
    required this.venue,
    required this.name,
    required this.pricePerHour,
    required this.imageAsset,
    this.row,
  });

  /// Dari baris tabel `facilities` di Supabase.
  factory OtherFacility.fromRow(Map<String, dynamic> row) => OtherFacility(
    venue: (row['location'] ?? '') as String,
    name: (row['name'] ?? '') as String,
    pricePerHour: (row['price_per_hour'] as num? ?? 0).toInt(),
    imageAsset: (row['image_url'] ?? '') as String,
    row: row,
  );

  final String venue;
  final String name;
  final int pricePerHour;

  /// Path aset (`assets/...`) atau URL `http(s)://`.
  final String imageAsset;

  /// Baris asli dari Supabase, dipakai untuk membuka detailnya.
  final Map<String, dynamic>? row;
}

class FacilityReview {
  const FacilityReview({
    required this.author,
    required this.timeAgo,
    required this.rating,
    required this.comment,
  });

  /// Dari baris tabel `reviews` (lihat supabase/migrations/004_detail_lapangan.sql).
  factory FacilityReview.fromRow(Map<String, dynamic> row) => FacilityReview(
    author: (row['author_name'] ?? 'Pengguna') as String,
    timeAgo: _timeAgo(DateTime.tryParse('${row['created_at']}')),
    rating: (row['rating'] as num? ?? 0).toInt(),
    comment: (row['comment'] ?? '') as String,
  );

  final String author;
  final String timeAgo;
  final int rating;
  final String comment;

  static String _timeAgo(DateTime? at) {
    if (at == null) return '';
    final diff = DateTime.now().difference(at.toLocal());
    if (diff.inDays >= 30) return '${diff.inDays ~/ 30} bulan yang lalu';
    if (diff.inDays >= 7) return '${diff.inDays ~/ 7} minggu yang lalu';
    if (diff.inDays >= 1) return '${diff.inDays} hari yang lalu';
    if (diff.inHours >= 1) return '${diff.inHours} jam yang lalu';
    return 'Baru saja';
  }
}

List<String> _strings(dynamic v) =>
    v is List ? v.map((e) => '$e').toList() : const [];

class FacilityDetail {
  const FacilityDetail({
    this.id,
    this.openHour = 8,
    this.closeHour = 20,
    required this.name,
    required this.rating,
    required this.reviewCount,
    required this.location,
    required this.imageAsset,
    required this.description,
    required this.size,
    required this.capacity,
    required this.lighting,
    required this.pricePerHour,
    required this.serviceFee,
    required this.otherFacilities,
    required this.mainFacilities,
    required this.supportFacilities,
    required this.rules,
    required this.ratingBreakdown,
    required this.reviews,
  });

  /// Dari baris tabel `facilities` di Supabase (+ data pendukung).
  factory FacilityDetail.fromRow(
    Map<String, dynamic> row, {
    List<Map<String, dynamic>> others = const [],
    List<Map<String, dynamic>> reviews = const [],
  }) {
    final breakdown = <int, int>{};
    for (final r in reviews) {
      final star = (r['rating'] as num? ?? 0).toInt();
      breakdown[star] = (breakdown[star] ?? 0) + 1;
    }
    return FacilityDetail(
      id: row['id'] as String?,
      name: (row['name'] ?? '') as String,
      rating: (row['rating'] as num? ?? 0).toDouble(),
      reviewCount: (row['review_count'] as num? ?? reviews.length).toInt(),
      location: (row['address'] ?? row['location'] ?? '') as String,
      imageAsset: (row['image_url'] ?? '') as String,
      description: (row['description'] ?? '') as String,
      size: (row['size_text'] ?? '-') as String,
      capacity: (row['capacity_text'] ?? '-') as String,
      lighting: (row['lighting_text'] ?? '-') as String,
      pricePerHour: (row['price_per_hour'] as num? ?? 0).toInt(),
      serviceFee: (row['service_fee'] as num? ?? 5000).toInt(),
      openHour: (row['open_hour'] as num? ?? 8).toInt(),
      closeHour: (row['close_hour'] as num? ?? 20).toInt(),
      mainFacilities: _strings(row['amenities']),
      supportFacilities: _strings(row['support_amenities']),
      rules: _strings(row['rules']),
      otherFacilities: others.map(OtherFacility.fromRow).toList(),
      ratingBreakdown: breakdown,
      reviews: reviews.map(FacilityReview.fromRow).toList(),
    );
  }

  /// `null` untuk data contoh (tidak tersambung ke Supabase).
  final String? id;

  /// Jam buka/tutup; slot yang bisa dipesan = openHour .. closeHour-1.
  final int openHour;
  final int closeHour;

  final String name;
  final double rating;
  final int reviewCount;
  final String location;
  final String imageAsset;
  final String description;
  final String size;
  final String capacity;
  final String lighting;
  final int pricePerHour;
  final int serviceFee;
  final List<OtherFacility> otherFacilities;
  final List<String> mainFacilities;
  final List<String> supportFacilities;
  final List<String> rules;

  /// Jumlah ulasan per bintang, kunci 5..1.
  final Map<int, int> ratingBreakdown;
  final List<FacilityReview> reviews;

  /// Data contoh sesuai desain Figma. Ganti dengan data dari backend nanti.
  static const stadionUtamaIts = FacilityDetail(
    name: 'Stadion Utama ITS',
    rating: 4.8,
    reviewCount: 120,
    location: 'Kampus ITS Sukolilo, Surabaya',
    imageAsset: 'assets/images/stadion_utama_its.png',
    description:
        'Stadion Utama ITS merupakan fasilitas olahraga bertaraf nasional '
        'yang terletak di jantung kampus ITS. Memiliki rumput alami '
        'berkualitas tinggi dengan sistem drainase modern, stadion ini cocok '
        'untuk pertandingan sepak bola formal maupun latihan rutin.',
    size: '105m x 68m',
    capacity: '1,000 Penonton',
    lighting: 'Lampu LED 1200 Lux',
    pricePerHour: 700000,
    serviceFee: 5000,
    otherFacilities: [
      OtherFacility(
        venue: 'ITS Sports Center',
        name: 'Lapangan Badminton',
        pricePerHour: 35000,
        imageAsset: 'assets/images/lapangan_badminton.png',
      ),
      OtherFacility(
        venue: 'ITS Sports Center',
        name: 'GOR Pertamina',
        pricePerHour: 500000,
        imageAsset: 'assets/images/gor_pertamina.png',
      ),
      OtherFacility(
        venue: 'ITS Sports Center',
        name: 'Lapangan Futsal Outdoor',
        pricePerHour: 120000,
        imageAsset: 'assets/images/lapangan_futsal_outdoor.png',
      ),
      OtherFacility(
        venue: 'ITS Sports Center',
        name: 'Lapangan Basket Indoor',
        pricePerHour: 150000,
        imageAsset: 'assets/images/lapangan_basket_indoor.png',
      ),
    ],
    mainFacilities: [
      'Lapangan sepak bola standar',
      'Trek lari dan area jogging',
      'Tribun penonton',
      'Ruang ganti atlet',
      'Area parkir kendaraan',
    ],
    supportFacilities: [
      'Toilet Umum',
      'Pencahayaan untuk kegiatan malam',
      'Area latihan dan pemanasan',
      'Pos keamanan',
      'Tempat sampah di beberapa titik',
    ],
    rules: [
      'Gunakan sepatu olahraga yang sesuai (non-marking).',
      'Dilarang membawa makanan dan minuman berwarna ke area lapangan.',
      'Datang 15 menit sebelum jadwal pemesanan.',
      'Menjaga kebersihan dan ketertiban di area fasilitas.',
      'Dilarang merokok di seluruh area olahraga.',
    ],
    ratingBreakdown: {5: 102, 4: 14, 3: 4, 2: 0, 1: 0},
    reviews: [
      FacilityReview(
        author: 'Budi Santoso',
        timeAgo: '2 hari yang lalu',
        rating: 5,
        comment:
            'Lapangan sangat terawat, rumputnya bagus sekali. Fasilitas ganti '
            'pakaian juga bersih. Sangat direkomendasikan untuk main sore hari.',
      ),
      FacilityReview(
        author: 'Siti Aminah',
        timeAgo: '1 minggu yang lalu',
        rating: 4,
        comment:
            'Pencahayaan di malam hari cukup terang, tapi area parkir agak '
            'penuh kalau ada acara barengan. Overall bagus.',
      ),
    ],
  );
}
