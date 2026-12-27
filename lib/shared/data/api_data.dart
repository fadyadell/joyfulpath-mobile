import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/auth/auth_controller.dart';
import '../bidi.dart';

/// Any `GET` on the backend, keyed by path (with query string). Reloads when
/// the active account changes; screens offer their own retry. Once signed
/// out it waits instead of calling without a token (a 401) while the router
/// leaves the screen.
final apiGetProvider = FutureProvider.autoDispose.family<Object?, String>(
  (ref, path) {
    final user =
        ref.watch(authControllerProvider.select((s) => s.session?.user.id));
    if (user == null) return Completer<Object?>().future;
    return ref.watch(apiClientProvider).get<Object?>(path);
  },
  retry: (_, _) => null,
);

typedef Json = Map<String, dynamic>;

Json asMap(Object? value) =>
    value is Map ? value.cast<String, dynamic>() : <String, dynamic>{};

/// Accepts a bare array or `{data: [...]}`.
List<Json> asList(Object? value) => unwrapList(value);

/// Person name from any of the shapes the backend returns.
String personName(Object? person) {
  final p = asMap(person);
  final display = (p['displayName'] as String?)?.trim() ?? '';
  if (display.isNotEmpty) return display;
  final full = '${p['firstName'] ?? ''} ${p['lastName'] ?? ''}'.trim();
  return full.isNotEmpty ? full : '${p['username'] ?? ''}';
}

String fmtDate(Object? iso) {
  final d = DateTime.tryParse('${iso ?? ''}')?.toLocal();
  return d == null ? '' : '${d.day}/${d.month}/${d.year}';
}

/// Joins the non-empty parts of a subtitle. Each part is isolated, so English
/// data keeps its own word order inside an Arabic line.
String joinParts(List<Object?> parts) => parts
    .where((p) => p != null && '$p'.isNotEmpty)
    .map((p) => isolate('$p'))
    .join(' · ');
