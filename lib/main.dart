import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

<<<<<<< HEAD

// URL & publishable key aman ada di aplikasi (data dilindungi RLS).
// JANGAN pernah menaruh password database / secret / service_role key di sini.
const supabaseUrl = 'https://qzjmycricikgjrpikgos.supabase.co';
const supabaseKey = 'sb_publishable_8xiori5nvuoloLrVp3fTEA_G6FgxtHk';

/// Lebar frame desain Figma (hi-fi). Seluruh UI digambar pada kanvas selebar ini
/// lalu diskalakan ke lebar layar, sehingga proporsinya sama dengan Figma.
const kDesignWidth = 780.0;
=======
import 'core/auth_recovery_listener.dart';
import 'core/supabase_config.dart';
import 'core/theme/app_theme.dart';
import 'features/landing/presentation/pages/landing_page.dart';
import 'screens/account/account_screen.dart';
import 'screens/account/delete_account_screen.dart';
import 'screens/account/delete_success_screen.dart';
import 'screens/auth/reset_password_screen.dart';
import 'screens/auth/sign_in_screen.dart';
import 'screens/auth/sign_up_screen.dart';
import 'screens/payment/payment_success_screen.dart';
import 'screens/payment/qris_payment_screen.dart';

const landingRoute = '/landing';
>>>>>>> origin/develop

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
<<<<<<< HEAD
  runApp(const FasorApp());
}

class FasorApp extends StatelessWidget {
  const FasorApp({super.key});
=======
  listenPasswordRecovery();

  final loggedIn = Supabase.instance.client.auth.currentSession != null;
  runApp(FasorApp(initialRoute: loggedIn ? landingRoute : SignInScreen.routeName));
}

class FasorApp extends StatelessWidget {
  const FasorApp({super.key, this.initialRoute = SignInScreen.routeName});

  final String initialRoute;

  static ThemeData get _theme {
    final base = AppTheme.light;
    return base.copyWith(
      textTheme: base.textTheme.apply(fontFamily: 'Geist'),
      primaryTextTheme: base.primaryTextTheme.apply(fontFamily: 'Geist'),
    );
  }
>>>>>>> origin/develop

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FasorITS',
      debugShowCheckedModeBanner: false,
<<<<<<< HEAD
      home: Scaffold(
        appBar: AppBar(title: const Text('FasorITS')),
        body: FutureBuilder(
          future: Supabase.instance.client.from('facilities').select('name'),
          builder: (context, snap) {
            if (snap.hasError) return Center(child: Text('Gagal: ${snap.error}'));
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final rows = snap.data as List;
            return Center(child: Text('Terhubung ke Supabase: ${rows.length} fasilitas'));
          },
        ),
      ),
=======
      theme: _theme,
      navigatorKey: appNavigatorKey,
      onUnknownRoute: authFallbackRoute,
      initialRoute: initialRoute,
      routes: {
        SignInScreen.routeName: (_) => const SignInScreen(),
        SignUpScreen.routeName: (_) => const SignUpScreen(),
        ResetPasswordScreen.routeName: (_) => const ResetPasswordScreen(),
        landingRoute: (_) => const LandingPage(),

        AccountScreen.routeName: (_) => const AccountScreen(),
        DeleteAccountScreen.routeName: (_) => const DeleteAccountScreen(),
        DeleteSuccessScreen.routeName: (_) => const DeleteSuccessScreen(),
        QrisPaymentScreen.routeName: (_) => const QrisPaymentScreen(),
        PaymentSuccessScreen.routeName: (_) => const PaymentSuccessScreen(),
      },
>>>>>>> origin/develop
    );
  }
}