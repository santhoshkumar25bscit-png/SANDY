import 'package:shared_preferences/shared_preferences.dart';

class AuthResult {
  const AuthResult({required this.success, this.errorMessage});

  final bool success;
  final String? errorMessage;
}

class UserProfile {
  const UserProfile({
    this.name,
    this.email,
    this.phone,
    this.bloodGroup,
    this.emergencyContact,
  });

  final String? name;
  final String? email;
  final String? phone;
  final String? bloodGroup;
  final String? emergencyContact;
}

class AuthService {
  static const _keySignedIn = 'freshaid_signed_in';
  static const _keyUserName = 'freshaid_user_name';
  static const _keyUserEmail = 'freshaid_user_email';
  static const _keyUserPassword = 'freshaid_user_password';
  static const _keyUserPhone = 'freshaid_user_phone';
  static const _keyBloodGroup = 'freshaid_blood_group';
  static const _keyEmergencyContact = 'freshaid_emergency_contact';
  static const _keyRememberMe = 'freshaid_remember_me';

  Future<bool> getRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyRememberMe) ?? true;
  }

  Future<void> setRememberMe(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyRememberMe, value);
  }

  Future<AuthResult> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final trimmedEmail = email.trim().toLowerCase();
    if (newPassword.length < 6) {
      return const AuthResult(
        success: false,
        errorMessage: 'New password must be at least 6 characters.',
      );
    }
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString(_keyUserEmail);
    if (savedEmail == null || savedEmail != trimmedEmail) {
      return const AuthResult(
        success: false,
        errorMessage: 'No registered account matches that email address.',
      );
    }
    await prefs.setString(_keyUserPassword, newPassword);
    return const AuthResult(success: true);
  }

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
    String? phone,
    String? bloodGroup,
    String? emergencyContact,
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
    if (phone != null && phone.trim().isNotEmpty) {
      await prefs.setString(_keyUserPhone, phone.trim());
    }
    if (bloodGroup != null && bloodGroup.trim().isNotEmpty) {
      await prefs.setString(_keyBloodGroup, bloodGroup.trim());
    }
    if (emergencyContact != null && emergencyContact.trim().isNotEmpty) {
      await prefs.setString(_keyEmergencyContact, emergencyContact.trim());
    }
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

  Future<UserProfile> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return UserProfile(
      name: prefs.getString(_keyUserName),
      email: prefs.getString(_keyUserEmail),
      phone: prefs.getString(_keyUserPhone),
      bloodGroup: prefs.getString(_keyBloodGroup),
      emergencyContact: prefs.getString(_keyEmergencyContact),
    );
  }

  Future<void> updateUserProfile({
    required String name,
    String? phone,
    String? bloodGroup,
    String? emergencyContact,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (name.trim().isNotEmpty) {
      await prefs.setString(_keyUserName, name.trim());
    }
    if (phone != null) {
      await prefs.setString(_keyUserPhone, phone.trim());
    }
    if (bloodGroup != null && bloodGroup.trim().isNotEmpty) {
      await prefs.setString(_keyBloodGroup, bloodGroup.trim());
    }
    if (emergencyContact != null) {
      await prefs.setString(_keyEmergencyContact, emergencyContact.trim());
    }
  }
}
