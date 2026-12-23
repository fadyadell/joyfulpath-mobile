// Shared helpers for the live tests: a real Dio with a failure recorder and
// request pacing, the app wired to it, sign-in through the login screen, and
// small form and navigation helpers. Not a test file itself.
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:joyfulpath_mobile/app.dart';
import 'package:joyfulpath_mobile/core/api/api_client.dart';
import 'package:joyfulpath_mobile/core/auth/auth_controller.dart';
import 'package:joyfulpath_mobile/core/auth/user_role.dart';
import 'package:joyfulpath_mobile/core/localization/app_localizations_ar.dart';
import 'package:joyfulpath_mobile/core/routing/nav_items.dart';
import 'package:material_ui/material_ui.dart';

import '../test/features/login_flow_test.dart' show pickRole;
import '../test/helpers/fakes.dart';

const api = String.fromEnvironment('LIVE_API');
const password =
    String.fromEnvironment('LIVE_PASSWORD', defaultValue: 'demo123');

/// The app runs in Arabic.
final ar = AppLocalizationsAr();

/// Real requests sent by this process, for pacing under the backend's
/// throttle (60 requests and 10 logins per minute per IP).
final _sent = <DateTime>[];
final _logins = <DateTime>[];
const _perMinute = 45;
const _loginsPerMinute = 7;

Duration _waitFor(List<DateTime> log, int limit) {
  final now = DateTime.now();
  log.removeWhere((t) => now.difference(t) > const Duration(seconds: 61));
  if (log.length < limit) return Duration.zero;
  return log.first.add(const Duration(seconds: 62)).difference(now);
}

/// A live session: the Dio the app uses, what failed, and what came back.
class Live {
  Live() {
    dio = Dio(BaseOptions(baseUrl: api))
      ..interceptors.add(InterceptorsWrapper(
        onRequest: (o, h) {
          inFlight++;
          final login = o.path.endsWith('/auth/login');
          final wait = [
            _waitFor(_sent, _perMinute),
            if (login) _waitFor(_logins, _loginsPerMinute),
          ].reduce((a, b) => a > b ? a : b);
          void go() {
            _sent.add(DateTime.now());
            if (login) _logins.add(DateTime.now());
            h.next(o);
          }

          // A real timer, outside the test's fake clock: the settle loop
          // lets real time pass.
          if (wait > Duration.zero) {
            paced++;
            Zone.root.createTimer(wait, go);
          } else {
            go();
          }
        },
        onResponse: (r, h) {
          inFlight--;
          responses['${r.requestOptions.method} ${r.requestOptions.uri.path}'] =
              r.data;
          h.next(r);
        },
        onError: (e, h) {
          final o = e.requestOptions;
          final retries = (o.extra['retries'] as int?) ?? 0;
          // Another process may share the throttle: wait it out once.
          if (e.response?.statusCode == 429 && retries < 2) {
            notes.add('[$step] 429 on ${o.method} ${o.uri.path}, retried');
            o.extra['retries'] = retries + 1;
            Zone.root.createTimer(const Duration(seconds: 30), () {
              inFlight--;
              dio.fetch<Object?>(o).then(h.resolve,
                  onError: (Object err) => h.next(err as DioException));
            });
            return;
          }
          inFlight--;
          final data = e.response?.data;
          final line = '[$step] ${o.method} ${o.uri.path}'
              '${o.uri.hasQuery ? '?${o.uri.query}' : ''}'
              ' ${o.data ?? ''} -> ${e.response?.statusCode} '
              '${data is Map ? data['message'] : e.message}';
          if (allow != null && allow!(line)) {
            notes.add('expected: $line');
          } else {
            failures.add(line);
          }
          h.next(e);
        },
      ));
  }

  late final Dio dio;
  final failures = <String>[];
  final notes = <String>[];
  final responses = <String, Object?>{};
  String step = 'login';
  UserRole role = UserRole.student;
  int inFlight = 0;
  int paced = 0;

  /// Failed calls this matches are expected (a refusal the step provokes).
  bool Function(String line)? allow;

  /// Lets real network calls finish between frames: at least [min] rounds,
  /// then until nothing has been in flight for three rounds and nothing is
  /// animating.
  Future<void> settle(WidgetTester tester, {int min = 4}) async {
    var idle = 0;
    // Long enough for a request held back for the throttle (up to a minute).
    final until = DateTime.now().add(const Duration(seconds: 150));
    for (var i = 0; DateTime.now().isBefore(until); i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 60)));
      await tester.pump(const Duration(milliseconds: 50));
      idle = inFlight == 0 ? idle + 1 : 0;
      // Quiet, and no animation (a page closing after its request) running;
      // a spinner that never stops is given up on after a while.
      final animating = tester.binding.transientCallbackCount > 0;
      if (i >= min && idle >= 3 && (!animating || idle >= 12)) return;
    }
    if (inFlight > 0) failures.add('[$step] $inFlight requests still open');
  }

  /// Pumps the app with this Dio, signs in as [role] and waits for the shell.
  Future<void> start(WidgetTester tester, UserRole role) async {
    this.role = role;
    tester.view.physicalSize = const Size(400, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sessionStoreProvider.overrideWithValue(MemorySessionStore()),
        apiClientProvider.overrideWith((ref) => ApiClient(
              tokenReader: () =>
                  ref.read(authControllerProvider).session?.accessToken,
              onUnauthorized: () => ref
                  .read(authControllerProvider.notifier)
                  .expireActiveSession(),
              dio: dio,
            )),
      ],
      child: const JoyfulPathApp(),
    ));
    await settle(tester);
    await tester.enterText(
        find.byType(TextFormField).at(0), 'test_${role.wire}');
    await tester.enterText(find.byType(TextFormField).at(1), password);
    await pickRole(tester, role);
    await tester.tap(find.text('دخول'));
    await settle(tester);
  }

  /// Runs one action; records an exception, an ErrorWidget or a broken
  /// expectation instead of stopping, so later steps still run.
  Future<void> run(WidgetTester tester, String name,
      Future<void> Function() body) async {
    step = name;
    try {
      await body();
    } on TestFailure catch (e) {
      failures.add('[$name] ${e.message?.split('\n').take(4).join(' ')}'
          ' | on screen: ${_texts()}');
    } catch (e, st) {
      final where = st.toString().split('\n').where((l) => l.contains('test_live/')).take(2).join(' <- ');
      failures.add('[$name] $e at $where | on screen: ${_texts()}');
    }
    final ex = tester.takeException();
    if (ex != null) failures.add('[$name] exception: $ex');
    if (find.byType(ErrorWidget).evaluate().isNotEmpty) {
      failures.add('[$name] ErrorWidget shown');
    }
    allow = null;
    await closeDialogs(tester);
  }

  /// Drops the app, closes the client and reports.
  Future<void> finish(WidgetTester tester, String who) async {
    // ignore: avoid_print
    print('$who: ${failures.isEmpty ? 'all OK' : 'FAILED:\n  ${failures.join('\n  ')}'}'
        '${notes.isEmpty ? '' : '\n  notes:\n  ${notes.join('\n  ')}'}'
        '${paced == 0 ? '' : '\n  ($paced requests paced for the throttle)'}');
    await tester.pumpWidget(const SizedBox());
    dio.close(force: true);
    await tester.pump(const Duration(seconds: 20));
    expect(failures, isEmpty);
  }

  /// Opens a section of the signed-in role the way a user does: its tab in
  /// the bottom bar, or "More" and then the section.
  Future<void> open(WidgetTester tester, NavSection section) async {
    await closeDialogs(tester);
    final bar = find.byType(NavigationBar);
    final label = section.label(ar);
    if (barSectionsFor(role).contains(section)) {
      await tester.tap(find.descendant(of: bar, matching: find.text(label)));
    } else {
      await tester.tap(find.descendant(of: bar, matching: find.text(ar.navMore)));
      await pumpUi(tester);
      await tester.tap(find.descendant(
          of: find.byType(BottomSheet), matching: find.text(label)));
    }
    await pumpUi(tester);
    await settle(tester);
  }

  /// Taps [finder] (scrolling to it first) and waits for the network.
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await reveal(tester, finder);
    await tester.tap(finder.first);
    await pumpUi(tester);
    await settle(tester);
  }

  /// Presses the form's save button.
  Future<void> save(WidgetTester tester) => tap(tester, find.text(ar.save).last);
}

String _texts() => find
    .byType(Text)
    .evaluate()
    .map((e) => (e.widget as Text).data)
    .whereType<String>()
    .take(24)
    .join(' / ');

/// Lets animations (routes, dialogs, menus) run on the fake clock.
Future<void> pumpUi(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> closeDialogs(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    final dialogs = find.byType(Dialog);
    if (dialogs.evaluate().isEmpty) return;
    Navigator.of(tester.element(dialogs.last)).pop();
    await pumpUi(tester);
  }
}

/// Scrolls the top page until [finder] is built and on screen.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  // Down the page first, then back up to its top.
  for (var i = 0; i < 120 && finder.evaluate().isEmpty; i++) {
    final lists = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down);
    if (lists.evaluate().isEmpty) break;
    await tester.drag(lists.last, Offset(0, i < 40 ? -250 : 250),
        warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(finder, findsWidgets);
  await tester.ensureVisible(finder.first);
  await tester.pump();
  // Built but still off screen (above the app bar or under the bottom bar).
  for (var i = 0; i < 40; i++) {
    final y = tester.getCenter(finder.first).dy;
    if (y > 90 && y < 760) break;
    final lists = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down);
    await tester.drag(lists.last, Offset(0, y <= 90 ? 200 : -200),
        warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// The back arrow of the top page.
Future<void> back(WidgetTester tester) async {
  final ml = MaterialLocalizations.of(tester.element(find.byType(Scaffold).last));
  await tester.tap(find.byTooltip(ml.backButtonTooltip).last);
  await pumpUi(tester);
}

Finder field(String key) => find.byKey(Key('field-$key'));

Future<void> fill(WidgetTester tester, String key, String text) async {
  await reveal(tester, field(key));
  await tester.enterText(field(key), text);
  await tester.pump();
}

/// Picks [label] in the dropdown of form field [key].
Future<void> choose(WidgetTester tester, String key, String label) async {
  await reveal(tester, field(key));
  await tester.tap(field(key));
  await pumpUi(tester);
  await tester.tap(find.text(label).last);
  await pumpUi(tester);
}

/// Picks a day [daysAhead] from today in the date picker of field [key].
Future<void> pickDate(WidgetTester tester, String key,
    {int daysAhead = 1}) async {
  await reveal(tester, field(key));
  await tester.tap(field(key));
  await pumpUi(tester);
  final dialog = find.byType(DatePickerDialog);
  final ml = MaterialLocalizations.of(tester.element(dialog));
  final now = DateTime.now();
  final day = now.add(Duration(days: daysAhead));
  if (day.month != now.month) {
    await tester.tap(find.byTooltip(ml.nextMonthTooltip));
    await pumpUi(tester);
  }
  await tester.tap(find
      .descendant(of: dialog, matching: find.text(ml.formatDecimal(day.day)))
      .first);
  await pumpUi(tester);
  await tester.tap(find.text(ml.okButtonLabel));
  await pumpUi(tester);
}

/// The card that shows [text].
Finder cardWith(Finder text) =>
    find.ancestor(of: text, matching: find.byType(Card));

/// [matching] inside the card that shows [text].
Finder inCard(Finder text, Finder matching) =>
    find.descendant(of: cardWith(text), matching: matching);
