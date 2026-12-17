import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_theme.dart';
import '../../services/supabase_service.dart';
import '../../widgets/app_navbar.dart';
import '../../widgets/auth_widgets.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  static const routeName = '/sign-in';

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _busy = true);
    try {
      await FasorService.signIn(
        nrpOrEmail: _identifierController.text,
        password: _passwordController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/landing');
    } on AuthException catch (e) {
      if (!mounted) return;
      if (e.code == 'email_not_confirmed') {
        _showMessage(
          'Email belum diverifikasi. Cek inbox/spam, atau kirim ulang.',
          action: SnackBarAction(label: 'Kirim ulang', onPressed: _resendVerification),
        );
      } else {
        _showMessage(e.message);
      }
    } catch (e) {
      if (mounted) _showMessage('Gagal masuk: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resendVerification() async {
    try {
      await FasorService.resendVerification(_identifierController.text);
      if (mounted) _showMessage('Email verifikasi dikirim ulang.');
    } on AuthException catch (e) {
      if (mounted) _showMessage(e.message);
    } catch (e) {
      if (mounted) _showMessage('Gagal mengirim ulang: $e');
    }
  }

  Future<void> _forgotPassword() async {
    if (_identifierController.text.trim().isEmpty) {
      _showMessage('Isi Email/NRP dulu, lalu klik Forgot Password.');
      return;
    }
    try {
      await FasorService.resetPassword(_identifierController.text);
      if (mounted) _showMessage('Link reset password dikirim ke email kamu.');
    } on AuthException catch (e) {
      if (mounted) _showMessage(e.message);
    } catch (e) {
      if (mounted) _showMessage('Gagal mengirim link reset: $e');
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
      appBar: const AppNavbar(showBrowseFacilities: false),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Align(
                // Di desain kartu sedikit di atas tengah layar.
                alignment: const Alignment(0, -0.3),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: AuthCard(
                    borderColor: const Color(0xFFE5E7EB),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Sign In',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Access your sports facility dashboard',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 28),
                          AuthTextField(
                            label: 'Email/NRP',
                            hint: 'Enter your email or NRP',
                            controller: _identifierController,
                            fieldHeight: 42,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.username],
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Email atau NRP wajib diisi' : null,
                          ),
                          const SizedBox(height: 16),
                          AuthTextField(
                            label: 'Password',
                            hint: '••••••••',
                            controller: _passwordController,
                            isPassword: true,
                            fieldHeight: 42,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.password],
                            onSubmitted: (_) => _submit(),
                            trailingLabel: InkWell(
                              onTap: _forgotPassword,
                              child: const Text(
                                'Forgot Password?',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            validator: (v) =>
                                (v == null || v.isEmpty) ? 'Password wajib diisi' : null,
                          ),
                          const SizedBox(height: 24),
                          PrimaryButton(
                            label: 'Sign In',
                            height: 36,
                            radius: 4,
                            isLoading: _busy,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: 24),
                          const OrDivider(),
                          const SizedBox(height: 24),
                          GoogleButton(
                            label: 'Sign In with Google',
                            height: 39,
                            radius: 4,
                            borderColor: AppColors.divider,
                            onPressed: () => _signInWithGoogle(),
                          ),
                          const SizedBox(height: 32),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                "Don't have an account? ",
                                style: TextStyle(fontSize: 14, color: AppColors.textBody),
                              ),
                              InkWell(
                                onTap: () => Navigator.of(context).pushReplacementNamed('/sign-up'),
                                child: const Text(
                                  'Sign Up',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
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
        ),
      ),
    );
  }
}
