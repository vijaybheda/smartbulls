import 'dart:async';
import 'dart:convert';

import 'package:smartbulls/features/auth/domain/entities/user_session.dart';

/// Simulated auth API. Replace with real HTTP when backend is ready.
class AuthRemoteDatasource {
  const AuthRemoteDatasource();

  Future<void> sendOtp(String phone) async {
    await Future<void>.delayed(const Duration(seconds: 2));
    // TODO(api-integration): POST /auth/otp { phone }
    jsonDecode('{"ok":true}');
  }

  Future<UserSession> verifyOtp({
    required String phone,
    required String otp,
    String? referralCode,
  }) async {
    await Future<void>.delayed(const Duration(seconds: 2));
    // TODO(api-integration): POST /auth/verify { phone, otp, referralCode }
    final payload = <String, dynamic>{
      'phone': phone,
      'referralCode': referralCode,
      'isGuest': false,
      'biometricEnabled': false,
    };
    // TODO(api-integration): map response body from verify endpoint
    jsonDecode(jsonEncode(payload));
    return UserSession.fromJson(payload);
  }
}
