// Screen Riwayat Pesanan (Figma: "Riwayat Pesanan (Semua / Berlangsung / Riwayat)")//
// Isi file (urut): 1) style  2) data dummy  3) NavBar+Footer  4) halaman & kartu.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// =====================================================================
// 1) STYLE
// =====================================================================
/// Token desain khusus layar Riwayat Pesanan (disalin dari Figma "Hi Fi Working Space").
/// Sengaja diberi prefix `Oh` supaya tidak bentrok dengan file teman.
/// Nanti kalau tim sudah punya tema bersama, tinggal ganti isi file ini.
class OhColors {
  OhColors._();
  static const bg = Color(0xFFF8FAFC);
  static const lavender = Color(0xFFF2F3FF);
  static const primary = Color(0xFF0058BE);
  static const ink = Color(0xFF131B2E);
  static const muted = Color(0xFF424754);
  static const line = Color(0xFFC2C6D6);
}

TextStyle ohText(
  double size, {
  FontWeight w = FontWeight.w400,
  Color c = OhColors.ink,
  double? h,
  double? ls,
}) {
  try {
    return GoogleFonts.getFont(
      'Geist',
      fontSize: size,
      fontWeight: w,
      color: c,
      height: h,
      letterSpacing: ls,
    );
  } catch (_) {
    return TextStyle(
      fontSize: size,
      fontWeight: w,
      color: c,
      height: h,
      letterSpacing: ls,
    );
  }
}

const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const _bulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// "Selasa, 25 Mei 2026"
String ohTanggal(DateTime d) =>
    '${_hari[d.weekday - 1]}, ${d.day} ${_bulan[d.month - 1]} ${d.year}';

/// 19 -> "19:00"
String ohJam(int h) => '${h.toString().padLeft(2, '0')}:00';

void ohToast(BuildContext context, String msg) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
}

// =====================================================================
// 2) DATA DUMMY (hapus saat sambung DB)
// =====================================================================
/// DATA DUMMY untuk versi screen.
final List<Map<String, dynamic>> kDummyBookings = [
  {
    'id': 'b-001',
    'booking_code': 'FSR-7K2M9A',
    'facility_id': 'f-badminton',
    'booking_date': '2026-12-03',
    'start_hour': 19,
    'end_hour': 21,
    'status': 'pending',
    'facilities': {
      'name': 'Lapangan Badminton',
      'location': 'GOR ITS',
      'image_url': null, // foto nanti dari DB (placeholder dulu)
    },
  },
  {
    'id': 'b-002',
    'booking_code': 'FSR-3QX81B',
    'facility_id': 'f-futsal',
    'booking_date': '2026-12-05',
    'start_hour': 16,
    'end_hour': 18,
    'status': 'paid',
    'facilities': {
      'name': 'Lapangan Futsal Outdoor',
      'location': 'ITS Sport Center',
      'image_url': null, // foto nanti dari DB (placeholder dulu)
    },
  },
  {
    'id': 'b-003',
    'booking_code': 'FSR-9D4C2E',
    'facility_id': 'f-basket',
    'booking_date': '2026-11-20',
    'start_hour': 15,
    'end_hour': 17,
    'status': 'completed',
    'facilities': {
      'name': 'Lapangan Basket Indoor',
      'location': 'GOR ITS',
      'image_url': null, // foto nanti dari DB (placeholder dulu)
    },
  },
  {
    'id': 'b-004',
    'booking_code': 'FSR-5H7R6T',
    'facility_id': 'f-gor',
    'booking_date': '2026-11-12',
    'start_hour': 8,
    'end_hour': 10,
    'status': 'cancelled',
    'facilities': {
      'name': 'GOR Pertamina',
      'location': 'Kampus ITS Sukolilo',
      'image_url': null, // foto nanti dari DB (placeholder dulu)
    },
  },
  {
    'id': 'b-005',
    'booking_code': 'FSR-1A8W4Z',
    'facility_id': 'f-badminton',
    'booking_date': '2026-11-05',
    'start_hour': 18,
    'end_hour': 19,
    'status': 'expired',
    'facilities': {
      'name': 'Lapangan Badminton',
      'location': 'GOR ITS',
      'image_url': null, // foto nanti dari DB (placeholder dulu)
    },
  },
];

// =====================================================================
// 3) NAVBAR + FOOTER (ganti dengan milik tim bila sudah ada)
// =====================================================================

/// Kerangka halaman khusus Riwayat Pesanan: NavBar + isi (scroll) + Footer.
/// Versi mandiri; kalau tim sudah punya NavBar/Footer bersama,
/// ganti `OhPageScaffold` dengan scaffold itu dan hapus file ini.
class OhPageScaffold extends StatelessWidget {
  const OhPageScaffold({
    super.key,
    required this.child,
    this.onLogo,
    this.onBrowse,
    this.onProfile,
  });

  final Widget child;
  final VoidCallback? onLogo;
  final VoidCallback? onBrowse;
  final VoidCallback? onProfile;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OhColors.bg,
      body: Column(
        children: [
          _OhNavBar(onLogo: onLogo, onBrowse: onBrowse, onProfile: onProfile),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [child, const _OhFooter()],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OhLogo extends StatelessWidget {
  const _OhLogo({this.textColor = OhColors.primary});
  final Color textColor;

  static const double size = 44;
  static const double textSize = 24;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipOval(
          child: Image.asset(
            'assets/images/logo.png',
            width: size,
            height: size,
            errorBuilder: (_, _, _) => Container(
              width: size,
              height: size,
              color: OhColors.primary,
              alignment: Alignment.center,
              child: Icon(Icons.sports, size: size * 0.55, color: Colors.white),
            ),
          ),
        ),
        SizedBox(width: size * 0.45),
        Text(
          'FasorITS',
          style: ohText(textSize, w: FontWeight.w700, c: textColor),
        ),
      ],
    );
  }
}

class _OhNavBar extends StatelessWidget {
  const _OhNavBar({this.onLogo, this.onBrowse, this.onProfile});
  final VoidCallback? onLogo;
  final VoidCallback? onBrowse;
  final VoidCallback? onProfile;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 65,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: OhColors.line)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap:
                onLogo ??
                () => ohToast(context, 'Navigasi Beranda belum tersambung'),
            child: const _OhLogo(),
          ),
          const Spacer(),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap:
                onBrowse ??
                () => ohToast(
                  context,
                  'Navigasi Browse Facilities belum tersambung',
                ),
            child: Text(
              'Browse Facilities',
              style: ohText(15, c: OhColors.muted),
            ),
          ),
          const SizedBox(width: 24),
          // Halaman ini sendiri -> aktif
          Text('Order History', style: ohText(15, c: OhColors.primary)),
          const SizedBox(width: 24),
          GestureDetector(
            onTap:
                onProfile ??
                () => ohToast(context, 'Navigasi Profil belum tersambung'),
            child: const Icon(Icons.person, size: 36, color: OhColors.primary),
          ),
        ],
      ),
    );
  }
}

class _OhFooter extends StatelessWidget {
  const _OhFooter();

  @override
  Widget build(BuildContext context) {
    final head = ohText(14, w: FontWeight.w700, ls: 1.2);
    final link = ohText(12, w: FontWeight.w500, c: OhColors.muted);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
      decoration: const BoxDecoration(
        color: OhColors.lavender,
        border: Border(top: BorderSide(color: OhColors.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _OhLogo(textColor: OhColors.ink),
                    const SizedBox(height: 16),
                    Text(
                      'A centralized platform for sports facility management at Institut '
                      'Teknologi Sepuluh Nopember. Promoting a healthy and active campus lifestyle.',
                      style: ohText(16, c: OhColors.muted, h: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('QUICK LINKS', style: head),
                    const SizedBox(height: 12),
                    Text('Browse Facilities', style: link),
                    const SizedBox(height: 10),
                    Text('Membership', style: link),
                    const SizedBox(height: 10),
                    Text('Support', style: link),
                  ],
                ),
              ),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('LEGAL', style: head),
                    const SizedBox(height: 12),
                    Text('Privacy Policy', style: link),
                    const SizedBox(height: 10),
                    Text('Terms of Service', style: link),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text(
            '© 2026 FasorITS Sports Facilities. All rights reserved.',
            style: ohText(12, w: FontWeight.w500, c: OhColors.muted),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// 4) HALAMAN & KARTU
// =====================================================================

/// Riwayat Pesanan (Figma: "Riwayat Pesanan (Semua / Berlangsung / Riwayat)").
///
/// VERSI SCREEN: data dari [kDummyBookings], belum tersambung ke Supabase.
/// Navigasi ke halaman lain lewat callback (default: toast), jadi file ini
/// tidak meng-import halaman milik orang lain.
class OrderHistoryPage extends StatefulWidget {
  const OrderHistoryPage({
    super.key,
    this.onPay,
    this.onDetail,
    this.onReorder,
    this.onLogo,
    this.onBrowse,
    this.onProfile,
  });

  /// Tombol "Bayar" (pesanan pending) -> halaman pembayaran.
  final void Function(String bookingId)? onPay;

  /// Tombol "Lihat Detail".
  final void Function(String bookingId)? onDetail;

  /// Tombol "Pesan Lagi" -> detail fasilitas.
  final void Function(String facilityId)? onReorder;

  final VoidCallback? onLogo;
  final VoidCallback? onBrowse;
  final VoidCallback? onProfile;

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  int _tab = 0; // 0 semua, 1 berlangsung, 2 riwayat

  // Salinan lokal supaya "Batalkan" bisa didemokan tanpa DB.
  final List<Map<String, dynamic>> _data = kDummyBookings
      .map((e) => Map<String, dynamic>.from(e))
      .toList();

  late Future<List<Map<String, dynamic>>> _future = _load();

  // >>> Satu-satunya fungsi yang diganti saat sambung DB:
  //     FasorService.getMyBookings(onlyActive: ...)
  Future<List<Map<String, dynamic>>> _load() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _data.where((b) {
      final s = b['status'] as String;
      if (_tab == 1) return s == 'pending' || s == 'paid';
      if (_tab == 2) {
        return s == 'completed' || s == 'expired' || s == 'cancelled';
      }
      return true;
    }).toList();
  }

  void _reload() => setState(() => _future = _load());

  void _setTab(int t) => setState(() {
    _tab = t;
    _future = _load();
  });

  Future<void> _cancel(String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Batalkan pesanan?'),
        content: const Text('Slot akan dibuka lagi untuk pengguna lain.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Tidak'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya, batalkan'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    // >>> Saat sambung DB: await FasorService.cancelBooking(id) (+ try/catch PostgrestException)
    final i = _data.indexWhere((b) => b['id'] == id);
    if (i != -1) _data[i]['status'] = 'cancelled';
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    const names = ['Semua', 'Berlangsung', 'Riwayat'];
    return OhPageScaffold(
      onLogo: widget.onLogo,
      onBrowse: widget.onBrowse,
      onProfile: widget.onProfile,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Riwayat Pesanan',
              style: ohText(32, w: FontWeight.w600, ls: -0.5),
            ),
            const SizedBox(height: 24),
            Container(
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: OhColors.line)),
              ),
              child: Row(
                children: [
                  for (var i = 0; i < names.length; i++)
                    GestureDetector(
                      onTap: () => _setTab(i),
                      child: Container(
                        margin: EdgeInsets.only(right: i == 0 ? 28 : 32),
                        padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: i == _tab
                                  ? OhColors.primary
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                        child: Text(
                          names[i],
                          style: ohText(
                            14,
                            w: i == _tab ? FontWeight.w500 : FontWeight.w400,
                            c: i == _tab ? OhColors.primary : OhColors.muted,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 48),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(48),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snap.hasError) return Text('Gagal memuat: ${snap.error}');
                final items = snap.data!;
                if (items.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(48),
                    child: Center(
                      child: Text(
                        'Belum ada pesanan',
                        style: ohText(16, c: OhColors.muted),
                      ),
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final b in items) ...[
                      _OrderCard(
                        booking: b,
                        onCancel: () => _cancel(b['id'] as String),
                        onPay: () =>
                            (widget.onPay ??
                            (String _) => ohToast(
                              context,
                              'Halaman Pembayaran belum tersambung',
                            ))(b['id'] as String),
                        onDetail: () =>
                            (widget.onDetail ??
                            (String _) => ohToast(
                              context,
                              'Halaman Detail belum tersambung',
                            ))(b['id'] as String),
                        onReorder: () =>
                            (widget.onReorder ??
                            (String _) => ohToast(
                              context,
                              'Halaman Detail Lapangan belum tersambung',
                            ))(b['facility_id'] as String),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.booking,
    required this.onCancel,
    required this.onPay,
    required this.onDetail,
    required this.onReorder,
  });

  final Map<String, dynamic> booking;
  final VoidCallback onCancel;
  final VoidCallback onPay;
  final VoidCallback onDetail;
  final VoidCallback onReorder;

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final fac = b['facilities'] as Map<String, dynamic>;
    final status = b['status'] as String;
    final date = DateTime.parse(b['booking_date'] as String);
    final cancelled = status == 'cancelled' || status == 'expired';

    late String label;
    late Color bg;
    late Color fg;
    switch (status) {
      case 'paid':
        label = 'Berhasil';
        bg = const Color(0xFFD5F0DE);
        fg = const Color(0xFF1B5E3A);
        break;
      case 'completed':
        label = 'Selesai';
        bg = const Color(0xFFD3EEF1);
        fg = const Color(0xFF1C5560);
        break;
      case 'pending':
        label = 'Menunggu Bayar';
        bg = const Color(0xFFFFEFC7);
        fg = const Color(0xFF7A5400);
        break;
      default:
        label = 'Dibatalkan';
        bg = const Color(0xFFF7D9DD);
        fg = const Color(0xFF8B2332);
    }

    final textColor = cancelled ? OhColors.muted : OhColors.ink;

    final content = Container(
      padding: const EdgeInsets.fromLTRB(24, 30, 24, 30),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: OhColors.line),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 171,
            height: 99,
            child: _Photo(fac['image_url'] as String?),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      color: bg,
                      child: Text(
                        label,
                        style: ohText(12, w: FontWeight.w600, c: fg),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '${b['booking_code']}',
                        overflow: TextOverflow.ellipsis,
                        style: ohText(12, c: OhColors.muted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  fac['name'] as String,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ohText(24, w: FontWeight.w600, c: textColor),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 17,
                      color: OhColors.ink,
                    ),
                    const SizedBox(width: 6),
                    Text(ohTanggal(date), style: ohText(17, c: textColor)),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.schedule, size: 17, color: OhColors.ink),
                    const SizedBox(width: 6),
                    Text(
                      '${ohJam(b['start_hour'] as int)} - ${ohJam(b['end_hour'] as int)} WIB',
                      style: ohText(17, c: textColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 160,
            child: Column(
              children: [
                if (status == 'pending') ...[
                  _OutlineBtn(
                    label: 'Bayar',
                    color: OhColors.primary,
                    onPressed: onPay,
                  ),
                  const SizedBox(height: 9),
                  _OutlineBtn(label: 'Batalkan', onPressed: onCancel),
                ] else ...[
                  _OutlineBtn(label: 'Lihat Detail', onPressed: onDetail),
                  const SizedBox(height: 9),
                  _OutlineBtn(
                    label: 'Pesan Lagi',
                    color: OhColors.primary,
                    onPressed: onReorder,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    return cancelled ? Opacity(opacity: 0.75, child: content) : content;
  }
}

/// Foto fasilitas: URL http(s) -> network, selain itu -> asset. Ada placeholder bila gagal.
class _Photo extends StatelessWidget {
  const _Photo(this.url);
  final String? url;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: const Color(0xFFE2E7FF),
      alignment: Alignment.center,
      child: const Icon(Icons.sports, size: 48, color: OhColors.primary),
    );
    final u = url;
    if (u == null || u.isEmpty) return placeholder;
    if (u.startsWith('http')) {
      return Image.network(
        u,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
      );
    }
    return Image.asset(
      u,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}

class _OutlineBtn extends StatelessWidget {
  const _OutlineBtn({
    required this.label,
    required this.onPressed,
    this.color = OhColors.muted,
  });
  final String label;
  final VoidCallback? onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: color == OhColors.primary ? OhColors.primary : OhColors.line,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
          padding: EdgeInsets.zero,
        ),
        child: Text(
          label,
          style: ohText(14, w: FontWeight.w500, c: color),
        ),
      ),
    );
  }
}
