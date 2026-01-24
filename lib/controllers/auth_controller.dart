import 'package:firebase_auth/firebase_auth.dart';
import 'package:walkquest1/services/auth_service.dart';

class AuthController {
  final AuthService _authService = AuthService();

  Stream<User?> get authStateChanges =>
      FirebaseAuth.instance.authStateChanges();

  Future<User?> login(String email, String password) async {
    return await _authService.loginWithEmail(email, password);
  }

  Future<User?> register(String email, String password) async {
    return await _authService.registerWithEmail(email, password);
  }

  Future<void> logout() async {
    return await FirebaseAuth.instance.signOut();
  }
}
