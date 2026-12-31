import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/notes.dart';
import 'code_highlight.dart';
import 'common.dart';

/// Lesson-style blocks for the Learn section. The look follows open source
/// learning tools: callouts like Docusaurus, code windows like Carbon and
/// one step at a time like freeCodeCamp.

/// Colour, icon and name of each kind of lesson step.
({Color color, IconData icon, String label}) lessonStyle(LessonKind kind, ColorScheme scheme) {
  final dark = scheme.brightness == Brightness.dark;
  return switch (kind) {
    LessonKind.concept => (color: scheme.primary, icon: Icons.auto_stories_rounded, label: 'Concept'),
    LessonKind.question => (
      color: dark ? const Color(0xFF67E8F9) : const Color(0xFF0E7490),
      icon: Icons.quiz_rounded,
      label: 'Question',
    ),
    LessonKind.mistakes => (color: scheme.error, icon: Icons.error_outline_rounded, label: 'Watch out'),
    LessonKind.recap => (
      color: dark ? const Color(0xFF86EFAC) : const Color(0xFF15803D),
      icon: Icons.bolt_rounded,
      label: 'Quick recap',
    ),
  };
}

/// iOS has no family called `monospace`.
const _monoFallback = ['Menlo', 'Courier New'];

TextStyle _body(ColorScheme scheme, {double size = 15.5}) =>
    TextStyle(fontSize: size, height: 1.55, color: scheme.onSurface);

String _capital(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Text with inline code tinted in the accent colour.
class _Rich extends StatelessWidget {
  const _Rich(this.text, {this.style});
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return RichLine(
      text,
      style: style ?? _body(scheme),
      codeStyle: TextStyle(
        color: scheme.primary,
        fontWeight: FontWeight.w600,
        fontFamilyFallback: _monoFallback,
        backgroundColor: scheme.primary.withValues(alpha: 0.09),
      ),
    );
  }
}

/// The body of one step. In a question step, everything from the
/// `**Answer:**` line on stays hidden until asked for, and so do the outputs
/// written as comments after `console.log(...)`.
class LessonSectionBody extends StatefulWidget {
  const LessonSectionBody(this.section, {super.key});
  final LessonSection section;

  @override
  State<LessonSectionBody> createState() => _LessonSectionBodyState();
}

class _LessonSectionBodyState extends State<LessonSectionBody> {
  bool _shown = false;

  static final _output = RegExp(r'(console\.log\(.*\);?)\s*//.*$');

  @override
  Widget build(BuildContext context) {
    final section = widget.section;
    final lines = section.lines;
    final answer = section.kind == LessonKind.question ? lines.indexWhere((l) => l.startsWith('**Answer:**')) : -1;
    if (answer < 0) return LessonContent(lines, kind: section.kind);

    final question = lines.sublist(0, answer);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LessonContent(
          _shown ? question : [for (final l in question) l.replaceFirstMapped(_output, (m) => m[1]!)],
          kind: section.kind,
        ),
        const SizedBox(height: 10),
        if (_shown)
          _Answer([_capital(lines[answer].replaceFirst('**Answer:**', '').trim()), ...lines.sublist(answer + 1)])
        else
          _AnswerPrompt(onShow: () => setState(() => _shown = true)),
      ],
    );
  }
}

class _AnswerPrompt extends StatelessWidget {
  const _AnswerPrompt({required this.onShow});
  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(Icons.record_voice_over_rounded, color: scheme.primary, size: 28),
          const SizedBox(height: 8),
          Text('Say your answer out loud first', textAlign: TextAlign.center, style: _body(scheme)),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: onShow,
            icon: const Icon(Icons.visibility_rounded),
            label: const Text('Show answer'),
          ),
        ],
      ),
    );
  }
}

class _Answer extends StatelessWidget {
  const _Answer(this.lines);
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final green = lessonStyle(LessonKind.recap, Theme.of(context).colorScheme).color;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 300),
      builder: (_, v, child) => Opacity(opacity: v, child: child),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle_rounded, color: green, size: 20),
              const SizedBox(width: 8),
              Text('Answer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: green)),
            ],
          ),
          const SizedBox(height: 4),
          LessonContent(lines),
        ],
      ),
    );
  }
}

/// Turns markdown lines into lesson blocks.
class LessonContent extends StatelessWidget {
  const LessonContent(this.lines, {super.key, this.kind = LessonKind.concept});
  final List<String> lines;
  final LessonKind kind;

  static final _heading = RegExp(r'^#{1,4}\s+(.*)$');
  static final _boldLine = RegExp(r'^\*\*([^*]+)\*\*$');
  static final _item = RegExp(r'^(?:[-*]|(\d+)\.)\s+(.*)$');

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _blocks());

  List<Widget> _blocks() {
    final out = <Widget>[];
    var i = 0;
    while (i < lines.length) {
      final t = lines[i].trim();

      if (t.startsWith('```')) {
        final code = <String>[];
        for (i++; i < lines.length && !lines[i].trimLeft().startsWith('```'); i++) {
          code.add(lines[i]);
        }
        i++; // closing fence
        out.add(_CodeWindow(code.join('\n'), language: t.substring(3).trim()));
        continue;
      }

      if (t.startsWith('|')) {
        final rows = <List<String>>[];
        for (; i < lines.length && lines[i].trimLeft().startsWith('|'); i++) {
          final row = lines[i].trim();
          if (RegExp(r'^\|[\s\-:|]+\|$').hasMatch(row)) continue;
          // `\|` is a literal pipe inside a cell.
          final cells = row.split(RegExp(r'(?<!\\)\|'));
          rows.add([for (final c in cells.sublist(1, cells.length - 1)) c.trim().replaceAll(r'\|', '|')]);
        }
        if (rows.isNotEmpty) out.add(_LessonTable(rows));
        continue;
      }

      if (_item.hasMatch(t)) {
        final items = <_Item>[];
        for (; i < lines.length; i++) {
          final m = _item.firstMatch(lines[i].trim());
          if (m == null) break;
          final indent = lines[i].length - lines[i].trimLeft().length;
          items.add(_Item(m[2]!, number: m[1], level: indent >= 2 ? 1 : 0));
        }
        out.add(_ItemList(items, kind: kind));
        continue;
      }

      i++;
      if (t.isEmpty) continue;
      if (t == '---') {
        out.add(const Divider(height: 28));
        continue;
      }
      final sub = _heading.firstMatch(t)?[1] ?? _boldLine.firstMatch(t)?[1];
      if (sub != null) {
        out.add(_SubHeading(sub));
      } else {
        out.addAll(_paragraph(t.startsWith('> ') ? t.substring(2) : t));
      }
    }
    return out;
  }

  static final _aside = RegExp(r'(?:^|(?<=[.!?]\s))(Analogy|Memory trick|Memory line|Rule):\s+');
  static final _boldLabel = RegExp(r'^\*\*([^*]+?)(?::\*\*|\*\*:)\s+(.*)$');

  /// A paragraph, with "Analogy: ..." and "**Label:** ..." lifted into callouts.
  List<Widget> _paragraph(String text) {
    final aside = _aside.firstMatch(text);
    if (aside != null) {
      final before = text.substring(0, aside.start).trim();
      return [
        if (before.isNotEmpty) _Paragraph(before),
        _Callout(
          type: aside[1] == 'Analogy' ? _CalloutType.analogy : _CalloutType.remember,
          title: aside[1] == 'Analogy' ? 'Think of it like this' : 'Remember',
          text: text.substring(aside.end),
        ),
      ];
    }
    final label = _boldLabel.firstMatch(text);
    if (label != null && label[1] == 'Question') {
      return [_Callout(type: _CalloutType.question, title: 'Question', text: label[2]!)];
    }
    if (label != null && label[2]!.length > 40) {
      return [_Callout(type: _CalloutType.note, title: label[1]!, text: label[2]!)];
    }
    return [_Paragraph(text)];
  }
}

class _Paragraph extends StatelessWidget {
  const _Paragraph(this.text);
  final String text;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: _Rich(text));
}

class _SubHeading extends StatelessWidget {
  const _SubHeading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 6),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(4)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _Rich(text, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: scheme.onSurface)),
          ),
        ],
      ),
    );
  }
}

enum _CalloutType { analogy, remember, note, question }

class _Callout extends StatelessWidget {
  const _Callout({required this.type, required this.title, required this.text});
  final _CalloutType type;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final (color, icon) = switch (type) {
      _CalloutType.analogy => (dark ? const Color(0xFFFCD34D) : const Color(0xFFB45309), Icons.lightbulb_rounded),
      _CalloutType.remember => (dark ? const Color(0xFFD8B4FE) : const Color(0xFF7E22CE), Icons.psychology_rounded),
      _CalloutType.note => (scheme.primary, Icons.info_rounded),
      _CalloutType.question => (lessonStyle(LessonKind.question, scheme).color, Icons.help_rounded),
    };
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: dark ? 0.12 : 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: RichLine(
                  title,
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: color),
                  codeStyle: TextStyle(color: color, backgroundColor: Colors.transparent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _Rich(_capital(text)),
        ],
      ),
    );
  }
}

class _Item {
  _Item(this.text, {this.number, this.level = 0});
  final String text;
  final String? number;
  final int level;

  static final _boldTerm = RegExp(r'^\*\*([^*]+):\*\*\s+(.+)$');
  static final _term = RegExp(r'^((?:`[^`]+`|[^`:])+):\s+(.+)$');

  /// "`map`: transform every item" -> (`map`, transform every item).
  (String?, String) get parts {
    final m = _boldTerm.firstMatch(text) ?? _term.firstMatch(text);
    if (m == null || m[1]!.length > 48 || m[1]!.contains('. ')) return (null, text);
    return (m[1]!.replaceAll('**', ''), _capital(m[2]!));
  }
}

/// A list as one panel of rows; mistakes and recap points get a card each.
class _ItemList extends StatelessWidget {
  const _ItemList(this.items, {required this.kind});
  final List<_Item> items;
  final LessonKind kind;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cards = kind == LessonKind.mistakes || kind == LessonKind.recap;
    if (cards) {
      final color = lessonStyle(kind, scheme).color;
      return Column(
        children: [
          for (final item in items)
            Container(
              margin: const EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withValues(alpha: 0.22)),
              ),
              child: _row(scheme, item, color),
            ),
        ],
      );
    }
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(color: scheme.surfaceContainerLow, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Divider(height: 1, indent: 50, color: scheme.outlineVariant.withValues(alpha: 0.6)),
            _row(scheme, items[i], scheme.primary),
          ],
        ],
      ),
    );
  }

  Widget _row(ColorScheme scheme, _Item item, Color color) {
    final (term, text) = item.parts;
    final icon = switch (kind) {
      LessonKind.mistakes => Icons.close_rounded,
      LessonKind.recap => Icons.bolt_rounded,
      _ => Icons.arrow_right_alt_rounded,
    };
    return Padding(
      padding: EdgeInsets.fromLTRB(12 + item.level * 24, 11, 14, 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
            alignment: Alignment.center,
            width: 26,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.13), shape: BoxShape.circle),
            child: item.number == null
                ? Icon(icon, size: 16, color: color)
                : Text(
                    item.number!,
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: color),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (term != null) _Rich(term, style: _body(scheme, size: 15).copyWith(fontWeight: FontWeight.w800)),
                _Rich(text, style: _body(scheme, size: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Dark editor window in both themes, so code always stands out from text.
class _CodeWindow extends StatelessWidget {
  const _CodeWindow(this.code, {required this.language});
  final String code;
  final String language;

  static const _names = {'js': 'JavaScript', 'ts': 'TypeScript', 'sql': 'SQL', 'dart': 'Dart', 'json': 'JSON'};

  @override
  Widget build(BuildContext context) {
    const muted = Color(0xFF94A3B8);
    Widget dot(Color c) => Container(
      width: 10,
      height: 10,
      margin: const EdgeInsets.only(right: 6),
      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
    );
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: const Color(0xFF1E293B),
            padding: const EdgeInsets.only(left: 14),
            child: Row(
              children: [
                dot(const Color(0xFFFF5F57)),
                dot(const Color(0xFFFEBC2E)),
                dot(const Color(0xFF28C840)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _names[language] ?? (language.isEmpty ? 'Code' : language),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: muted),
                  ),
                ),
                IconButton(
                  tooltip: 'Copy',
                  iconSize: 17,
                  icon: const Icon(Icons.copy_rounded, color: muted),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: code));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Code copied'), duration: Duration(seconds: 1)),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(14),
            child: Text.rich(
              CodeHighlighter(Brightness.dark).highlight(
                code,
                const TextStyle(
                  fontFamily: 'monospace',
                  fontFamilyFallback: _monoFallback,
                  fontSize: 13,
                  height: 1.6,
                  color: Color(0xFFE2E8F0),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Two columns fit the screen. Wider tables become one card per row when the
/// cells hold sentences, and scroll sideways when they are short.
class _LessonTable extends StatelessWidget {
  const _LessonTable(this.rows);
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    final cols = rows.first.length;
    final longest = rows.expand((r) => r).fold(0, (n, c) => c.length > n ? c.length : n);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: cols > 2 && longest > 22 ? _cards(context) : _grid(context, cols),
    );
  }

  Widget _grid(BuildContext context, int cols) {
    final scheme = Theme.of(context).colorScheme;
    final table = Table(
      columnWidths: cols == 2
          ? const {0: FlexColumnWidth(2), 1: FlexColumnWidth(3)}
          : {for (var c = 0; c < cols; c++) c: const IntrinsicColumnWidth(flex: 1)},
      border: TableBorder(
        horizontalInside: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        for (var r = 0; r < rows.length; r++)
          TableRow(
            decoration: BoxDecoration(color: r == 0 ? scheme.primaryContainer : null),
            children: [
              for (var c = 0; c < cols; c++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  child: _Rich(
                    c < rows[r].length ? rows[r][c] : '',
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.4,
                      fontWeight: r == 0 ? FontWeight.w800 : (c == 0 ? FontWeight.w600 : null),
                      color: r == 0 ? scheme.onPrimaryContainer : scheme.onSurface,
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: scheme.surfaceContainerLow, borderRadius: BorderRadius.circular(16)),
      child: cols == 2
          ? table
          : LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(constraints: BoxConstraints(minWidth: box.maxWidth), child: table),
              ),
            ),
    );
  }

  Widget _cards(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final header = rows.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final row in rows.skip(1))
          Container(
            margin: const EdgeInsets.symmetric(vertical: 5),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: scheme.surfaceContainerLow, borderRadius: BorderRadius.circular(16)),
            child: Builder(
              builder: (context) {
                // A "#" column joins the next one: "1. Debounce vs throttle".
                final numbered = int.tryParse(row.first) != null && row.length > 1;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Rich(
                      numbered ? '${row[0]}. ${row[1]}' : row.first,
                      style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: scheme.onSurface),
                    ),
                    for (var c = numbered ? 2 : 1; c < row.length; c++)
                      if (row[c].isNotEmpty) ...[
                        const SizedBox(height: 9),
                        if (c < header.length)
                          Text(
                            header[c].replaceAll('`', ''),
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: scheme.primary),
                          ),
                        _Rich(row[c], style: _body(scheme, size: 14.5)),
                      ],
                  ],
                );
              },
            ),
          ),
      ],
    );
  }
}
