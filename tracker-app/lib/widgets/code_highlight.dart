import 'package:flutter/material.dart';

/// Small syntax highlighter for the code in notes (JS/TS, Dart, SQL-ish).
/// `#name` (private fields) is coloured like a type.
/// Colours comments, strings, numbers, keywords, types and function calls.
class CodeHighlighter {
  CodeHighlighter(Brightness brightness) : _dark = brightness == Brightness.dark;
  final bool _dark;

  static const _keywords = {
    'const', 'let', 'var', 'function', 'return', 'if', 'else', 'for', 'while', 'do', 'of', 'in',
    'switch', 'case', 'default', 'break', 'continue', 'new', 'class', 'extends', 'super', 'this',
    'static', 'get', 'set', 'async', 'await', 'try', 'catch', 'finally', 'throw', 'typeof',
    'instanceof', 'import', 'export', 'from', 'as', 'true', 'false', 'null', 'undefined', 'void',
    'interface', 'type', 'enum', 'implements', 'abstract', 'private', 'public', 'protected',
    'readonly', 'final', 'late', 'required', 'yield', 'delete', 'with',
    'SELECT', 'FROM', 'WHERE', 'JOIN', 'GROUP', 'BY', 'ORDER', 'INSERT', 'UPDATE', 'DELETE',
  };

  static final _token = RegExp(
    r'(//[^\n]*|/\*[\s\S]*?\*/)' // 1 comment
    r'|("(?:\\.|[^"\\])*"|' "'(?:\\\\.|[^'\\\\])*'" r'|`(?:\\.|[^`\\])*`)' // 2 string
    r'|(\b\d[\d_]*(?:\.\d+)?\b)' // 3 number
    r'|(#?[A-Za-z_$][\w$]*)', // 4 identifier
  );

  Color get _comment => _dark ? const Color(0xFF8B949E) : const Color(0xFF6A737D);
  Color get _string => _dark ? const Color(0xFFA5D6FF) : const Color(0xFF0A3069);
  Color get _number => _dark ? const Color(0xFF79C0FF) : const Color(0xFF0550AE);
  Color get _keyword => _dark ? const Color(0xFFFF7B72) : const Color(0xFFCF222E);
  Color get _type => _dark ? const Color(0xFFFFA657) : const Color(0xFF953800);
  Color get _call => _dark ? const Color(0xFFD2A8FF) : const Color(0xFF8250DF);

  TextSpan highlight(String code, TextStyle base) {
    final spans = <TextSpan>[];
    var last = 0;
    for (final m in _token.allMatches(code)) {
      if (m.start > last) spans.add(TextSpan(text: code.substring(last, m.start)));
      final text = m[0]!;
      Color? color;
      var italic = false;
      if (m[1] != null) {
        color = _comment;
        italic = true;
      } else if (m[2] != null) {
        color = _string;
      } else if (m[3] != null) {
        color = _number;
      } else if (_keywords.contains(text)) {
        color = _keyword;
      } else if (text.startsWith('#') || RegExp(r'^[A-Z]').hasMatch(text)) {
        color = _type;
      } else if (code.length > m.end && code[m.end] == '(') {
        color = _call;
      }
      spans.add(
        TextSpan(
          text: text,
          style: color == null ? null : TextStyle(color: color, fontStyle: italic ? FontStyle.italic : null),
        ),
      );
      last = m.end;
    }
    if (last < code.length) spans.add(TextSpan(text: code.substring(last)));
    return TextSpan(style: base, children: spans);
  }
}
