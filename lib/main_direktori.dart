import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/supabase_config.dart';
import 'screens/direktori_fasilitas.dart';

// Menjalankan screen Direktori Fasilitas secara terpisah:
// flutter run -d chrome -t lib/main_direktori.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
  runApp(const DirektoriApp());
}

class DirektoriApp extends StatelessWidget {
  const DirektoriApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FasorITS',
      debugShowCheckedModeBanner: false,
      home: const DirektoriFasilitasPage(),
    );
  }
}
