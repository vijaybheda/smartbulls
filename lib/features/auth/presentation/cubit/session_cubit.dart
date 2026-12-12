import 'package:flutter_bloc/flutter_bloc.dart';

enum AuthStatus {
  unknown,
  unauthenticated,
  guest,
  needsPin,
  authenticated,
}

class SessionState {
  const SessionState({required this.status});

  const SessionState.unknown() : status = AuthStatus.unknown;

  final AuthStatus status;
}

/// Lightweight session flag for [GoRouter] redirects.
class SessionCubit extends Cubit<SessionState> {
  SessionCubit() : super(const SessionState.unknown());

  void setStatus(AuthStatus status) {
    if (state.status == status) return;
    emit(SessionState(status: status));
  }
}
