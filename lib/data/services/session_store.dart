import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SessionStore {
  static const _tokenKey = 'auth_token';
  final FlutterSecureStorage _secure = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  Future<String?> readToken() async {
    try {
      final t = await _secure.read(key: _tokenKey);
      if (t != null && t.isNotEmpty) return t;
    } catch (_) {}
    return null;
  }

  Future<void> saveToken(String token) async {
    try { await _secure.write(key: _tokenKey, value: token); } catch (_) {}
  }

  Future<void> clear() async {
    try { await _secure.delete(key: _tokenKey); } catch (_) {}
  }
}
