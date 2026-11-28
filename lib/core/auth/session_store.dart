import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'auth_user.dart';
import 'session.dart';

/// Persists sessions in the platform keystore (Keychain / EncryptedSharedPrefs).
/// Tokens never go to SharedPreferences.
///
/// Supports several saved accounts for account switching; one is active.
abstract class SessionStore {
  Future<List<Session>> loadAll();
  Future<String?> activeUserId();
  Future<void> save(Session session, {bool makeActive = true});
  Future<void> setActive(String userId);
  Future<void> remove(String userId);
}

class SecureSessionStore implements SessionStore {
  SecureSessionStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  static const _accountsKey = 'jp_accounts';
  static const _activeKey = 'jp_active_user';

  final FlutterSecureStorage _storage;

  @override
  Future<List<Session>> loadAll() async {
    final raw = await _storage.read(key: _accountsKey);
    if (raw == null) return [];
    try {
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      return [
        for (final m in list)
          Session(
            accessToken: m['token'] as String,
            user: AuthUser.fromJson(m['user'] as Map<String, dynamic>),
          ),
      ];
    } catch (_) {
      // Corrupt data: treat as signed out rather than crash on launch.
      await _storage.delete(key: _accountsKey);
      return [];
    }
  }

  Future<void> _writeAll(List<Session> sessions) => _storage.write(
        key: _accountsKey,
        value: jsonEncode([
          for (final s in sessions)
            {'token': s.accessToken, 'user': s.user.toJson()},
        ]),
      );

  @override
  Future<String?> activeUserId() => _storage.read(key: _activeKey);

  @override
  Future<void> save(Session session, {bool makeActive = true}) async {
    final all = await loadAll();
    all.removeWhere((s) => s.user.id == session.user.id);
    all.add(session);
    await _writeAll(all);
    if (makeActive) await setActive(session.user.id);
  }

  @override
  Future<void> setActive(String userId) =>
      _storage.write(key: _activeKey, value: userId);

  @override
  Future<void> remove(String userId) async {
    final all = await loadAll();
    all.removeWhere((s) => s.user.id == userId);
    await _writeAll(all);
    if (await activeUserId() == userId) {
      await _storage.delete(key: _activeKey);
    }
  }
}
