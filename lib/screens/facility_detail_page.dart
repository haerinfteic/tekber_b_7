import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/facility_detail.dart';
import '../services/facility_detail_service.dart';
import 'auth/sign_in_screen.dart';
import 'payment/payment_order.dart';
import 'payment/qris_payment_screen.dart';
import 'facility_detail_screen.dart';

/// Detail Lapangan yang tersambung ke Supabase.
///
/// Buka dengan baris tabel `facilities` ([row], mis. dari Direktori) atau
/// dengan nama lapangan ([FacilityDetailPage.byName]). Data pendukung
/// (Fasilitas Lainnya, Ulasan) dimuat di sini; jam terpesan dipantau
/// real-time dan pemesanan lewat fungsi database `create_booking`.
class FacilityDetailPage extends StatefulWidget {
  const FacilityDetailPage({super.key, required Map<String, dynamic> this.row})
    : name = null;

  const FacilityDetailPage.byName(String this.name, {super.key}) : row = null;

  final Map<String, dynamic>? row;
  final String? name;

  @override
  State<FacilityDetailPage> createState() => _FacilityDetailPageState();
}

class _FacilityDetailPageState extends State<FacilityDetailPage> {
  late final Future<FacilityDetail> _future = _load();

  Future<FacilityDetail> _load() async {
    final row =
        widget.row ??
        await FacilityDetailService.getFacilityByName(widget.name!);
    final id = row['id'] as String;
    final others = await FacilityDetailService.getOtherFacilities(id);

    // Tabel `reviews` dibuat oleh migration 004. Jika belum dijalankan,
    // tab Ulasan tetap tampil tanpa daftar ulasan.
    var reviews = <Map<String, dynamic>>[];
    try {
      reviews = await FacilityDetailService.getReviews(id);
    } on PostgrestException catch (e) {
      debugPrint('[Detail] Ulasan belum tersedia: ${e.message}');
    }

    return FacilityDetail.fromRow(row, others: others, reviews: reviews);
  }

  Future<bool> _book(FacilityDetail facility, DateTime date, List<int> hours) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    if (FacilityDetailService.currentUser == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Silakan Sign In dulu untuk memesan.')),
      );
      navigator.pushNamed(SignInScreen.routeName);
      return false;
    }
    try {
      final bookingId = await FacilityDetailService.createBooking(
        facilityId: facility.id!,
        date: date,
        hours: hours,
      );
      // Batas bayar 15 menit, sama dengan payments.expires_at di database.
      navigator.pushNamed(
        QrisPaymentScreen.routeName,
        arguments: PaymentOrder(
          id: bookingId,
          facilityName: facility.name,
          facilityLocation: facility.location,
          date: date,
          startHour: hours.first,
          endHour: hours.last + 1,
          rentalFee: facility.pricePerHour * hours.length,
          serviceFee: facility.serviceFee,
          expiresAt: DateTime.now().add(const Duration(minutes: 15)),
          imageAsset: facility.imageAsset.startsWith('assets/')
              ? facility.imageAsset
              : 'assets/images/stadion_utama_its.jpg',
        ),
      );
      return true;
    } on PostgrestException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<FacilityDetail>(
      future: _future,
      builder: (context, snap) {
        if (snap.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Gagal memuat detail lapangan:\n${snap.error}'),
              ),
            ),
          );
        }
        // Selagi data pendukung dimuat, tampilkan dulu baris yang sudah ada.
        final facility =
            snap.data ??
            (widget.row != null ? FacilityDetail.fromRow(widget.row!) : null);
        if (facility == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final id = facility.id!;
        return FacilityDetailScreen(
          facility: facility,
          onBook: (date, hours) => _book(facility, date, hours),
          bookedHoursFor: (date) => FacilityDetailService.bookedHours(id, date),
          onOpenOther: (other) {
            final row = other.row;
            if (row == null) return;
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => FacilityDetailPage(row: row)),
            );
          },
        );
      },
    );
  }
}
