import 'package:material_ui/material_ui.dart';

/// Arabic, Hebrew and other right-to-left scripts.
final _rtl = RegExp('[\u0590-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF]');

/// Latin and other left-to-right letters.
final _ltr = RegExp('[A-Za-z\u00C0-\u024F\u0370-\u03FF\u0400-\u04FF]');

/// The direction of [text] from its first strong letter, or null if it has
/// none (only digits and punctuation), so the ambient direction applies.
TextDirection? directionOf(String text) {
  for (final rune in text.runes) {
    final c = String.fromCharCode(rune);
    if (_rtl.hasMatch(c)) return TextDirection.rtl;
    if (_ltr.hasMatch(c)) return TextDirection.ltr;
  }
  return null;
}

/// Wraps each line of [text] in a first-strong isolate, so English data in
/// an Arabic line keeps its own order ("365 Days in the Bible" stays as is,
/// and a sentence's full stop stays at its end).
String isolate(String text) => text
    .split('\n')
    .map((line) => line.isEmpty ? line : '\u2068$line\u2069')
    .join('\n');

/// A [Text] laid out in its content's own direction, but aligned to the
/// start of the surrounding layout.
class BidiText extends StatelessWidget {
  const BidiText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final ambient = Directionality.of(context);
    return Text(
      text,
      style: style,
      maxLines: maxLines,
      overflow: overflow,
      textDirection: directionOf(text) ?? ambient,
      textAlign: ambient == TextDirection.rtl
          ? TextAlign.right
          : TextAlign.left,
    );
  }
}
