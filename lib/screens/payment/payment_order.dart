import 'package:flutter/material.dart';

/// Data pesanan yang ditampilkan di layar pembayaran.
///
/// Sementara diisi data contoh lewat [PaymentOrder.demo].
/// TODO(supabase): isi dari `FasorService.getBooking(bookingId)` (tabel bookings,
/// facilities, payments). `expiresAt` = payments.expires_at, `transactionId` =
/// hasil `FasorService.payBooking`.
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

  /// Foto lapangan. TODO(supabase): pakai facilities.image_url.
  final String imageAsset;

  int get total => rentalFee + serviceFee;
  int get hours => endHour - startHour;

  /// Isi kode QR. Unik per pesanan karena memuat id pesanan, total, dan batas waktu.
  /// TODO(supabase): ganti dengan payload QRIS dari payment gateway.
  String get qrPayload =>
      'FASORITS|$id|$total|${expiresAt.millisecondsSinceEpoch}';

  PaymentOrder copyWith({DateTime? expiresAt}) => PaymentOrder(
        id: id,
        facilityName: facilityName,
        facilityLocation: facilityLocation,
        date: date,
        startHour: startHour,
        endHour: endHour,
        rentalFee: rentalFee,
        serviceFee: serviceFee,
        expiresAt: expiresAt ?? this.expiresAt,
        transactionId: transactionId,
        imageAsset: imageAsset,
      );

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

/// Lebar kanvas layar pembayaran. Makin kecil angkanya, makin besar tampilannya
/// (780 = ukuran frame Figma, terlalu kecil di HP; 411 = ukuran asli layar HP).
/// Ubah angka ini kalau tampilannya mau diperbesar/diperkecil.
const kPaymentCanvasWidth = 480.0;

/// Warna tambahan khusus layar pembayaran (diambil dari Figma Hi-Fi).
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

/// "Rp 705.000"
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

/// "Selasa, 25 Mei 2026"
String formatTanggal(DateTime d) =>
    '${_hari[d.weekday - 1]}, ${d.day} ${_bulan[d.month - 1]} ${d.year}';

/// "19:00"
String formatJam(int h) => '${h.toString().padLeft(2, '0')}:00';
