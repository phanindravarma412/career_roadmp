import 'dart:convert';

import 'package:http/http.dart' as http;

import 'repo_sync.dart';

/// The progress kept in the repo at `progress/progress.json`, in the same
/// shape as the app's backup, so a backup can be committed as-is.
class ProgressData {
  ProgressData({required this.done, this.startDate, this.goal});

  /// taskId -> ISO date it was ticked ('' when back-filled at onboarding).
  final Map<String, String> done;
  final String? startDate;
  final String? goal;

  static ProgressData? tryParse(String? json) {
    if (json == null || json.trim().isEmpty) return null;
    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      return ProgressData(
        done: (map['done'] as Map<String, dynamic>? ?? {}).map((k, v) => MapEntry(k, v as String)),
        startDate: map['startDate'] as String?,
        goal: map['goal'] as String?,
      );
    } catch (_) {
      return null;
    }
  }

  /// Stable output (sorted keys) so an unchanged file is byte-identical and
  /// git diffs show only the ticks that changed.
  String encode() {
    final keys = done.keys.toList()..sort();
    return '${const JsonEncoder.withIndent('  ').convert({
      'version': 1,
      'startDate': startDate,
      'goal': goal,
      'done': {for (final k in keys) k: done[k]},
    })}\n';
  }
}

/// Three-way merge of ticked tasks.
///
/// [base] is what this phone and GitHub last agreed on. Ticks added on the
/// phone since then are added to [remote]; ticks removed on the phone are
/// removed from it. Everything else comes from [remote], so changes pushed
/// from the laptop are kept. With no [base] (first sync on this phone) it
/// takes the union, so nothing is ever dropped.
Map<String, String> mergeDone({
  required Map<String, String>? base,
  required Map<String, String> local,
  required Map<String, String> remote,
}) {
  final out = Map<String, String>.of(remote);
  if (base == null) {
    local.forEach((k, v) => out.putIfAbsent(k, () => v));
    return out;
  }
  local.forEach((k, v) {
    if (!base.containsKey(k)) out[k] = v;
  });
  for (final k in base.keys) {
    if (!local.containsKey(k)) out.remove(k);
  }
  return out;
}

class ProgressConflict implements Exception {}

/// Reads and writes `progress/progress.json` through GitHub's contents API.
/// Needs a fine-grained token with "Contents: read and write" on the repo.
class ProgressClient {
  ProgressClient({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  Map<String, String> _headers(String token) => {
    'Accept': 'application/vnd.github+json',
    'Authorization': 'Bearer $token',
    'User-Agent': 'roadmap-tracker-app',
  };

  String _url(String repo) => 'https://api.github.com/repos/$repo/contents/${RepoSnapshot.progressPath}';

  void _check(http.Response res) {
    if (res.statusCode == 401) throw SyncException('GitHub token rejected. Check it in Settings.');
    if (res.statusCode == 403) throw SyncException('Token can\'t write to this repo (needs Contents: write).');
    if (res.statusCode == 409 || res.statusCode == 422) throw ProgressConflict();
  }

  /// The file's blob sha and text, or nulls when it doesn't exist yet.
  Future<({String? sha, String? text})> read({
    required String repo,
    required String branch,
    required String token,
  }) async {
    final http.Response res;
    try {
      res = await _client
          .get(Uri.parse('${_url(repo)}?ref=$branch'), headers: _headers(token))
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      throw SyncException('No connection to GitHub');
    }
    if (res.statusCode == 404) return (sha: null, text: null);
    _check(res);
    if (res.statusCode != 200) throw SyncException('GitHub error ${res.statusCode}');
    final map = jsonDecode(res.body) as Map<String, dynamic>;
    final b64 = (map['content'] as String? ?? '').replaceAll('\n', '');
    return (sha: map['sha'] as String?, text: utf8.decode(base64.decode(b64)));
  }

  /// Creates or updates the file. [sha] must be the current blob sha (null to
  /// create); a stale sha throws [ProgressConflict].
  Future<void> write({
    required String repo,
    required String branch,
    required String token,
    required String text,
    required String? sha,
    required String message,
  }) async {
    final http.Response res;
    try {
      res = await _client
          .put(
            Uri.parse(_url(repo)),
            headers: _headers(token),
            body: jsonEncode({
              'message': message,
              'content': base64.encode(utf8.encode(text)),
              'branch': branch,
              'sha': ?sha,
            }),
          )
          .timeout(const Duration(seconds: 20));
    } catch (_) {
      throw SyncException('No connection to GitHub');
    }
    _check(res);
    if (res.statusCode != 200 && res.statusCode != 201) throw SyncException('GitHub error ${res.statusCode}');
  }
}
