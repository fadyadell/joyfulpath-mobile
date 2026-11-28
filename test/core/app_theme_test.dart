import 'package:flutter_test/flutter_test.dart';
import 'package:joyfulpath_mobile/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('uses the web brand colors', () {
    final scheme = AppTheme.light(const Locale('ar')).colorScheme;
    expect(scheme.primary, const Color(0xFF214FC7));
    expect(scheme.secondaryContainer, const Color(0xFFFCD400));
  });

  test('leads with Cairo for Arabic and Inter for English', () {
    String? family(String code) =>
        AppTheme.light(Locale(code)).textTheme.bodyMedium?.fontFamily;
    expect(family('ar'), 'Cairo');
    expect(family('en'), 'Inter');
  });
}
