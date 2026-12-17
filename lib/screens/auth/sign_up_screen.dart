import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_theme.dart';
import '../../services/supabase_service.dart';
import '../../widgets/app_navbar.dart';
import '../../widgets/auth_widgets.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  static const routeName = '/sign-up';

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _nameController.dispose();
    _identifierController.dispose();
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
      final res = await FasorService.signUp(
        fullName: _nameController.text.trim(),
        nrpOrEmail: _identifierController.text,
        password: _passwordController.text,
      );
      if (!mounted) return;

      // Kalau email sudah terdaftar, Supabase tidak melempar error: user
      // dikembalikan dengan daftar identities kosong.
      if (res.user?.identities?.isEmpty ?? false) {
        _showMessage('NRP/Email ini sudah terdaftar. Silakan Sign In.');
        return;
      }

      if (res.session != null) {
        // "Confirm email" mati di Supabase: user langsung login.
        Navigator.of(context).pushReplacementNamed('/landing');
      } else {
        // "Confirm email" nyala: user harus verifikasi lewat email dulu.
        _showMessage('Akun dibuat. Cek email untuk verifikasi, lalu Sign In.');
        Navigator.of(context).pushReplacementNamed('/sign-in');
      }
    } on AuthException catch (e) {
      if (mounted) _showMessage(e.message);
    } catch (e) {
      if (mounted) _showMessage('Gagal mendaftar: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    try {
      await FasorService.signInWithGoogle();
    } on AuthException catch (e) {
      if (mounted) _showMessage(e.message);
    } catch (e) {
      if (mounted) _showMessage('Gagal masuk dengan Google: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppNavbar(
        showOrderHistory: true,
        showSignInButton: true,
        onSignIn: () => Navigator.of(context).pushReplacementNamed('/sign-in'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 44, 16, 32),
              child: AuthCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Sign Up',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Create your account to start booking facilities.',
                        style: TextStyle(fontSize: 16, color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 32),
                      AuthTextField(
                        label: 'Full Name',
                        hint: 'John Doe',
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Nama lengkap wajib diisi' : null,
                      ),
                      const SizedBox(height: 20),
                      AuthTextField(
                        label: 'NRP/Email',
                        hint: 'nrp@its.ac.id',
                        controller: _identifierController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.username],
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'NRP atau email wajib diisi' : null,
                      ),
                      const SizedBox(height: 20),
                      AuthTextField(
                        label: 'Password',
                        hint: '••••••••',
                        controller: _passwordController,
                        isPassword: true,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.newPassword],
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Password wajib diisi';
                          if (v.length < 8) return 'Password minimal 8 karakter';
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      AuthTextField(
                        label: 'Confirm Password',
                        hint: '••••••••',
                        controller: _confirmController,
                        isPassword: true,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Konfirmasi password wajib diisi';
                          if (v != _passwordController.text) return 'Password tidak sama';
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      PrimaryButton(label: 'Sign Up', isLoading: _busy, onPressed: _submit),
                      const SizedBox(height: 32),
                      const OrDivider(),
                      const SizedBox(height: 32),
                      GoogleButton(
                        label: 'Sign Up with Google',
                        onPressed: _signInWithGoogle,
                      ),
                      const SizedBox(height: 32),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            'Already have an account? ',
                            style: TextStyle(fontSize: 16, color: AppColors.textBody),
                          ),
                          InkWell(
                            onTap: () => Navigator.of(context).pushReplacementNamed('/sign-in'),
                            child: const Text(
                              'Sign In',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
