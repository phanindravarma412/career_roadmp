/// Learning notes (`<subject>/learn/NN-topic.md`) as shown in the Learn tab.
library;

enum LessonKind { concept, question, mistakes, recap }

/// One `## ` section of a note, shown as one step of the lesson.
class LessonSection {
  LessonSection(this.heading, this.lines);

  final String heading;
  final List<String> lines;

  /// Heading without its own number ("3. Generics"), as the step shows one.
  String get title => heading.replaceFirst(RegExp(r'^\d+\.\s+'), '');

  late final LessonKind kind = _kind();

  LessonKind _kind() {
    final h = heading.toLowerCase();
    if (h.contains('mistake') || h.contains('risk')) return LessonKind.mistakes;
    if (h.contains('one-liner') || h.contains('to remember')) return LessonKind.recap;
    if (lines.any((l) => l.startsWith('**Question:**'))) return LessonKind.question;
    return LessonKind.concept;
  }
}

class NoteDoc {
  NoteDoc({required this.path, required this.subject, required this.title, required this.number, required this.body});

  final String path;

  /// Folder the note lives in: `js-ts`, `dart`, ...
  final String subject;

  /// From the first `# ` heading, e.g. `Day 3 - Arrays, objects, Map, Set`.
  final String title;

  /// `03` from `03-arrays.md`; null when the file name has no number.
  final String? number;
  final String body;

  /// Lines between the `# ` title and the first `## ` heading.
  late final List<String> intro = _split().$1;

  /// `## ` sections, ignoring headings inside code fences.
  late final List<LessonSection> lessons = _split().$2;

  List<String> get sections => [for (final l in lessons) l.heading];

  int get codeExamples => RegExp(r'^\s*```', multiLine: true).allMatches(body).length ~/ 2;

  /// Rough reading time at a slow, study pace.
  int get minutes => (RegExp(r'\S+').allMatches(body).length / 150).ceil();

  (List<String>, List<LessonSection>) _split() {
    final intro = <String>[];
    final out = <LessonSection>[];
    var inCode = false;
    var titleSeen = false;
    for (final line in body.split('\n')) {
      final t = line.trimLeft();
      if (t.startsWith('```')) inCode = !inCode;
      if (!inCode && t.startsWith('## ')) {
        out.add(LessonSection(t.substring(3).trim(), []));
      } else if (!inCode && !titleSeen && t.startsWith('# ')) {
        titleSeen = true;
      } else {
        (out.isEmpty ? intro : out.last.lines).add(line);
      }
    }
    return (intro, out);
  }

  static const _subjectNames = {
    'js-ts': 'JavaScript / TypeScript',
    'dart': 'Dart',
    'flutter': 'Flutter',
    'react': 'React',
    'sql': 'SQL',
    'dsa': 'DSA',
    'lld': 'Low-level design',
    'system-design': 'System design',
    'backend': 'Backend',
    'interview': 'Interview',
    'mock-interviews': 'Mock interviews',
  };

  String get subjectName => _subjectNames[subject] ?? subject;

  static NoteDoc parse(String path, String body) {
    final parts = path.split('/');
    final file = parts.last.replaceAll('.md', '');
    final number = RegExp(r'^(\d+)').firstMatch(file)?[1];
    final heading = RegExp(r'^#\s+(.+)$', multiLine: true).firstMatch(body)?[1]?.trim();
    final fallback = file.replaceFirst(RegExp(r'^\d+-'), '').replaceAll('-', ' ');
    return NoteDoc(path: path, subject: parts.first, title: heading ?? fallback, number: number, body: body);
  }

  /// Grouped by subject, each group in file-name order.
  static Map<String, List<NoteDoc>> grouped(Map<String, String> files) {
    final paths = files.keys.toList()..sort();
    final out = <String, List<NoteDoc>>{};
    for (final p in paths) {
      final doc = parse(p, files[p]!);
      out.putIfAbsent(doc.subject, () => []).add(doc);
    }
    return out;
  }
}
