import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smartbulls/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:smartbulls/features/auth/domain/entities/user_session.dart';
import 'package:smartbulls/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required SharedPreferences prefs,
    required AuthRemoteDatasource remote,
    FlutterSecureStorage? secureStorage,
  }) : _prefs = prefs,
       _remote = remote,
       _secure =
           secureStorage ??
           const FlutterSecureStorage(
             aOptions: AndroidOptions(encryptedSharedPreferences: true),
           );

  static const _welcomeKey = 'welcome_seen';
  static const _sessionKey = 'auth_session';
  static const _pinKey = 'auth_pin';

  final SharedPreferences _prefs;
  final AuthRemoteDatasource _remote;
  final FlutterSecureStorage _secure;

  @override
  Future<bool> hasSeenWelcome() async => _prefs.getBool(_welcomeKey) ?? false;

  @override
  Future<void> markWelcomeSeen() async {
    await _prefs.setBool(_welcomeKey, true);
  }

  @override
  Future<UserSession?> loadSession() async {
    final raw = _prefs.getString(_sessionKey);
    if (raw == null) return null;
    try {
      return UserSession.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } on Object {
      return null;
    }
  }

  @override
  Future<void> saveSession(UserSession session) async {
    await _prefs.setString(_sessionKey, jsonEncode(session.toJson()));
  }

  @override
  Future<void> clearSession() async {
    await _prefs.remove(_sessionKey);
  }

  @override
  Future<bool> hasPin() async {
    final pin = await _secure.read(key: _pinKey);
    return pin != null && pin.length == 4;
  }

  @override
  Future<void> savePin(String pin) async {
    await _secure.write(key: _pinKey, value: pin);
  }

  @override
  Future<bool> verifyPin(String pin) async {
    final stored = await _secure.read(key: _pinKey);
    return stored == pin;
  }

  @override
  Future<void> clearPin() async {
    await _secure.delete(key: _pinKey);
  }

  @override
  Future<void> sendOtp(String phone) => _remote.sendOtp(phone);

  @override
  Future<UserSession> verifyOtp({
    required String phone,
    required String otp,
    String? referralCode,
  }) async {
    final session = await _remote.verifyOtp(
      phone: phone,
      otp: otp,
      referralCode: referralCode,
    );
    final existing = await loadSession();
    if (existing != null &&
        existing.phone == phone &&
        existing.name != null &&
        existing.name!.isNotEmpty) {
      return existing;
    }
    return session;
  }

  @override
  Future<void> setBiometricEnabled({required bool enabled}) async {
    final session = await loadSession();
    if (session == null) return;
    await saveSession(session.copyWith(biometricEnabled: enabled));
  }
}
