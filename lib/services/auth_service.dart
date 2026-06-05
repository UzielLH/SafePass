import 'dart:async';
import '../core/config/env.dart';
import '../models/user.dart';
import '../models/user_role.dart';
import 'api_client.dart';
import 'api_exception.dart';
import 'mock_data.dart';
import 'token_storage.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  Future<AppUser> login({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 600));
      if (email.trim().isEmpty || password.isEmpty) {
        throw const ApiException('Credenciales inválidas', statusCode: 401);
      }
      // Demo accept any credentials in mock mode.
      await TokenStorage.instance.saveTokens(accessToken: 'mock-token-${role.apiValue}');
      return role == UserRole.parent ? MockData.parentUser : MockData.teacherUser;
    }
    final body = {'email': email.trim(), 'password': password, 'role': role.apiValue};
    return ApiClient.instance.post(
      '/auth/login',
      body: body,
      parser: (data) {
        if (data is! Map) throw const ApiException('Respuesta inválida del servidor');
        final access = data['accessToken'] as String?;
        if (access == null) throw const ApiException('Token no recibido');
        TokenStorage.instance.saveTokens(
          accessToken: access,
          refreshToken: data['refreshToken'] as String?,
        );
        return AppUser.fromJson(data['user'] as Map<String, dynamic>);
      },
    );
  }

  Future<AppUser> registerParent({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    String? photoUrl,
  }) async {
    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 700));
      await TokenStorage.instance.saveTokens(accessToken: 'mock-token-parent');
      return AppUser(
        id: 'u-${DateTime.now().millisecondsSinceEpoch}',
        fullName: fullName,
        email: email,
        phone: phone,
        photoUrl: photoUrl,
        role: UserRole.parent,
      );
    }
    return ApiClient.instance.post(
      '/auth/register',
      body: {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'password': password,
        if (photoUrl != null) 'photoUrl': photoUrl,
        'role': UserRole.parent.apiValue,
      },
      parser: (data) {
        if (data is! Map) throw const ApiException('Respuesta inválida del servidor');
        final access = data['accessToken'] as String?;
        if (access != null) {
          TokenStorage.instance.saveTokens(
            accessToken: access,
            refreshToken: data['refreshToken'] as String?,
          );
        }
        return AppUser.fromJson(data['user'] as Map<String, dynamic>);
      },
    );
  }

  Future<void> logout() async {
    if (!Env.useMockData) {
      try {
        await ApiClient.instance.post('/auth/logout', parser: (_) => null);
      } catch (_) {/* ignore network errors during logout */}
    }
    await TokenStorage.instance.clear();
  }

  Future<void> requestPasswordReset(String email) async {
    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 500));
      return;
    }
    await ApiClient.instance.post('/auth/forgot', body: {'email': email}, parser: (_) => null);
  }
}
