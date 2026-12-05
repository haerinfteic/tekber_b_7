import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/auth_recovery_listener.dart';
import 'core/supabase_config.dart';
import 'core/theme/app_theme.dart'; // tema milik landing page (Riu)
import 'features/landing/presentation/pages/landing_page.dart';
import 'screens/auth/reset_password_screen.dart';
import 'screens/auth/sign_in_screen.dart';
import 'screens/auth/sign_up_screen.dart';

/// Route landing page, dipakai setelah Sign In / Sign Up berhasil.
const landingRoute = '/landing';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
  listenPasswordRecovery();

  // Kalau masih ada sesi login tersimpan, langsung ke landing page.
  final loggedIn = Supabase.instance.client.auth.currentSession != null;
  runApp(FasorApp(initialRoute: loggedIn ? landingRoute : SignInScreen.routeName));
}

class FasorApp extends StatelessWidget {
  const FasorApp({super.key, this.initialRoute = SignInScreen.routeName});

  final String initialRoute;

  /// Tema landing page + font Geist yang di-bundle di assets/fonts, supaya
  /// font tampil sama di semua screen (tidak bergantung versi google_fonts).
  static ThemeData get _theme {
    final base = AppTheme.light;
    return base.copyWith(
      textTheme: base.textTheme.apply(fontFamily: 'Geist'),
      primaryTextTheme: base.primaryTextTheme.apply(fontFamily: 'Geist'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FasorITS',
      debugShowCheckedModeBanner: false,
      theme: _theme,
      navigatorKey: appNavigatorKey,
      onUnknownRoute: authFallbackRoute,
      initialRoute: initialRoute,
      routes: {
        SignInScreen.routeName: (_) => const SignInScreen(),
        SignUpScreen.routeName: (_) => const SignUpScreen(),
        ResetPasswordScreen.routeName: (_) => const ResetPasswordScreen(),
        landingRoute: (_) => const LandingPage(),
      },
    );
  }
}
