import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists JWT tokens in the device secure storage.
class AuthStorage {
  static const _keyAccess = 'bookmeal:access_token';
  static const _keyRefresh = 'bookmeal:refresh_token';

  final FlutterSecureStorage _store;

  const AuthStorage(this._store);

  Future<String?> getAccessToken() => _store.read(key: _keyAccess);
  Future<String?> getRefreshToken() => _store.read(key: _keyRefresh);

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _store.write(key: _keyAccess, value: accessToken),
      _store.write(key: _keyRefresh, value: refreshToken),
    ]);
  }

  Future<void> clearTokens() async {
    await Future.wait([
      _store.delete(key: _keyAccess),
      _store.delete(key: _keyRefresh),
    ]);
  }

  Future<bool> hasTokens() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
