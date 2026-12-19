import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../design/metro.dart';
import 'strings.dart';

export 'strings.dart' show AppLang, tr;

const _prefsKey = 'poolup_lang';

AppLang _parse(String? code) => switch (code) {
  'te' => AppLang.te,
  'hi' => AppLang.hi,
  _ => AppLang.en,
};

class LangNotifier extends Notifier<AppLang> {
  @override
  AppLang build() {
    _restore();
    return _parse(PlatformDispatcher.instance.locale.languageCode);
  }

  Future<void> _restore() async {
    final saved = (await SharedPreferences.getInstance()).getString(_prefsKey);
    if (saved != null && ref.mounted) state = _parse(saved);
  }

  Future<void> set(AppLang lang) async {
    state = lang;
    await (await SharedPreferences.getInstance()).setString(_prefsKey, lang.name);
  }

  /// EN → తె → हि → EN
  Future<void> cycle() =>
      set(AppLang.values[(state.index + 1) % AppLang.values.length]);
}

final langProvider = NotifierProvider<LangNotifier, AppLang>(LangNotifier.new);

extension TrX on WidgetRef {
  /// `ref.t('your_line')` — watches [langProvider], so call it in build().
  String t(String key, [Map<String, Object> args = const {}]) =>
      tr(key, watch(langProvider), args);
}

/// Language code for the voice reminder / TTS endpoint.
String voiceCode(AppLang lang) => lang.name;

/// Font families for ThemeData `fontFamilyFallback` so Telugu and Devanagari
/// glyphs render on web (Space Grotesk / Unbounded are Latin-only).
List<String> scriptFallbacks() => [
  GoogleFonts.notoSansTelugu().fontFamily!,
  GoogleFonts.notoSansDevanagari().fontFamily!,
];

/// Tap to cycle EN → తె → हि. 48px tap target.
class LangChip extends ConsumerWidget {
  const LangChip({super.key});

  static const _labels = {AppLang.en: 'EN', AppLang.te: 'తె', AppLang.hi: 'हि'};
  static const _names = {
    AppLang.en: 'English',
    AppLang.te: 'తెలుగు',
    AppLang.hi: 'हिंदी',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(langProvider);
    return Semantics(
      button: true,
      label: 'Language: ${_names[lang]}',
      child: InkWell(
        onTap: () => ref.read(langProvider.notifier).cycle(),
        borderRadius: BorderRadius.circular(99),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Center(
            child: ExcludeSemantics(
              child: SignalChip(_labels[lang]!, color: M.info),
            ),
          ),
        ),
      ),
    );
  }
}
