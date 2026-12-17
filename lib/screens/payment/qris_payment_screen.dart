import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_theme.dart';
import '../../services/supabase_service.dart';
import '../../widgets/app_footer.dart';
import '../../widgets/app_navbar.dart';
import 'payment_order.dart';
import 'payment_success_screen.dart';

class QrisPaymentScreen extends StatefulWidget {
  const QrisPaymentScreen({super.key, this.order});

  static const routeName = '/payment/qris';

  final PaymentOrder? order;

  @override
  State<QrisPaymentScreen> createState() => _QrisPaymentScreenState();
}

class _QrisPaymentScreenState extends State<QrisPaymentScreen> {
  static const _qrisDuration = Duration(minutes: 15);

  late PaymentOrder _order;
  Duration _remaining = Duration.zero;
  Timer? _timer;
  bool _initialized = false;
  bool _loading = false;
  bool _paying = false;
  String? _loadError;

  bool get _expired => _remaining == Duration.zero;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (widget.order == null && args is String) {
      _loading = true;
      _loadBooking(args);
      return;
    }
    _order =
        widget.order ?? (args is PaymentOrder ? args : PaymentOrder.demo());
    _remaining = _computeRemaining();
    _startTimer();
  }

  /// Ambil data pesanan dari Supabase.
  Future<void> _loadBooking(String bookingId) async {
    try {
      final data = await FasorService.getBooking(bookingId);
      if (!mounted) return;
      setState(() {
        _order = PaymentOrder.fromBooking(data);
        _remaining = _computeRemaining();
        _loading = false;
        _loadError = null;
      });
      _startTimer();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'Gagal memuat pesanan. Periksa koneksi lalu coba lagi.';
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Duration _computeRemaining() {
    final diff = _order.expiresAt.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  void _startTimer() {
    _timer?.cancel();
    if (_expired) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _remaining = _computeRemaining());
      if (_expired) _timer?.cancel();
    });
  }

  Future<void> _reloadCode() async {
    if (_order.isDemo) {
      setState(() {
        _order = _order.copyWith(expiresAt: DateTime.now().add(_qrisDuration));
        _remaining = _computeRemaining();
      });
      _startTimer();
      return;
    }

    await _loadBooking(_order.id);
    if (!mounted || !_expired) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Waktu pembayaran sudah habis. Buat pesanan baru.'),
        ),
      );
  }

  Future<void> _simulatePaid() async {
    if (_paying) return;

    if (_order.isDemo) {
      Navigator.of(
        context,
      ).pushReplacementNamed(PaymentSuccessScreen.routeName, arguments: _order);
      return;
    }

    setState(() => _paying = true);
    try {
      final transactionId = await FasorService.payBooking(_order.id);
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(
        PaymentSuccessScreen.routeName,
        arguments: _order.copyWith(transactionId: transactionId),
      );
    } on PostgrestException catch (e) {
      _showPayError(e.message);
    } catch (_) {
      _showPayError('Pembayaran gagal diproses. Coba lagi.');
    }
  }

  void _showPayError(String message) {
    if (!mounted) return;
    setState(() => _paying = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String get _countdownText {
    final m = _remaining.inMinutes.toString().padLeft(2, '0');
    final s = (_remaining.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _loadError != null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: const AppNavbar(showOrderHistory: true),
        body: Center(
          child: _loading
              ? const CircularProgressIndicator()
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_loadError!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _loading = true;
                            _loadError = null;
                          });
                          final args = ModalRoute.of(
                            context,
                          )?.settings.arguments;
                          if (args is String) _loadBooking(args);
                        },
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppNavbar(showOrderHistory: true),
      body: SafeArea(
        top: false,
        child: FooterScrollView(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: kPaymentCanvasWidth,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 730),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildQrCard(),
                        const SizedBox(height: 24),
                        _SummaryCard(order: _order),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQrCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: PaymentColors.line, width: 2),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTimerPill(),
          const SizedBox(height: 20),
          const _QrisLabel(),
          const SizedBox(height: 12),
          _buildQrCode(),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'NMID:ID20255026249999',
              style: TextStyle(fontSize: 16, color: Color(0x99424754)),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: _reloadCode,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Muat ulang kode QR'),
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 498),
              child: const _Instructions(),
            ),
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, color: PaymentColors.line),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: (_expired || _paying) ? null : _simulatePaid,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            child: const Text('Simulasi: tandai sudah dibayar'),
          ),
          const SizedBox(height: 6),
          const Text(
            'Hanya untuk simulasi. Belum terhubung ke payment gateway.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.hint),
          ),
        ],
      ),
    );
  }

  Widget _buildTimerPill() {
    const style = TextStyle(
      fontSize: 20,
      color: PaymentColors.timerText,
      letterSpacing: 0.1,
    );
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: PaymentColors.timerBg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.schedule,
              size: 18,
              color: PaymentColors.timerText,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _expired
                    ? const Text(
                        'Waktu pembayaran habis',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: PaymentColors.timerText,
                        ),
                      )
                    : Text.rich(
                        TextSpan(
                          text: 'Selesaikan Pembayaran dalam ',
                          style: style,
                          children: [
                            TextSpan(
                              text: _countdownText,
                              style: style.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQrCode() {
    return Center(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.maxWidth < 286
              ? constraints.maxWidth
              : 286.0;
          return SizedBox(
            width: size,
            height: size,
            child: Stack(
              fit: StackFit.expand,
              children: [
                QrImageView(
                  data: _order.qrPayload,
                  size: size,
                  backgroundColor: Colors.white,
                ),
                if (_expired)
                  Container(
                    color: const Color(0xE6FFFFFF),
                    alignment: Alignment.center,
                    child: const Text(
                      'Kode QR kedaluwarsa',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: PaymentColors.timerText,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Logo QRIS di atas kode QR.
class _QrisLabel extends StatelessWidget {
  const _QrisLabel();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        'assets/images/qris_logo.png',
        width: 133,
        height: 40,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}

class _Instructions extends StatelessWidget {
  const _Instructions();

  static const _steps = [
    'Simpan atau screenshot kode QR, yang berlaku selama 15 menit. '
        'Kamu bisa muat ulang untuk dapatkan kode baru',
    'Scan Kode QR dengan m-banking, dompet elektronik, atau aplikasi '
        'pembayaran lain',
    'Pastikan rincian pembayaran telah sesuai, lalu lanjutkan pembayaran',
    'Simpan bukti pembayaran untuk verifikasi lebih lanjut jika diperlukan',
    'Pembayaran tidak dapat diproses jika menggunakan metode pembayaran '
        'yang tidak didukung',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Petunjuk Pembayaran QRIS',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < _steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '${i + 1}. ${_steps[i]}',
              style: const TextStyle(
                fontSize: 14,
                height: 1.4,
                color: AppColors.textMuted,
              ),
            ),
          ),
      ],
    );
  }
}

/// Kartu "Ringkasan Pesanan".
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.order});

  final PaymentOrder order;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: PaymentColors.line),
        borderRadius: BorderRadius.circular(4),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: PaymentColors.lavender,
              border: Border(bottom: BorderSide(color: PaymentColors.line)),
            ),
            child: const Text(
              'Ringkasan Pesanan',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _facilityInfo(),
                const SizedBox(height: 20),
                _infoRow(
                  Icons.calendar_today_outlined,
                  'Tanggal',
                  formatTanggal(order.date),
                ),
                const SizedBox(height: 8),
                _infoRow(
                  Icons.schedule,
                  'Waktu',
                  '${formatJam(order.startHour)} - ${formatJam(order.endHour)} '
                      '(${order.hours} Jam)',
                ),
                const SizedBox(height: 16),
                const Divider(height: 1, color: PaymentColors.line),
                const SizedBox(height: 16),
                _priceRow('Biaya Sewa', formatRupiah(order.rentalFee)),
                const SizedBox(height: 8),
                _priceRow('Biaya Layanan', formatRupiah(order.serviceFee)),
                const SizedBox(height: 16),
                _totalBar(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _photo() {
    Widget placeholder(BuildContext context, Object error, StackTrace? st) =>
        Container(
          width: 80,
          height: 80,
          color: PaymentColors.imagePlaceholder,
          child: const Icon(
            Icons.sports_soccer,
            size: 36,
            color: AppColors.primary,
          ),
        );

    final url = order.imageUrl;
    if (url != null && url.isNotEmpty) {
      return Image.network(
        url,
        width: 80,
        height: 80,
        fit: BoxFit.cover,
        errorBuilder: placeholder,
      );
    }
    return Image.asset(
      order.imageAsset,
      width: 80,
      height: 80,
      fit: BoxFit.cover,
      errorBuilder: placeholder,
    );
  }

  Widget _facilityInfo() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(borderRadius: BorderRadius.circular(4), child: _photo()),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                order.facilityName,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                order.facilityLocation,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: PaymentColors.label),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 16, color: PaymentColors.label),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, color: PaymentColors.label),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 16, color: AppColors.textDark),
        ),
      ],
    );
  }

  Widget _totalBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PaymentColors.lavender,
        borderRadius: BorderRadius.circular(2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Total',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                formatRupiah(order.total),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
