import 'package:serverpod/serverpod.dart';

import '../../generated/protocol.dart';
import 'fallback.dart';
import 'language.dart';
import 'llm_client.dart';
import 'prompt.dart';
import 'tools.dart';

/// One stored turn of conversation history.
typedef Turn = ({String role, String text});

/// Shared conversational brain for the app, WhatsApp and phone calls.
///
/// CONTRACT (do not change the signature): every channel calls [reply].
/// A tool-use loop against the language model, with a rule-based
/// fallback when the model is not configured or does not answer.
class AssistantBrain {
  /// How many earlier turns the model sees.
  static const historyTurns = 8;

  /// Stored text is cut to this length.
  static const maxStoredChars = 500;

  /// Test hook: replaces the HTTP call to the language model.
  static LlmPost? debugPost;

  static Future<AssistantReply> reply(
    Session session, {
    required int riderId,
    required String text,
    String language = 'en',
    double? lat,
    double? lng,
    String channel = 'app',
  }) async {
    final hint = Lang.supported.contains(language) ? language : 'en';
    final input = text.trim();
    final lang = Lang.detect(input, hint: hint);
    try {
      final rider = await Rider.db.findById(session, riderId);
      if (rider == null) {
        return AssistantReply(
          text: Fallback.noAccountText(lang),
          language: lang,
          sosRaised: false,
        );
      }
      final ctx = ToolContext(
        session: session,
        rider: rider,
        channel: channel,
        nowUtc: DateTime.now().toUtc(),
        lat: lat,
        lng: lng,
      );
      final history = await _loadHistory(session, riderId, channel);

      // Danger words raise SOS before anything else, model or not.
      if (Emergency.detect(input)) {
        try {
          await AssistantTools.raiseSos(ctx, note: input);
        } catch (e) {
          session.log('assistant SOS failed: $e', level: LogLevel.error);
          ctx.sosRaised = true;
          ctx.action = 'open_sos';
        }
      }
      await _store(session, riderId, channel, 'user', input);

      final key = session.passwords['llmApiKey'];
      final model = session.passwords['llmModel'];
      final cap = int.tryParse(session.passwords['llmDailyLimit'] ?? '');
      final allowed =
          debugPost != null || LlmBudget.take(riderId, serverLimit: cap);
      if (!allowed) {
        session.log(
          'assistant daily model budget reached, using fallback',
          level: LogLevel.warning,
        );
      }
      final post =
          debugPost ??
          (key == null || key.isEmpty || !allowed ? null : httpLlmPost(key));
      final system = Prompt.build(
        PromptContext(
          riderName: rider.name,
          isDriver: rider.vehicle != VehicleType.none,
          vehicle: rider.vehicle.name,
          homeLabel: rider.homeLabel,
          workLabel: rider.workLabel,
          channel: channel,
          language: lang,
          romanized: Lang.isRomanized(input),
          nowUtc: ctx.nowUtc,
          lat: lat,
          lng: lng,
          sosAlreadyRaised: ctx.sosRaised,
          sosSummary: ctx.sosResult?['whatHappened'] as String?,
        ),
      );
      final lastAssistant = history.reversed
          .where((t) => t.role == 'assistant')
          .map((t) => t.text)
          .firstOrNull;

      final answer = await converse(
        post: post,
        model: model == null || model.isEmpty ? LlmConfig.defaultModel : model,
        system: system,
        history: history,
        userText: input.isEmpty ? '...' : input,
        tools: AssistantTools.schemas,
        runTool: (name, args) => AssistantTools.run(ctx, name, args),
        fallback: () => Fallback.reply(
          ctx,
          text: input,
          lang: lang,
          lastAssistant: lastAssistant,
        ),
        onError: (e) => session.log(
          'assistant model call failed: $e',
          level: LogLevel.warning,
        ),
      );
      // An emergency answer must always point to 112.
      final out = ctx.sosRaised && !answer.contains('112')
          ? '${Fallback.emergencyText(lang)} $answer'
          : answer;

      await _store(session, riderId, channel, 'assistant', out);
      return AssistantReply(
        text: out,
        language: lang,
        action: ctx.action,
        actionArg: ctx.actionArg,
        sosRaised: ctx.sosRaised,
      );
    } catch (e, st) {
      session.log(
        'assistant reply failed: $e',
        level: LogLevel.error,
        stackTrace: st,
      );
      final sos = Emergency.detect(input);
      return AssistantReply(
        text: sos ? Fallback.emergencyText(lang) : Fallback.sorryText(lang),
        language: lang,
        action: sos ? 'open_sos' : null,
        sosRaised: false,
      );
    }
  }

  /// One turn: the model with tools when available, else [fallback].
  /// Never throws as long as [fallback] does not.
  static Future<String> converse({
    required LlmPost? post,
    required String model,
    required String system,
    required List<Turn> history,
    required String userText,
    required List<Map<String, dynamic>> tools,
    required ToolRunner runTool,
    required Future<String> Function() fallback,
    void Function(Object error)? onError,
  }) async {
    if (post == null) return fallback();
    try {
      final r = await runToolLoop(
        post: post,
        model: model,
        system: system,
        messages: buildMessages(history, userText),
        tools: tools,
        runTool: runTool,
      );
      final t = Prompt.clean(r.text);
      if (t.isNotEmpty) return t;
      onError?.call('empty answer');
    } catch (e) {
      onError?.call(e);
    }
    // Safety net: a plain conversational reply with no tools, so the
    // rider still hears a real answer instead of a canned line.
    try {
      final res = await post({
        'model': model,
        'max_tokens': LlmConfig.maxTokens,
        'system': system,
        'messages': buildMessages(history, userText),
      });
      final t = Prompt.clean(responseText(res));
      if (t.isNotEmpty) return t;
      onError?.call('plain retry empty: stop=${res['stop_reason']}');
    } catch (e) {
      onError?.call('plain retry failed: $e');
    }
    return fallback();
  }

  /// History plus the new user turn as Messages API messages: roles
  /// alternate, the first is the user, empty turns are dropped and
  /// back-to-back turns of the same role are joined.
  static List<Map<String, dynamic>> buildMessages(
    List<Turn> history,
    String userText,
  ) {
    final out = <Map<String, dynamic>>[];
    for (final t in [...history, (role: 'user', text: userText)]) {
      final text = t.text.trim();
      final role = t.role == 'assistant' ? 'assistant' : 'user';
      if (text.isEmpty) continue;
      if (out.isEmpty && role != 'user') continue;
      if (out.isNotEmpty && out.last['role'] == role) {
        out.last['content'] = '${out.last['content']}\n$text';
      } else {
        out.add({'role': role, 'content': text});
      }
    }
    return out;
  }

  static Future<List<Turn>> _loadHistory(
    Session session,
    int riderId,
    String channel,
  ) async {
    final rows = await AssistantMessage.db.find(
      session,
      where: (t) => t.riderId.equals(riderId) & t.channel.equals(channel),
      orderBy: (t) => t.id.desc(),
      limit: historyTurns,
    );
    return [
      for (final m in rows.reversed) (role: m.role, text: m.text),
    ];
  }

  static Future<void> _store(
    Session session,
    int riderId,
    String channel,
    String role,
    String text,
  ) async {
    if (text.isEmpty) return;
    try {
      await AssistantMessage.db.insertRow(
        session,
        AssistantMessage(
          riderId: riderId,
          channel: channel,
          role: role,
          text: text.length > maxStoredChars
              ? text.substring(0, maxStoredChars)
              : text,
          createdAt: DateTime.now().toUtc(),
        ),
      );
    } catch (e) {
      session.log('assistant memory write failed: $e', level: LogLevel.warning);
    }
  }
}
