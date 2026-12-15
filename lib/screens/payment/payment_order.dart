import 'package:flutter/material.dart';

/// Data pesanan yang ditampilkan di layar pembayaran.
///
/// Dari Supabase lewat [PaymentOrder.fromBooking]; [PaymentOrder.demo] hanya
/// untuk mencoba layar tanpa data. `expiresAt` = payments.expires_at,
/// `transactionId` = hasil `FasorService.payBooking`.
class PaymentOrder {
  const PaymentOrder({
    required this.id,
    required this.facilityName,
    required this.facilityLocation,
    required this.date,
    required this.startHour,
    required this.endHour,
    required this.rentalFee,
    required this.serviceFee,
    required this.expiresAt,
    this.transactionId = '#FITS-0000123',
    this.imageAsset = 'assets/images/stadion_utama_its.jpg',
    this.imageUrl,
  });

  final String id;
  final String facilityName;
  final String facilityLocation;
  final DateTime date;
  final int startHour;
  final int endHour;
  final int rentalFee;
  final int serviceFee;
  final DateTime expiresAt;
  final String transactionId;

  final String imageAsset;

  /// Foto lapangan dari Supabase (facilities.image_url). Kalau ada, dipakai
  /// menggantikan [imageAsset].
  final String? imageUrl;

  /// Pesanan contoh (bukan dari database) -> tidak memanggil Supabase.
  bool get isDemo => id.startsWith('demo-');

  int get total => rentalFee + serviceFee;
  int get hours => endHour - startHour;

  String get qrPayload =>
      'FASORITS|$id|$total|${expiresAt.millisecondsSinceEpoch}';

  PaymentOrder copyWith({DateTime? expiresAt, String? transactionId}) =>
      PaymentOrder(
        id: id,
        facilityName: facilityName,
        facilityLocation: facilityLocation,
        date: date,
        startHour: startHour,
        endHour: endHour,
        rentalFee: rentalFee,
        serviceFee: serviceFee,
        expiresAt: expiresAt ?? this.expiresAt,
        transactionId: transactionId ?? this.transactionId,
        imageAsset: imageAsset,
        imageUrl: imageUrl,
      );

  factory PaymentOrder.fromBooking(Map<String, dynamic> b) {
    final facility = (b['facilities'] as Map?) ?? const {};
    final rawPayment = b['payments'];
    final Map payment = rawPayment is List
        ? (rawPayment.isNotEmpty ? rawPayment.first as Map : const {})
        : (rawPayment as Map?) ?? const {};
    final expires = payment['expires_at'] as String?;

    return PaymentOrder(
      id: b['id'] as String,
      facilityName: (facility['name'] as String?) ?? '-',
      facilityLocation:
          (facility['location'] ?? facility['address'] ?? '') as String,
      date: DateTime.parse(b['booking_date'] as String),
      startHour: b['start_hour'] as int,
      endHour: b['end_hour'] as int,
      rentalFee: b['rental_fee'] as int,
      serviceFee: b['service_fee'] as int,
      expiresAt:
          expires != null ? DateTime.parse(expires).toLocal() : DateTime.now(),
      transactionId: (payment['transaction_id'] as String?) ?? '-',
      imageUrl: facility['image_url'] as String?,
    );
  }

  /// Data contoh sesuai desain Figma (Stadion Utama ITS, Rp 705.000).
  factory PaymentOrder.demo() => PaymentOrder(
        id: 'demo-0001',
        facilityName: 'Stadion Utama ITS',
        facilityLocation: 'Kampus ITS Sukolilo, Surabaya',
        date: DateTime(2026, 5, 25),
        startHour: 19,
        endHour: 20,
        rentalFee: 700000,
        serviceFee: 5000,
        expiresAt: DateTime.now().add(const Duration(minutes: 15)),
      );
}

const kPaymentCanvasWidth = 480.0;

class PaymentColors {
  PaymentColors._();

  static const lavender = Color(0xFFF2F3FF);
  static const line = Color(0xFFC2C6D6);
  static const label = Color(0xFF505F76);
  static const timerBg = Color(0xFFFFDAD6);
  static const timerText = Color(0xFF93000A);
  static const successBlue = Color(0xFF2170E4);
  static const pageBg = Color(0xFFFAF8FF);
  static const imagePlaceholder = Color(0xFFDAE2FD);
}

String formatRupiah(int value) {
  final s = value.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return 'Rp $b';
}

const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const _bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

String formatTanggal(DateTime d) =>
    '${_hari[d.weekday - 1]}, ${d.day} ${_bulan[d.month - 1]} ${d.year}';

String formatJam(int h) => '${h.toString().padLeft(2, '0')}:00';