import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;

import 'supabase_service.dart';

class AppUser {
  const AppUser({
    required this.name,
    required this.nrp,
    required this.email,
  });

  final String name;
  final String nrp;
  final String email;
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Penghubung layar Akun ke Supabase lewat [FasorService].
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  /// Data akun user yang sedang login (dari tabel `profiles`).
  /// Mengembalikan null kalau belum login.
  Future<AppUser?> loadCurrentUser() async {
    final user = FasorService.currentUser;
    if (user == null) return null;

    final profile = await FasorService.getMyProfile();
    return AppUser(
      name: (profile['full_name'] as String?) ?? '-',
      nrp: (profile['nrp'] as String?) ?? '-',
      email: (profile['email'] as String?) ?? user.email ?? '-',
    );
  }

  /// Hapus akun permanen:
  Future<void> deleteAccount({required String password}) async {
    final email = FasorService.currentUser?.email;
    if (email == null) {
      throw const AuthException('Sesi berakhir. Silakan masuk lagi.');
    }

    try {
      await FasorService.signIn(nrpOrEmail: email, password: password);
    } on AuthApiException catch (e) {
      throw AuthException(
        e.statusCode == '400' ? 'Password salah. Coba lagi.' : e.message,
      );
    } catch (_) {
      throw const AuthException('Tidak dapat terhubung ke server. Coba lagi.');
    }

    try {
      await FasorService.deleteMyAccount();
    } on PostgrestException catch (e) {
      throw AuthException('Gagal menghapus akun: ${e.message}');
    } catch (_) {
      throw const AuthException('Tidak dapat terhubung ke server. Coba lagi.');
    }
  }
}