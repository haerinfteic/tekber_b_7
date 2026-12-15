import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekber_b_7/models/facility_detail.dart';
import 'package:tekber_b_7/screens/facility_detail_screen.dart';
import 'package:tekber_b_7/widgets/booking_card.dart';

void main() {
  Future<void> setUpView(WidgetTester tester) async {
    tester.view.physicalSize = const Size(440 * 2, 3200 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
  }

  Future<void> pumpScreen(WidgetTester tester) async {
    await setUpView(tester);
    await tester.pumpWidget(const MaterialApp(home: FacilityDetailScreen()));
  }

  testWidgets('tab Deskripsi tampil default dengan harga & Fasilitas Lainnya', (
    tester,
  ) async {
    await pumpScreen(tester);

    // Harga memakai Text.rich (angka besar + "/jam").
    expect(find.textContaining('Rp 700.000'), findsOneWidget);
    expect(find.text('Pilih Tanggal'), findsOneWidget);
    expect(find.text('Fasilitas Lainnya'), findsOneWidget);
    expect(find.text('Lapangan Badminton'), findsOneWidget);
    expect(find.text('Rp 35.000/jam'), findsOneWidget);
  });

  testWidgets('tab Fasilitas menampilkan Fasilitas Utama & Pendukung', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Fasilitas'));
    await tester.pump();

    expect(find.text('Fasilitas Utama'), findsOneWidget);
    expect(find.text('Fasilitas Pendukung'), findsOneWidget);
    expect(find.text('Tribun penonton'), findsOneWidget);
    expect(find.text('Pos keamanan'), findsOneWidget);
  });

  testWidgets('tab Peraturan menampilkan daftar peraturan', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Peraturan'));
    await tester.pump();

    expect(
      find.text('Datang 15 menit sebelum jadwal pemesanan.'),
      findsOneWidget,
    );
    expect(
      find.text('Dilarang merokok di seluruh area olahraga.'),
      findsOneWidget,
    );
    expect(find.text('Fasilitas Utama'), findsNothing);
  });

  testWidgets('tab Ulasan menampilkan rating, distribusi, dan ulasan', (
    tester,
  ) async {
    await pumpScreen(tester);

    // Tab bar bisa di-scroll horizontal; pastikan tab terlihat dulu.
    await tester.ensureVisible(find.text('Ulasan'));
    await tester.pump();
    await tester.tap(find.text('Ulasan'));
    await tester.pump();

    // Satu di header screen, satu di kartu ringkasan rating.
    expect(find.text('4.8'), findsNWidgets(2));
    expect(find.text('120 Ulasan'), findsOneWidget);
    expect(find.text('5 Bintang'), findsOneWidget);
    expect(find.text('102'), findsOneWidget);
    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.text('Siti Aminah'), findsOneWidget);
    expect(find.text('Lihat Semua Ulasan'), findsOneWidget);
  });

  testWidgets('booking: pilih tanggal, pilih jam, total & pesan', (
    tester,
  ) async {
    await setUpView(tester);
    DateTime? bookedDate;
    List<int>? bookedHours;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: BookingCard(
              pricePerHour: 700000,
              serviceFee: 5000,
              today: DateTime(2026, 5, 25),
              onBook: (date, hours) async {
                bookedDate = date;
                bookedHours = hours;
                return true;
              },
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Pilih Tanggal'));
    await tester.pump();
    expect(find.text('Mei 2026'), findsOneWidget);

    await tester.tap(find.text('26'));
    await tester.pump();
    await tester.tap(find.text('Pilih'));
    await tester.pump();

    expect(find.text('Selasa, 26 Mei 2026'), findsOneWidget);
    expect(find.text('Pilih Waktu Tersedia'), findsOneWidget);
    expect(find.text('Total Tagihan'), findsNothing);

    // Jam yang sudah terpesan tidak bisa dipilih.
    await tester.tap(find.text('08:00'));
    await tester.pump();
    expect(find.text('Total Tagihan'), findsNothing);

    await tester.tap(find.text('17:00'));
    await tester.pump();
    expect(find.text('Rp 705.000'), findsOneWidget);
    expect(find.text('Rp 5.000'), findsOneWidget);

    await tester.tap(find.text('Pesan Sekarang'));
    await tester.pump();
    expect(bookedDate, DateTime(2026, 5, 26));
    expect(bookedHours, [17]);

    // Pilih beberapa jam berurutan: 13 + 14 = 2 jam, layanan tetap sekali.
    await tester.tap(find.text('10:00'));
    await tester.pump();
    await tester.tap(find.text('11:00'));
    await tester.pump();
    expect(find.text('Sewa Lapangan (2 Jam)'), findsOneWidget);
    // Jam tidak berurutan memulai pilihan baru, bukan menambah.
    await tester.tap(find.text('14:00'));
    await tester.pump();
    expect(find.text('Sewa Lapangan (1 Jam)'), findsOneWidget);
    await tester.tap(find.text('13:00'));
    await tester.pump();
    expect(find.text('Sewa Lapangan (2 Jam)'), findsOneWidget);
    expect(find.text('Rp 1.400.000'), findsOneWidget);
    expect(find.text('Rp 1.405.000'), findsOneWidget);
    await tester.tap(find.text('Pesan Sekarang'));
    await tester.pump();
    expect(bookedHours, [13, 14]);
  });

  test('FacilityDetail.fromRow memetakan baris tabel facilities Supabase', () {
    final detail = FacilityDetail.fromRow(
      {
        'id': 'abc',
        'name': 'Stadion Utama ITS',
        'rating': 4.8,
        'review_count': 120,
        'location': 'ITS Sports Center',
        'address': 'Kampus ITS Sukolilo, Surabaya',
        'image_url': 'assets/images/stadion_utama.jpg',
        'description': 'Deskripsi',
        'price_per_hour': 700000,
        'open_hour': 6,
        'close_hour': 22,
        'amenities': ['Toilet', 'Parkir'],
        'rules': ['Dilarang merokok'],
        'size_text': '105m x 68m',
      },
      others: [
        {
          'id': 'x',
          'name': 'GOR Pertamina',
          'location': 'ITS Sports Center',
          'price_per_hour': 500000,
          'image_url': 'assets/images/gor_pertamina.jpg',
        },
      ],
      reviews: [
        {
          'author_name': 'Budi',
          'rating': 5,
          'comment': 'Bagus',
          'created_at': DateTime.now().toIso8601String(),
        },
      ],
    );

    expect(detail.id, 'abc');
    expect(detail.location, 'Kampus ITS Sukolilo, Surabaya');
    expect(detail.openHour, 6);
    expect(detail.closeHour, 22);
    expect(detail.mainFacilities, ['Toilet', 'Parkir']);
    expect(detail.supportFacilities, isEmpty);
    expect(detail.capacity, '-');
    expect(detail.serviceFee, 5000);
    expect(detail.otherFacilities.single.name, 'GOR Pertamina');
    expect(detail.otherFacilities.single.row?['id'], 'x');
    expect(detail.reviews.single.author, 'Budi');
    expect(detail.ratingBreakdown, {5: 1});
  });
}
