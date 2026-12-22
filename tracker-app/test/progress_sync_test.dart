import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:roadmap_tracker/services/progress_sync.dart';
import 'package:roadmap_tracker/services/repo_sync.dart';
import 'package:roadmap_tracker/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A fake GitHub repo: branch head, tree, raw files and the contents API.
class FakeRepo {
  FakeRepo(this.files);
  final Map<String, String> files;
  int commitNo = 1;
  int writes = 0;
  final messages = <String>[];

  String get commit => 'c$commitNo';
  String sha(String text) => text.hashCode.toRadixString(16);

  /// A change pushed from the laptop.
  void laptopEdit(void Function(ProgressData p) edit) {
    final p = ProgressData.tryParse(files[RepoSnapshot.progressPath])!;
    edit(p);
    files[RepoSnapshot.progressPath] = p.encode();
    commitNo++;
  }

  ProgressData get progress => ProgressData.tryParse(files[RepoSnapshot.progressPath])!;

  late final client = MockClient((req) async {
    final url = req.url.toString();
    const contents = 'https://api.github.com/repos/me/repo/contents/progress/progress.json';
    if (url.startsWith(contents)) {
      expect(req.headers['Authorization'], 'Bearer tok');
      final current = files[RepoSnapshot.progressPath];
      if (req.method == 'GET') {
        if (current == null) return http.Response('', 404);
        return http.Response(jsonEncode({'sha': sha(current), 'content': base64.encode(utf8.encode(current))}), 200);
      }
      final body = jsonDecode(req.body) as Map<String, dynamic>;
      if (current != null && body['sha'] != sha(current)) return http.Response('', 409);
      files[RepoSnapshot.progressPath] = utf8.decode(base64.decode(body['content'] as String));
      messages.add(body['message'] as String);
      writes++;
      commitNo++;
      return http.Response('{}', 200);
    }
    if (url.endsWith('/branches/main')) return http.Response(jsonEncode({'commit': {'sha': commit}}), 200);
    if (url.contains('/git/trees/')) {
      return http.Response(
        jsonEncode({
          'tree': [
            for (final e in files.entries) {'path': e.key, 'type': 'blob', 'sha': sha(e.value)},
          ],
        }),
        200,
      );
    }
    const raw = 'https://raw.githubusercontent.com/me/repo/';
    if (url.startsWith(raw)) {
      final path = Uri.decodeFull(url.substring(raw.length).split('/').skip(1).join('/'));
      return http.Response.bytes(utf8.encode(files[path]!), 200);
    }
    return http.Response('not found', 404);
  });
}

void main() {
  final planText = File('assets/repo/plan/daily-plan.md').readAsStringSync();
  final logText = File('assets/repo/plan/progress-log.md').readAsStringSync();

  group('mergeDone', () {
    test('first sync takes the union', () {
      expect(
        mergeDone(base: null, local: {'a': '1', 'b': '2'}, remote: {'b': '9', 'c': '3'}),
        {'a': '1', 'b': '9', 'c': '3'},
      );
    });

    test('keeps laptop changes and applies phone ticks and unticks', () {
      final base = {'a': '1', 'b': '2'};
      final local = {'a': '1', 'p': '5'}; // phone unticked b, ticked p
      final remote = {'a': '1', 'b': '2', 'l': '6'}; // laptop ticked l
      expect(mergeDone(base: base, local: local, remote: remote), {'a': '1', 'p': '5', 'l': '6'});
    });
  });

  group('progress on GitHub', () {
    late FakeRepo repo;

    Future<AppState> makeState({String? token = 'tok', Map<String, Object> prefs = const {}}) async {
      SharedPreferences.setMockInitialValues({
        'onboarded': true,
        'repo': 'me/repo',
        'githubToken': ?token,
        ...prefs,
      });
      final p = await SharedPreferences.getInstance();
      return AppState.fromSnapshot(
        RepoSnapshot(files: {'plan/daily-plan.md': planText, 'plan/progress-log.md': logText}),
        prefs: p,
        sync: GitHubSync(client: repo.client),
        progressClient: ProgressClient(client: repo.client),
        clock: () => DateTime(2026, 12, 21, 10),
      );
    }

    setUp(() {
      repo = FakeRepo({
        'plan/daily-plan.md': planText,
        'plan/progress-log.md': logText,
        RepoSnapshot.progressPath: ProgressData(
          done: {'old-1': '2026-11-08', 'old-2': '2026-11-09'},
          startDate: '2026-11-08',
          goal: 'Senior role',
        ).encode(),
      });
    });

    test('a fresh install loads progress from GitHub', () async {
      final state = await makeState(token: null);
      await state.syncNow();
      expect(state.exportBackup(), contains('old-2'));
      expect(state.startDate, DateTime(2026, 11, 8));
      expect(state.goal, 'Senior role');
      expect(repo.writes, 0);
    });

    test('first sync keeps ticks that exist only on the phone', () async {
      final state = await makeState(prefs: {'done': jsonEncode({'phone-1': '2026-12-20'})});
      await state.syncNow();
      expect(repo.progress.done.keys, containsAll(['old-1', 'old-2', 'phone-1']));
      expect(state.hasUnsavedProgress, isFalse);
    });

    test('a tick is saved to GitHub and a laptop change comes back', () async {
      final state = await makeState();
      await state.syncNow();
      final task = state.plan.days.firstWhere((d) => d.tasks.isNotEmpty).tasks.first;
      await state.toggle(task);
      await state.pushProgress();
      expect(repo.progress.done[task.id], '2026-12-21');
      expect(repo.messages.last, 'Progress from phone: +1 task');

      repo.laptopEdit((p) => p.done['laptop-1'] = '2026-12-21');
      await state.syncNow();
      expect(state.exportBackup(), contains('laptop-1'));
      expect(state.isDone(task), isTrue);
    });

    test('an untick on the phone removes it on GitHub, laptop changes survive a conflict', () async {
      final state = await makeState();
      await state.syncNow();
      final task = state.plan.days.firstWhere((d) => d.tasks.isNotEmpty).tasks.first;
      await state.toggle(task);
      await state.pushProgress();

      await state.toggle(task); // untick
      repo.laptopEdit((p) => p.done['laptop-2'] = '2026-12-21'); // GitHub moved meanwhile
      await state.pushProgress();
      expect(repo.progress.done.containsKey(task.id), isFalse);
      expect(repo.progress.done.containsKey('laptop-2'), isTrue);
      expect(state.isDone(task), isFalse);
    });

    test('without a token ticks stay local and nothing is written', () async {
      final state = await makeState(token: null);
      await state.syncNow();
      final task = state.plan.days.firstWhere((d) => d.tasks.isNotEmpty).tasks.first;
      await state.toggle(task);
      await state.pushProgress();
      expect(repo.writes, 0);
      expect(state.hasUnsavedProgress, isTrue);

      // A later sync still merges in GitHub's changes without losing the tick.
      repo.laptopEdit((p) => p.done['laptop-3'] = '2026-12-21');
      await state.syncNow();
      expect(state.isDone(task), isTrue);
      expect(state.exportBackup(), contains('laptop-3'));
    });

    test('notes in <subject>/learn are synced', () async {
      repo.files['js-ts/learn/01-variables.md'] = '# Day 1 - Variables';
      repo.files['js-ts/programs/01.js'] = 'x';
      final state = await makeState(token: null);
      await state.syncNow();
      expect(state.learnNotes.keys, ['js-ts/learn/01-variables.md']);
    });
  });
}
