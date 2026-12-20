/// Minimal client for the language model's Messages API with a tool-use
/// loop. The HTTP call is injectable ([LlmPost]) so the loop is unit
/// tested with a fake model and never touches the network in tests.
library;

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Sends one Messages API request body and returns the decoded response.
/// Throws on network errors, timeouts and non-200 answers.
typedef LlmPost =
    Future<Map<String, dynamic>> Function(
      Map<String, dynamic> body,
    );

/// Runs one tool and returns its result as text (usually JSON).
typedef ToolRunner =
    Future<String> Function(
      String name,
      Map<String, dynamic> input,
    );

class LlmException implements Exception {
  final String message;
  final int? status;
  LlmException(this.message, {this.status});
  @override
  String toString() => 'LlmException($status): $message';
}

class LlmConfig {
  static const endpoint = 'https://api.anthropic.com/v1/messages';
  static const apiVersion = '2023-06-01';

  /// Default model; override with the `llmModel` password.
  static const defaultModel = 'claude-haiku-5-5';
  static const maxTokens = 1024;
  static const timeout = Duration(seconds: 20);
  static const maxIterations = 4;
}

/// Keeps model usage small so the API credit lasts: a daily cap per
/// rider and for the whole server (override the server cap with the
/// `llmDailyLimit` password). Over the cap the assistant answers with
/// the rule-based fallback instead.
class LlmBudget {
  static const perRiderPerDay = 40;
  static const defaultServerPerDay = 400;
  static String _day = '';
  static int _total = 0;
  static final Map<int, int> _byRider = {};

  static bool take(int riderId, {int? serverLimit}) {
    final today = DateTime.now().toUtc().toIso8601String().substring(0, 10);
    if (today != _day) {
      _day = today;
      _total = 0;
      _byRider.clear();
    }
    final limit = serverLimit ?? defaultServerPerDay;
    final mine = _byRider[riderId] ?? 0;
    if (_total >= limit || mine >= perRiderPerDay) return false;
    _total++;
    _byRider[riderId] = mine + 1;
    return true;
  }

  static int get usedToday => _total;
}

/// The real HTTP transport. One quick retry on overload or rate limit
/// when the first attempt failed fast, so a phone caller is not kept
/// waiting long.
LlmPost httpLlmPost(String apiKey, {http.Client? client}) {
  return (body) async {
    final c = client ?? http.Client();
    try {
      for (var attempt = 0; ; attempt++) {
        final started = DateTime.now();
        final res = await c
            .post(
              Uri.parse(LlmConfig.endpoint),
              headers: {
                'x-api-key': apiKey,
                'anthropic-version': LlmConfig.apiVersion,
                'content-type': 'application/json',
              },
              body: jsonEncode(body),
            )
            .timeout(LlmConfig.timeout);
        if (res.statusCode == 200) {
          final decoded = jsonDecode(utf8.decode(res.bodyBytes));
          if (decoded is Map<String, dynamic>) return decoded;
          throw LlmException('Unexpected response shape');
        }
        final retryable = const {429, 500, 502, 503, 529}.contains(
          res.statusCode,
        );
        final fast = DateTime.now().difference(started).inSeconds < 4;
        if (retryable && fast && attempt == 0) {
          await Future<void>.delayed(const Duration(milliseconds: 700));
          continue;
        }
        final text = res.body.length > 300
            ? res.body.substring(0, 300)
            : res.body;
        throw LlmException(text, status: res.statusCode);
      }
    } finally {
      if (client == null) c.close();
    }
  };
}

/// Outcome of a conversation turn with tools.
class LoopResult {
  final String text;

  /// Names of the tools called, in order (for logs and tests).
  final List<String> toolCalls;
  final int iterations;
  const LoopResult(this.text, this.toolCalls, this.iterations);
}

/// Text blocks of a response joined together.
String responseText(Map<String, dynamic> response) {
  final content = response['content'];
  if (content is! List) return '';
  return [
    for (final b in content)
      if (b is Map && b['type'] == 'text' && b['text'] is String)
        b['text'] as String,
  ].join(' ').trim();
}

/// Calls the model, runs every tool it asks for, feeds results back and
/// repeats until it answers in text (at most [maxIterations] calls). On
/// the last call tools are switched off so the model must answer.
Future<LoopResult> runToolLoop({
  required LlmPost post,
  required String model,
  required String system,
  required List<Map<String, dynamic>> messages,
  required List<Map<String, dynamic>> tools,
  required ToolRunner runTool,
  int maxIterations = LlmConfig.maxIterations,
  int maxTokens = LlmConfig.maxTokens,
}) async {
  final convo = [...messages];
  final calls = <String>[];
  final spoken = <String>[];
  for (var i = 1; i <= maxIterations; i++) {
    final last = i == maxIterations;
    final body = <String, dynamic>{
      'model': model,
      'max_tokens': maxTokens,
      'system': system,
      'messages': convo,
      // Cache the long, unchanging tool list so repeat turns cost less.
      if (tools.isNotEmpty)
        'tools': [
          ...tools.take(tools.length - 1),
          {
            ...tools.last,
            'cache_control': {'type': 'ephemeral'},
          },
        ],
      if (tools.isNotEmpty && last) 'tool_choice': {'type': 'none'},
    };
    final res = await post(body);
    final content = res['content'];
    if (content is! List) throw LlmException('Response has no content');
    final uses = [
      for (final b in content)
        if (b is Map && b['type'] == 'tool_use') b,
    ];
    final said = responseText(res).trim();
    if (said.isNotEmpty) spoken.add(said);
    if (res['stop_reason'] != 'tool_use' || uses.isEmpty) {
      if (said.isNotEmpty) return LoopResult(said, calls, i);
      // The model sometimes ends with no text after tool results because
      // it already said "let me check". Ask once more, tools off, with a
      // nudge to tell the rider what it found.
      if (tools.isNotEmpty) {
        final nudged = [...convo];
        final tail = nudged.isEmpty ? null : nudged.last;
        if (tail != null && tail['role'] == 'user' && tail['content'] is List) {
          nudged[nudged.length - 1] = {
            'role': 'user',
            'content': [
              ...(tail['content'] as List),
              {
                'type': 'text',
                'text':
                    '(Now tell the rider what you found, in plain spoken '
                    'words, and give the next step.)',
              },
            ],
          };
        }
        final again = await post({
          ...body,
          'messages': nudged,
          'tool_choice': {'type': 'none'},
        });
        final t = responseText(again).trim();
        if (t.isNotEmpty) return LoopResult(t, calls, i + 1);
      }
      if (spoken.isNotEmpty) return LoopResult(spoken.last, calls, i);
      final kinds = [
        for (final b in content)
          if (b is Map) '${b['type']}',
      ].join(',');
      throw LlmException(
        'no text: stop=${res['stop_reason']} blocks=[$kinds] iter=$i',
      );
    }
    convo.add({'role': 'assistant', 'content': content});
    final results = <Map<String, dynamic>>[];
    for (final u in uses) {
      final name = '${u['name']}';
      calls.add(name);
      final rawInput = u['input'];
      final input = rawInput is Map
          ? Map<String, dynamic>.from(rawInput)
          : <String, dynamic>{};
      String out;
      var isError = false;
      try {
        out = await runTool(name, input);
      } catch (e) {
        var why = '$e'.replaceFirst(RegExp(r'^\w*Exception:?\s*'), '');
        if (why.length > 160) why = why.substring(0, 160);
        out = jsonEncode({
          'ok': false,
          'error': why.isEmpty ? 'Tool failed' : why,
          'note': 'Explain this simply to the rider and offer the next step.',
        });
        isError = true;
      }
      results.add({
        'type': 'tool_result',
        'tool_use_id': u['id'],
        'content': out,
        if (isError) 'is_error': true,
      });
    }
    if (i == maxIterations - 1) {
      // One call left: tell the model to stop looking things up and talk.
      results.add({
        'type': 'text',
        'text':
            '(Answer the rider now in plain spoken words using what you '
            'have. Do not call any more tools.)',
      });
    }
    convo.add({'role': 'user', 'content': results});
  }
  // The model kept asking for tools. Use anything it said along the way,
  // else one last call that must answer in words.
  if (spoken.isNotEmpty) return LoopResult(spoken.last, calls, maxIterations);
  final last = convo.last;
  if (last['role'] == 'user' && last['content'] is List) {
    final c = [...(last['content'] as List)];
    if (!c.any((b) => b is Map && b['type'] == 'text')) {
      c.add({
        'type': 'text',
        'text': '(Answer the rider now in plain spoken words. No tools.)',
      });
      convo[convo.length - 1] = {'role': 'user', 'content': c};
    }
  }
  final fin = await post({
    'model': model,
    'max_tokens': maxTokens,
    'system': system,
    'messages': convo,
    if (tools.isNotEmpty) 'tools': tools,
    if (tools.isNotEmpty) 'tool_choice': {'type': 'none'},
  });
  final t = responseText(fin).trim();
  if (t.isNotEmpty) return LoopResult(t, calls, maxIterations + 1);
  throw LlmException(
    'no text after tools ${calls.join(',')} stop=${fin['stop_reason']}',
  );
}
