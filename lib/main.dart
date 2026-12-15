import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/app_navigation.dart';
import 'core/auth_recovery_listener.dart';
import 'core/supabase_config.dart';
import 'core/theme/app_theme.dart';
import 'features/landing/presentation/pages/landing_page.dart';
import 'screens/order_history.dart';
import 'screens/account/account_screen.dart';
import 'screens/account/delete_account_screen.dart';
import 'screens/account/delete_success_screen.dart';
import 'screens/auth/reset_password_screen.dart';
import 'screens/auth/sign_in_screen.dart';
import 'screens/auth/sign_up_screen.dart';
import 'screens/direktori_fasilitas.dart';
import 'screens/facility_detail_page.dart';
import 'screens/payment/payment_success_screen.dart';
import 'screens/payment/qris_payment_screen.dart';
import 'widgets/design_scale.dart';

const landingRoute = '/landing';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
  listenPasswordRecovery();

  final loggedIn = Supabase.instance.client.auth.currentSession != null;
  runApp(
    FasorApp(initialRoute: loggedIn ? landingRoute : SignInScreen.routeName),
  );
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

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FasorITS',
      debugShowCheckedModeBanner: false,
      // Layar lebar: semua halaman jadi kolom tengah selebar desain (780px).
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        if (mq.size.width <= kDesignWidth) return child!;
        return ColoredBox(
          color: const Color(0xFFF2F3FF),
          child: Center(
            child: SizedBox(
              width: kDesignWidth,
              child: MediaQuery(
                data: mq.copyWith(size: Size(kDesignWidth, mq.size.height)),
                child: child!,
              ),
            ),
          ),
        );
      },
      theme: _theme,
      navigatorKey: appNavigatorKey,
      onUnknownRoute: authFallbackRoute,
      initialRoute: initialRoute,
      routes: {
        SignInScreen.routeName: (_) => const SignInScreen(),
        SignUpScreen.routeName: (_) => const SignUpScreen(),
        ResetPasswordScreen.routeName: (_) => const ResetPasswordScreen(),
        landingRoute: (_) => const LandingPage(),

        ordersRoute: (context) => OrderHistoryPage(
          onPay: (id) => openBooking(context, id),
          onDetail: (id) => openBooking(context, id),
          onReorder: (facilityId) => openFacilityById(context, facilityId),
          onLogo: () => Navigator.of(
            context,
          ).pushNamedAndRemoveUntil(landingRoute, (_) => false),
          onBrowse: () =>
              Navigator.of(context).pushNamed(DirektoriFasilitasPage.routeName),
          onProfile: () =>
              Navigator.of(context).pushNamed(AccountScreen.routeName),
        ),
        AccountScreen.routeName: (_) => const AccountScreen(),
        DeleteAccountScreen.routeName: (_) => const DeleteAccountScreen(),
        DeleteSuccessScreen.routeName: (_) => const DeleteSuccessScreen(),
        QrisPaymentScreen.routeName: (_) => const QrisPaymentScreen(),
        PaymentSuccessScreen.routeName: (_) => const PaymentSuccessScreen(),
        DirektoriFasilitasPage.routeName: (context) => DirektoriFasilitasPage(
          initialCategory:
              ModalRoute.of(context)?.settings.arguments as String?,
          onOpenFacility: (f) => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => FacilityDetailPage(row: f))),
        ),
      },
    );
  }
}
