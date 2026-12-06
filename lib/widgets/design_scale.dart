import 'package:flutter/material.dart';

/// Lebar frame desain Figma (Hi-Fi). Semua frame di Figma selebar 780px.
const kDesignWidth = 780.0;

/// Menggambar [child] pada kanvas selebar [designWidth] (780px) lalu
/// menskalakannya ke lebar layar, sehingga proporsinya sama dengan Figma.
///
/// Pakai dengan membungkus `Scaffold` sebuah screen:
/// ```dart
/// return DesignScale(child: Scaffold(...));
/// ```
/// Kalau nanti tim memasang ini di `MaterialApp.builder`, pembungkus ini
/// otomatis tidak menskalakan lagi (lebar sudah 780).
class DesignScale extends StatelessWidget {
  const DesignScale({
    super.key,
    required this.child,
    this.designWidth = kDesignWidth,
  });

  final Widget child;
  final double designWidth;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final w = mq.size.width;

    // Layar lebar (tablet/desktop): tampilkan di tengah dengan lebar 780.
    if (w >= designWidth) {
      return ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Center(child: SizedBox(width: designWidth, child: child)),
      );
    }

    final scale = designWidth / w;
    final h = mq.size.height * scale;
    return FittedBox(
      fit: BoxFit.fitWidth,
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: designWidth,
        height: h,
        child: MediaQuery(
          data: mq.copyWith(
            size: Size(designWidth, h),
            padding: mq.padding * scale,
            viewInsets: mq.viewInsets * scale,
            viewPadding: mq.viewPadding * scale,
          ),
          child: child,
        ),
      ),
    );
  }
}
