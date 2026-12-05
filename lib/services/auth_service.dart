import 'package:supabase_flutter/supabase_flutter.dart';

import 'connectivity_service.dart';
import 'supabase_client.dart';

/// Layanan autentikasi (email + password)
class AuthService {
  Session? get currentSession => supabase.auth.currentSession;
  User? get currentUser => supabase.auth.currentUser;
  Stream<AuthState> get authStateChanges => supabase.auth.onAuthStateChange;

  Future<void> signIn({required String email, required String password}) {
    return ConnectivityService.guard<void>(() async {
      await supabase.auth.signInWithPassword(email: email, password: password);
    });
  }

  /// Mengembalikan `true` jika langsung login (sesi aktif),
  /// `false` jika perlu verifikasi email dulu.
  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
  }) {
    return ConnectivityService.guard<bool>(() async {
      final res = await supabase.auth.signUp(
        email: email,
        password: password,
        data: {'nama_lengkap': fullName, 'full_name': fullName},
      );
      return res.session != null;
    });
  }

  Future<void> signOut() {
    return ConnectivityService.guard<void>(() => supabase.auth.signOut());
  }
}
