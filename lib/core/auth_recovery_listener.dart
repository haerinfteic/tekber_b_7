import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../screens/auth/reset_password_screen.dart';
import '../screens/auth/sign_in_screen.dart';

/// Navigator key global, supaya event auth (di luar widget) bisa pindah screen.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

StreamSubscription<AuthState>? _recoverySubscription;

/// Panggil sekali di main() setelah Supabase.initialize.
/// Saat pengguna membuka link reset password dari email, Supabase mengirim
/// event passwordRecovery; kita arahkan ke screen password baru.
void listenPasswordRecovery() {
  final auth = Supabase.instance.client.auth;
  var wasLoggedIn = auth.currentSession != null;

  _recoverySubscription ??= auth.onAuthStateChange.listen((state) {
    // Login Google: pindah ke landing saat user kembali dari browser.
    final providers =
        state.session?.user.appMetadata['providers'] as List<dynamic>?;
    if (!wasLoggedIn &&
        state.event == AuthChangeEvent.signedIn &&
        (providers?.contains('google') ?? false)) {
      appNavigatorKey.currentState?.pushNamedAndRemoveUntil(
        '/landing',
        (route) => false,
      );
    }
    wasLoggedIn = state.session != null;

    if (state.event == AuthChangeEvent.passwordRecovery) {
      appNavigatorKey.currentState?.pushNamedAndRemoveUntil(
        ResetPasswordScreen.routeName,
        (route) => false,
      );
    }
  }, onError: (Object error) => debugPrint('Auth error: $error'));
}

/// Dipakai sebagai MaterialApp.onUnknownRoute. Di web, link dari email dibuka
/// dengan alamat berisi "type=recovery" yang tidak dikenal sebagai route;
/// kalau begitu tampilkan screen password baru, selain itu kembali ke Sign In.
Route<dynamic> authFallbackRoute(RouteSettings settings) {
  final isRecovery = (settings.name ?? '').contains('type=recovery');
  return MaterialPageRoute<void>(
    settings: RouteSettings(
      name: isRecovery ? ResetPasswordScreen.routeName : SignInScreen.routeName,
    ),
    builder: (_) =>
        isRecovery ? const ResetPasswordScreen() : const SignInScreen(),
  );
}
