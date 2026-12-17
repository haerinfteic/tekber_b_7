import 'package:flutter/material.dart';

import '../screens/facility_detail_page.dart';
import '../screens/payment/payment_order.dart';
import '../screens/payment/payment_success_screen.dart';
import '../screens/payment/qris_payment_screen.dart';
import '../services/supabase_service.dart';

/// Route Riwayat Pesanan (didaftarkan di main.dart).
const ordersRoute = '/orders';

/// Pesanan dari baris tabel `bookings` (+ facilities & payments).
PaymentOrder paymentOrderFromBooking(Map<String, dynamic> b) {
  final fac = (b['facilities'] ?? const {}) as Map<String, dynamic>;
  final payments = (b['payments'] is List ? b['payments'] : const []) as List;
  final pay = payments.isEmpty ? null : payments.first as Map<String, dynamic>;
  final image = fac['image_url'] as String?;
  final expires = pay?['expires_at'] as String?;
  return PaymentOrder(
    id: b['id'] as String,
    facilityName: (fac['name'] ?? '') as String,
    facilityLocation: (fac['address'] ?? fac['location'] ?? '') as String,
    date: DateTime.parse(b['booking_date'] as String),
    startHour: b['start_hour'] as int,
    endHour: b['end_hour'] as int,
    rentalFee: (b['rental_fee'] as num).toInt(),
    serviceFee: (b['service_fee'] as num).toInt(),
    expiresAt: expires != null
        ? DateTime.parse(expires).toLocal()
        : DateTime.now().add(const Duration(minutes: 15)),
    transactionId: (pay?['transaction_id'] ?? '#FITS-0000123') as String,
    imageAsset: image != null && image.startsWith('assets/')
        ? image
        : 'assets/images/stadion_utama_its.jpg',
  );
}

/// Buka halaman bayar (QRIS) untuk pesanan yang sudah ada. Bila sudah lunas,
/// tampilkan layar sukses.
Future<void> openBooking(BuildContext context, String bookingId) async {
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    final b = await FasorService.getBooking(bookingId);
    final payments = (b['payments'] is List ? b['payments'] : const []) as List;
    final paid =
        b['status'] == 'paid' ||
        b['status'] == 'completed' ||
        (payments.isNotEmpty &&
            (payments.first as Map<String, dynamic>)['status'] == 'paid');
    navigator.pushNamed(
      paid ? PaymentSuccessScreen.routeName : QrisPaymentScreen.routeName,
      arguments: paymentOrderFromBooking(b),
    );
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text('Gagal membuka pesanan: $e')),
    );
  }
}

/// Buka Detail Lapangan dari id lapangan (mis. tombol "Pesan Lagi").
Future<void> openFacilityById(BuildContext context, String facilityId) async {
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    final row = await FasorService.getFacility(facilityId);
    navigator.push(
      MaterialPageRoute(builder: (_) => FacilityDetailPage(row: row)),
    );
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text('Gagal membuka lapangan: $e')),
    );
  }
}
