import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:joyfulpath_mobile/app.dart';
import 'package:joyfulpath_mobile/core/api/api_client.dart';
import 'package:joyfulpath_mobile/core/auth/auth_controller.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

/// The whole app with in-memory storage and a fake HTTP adapter.
Widget appWith(MemorySessionStore store, FakeAdapter adapter) => ProviderScope(
      overrides: [
        sessionStoreProvider.overrideWithValue(store),
        apiClientProvider.overrideWith((ref) => ApiClient(
              tokenReader: () =>
                  ref.read(authControllerProvider).session?.accessToken,
              onUnauthorized: () => ref
                  .read(authControllerProvider.notifier)
                  .expireActiveSession(),
              dio: Dio(BaseOptions(baseUrl: 'http://test/api'))
                ..httpClientAdapter = adapter,
            )),
      ],
      child: const JoyfulPathApp(),
    );
