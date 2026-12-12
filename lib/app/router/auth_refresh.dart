import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:smartbulls/features/auth/presentation/cubit/session_cubit.dart';

/// Bridges [SessionCubit] to [GoRouter.refreshListenable].
class AuthRefresh extends ChangeNotifier {
  AuthRefresh(SessionCubit sessionCubit) {
    _subscription = sessionCubit.stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<SessionState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
