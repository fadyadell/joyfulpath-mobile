import 'package:flutter_test/flutter_test.dart';
import 'package:joyfulpath_mobile/core/auth/user_role.dart';
import 'package:joyfulpath_mobile/core/routing/nav_items.dart';

import 'api_calls_test.dart' show ar, fakeApi, openSection;

void main() {
  testWidgets('a bottom tab leaves an open page for that section',
      (tester) async {
    final api = fakeApi({'GET /tasks/submissions': <Object>[]});
    await openSection(tester, UserRole.instructor, NavSection.tasks, api);
    await tester.tap(find.text(ar.submissions));
    await tester.pumpAndSettle();
    expect(find.byTooltip('رجوع'), findsOneWidget, reason: 'page open');

    // The bar is still there; its first tab is the dashboard.
    await tester.tap(find.text(ar.navClasses).last);
    await tester.pumpAndSettle();
    expect(find.byTooltip('رجوع'), findsNothing,
        reason: 'the page opened from tasks is gone');
    expect(find.text(ar.navClasses), findsWidgets);
  });

  testWidgets('a section from "More" also leaves an open page', (tester) async {
    final api = fakeApi({'GET /tasks/submissions': <Object>[]});
    await openSection(tester, UserRole.instructor, NavSection.tasks, api);
    await tester.tap(find.text(ar.submissions));
    await tester.pumpAndSettle();

    await tester.tap(find.text(ar.navMore));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ar.navPrayers).last);
    await tester.pumpAndSettle();
    expect(find.byTooltip('رجوع'), findsNothing);
    expect(find.text(ar.navPrayers), findsWidgets);
  });
}
