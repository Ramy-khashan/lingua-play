import 'package:supabase_flutter/supabase_flutter.dart';

/// Sign-in state from Supabase Auth.
class AuthRepository {
  AuthRepository(this._client);
  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  bool get hasSession => _auth.currentSession != null;
  String? get userId => _auth.currentUser?.id;
  String get email => _auth.currentUser?.email ?? '';
  Stream<AuthState> get changes => _auth.onAuthStateChange;

  Future<void> signIn(String email, String password) =>
      _auth.signInWithPassword(email: email, password: password);

  /// True when the account still needs its email confirmed.
  Future<bool> signUp(String email, String password, String name) async {
    final res = await _auth
        .signUp(email: email, password: password, data: {'display_name': name});
    return res.session == null;
  }

  Future<void> signOut() => _auth.signOut();
}
