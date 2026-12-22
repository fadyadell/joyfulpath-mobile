import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:joyfulpath_mobile/core/auth/user_role.dart';
import 'package:joyfulpath_mobile/core/routing/nav_items.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app.dart';
import '../helpers/fakes.dart';

/// Answers `METHOD /path` from [routes]; anything else gets `{}`.
FakeAdapter fakeApi(Map<String, Object> routes) => FakeAdapter((o) {
      final key = '${o.method} ${o.path}';
      final body = routes[key] ?? routes[o.path] ?? <String, Object>{};
      return jsonBody(jsonEncode(body), 200);
    });

/// Signs in as [role] and opens [section].
Future<void> openSection(WidgetTester tester, UserRole role,
    NavSection section, FakeAdapter adapter) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = MemorySessionStore();
  await store.save(sessionFor(role));
  await tester.pumpWidget(appWith(store, adapter));
  await tester.pumpAndSettle();
  GoRouter.of(tester.element(find.byType(NavigationBar))).go(section.path);
  await tester.pumpAndSettle();
}

RequestOptions sent(FakeAdapter adapter, String method, String path) =>
    adapter.requests.singleWhere((r) => r.method == method && r.path == path);

Future<void> save(WidgetTester tester) async {
  await tester.tap(find.text('حفظ'));
  await tester.pumpAndSettle();
}

const kid = {'id': 's1', 'firstName': 'مينا', 'lastName': 'عادل'};
const teacher = {'id': 'i1', 'firstName': 'بطرس', 'lastName': 'مرقس'};

/// The real `GET /classes/:id` shape: children and instructors share
/// `members[]`.
const classRow = {
  'id': 'c1',
  'name': 'فصل مارجرجس',
  'academicYear': '2026',
  'members': [
    {'id': 'm1', 'userId': 's1', 'role': 'student', 'user': kid},
    {'id': 'm2', 'userId': 'i1', 'role': 'instructor', 'user': teacher},
  ],
};

void main() {
  group('classes', () {
    testWidgets('a new class is sent with its academic year',
        (tester) async {
      final api = fakeApi({'GET /classes': [classRow]});
      await openSection(tester, UserRole.admin, NavSection.classes, api);
      expect(find.textContaining(': 1'), findsOneWidget,
          reason: 'one child among the members');

      await tester.tap(find.byTooltip('إضافة'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('field-name')), 'فصل');
      await save(tester);

      expect(sent(api, 'POST', '/classes').data, {
        'name': 'فصل',
        'academicYear': '${DateTime.now().year}',
      });
    });

    testWidgets('instructors are listed but cannot be added or removed',
        (tester) async {
      final api = fakeApi({
        'GET /classes': [classRow],
        'GET /classes/c1': classRow,
      });
      await openSection(tester, UserRole.instructor, NavSection.classes, api);
      await tester.tap(find.text('فصل مارجرجس'));
      await tester.pumpAndSettle();

      expect(find.text('بطرس مرقس'), findsOneWidget);
      expect(find.text('إضافة خادم'), findsNothing);
      expect(find.byIcon(Icons.person_remove), findsOneWidget);

      await tester.tap(find.byIcon(Icons.person_remove));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تمام'));
      await tester.pumpAndSettle();
      sent(api, 'DELETE', '/classes/c1/students/s1');
    });
  });
}
