import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AuthGuard {
  static String? redirect(GoRouterState state, AsyncValue<dynamic> authState) {
    final location = state.matchedLocation;
    final isAuthPage = location == '/login' || location == '/signup';
    final isSplash = location == '/splash';

    if (authState.isLoading) {
      return isSplash ? null : '/splash';
    }

    final isAuthenticated = authState.valueOrNull != null;

    if (!isAuthenticated) {
      return isAuthPage ? null : '/login';
    }

    if (isAuthPage || isSplash || location == '/') {
      return '/app/accounts';
    }

    return null;
  }
}
