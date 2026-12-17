import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_theme.dart';
import '../../widgets/app_navbar.dart';
import '../../widgets/auth_widgets.dart';
import 'sign_in_screen.dart';

/// Screen untuk mengisi password baru.
///
/// Dibuka dari link "reset password" di email (Supabase membuat sesi
/// sementara saat link diklik), lalu pengguna mengisi password baru di sini.
/// Kalau tidak ada sesi (link kedaluwarsa / dibuka langsung), pengguna
/// diminta meminta link baru dari halaman Sign In.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  static const routeName = '/reset-password';

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _busy = true);
    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: _passwordController.text),
      );
      if (!mounted) return;
      _showMessage('Password berhasil diganti.');
      Navigator.of(context).pushReplacementNamed('/landing');
    } on AuthException catch (e) {
      if (!mounted) return;
      if (e.code == 'same_password') {
        _showMessage('Password baru tidak boleh sama dengan password lama.');
      } else {
        _showMessage(e.message);
      }
    } catch (e) {
      if (mounted) _showMessage('Gagal mengganti password: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasSession = Supabase.instance.client.auth.currentSession != null;

    return Scaffold(
      appBar: const AppNavbar(showBrowseFacilities: false),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Align(
                alignment: const Alignment(0, -0.3),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: AuthCard(
                    borderColor: const Color(0xFFE5E7EB),
                    child: hasSession ? _buildForm() : _buildExpired(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Password Baru',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Masukkan password baru untuk akun kamu',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: AppColors.textMuted),
          ),
          const SizedBox(height: 28),
          AuthTextField(
            label: 'Password baru',
            hint: '••••••••',
            controller: _passwordController,
            isPassword: true,
            fieldHeight: 42,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            validator: (v) {
              if (v == null || v.isEmpty) return 'Password wajib diisi';
              if (v.length < 6) return 'Password minimal 6 karakter';
              return null;
            },
          ),
          const SizedBox(height: 16),
          AuthTextField(
            label: 'Ulangi password baru',
            hint: '••••••••',
            controller: _confirmController,
            isPassword: true,
            fieldHeight: 42,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Ulangi password baru';
              if (v != _passwordController.text) return 'Password tidak sama';
              return null;
            },
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Simpan Password',
            height: 36,
            radius: 4,
            isLoading: _busy,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }

  Widget _buildExpired() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Link tidak valid',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Link reset password sudah kedaluwarsa atau tidak valid. '
          'Minta link baru lewat "Forgot Password?" di halaman Sign In.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: AppColors.textMuted),
        ),
        const SizedBox(height: 28),
        PrimaryButton(
          label: 'Ke halaman Sign In',
          height: 36,
          radius: 4,
          onPressed: () => Navigator.of(context)
              .pushReplacementNamed(SignInScreen.routeName),
        ),
      ],
    );
  }
}
