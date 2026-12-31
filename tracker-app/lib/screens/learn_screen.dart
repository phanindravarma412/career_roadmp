import 'package:flutter/material.dart';

import '../models/notes.dart';
import '../state/app_state.dart';
import '../widgets/sync_status.dart';
import 'guides_screen.dart';
import 'note_screen.dart';

/// Notes from `<subject>/learn/*.md`, grouped by subject, plus the guides.
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final groups = NoteDoc.grouped(state.learnNotes);

    Widget label(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(fontSize: 12, letterSpacing: 0.8, fontWeight: FontWeight.w700, color: scheme.primary),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Learn'), actions: const [SyncButton()]),
      body: RefreshIndicator(
        onRefresh: () => syncWithFeedback(context),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            if (groups.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No notes yet. They appear here after Claude writes them and you push.'),
              ),
            for (final entry in groups.entries) ...[
              label('${entry.value.first.subjectName} notes (${entry.value.length})'),
              for (final note in entry.value) _NoteCard(note: note),
            ],
            label('How to prepare'),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: scheme.tertiaryContainer,
                  child: Icon(Icons.menu_book_rounded, color: scheme.onTertiaryContainer),
                ),
                title: const Text('Preparation guides', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${state.plan.guides.length} guides: DSA, React, SQL, interviews...'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GuidesScreen())),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note});
  final NoteDoc note;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sections = note.sections.where((s) => !s.toLowerCase().contains('mistake') && !s.toLowerCase().contains('interview'));
    // "Day 3 - Arrays, objects" -> badge "Day 3", title "Arrays, objects".
    final m = RegExp(r'^(Day \d+)\s*[-:]\s*(.+)$').firstMatch(note.title);
    final badge = m?[1] ?? (note.number == null ? '' : '#${int.parse(note.number!)}');
    final title = m?[2] ?? note.title;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NoteScreen(note: note))),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(14)),
                child: Text(
                  badge,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: scheme.onPrimaryContainer),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(
                      sections.join(' · ').replaceAll('`', ''),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
