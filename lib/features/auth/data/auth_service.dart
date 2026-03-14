import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/api/token_storage.dart';
import '../../../core/config/app_config.dart';
import '../../../core/utils/fallback_store.dart';
import '../../../shared/models/app_user.dart';

class AuthService {
  AuthService({
    required ApiClient apiClient,
    required TokenStorage tokenStorage,
  }) : _apiClient = apiClient,
       _tokenStorage = tokenStorage;

  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  Future<AppUser?> getCurrentUser() async {
    final token = await _tokenStorage.readAccessToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      final response = await _apiClient.get('/auth/me') as Map<String, dynamic>;
      return AppUser.fromJson(response);
    } on ApiException catch (error) {
      if (AppConfig.enableOfflineFallback && error.isNetworkError) {
        return FallbackStore.instance.user;
      }
      await _tokenStorage.clear();
      return null;
    }
  }

  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final response =
          await _apiClient.post(
                '/auth/login',
                data: {'email': email, 'password': password},
              )
              as Map<String, dynamic>;
      await _persistTokens(response);
      return AppUser.fromJson(response['user'] as Map<String, dynamic>);
    } on ApiException catch (error) {
      if (AppConfig.enableOfflineFallback && error.isNetworkError) {
        await _tokenStorage.saveTokens(
          accessToken: 'offline-access',
          refreshToken: 'offline-refresh',
        );
        return FallbackStore.instance.login(email);
      }
      rethrow;
    }
  }

  Future<AppUser> signup({
    required String email,
    required String password,
  }) async {
    try {
      final response =
          await _apiClient.post(
                '/auth/signup',
                data: {'email': email, 'password': password},
              )
              as Map<String, dynamic>;
      await _persistTokens(response);
      return AppUser.fromJson(response['user'] as Map<String, dynamic>);
    } on ApiException catch (error) {
      if (AppConfig.enableOfflineFallback && error.isNetworkError) {
        await _tokenStorage.saveTokens(
          accessToken: 'offline-access',
          refreshToken: 'offline-refresh',
        );
        return FallbackStore.instance.login(email);
      }
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      await _apiClient.post('/auth/logout');
    } catch (_) {
      // Clearing local tokens is enough for the fallback mode.
    }
    await _tokenStorage.clear();
  }

  Future<void> _persistTokens(Map<String, dynamic> response) async {
    await _tokenStorage.saveTokens(
      accessToken: response['access_token'].toString(),
      refreshToken: response['refresh_token'].toString(),
    );
  }
}

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(
    apiClient: ref.watch(apiClientProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  ),
);
