import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/facility_detail_page.dart';
import 'theme/app_colors.dart';

// Project Supabase kelompok (fasorits_supabase).
// URL & publishable key aman ada di aplikasi (data dilindungi RLS).
// JANGAN pernah menaruh password database / secret / service_role key di sini.
const supabaseUrl = 'https://qzjmycricikgjrpikgos.supabase.co';
const supabaseKey = 'sb_publishable_8xiori5nvuoloLrVp3fTEA_G6FgxtHk';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
  runApp(const FasorItsApp());
}

class FasorItsApp extends StatelessWidget {
  const FasorItsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FasorITS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.background,
        useMaterial3: true,
      ),
      // Sementara langsung ke Detail Lapangan (data dari Supabase).
      // Setelah digabung dengan tim, halaman ini dibuka dari Direktori:
      //   FacilityDetailPage(row: barisFacility)
      home: const FacilityDetailPage.byName('Stadion Utama ITS'),
    );
  }
}
