import 'package:dio/dio.dart';
import 'package:joyfulpath_mobile/core/auth/auth_user.dart';
import 'package:joyfulpath_mobile/core/auth/session.dart';
import 'package:joyfulpath_mobile/core/auth/session_store.dart';
import 'package:joyfulpath_mobile/core/auth/user_role.dart';

class MemorySessionStore implements SessionStore {
  final Map<String, Session> _sessions = {};
  String? _active;

  @override
  Future<List<Session>> loadAll() async => _sessions.values.toList();
  @override
  Future<String?> activeUserId() async => _active;
  @override
  Future<void> save(Session s, {bool makeActive = true}) async {
    _sessions[s.user.id] = s;
    if (makeActive) _active = s.user.id;
  }

  @override
  Future<void> setActive(String id) async => _active = id;
  @override
  Future<void> remove(String id) async {
    _sessions.remove(id);
    if (_active == id) _active = null;
  }
}

Session sessionFor(UserRole role, {String? id}) => Session(
      accessToken: 'tok-${id ?? role.wire}',
      user: AuthUser(
        id: id ?? 'u-${role.wire}',
        username: role.wire,
        role: role,
        displayName: 'Name ${role.wire}',
        forcePasswordChange: false,
        isProfileComplete: true,
      ),
    );

Map<String, dynamic> loginJson(Session s) => {
      'access_token': s.accessToken,
      'user': s.user.toJson(),
    };

/// Dio adapter answering from a handler, so no network is touched.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<List<int>>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonBody(String json, int status) => ResponseBody.fromString(
      json,
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
