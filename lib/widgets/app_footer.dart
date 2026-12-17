import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Footer FasorITS (Figma: komponen "Footer", lebar 780).
class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  static const _lavender = Color(0xFFF2F3FF);
  static const _line = Color(0xFFC2C6D6);

  static const _links = Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: _LinkColumn(
          title: 'QUICK LINKS',
          links: ['Browse Facilities', 'Membership', 'Support'],
        ),
      ),
      SizedBox(width: 16),
      Expanded(
        child: _LinkColumn(
          title: 'LEGAL',
          links: ['Privacy Policy', 'Terms of Service'],
        ),
      ),
    ],
  );

  /// Di HP kolom ditumpuk ke bawah; di layar lebar berjajar seperti desain.
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final narrow = box.maxWidth < 600;
        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: 24,
            vertical: narrow ? 32 : 48,
          ),
          decoration: const BoxDecoration(
            color: _lavender,
            border: Border(top: BorderSide(color: _line)),
          ),
          child: narrow
              ? const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [_Brand(), SizedBox(height: 24), _links],
                )
              : const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _Brand()),
                    SizedBox(width: 24),
                    Expanded(child: _links),
                  ],
                ),
        );
      },
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Image.asset(
              'assets/images/logo_fasorits.png',
              width: 44,
              height: 44,
              filterQuality: FilterQuality.high,
            ),
            const SizedBox(width: 14),
            const Text(
              'FasorITS',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'A centralized platform for sports facility management at '
          'Institut Teknologi Sepuluh Nopember. Promoting a healthy and '
          'active campus lifestyle.',
          style: TextStyle(
            fontSize: 16,
            height: 1.5,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          '© 2026 FasorITS Sports Facilities. All rights reserved.',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _LinkColumn extends StatelessWidget {
  const _LinkColumn({required this.title, required this.links});

  final String title;
  final List<String> links;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.7,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 9),
        for (final link in links)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Text(
              link,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ),
      ],
    );
  }
}

/// Isi halaman yang bisa di-scroll, dengan [AppFooter] menempel di bawah
/// layar kalau isinya pendek.
class FooterScrollView extends StatelessWidget {
  const FooterScrollView({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [child, const AppFooter()],
          ),
        ),
      ),
    );
  }
}
