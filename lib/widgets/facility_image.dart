import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Foto lapangan dari path aset (`assets/...`) atau URL (`https://...`,
/// mis. Supabase Storage). Kosong / gagal dimuat -> placeholder biru muda.
class FacilityImage extends StatelessWidget {
  const FacilityImage(
    this.source, {
    super.key,
    this.alignment = Alignment.center,
  });

  final String source;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    Widget placeholder(BuildContext _, Object _, StackTrace? _) =>
        const ColoredBox(
          color: AppColors.primarySoft,
          child: Center(
            child: Icon(
              Icons.stadium_outlined,
              size: 40,
              color: AppColors.primary,
            ),
          ),
        );

    if (source.isEmpty) return placeholder(context, '', null);
    if (source.startsWith('http')) {
      return Image.network(
        source,
        fit: BoxFit.cover,
        alignment: alignment,
        errorBuilder: placeholder,
      );
    }
    return Image.asset(
      source,
      fit: BoxFit.cover,
      alignment: alignment,
      errorBuilder: placeholder,
    );
  }
}
