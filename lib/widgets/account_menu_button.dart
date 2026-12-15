import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/app_theme.dart';
import '../screens/auth/sign_in_screen.dart';
import '../services/supabase_service.dart';

enum _AccountAction { account, signOut }

/// Tombol ikon profil untuk navbar.
///  - Belum login: membuka halaman Sign In.
///  - Sudah login: menu kecil berisi email dan tombol Sign Out.
///
/// Cara pasang: ganti ikon profil di navbar dengan `const AccountMenuButton()`.
class AccountMenuButton extends StatelessWidget {
  const AccountMenuButton({super.key, this.size = 28});

  final double size;

  GoTrueClient? _authOrNull() {
    try {
      return Supabase.instance.client.auth;
    } catch (_) {
      return null;
    }
  }

  Widget _icon() {
    return Image.asset(
      'assets/icons/profile.png',
      width: size,
      height: size,
      errorBuilder: (context, error, stackTrace) =>
          Icon(Icons.account_circle, size: size, color: AppColors.primary),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await FasorService.signOut();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal Sign Out: $e')));
      return;
    }
    navigator.pushNamedAndRemoveUntil(
      SignInScreen.routeName,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = _authOrNull();

    // Supabase belum diinisialisasi (mis. di widget test): tampilkan tombol Sign In saja.
    if (auth == null) {
      return IconButton(
        tooltip: 'Sign In',
        onPressed: () =>
            Navigator.of(context).pushNamed(SignInScreen.routeName),
        icon: _icon(),
      );
    }

    return StreamBuilder<AuthState>(
      stream: auth.onAuthStateChange,
      builder: (context, snapshot) {
        final user = auth.currentUser;

        if (user == null) {
          return IconButton(
            tooltip: 'Sign In',
            onPressed: () =>
                Navigator.of(context).pushNamed(SignInScreen.routeName),
            icon: _icon(),
          );
        }

        return PopupMenuButton<_AccountAction>(
          tooltip: 'Akun',
          offset: const Offset(0, 44),
          onSelected: (action) {
            switch (action) {
              case _AccountAction.account:
                // Route screen Akun milik Yonata ('/account').
                Navigator.of(context).pushNamed('/account');
              case _AccountAction.signOut:
                _signOut(context);
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem<_AccountAction>(
              enabled: false,
              child: Text(user.email ?? 'Akun saya'),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem<_AccountAction>(
              value: _AccountAction.account,
              child: Text('Akun Saya'),
            ),
            const PopupMenuItem<_AccountAction>(
              value: _AccountAction.signOut,
              child: Text('Sign Out'),
            ),
          ],
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: _icon(),
          ),
        );
      },
    );
  }
}
