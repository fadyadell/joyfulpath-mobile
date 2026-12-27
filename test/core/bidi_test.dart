import 'package:flutter_test/flutter_test.dart';
import 'package:joyfulpath_mobile/shared/bidi.dart';
import 'package:joyfulpath_mobile/shared/data/api_data.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('direction comes from the first strong letter', () {
    expect(directionOf('365 Days in the Bible'), TextDirection.ltr);
    expect(directionOf('أهلاً Mina'), TextDirection.rtl);
    expect(directionOf('2026 · 100%'), isNull);
  });

  test('each subtitle part is isolated, line by line', () {
    expect(joinParts(['النقاط: 5', 'A wooden cross.', null, '']),
        '\u2068النقاط: 5\u2069 · \u2068A wooden cross.\u2069');
    expect(isolate('a\nb'), '\u2068a\u2069\n\u2068b\u2069');
  });

  testWidgets('an English title in the Arabic layout keeps its order and the '
      "layout's alignment", (tester) async {
    await tester.pumpWidget(const Directionality(
        textDirection: TextDirection.rtl,
        child: BidiText('365 Days in the Bible')));
    final text = tester.widget<Text>(find.text('365 Days in the Bible'));
    expect(text.textDirection, TextDirection.ltr);
    expect(text.textAlign, TextAlign.right);
  });
}
