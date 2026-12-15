import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../widgets/app_footer.dart';
import '../../widgets/app_navbar.dart';
import 'payment_order.dart';

/// Halaman Notifikasi Pembayaran: "Pembayaran Berhasil!" (Figma: "Notifikasi Pembayaran").
///
/// Menerima [PaymentOrder] lewat constructor atau `arguments` route.
/// Kalau kosong, memakai [PaymentOrder.demo].
class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({super.key, this.order});

  static const routeName = '/payment/success';

  final PaymentOrder? order;

  void _openOrderHistory(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/orders',
      (route) => route.settings.name == '/landing' || route.isFirst,
    );
  }

  void _backToHome(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil('/landing', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final data = order ?? (args is PaymentOrder ? args : PaymentOrder.demo());

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: PaymentColors.pageBg,
        appBar: const AppNavbar(showOrderHistory: true),
        body: SafeArea(
          top: false,
          child: FooterScrollView(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: kPaymentCanvasWidth,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 48,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 448),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: PaymentColors.successBlue,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.check_circle,
                                size: 40,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 23),
                          const Text(
                            'Pembayaran Berhasil!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Terima kasih! Pesanan Anda telah berhasil diproses.\n'
                            'Detail pesanan telah dikirim ke email Anda.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              height: 1.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 40),
                          _SummaryCard(order: data),
                          const SizedBox(height: 40),
                          FilledButton(
                            onPressed: () => _openOrderHistory(context),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            child: const Text(
                              'Lihat Riwayat Pesanan',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton(
                            onPressed: () => _backToHome(context),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: PaymentColors.label,
                              side: const BorderSide(color: Color(0xFF727785)),
                              padding: const EdgeInsets.symmetric(vertical: 17),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            child: const Text(
                              'Kembali ke Beranda',
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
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
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.order});

  final PaymentOrder order;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: PaymentColors.line),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'RINGKASAN PESANAN',
            style: TextStyle(
              fontSize: 14,
              letterSpacing: 0.14,
              color: PaymentColors.label,
            ),
          ),
          const SizedBox(height: 16),
          _row('Facility Name', order.facilityName, divider: true),
          const SizedBox(height: 16),
          _row('Transaction ID', order.transactionId, divider: true),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Amount',
                style: TextStyle(fontSize: 16, color: AppColors.textMuted),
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
        ],
      ),
    );
  }

  Widget _row(String label, String value, {required bool divider}) {
    return Container(
      padding: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        border: divider
            ? const Border(bottom: BorderSide(color: PaymentColors.line))
            : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16, color: AppColors.textMuted),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 14, color: AppColors.textDark),
            ),
          ),
        ],
      ),
    );
  }
}
