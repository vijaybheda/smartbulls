import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:local_auth/local_auth.dart';
import 'package:smartbulls/features/auth/domain/entities/user_session.dart';
import 'package:smartbulls/features/auth/domain/repositories/auth_repository.dart';
import 'package:smartbulls/features/auth/presentation/cubit/auth_state.dart';
import 'package:smartbulls/features/auth/presentation/cubit/session_cubit.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required AuthRepository repository,
    required SessionCubit sessionCubit,
    LocalAuthentication? localAuth,
  }) : _repository = repository,
       _session = sessionCubit,
       _localAuth = localAuth ?? LocalAuthentication(),
       super(const AuthInitial());

  final AuthRepository _repository;
  final SessionCubit _session;
  final LocalAuthentication _localAuth;

  Future<void> checkSession() async {
    emit(const AuthLoading());
    final welcome = await _repository.hasSeenWelcome();
    final stored = await _repository.loadSession();
    if (stored == null) {
      _session.setStatus(AuthStatus.unauthenticated);
      emit(AuthUnauthenticated(hasSeenWelcome: welcome));
      return;
    }
    if (stored.isGuest) {
      _session.setStatus(AuthStatus.guest);
      emit(const AuthGuest());
      return;
    }
    final hasPin = await _repository.hasPin();
    if (hasPin) {
      _session.setStatus(AuthStatus.needsPin);
      emit(AuthNeedsPinUnlock(session: stored));
      return;
    }
    _session.setStatus(AuthStatus.authenticated);
    emit(AuthAuthenticated(session: stored));
  }

  Future<void> markWelcomeSeen() async {
    await _repository.markWelcomeSeen();
    final current = state;
    if (current is AuthUnauthenticated) {
      emit(AuthUnauthenticated(hasSeenWelcome: true));
    }
  }

  Future<void> sendOtp({
    required String phone,
    String? referralCode,
  }) async {
    emit(const AuthLoading());
    try {
      await _repository.sendOtp(phone);
      emit(AuthOtpSent(phone: phone, referralCode: referralCode));
    } on Object {
      emit(const AuthFailure('Could not send OTP'));
    }
  }

  Future<void> verifyOtp({
    required String phone,
    required String otp,
    String? referralCode,
  }) async {
    emit(const AuthLoading());
    try {
      final session = await _repository.verifyOtp(
        phone: phone,
        otp: otp,
        referralCode: referralCode,
      );
      await _repository.saveSession(session);
      if (session.isProfileComplete) {
        final hasPin = await _repository.hasPin();
        if (hasPin) {
          _session.setStatus(AuthStatus.needsPin);
          emit(AuthNeedsPinUnlock(session: session));
        } else {
          _session.setStatus(AuthStatus.authenticated);
          emit(AuthAuthenticated(session: session));
        }
      } else {
        _session.setStatus(AuthStatus.unauthenticated);
        emit(AuthNeedsProfile(session: session));
      }
    } on Object {
      emit(const AuthFailure('Invalid OTP'));
    }
  }

  Future<void> completeProfile({
    required String name,
    required String email,
    required String pin,
    required String confirmPin,
  }) async {
    if (pin.length != 4 || pin != confirmPin) {
      emit(const AuthFailure('PINs do not match'));
      return;
    }
    emit(const AuthLoading());
    try {
      final stored = await _repository.loadSession();
      if (stored == null) {
        emit(const AuthFailure('Session expired'));
        return;
      }
      final updated = stored.copyWith(
        name: name.trim(),
        email: email.trim(),
      );
      await _repository.saveSession(updated);
      await _repository.savePin(pin);
      if (stored.referralCode != null && stored.referralCode!.isNotEmpty) {
        // Referral credit handled at app level when portfolio is wired.
      }
      _session.setStatus(AuthStatus.authenticated);
      emit(AuthAuthenticated(session: updated));
    } on Object {
      emit(const AuthFailure('Could not save profile'));
    }
  }

  Future<void> unlockWithPin(String pin) async {
    emit(const AuthLoading());
    final ok = await _repository.verifyPin(pin);
    if (!ok) {
      emit(const AuthFailure('Incorrect PIN'));
      final session = await _repository.loadSession();
      if (session != null) {
        emit(AuthNeedsPinUnlock(session: session));
      }
      return;
    }
    final session = await _repository.loadSession();
    if (session == null) {
      _session.setStatus(AuthStatus.unauthenticated);
      emit(const AuthUnauthenticated(hasSeenWelcome: true));
      return;
    }
    _session.setStatus(AuthStatus.authenticated);
    emit(AuthAuthenticated(session: session));
  }

  Future<bool> unlockBiometric() async {
    final session = await _repository.loadSession();
    if (session == null || !session.biometricEnabled) return false;
    try {
      final can = await _localAuth.canCheckBiometrics;
      if (!can) return false;
      final ok = await _localAuth.authenticate(
        localizedReason: 'Unlock SmartBulls',
        options: const AuthenticationOptions(biometricOnly: true),
      );
      if (!ok) return false;
      _session.setStatus(AuthStatus.authenticated);
      emit(AuthAuthenticated(session: session));
      return true;
    } on Object {
      return false;
    }
  }

  Future<void> exploreGuest() async {
    await _repository.markWelcomeSeen();
    final guest = UserSession.guest();
    await _repository.saveSession(guest);
    _session.setStatus(AuthStatus.guest);
    emit(const AuthGuest());
  }

  Future<void> logout() async {
    await _repository.clearSession();
    await _repository.clearPin();
    final welcome = await _repository.hasSeenWelcome();
    _session.setStatus(AuthStatus.unauthenticated);
    emit(AuthUnauthenticated(hasSeenWelcome: welcome));
  }
}
