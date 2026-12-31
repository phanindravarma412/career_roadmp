import 'package:flutter/material.dart';

import '../models/notes.dart';
import '../state/app_state.dart';
import '../widgets/lesson_blocks.dart';

/// One note as a lesson: an overview, then one step per `## ` section with
/// Back / Next, a contents list and A-/A+.
class NoteScreen extends StatefulWidget {
  const NoteScreen({super.key, required this.note});
  final NoteDoc note;

  @override
  State<NoteScreen> createState() => _NoteScreenState();
}

class _NoteScreenState extends State<NoteScreen> {
  final _pages = PageController();

  /// 0 is the overview; step n shows `_lessons[n - 1]`.
  int _page = 0;

  List<LessonSection> get _lessons => widget.note.lessons;

  String get _title => widget.note.title.replaceFirst(RegExp(r'^Day \d+\s*[-:]\s*'), '');

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int page) {
    if ((page - _page).abs() == 1) {
      _pages.animateToPage(page, duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
    } else {
      _pages.jumpToPage(page);
    }
  }

  void _showContents() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (var i = 0; i < _lessons.length; i++)
              ListTile(
                dense: true,
                selected: _page == i + 1,
                leading: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.w800)),
                title: Text(_lessons[i].title.replaceAll('`', '')),
                onTap: () {
                  Navigator.pop(sheet);
                  _go(i + 1);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scale = state.notesTextScale;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(
          _page == 0 ? widget.note.subjectName : _title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, height: 1.2, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Smaller text',
            icon: const Icon(Icons.text_decrease_rounded),
            onPressed: scale <= 0.8 ? null : () => state.setNotesTextScale(scale - 0.1),
          ),
          IconButton(
            tooltip: 'Larger text',
            icon: const Icon(Icons.text_increase_rounded),
            onPressed: scale >= 1.6 ? null : () => state.setNotesTextScale(scale + 0.1),
          ),
          if (_lessons.isNotEmpty)
            IconButton(tooltip: 'Contents', icon: const Icon(Icons.toc_rounded), onPressed: _showContents),
        ],
      ),
      body: Column(
        children: [
          if (_lessons.isNotEmpty) _StepBar(step: _page, total: _lessons.length),
          Expanded(
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
              child: PageView.builder(
                controller: _pages,
                itemCount: _lessons.length + 1,
                onPageChanged: (p) => setState(() => _page = p),
                itemBuilder: (_, p) => SingleChildScrollView(
                  key: PageStorageKey(p),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                  child: p == 0
                      ? _Overview(note: widget.note, title: _title, onOpen: _go)
                      : _Step(section: _lessons[p - 1], number: p, total: _lessons.length),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _bottomBar(context),
    );
  }

  Widget _bottomBar(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final last = _page >= _lessons.length;
    final label = last
        ? 'Finish'
        : _page == 0
        ? 'Start lesson'
        : 'Next: ${_lessons[_page].title.replaceAll('`', '')}';
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              if (_page > 0) ...[
                IconButton.filledTonal(
                  tooltip: 'Previous step',
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => _go(_page - 1),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: FilledButton(
                  key: const ValueKey('lesson-next'),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                  onPressed: () => last ? Navigator.pop(context) : _go(_page + 1),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(last ? Icons.check_rounded : Icons.arrow_forward_rounded, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One segment per step, filled up to the current one.
class _StepBar extends StatelessWidget {
  const _StepBar({required this.step, required this.total});
  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Step $step of $total',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
        child: Row(
          children: [
            for (var i = 1; i <= total; i++)
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  height: 5,
                  margin: EdgeInsets.only(right: i == total ? 0 : 4),
                  decoration: BoxDecoration(
                    color: i <= step ? scheme.primary : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.section, required this.number, required this.total});
  final LessonSection section;
  final int number;
  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = lessonStyle(section.kind, scheme);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: style.color.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(style.icon, color: style.color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(style.label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: style.color)),
                  Text('Step $number of $total', style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          section.title.replaceAll('`', ''),
          style: TextStyle(fontSize: 25, height: 1.25, fontWeight: FontWeight.w800, color: scheme.onSurface),
        ),
        const SizedBox(height: 8),
        LessonSectionBody(section),
      ],
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.note, required this.title, required this.onOpen});
  final NoteDoc note;
  final String title;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final day = RegExp(r'^Day \d+').firstMatch(note.title)?[0];

    Widget stat(IconData icon, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: Colors.white),
        const SizedBox(width: 5),
        Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
      ],
    );
    String count(int n, String word) => '$n $word${n == 1 ? '' : 's'}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF4F46E5), Color(0xFF6D28D9)],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (day != null) ...[
                Text(day, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 4),
              ],
              Text(
                title,
                style: const TextStyle(fontSize: 25, height: 1.25, fontWeight: FontWeight.w800, color: Colors.white),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  if (note.lessons.isNotEmpty) stat(Icons.layers_rounded, count(note.lessons.length, 'step')),
                  stat(Icons.schedule_rounded, '${note.minutes} min'),
                  if (note.codeExamples > 0) stat(Icons.code_rounded, count(note.codeExamples, 'example')),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        LessonContent(note.intro),
        if (note.lessons.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            "What you'll cover",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: scheme.onSurface),
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < note.lessons.length; i++) _tile(scheme, i),
        ],
      ],
    );
  }

  Widget _tile(ColorScheme scheme, int i) {
    final section = note.lessons[i];
    final style = lessonStyle(section.kind, scheme);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(style.icon, color: style.color),
        title: Text(
          section.title.replaceAll('`', ''),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        subtitle: section.kind == LessonKind.concept ? null : Text(style.label),
        trailing: Text('${i + 1}', style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
        onTap: () => onOpen(i + 1),
      ),
    );
  }
}
