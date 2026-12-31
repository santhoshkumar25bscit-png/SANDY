import 'package:shared_preferences/shared_preferences.dart';

class AuthResult {
  const AuthResult({required this.success, this.errorMessage});

  final bool success;
  final String? errorMessage;
}

class AuthService {
  static const _keySignedIn = 'freshaid_signed_in';
  static const _keyUserName = 'freshaid_user_name';
  static const _keyUserEmail = 'freshaid_user_email';
  static const _keyUserPassword = 'freshaid_user_password';

  Future<bool> isSignedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keySignedIn) ?? false;
  }

  Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName);
  }

  Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserEmail);
  }

  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim().toLowerCase();
    if (trimmedName.isEmpty || trimmedEmail.isEmpty || password.length < 6) {
      return const AuthResult(
        success: false,
        errorMessage: 'Please enter a valid name, email, and 6+ character password.',
      );
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserName, trimmedName);
    await prefs.setString(_keyUserEmail, trimmedEmail);
    await prefs.setString(_keyUserPassword, password);
    await prefs.setBool(_keySignedIn, true);
    return const AuthResult(success: true);
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim().toLowerCase();
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString(_keyUserEmail);
    final savedPassword = prefs.getString(_keyUserPassword);

    if (savedEmail == null || savedPassword == null) {
      return const AuthResult(
        success: false,
        errorMessage: 'No account found on this device. Please create an account first.',
      );
    }

    if (trimmedEmail != savedEmail || password != savedPassword) {
      return const AuthResult(
        success: false,
        errorMessage: 'Invalid email or password. Please try again.',
      );
    }

    await prefs.setBool(_keySignedIn, true);
    return const AuthResult(success: true);
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySignedIn, false);
  }
}
