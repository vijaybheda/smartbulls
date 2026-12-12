import 'package:smartbulls/features/auth/domain/entities/user_session.dart';

abstract interface class AuthRepository {
  Future<bool> hasSeenWelcome();

  Future<void> markWelcomeSeen();

  Future<UserSession?> loadSession();

  Future<void> saveSession(UserSession session);

  Future<void> clearSession();

  Future<bool> hasPin();

  Future<void> savePin(String pin);

  Future<bool> verifyPin(String pin);

  Future<void> clearPin();

  Future<void> sendOtp(String phone);

  Future<UserSession> verifyOtp({
    required String phone,
    required String otp,
    String? referralCode,
  });

  Future<void> setBiometricEnabled({required bool enabled});
}
