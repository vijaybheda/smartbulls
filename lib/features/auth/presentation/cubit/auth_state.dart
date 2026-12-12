import 'package:equatable/equatable.dart';
import 'package:smartbulls/features/auth/domain/entities/user_session.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated({this.hasSeenWelcome = false});

  final bool hasSeenWelcome;

  @override
  List<Object?> get props => [hasSeenWelcome];
}

final class AuthOtpSent extends AuthState {
  const AuthOtpSent({required this.phone, this.referralCode});

  final String phone;
  final String? referralCode;

  @override
  List<Object?> get props => [phone, referralCode];
}

final class AuthNeedsProfile extends AuthState {
  const AuthNeedsProfile({required this.session});

  final UserSession session;

  @override
  List<Object?> get props => [session];
}

final class AuthNeedsPinUnlock extends AuthState {
  const AuthNeedsPinUnlock({required this.session});

  final UserSession session;

  @override
  List<Object?> get props => [session];
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({required this.session});

  final UserSession session;

  @override
  List<Object?> get props => [session];
}

final class AuthGuest extends AuthState {
  const AuthGuest();
}

final class AuthFailure extends AuthState {
  const AuthFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
