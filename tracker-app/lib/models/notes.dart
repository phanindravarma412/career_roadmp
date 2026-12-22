/// Learning notes (`<subject>/learn/NN-topic.md`) as shown in the Learn tab.
library;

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

  /// `## ` headings, skipping ones inside code fences.
  List<String> get sections {
    final out = <String>[];
    var inCode = false;
    for (final line in body.split('\n')) {
      final t = line.trimLeft();
      if (t.startsWith('```')) inCode = !inCode;
      if (!inCode && t.startsWith('## ')) out.add(t.substring(3).trim());
    }
    return out;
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
