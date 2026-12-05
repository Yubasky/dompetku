import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/utils/error_mapper.dart';
import '../services/auth_service.dart';

enum SignUpOutcome { signedIn, needsVerification, failed }

/// State autentikasi. Dipakai juga sebagai `refreshListenable` go_router.
class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthService? service}) : _service = service ?? AuthService() {
    _subscription = _service.authStateChanges.listen(
      (state) {
        if (state.event == AuthChangeEvent.passwordRecovery) {
          _isPasswordRecovery = true;
        }
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  final AuthService _service;
  StreamSubscription<AuthState>? _subscription;

  bool _loading = false;
  bool _isPasswordRecovery = false;
  String? _error;

  bool get isLoggedIn => _service.currentSession != null;
  bool get isPasswordRecovery => _isPasswordRecovery;
  bool get isLoading => _loading;
  String? get error => _error;
  String? get email => _service.currentUser?.email;
  String get metadataName {
    final meta = _service.currentUser?.userMetadata;
    return (meta?['nama_lengkap'] ?? meta?['full_name'] ?? '').toString();
  }

  Future<bool> signIn(String email, String password) async {
    _start();
    try {
      await _service.signIn(email: email.trim(), password: password);
      _isPasswordRecovery = false;
      _finish();
      return true;
    } catch (e) {
      _finish(mapException(e).message);
      return false;
    }
  }

  Future<SignUpOutcome> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _start();
    try {
      final signedIn = await _service.signUp(
        fullName: fullName.trim(),
        email: email.trim(),
        password: password,
      );
      _finish();
      return signedIn ? SignUpOutcome.signedIn : SignUpOutcome.needsVerification;
    } catch (e) {
      _finish(mapException(e).message);
      return SignUpOutcome.failed;
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    _start();
    try {
      await _service.resetPasswordForEmail(email.trim());
      _finish();
      return true;
    } catch (e) {
      _finish(mapException(e).message);
      return false;
    }
  }

  Future<bool> updatePassword(String newPassword) async {
    _start();
    try {
      await _service.updatePassword(newPassword);
      _isPasswordRecovery = false;
      _finish();
      return true;
    } catch (e) {
      _finish(mapException(e).message);
      return false;
    }
  }

  Future<bool> signOut() async {
    _start();
    try {
      await _service.signOut();
      _isPasswordRecovery = false;
      _finish();
      return true;
    } catch (e) {
      _finish(mapException(e).message);
      return false;
    }
  }

  void _start() {
    _loading = true;
    _error = null;
    notifyListeners();
  }

  void _finish([String? error]) {
    _loading = false;
    _error = error;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
