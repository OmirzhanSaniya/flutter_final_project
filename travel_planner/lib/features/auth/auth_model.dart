import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';
import 'login_exception.dart';

// Level 3: a fake login with a real secure store.
class AuthModel extends ChangeNotifier {
  AuthModel(this._store, [this._token]);

  final SecureStore _store;
  String? _token; // read in main() before runApp

  bool get signedIn => _token != null;

  /// F3: true after a 401 sent the user back; the login screen says why.
  bool expired = false;

  /// Only for the debug "Copy token" button. Never print it.
  String? get token => _token;

  // The fake: any password of 8+ characters, after one second.
  Future<void> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    if (password.length < 8) {
      throw const LoginException('Password must be at least 8 characters');
    }
    // The fake "server" refuses one well-known bad password, so the
    // error path can be shown at the defence.
    if (password == 'password') {
      throw const LoginException('Invalid email or password');
    }
    final token = 'tok_${email.hashCode}';
    await _store.saveToken(token);
    _token = token;
    expired = false;
    notifyListeners();
  }

  Future<void> logout() async {
    await _store.clear();
    _token = null;
    notifyListeners();
  }

  /// F3: the server answered 401 — the token is no good any more.
  /// Same as logout, plus a reason for the login screen.
  Future<void> sessionExpired() async {
    if (!signedIn) return; // three 401s at once -> one sign-out
    expired = true;
    await logout();
  }
}
