import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design/metro.dart';
import '../../l10n/locale_provider.dart';
import '../../theme/app_theme.dart';

/// Big "Ask PoolUp" mic button that opens the voice assistant.
class VoiceFab extends ConsumerWidget {
  const VoiceFab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Semantics(
      button: true,
      label: ref.t('k_fab_hint'),
      child: Tooltip(
        message: ref.t('k_fab_hint'),
        child: Material(
          color: M.primary,
          elevation: 6,
          shadowColor: Colors.black.withValues(alpha: 0.3),
          shape: const StadiumBorder(),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => context.push('/voice'),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 60, minWidth: 60),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Gap.s16 + 2,
                  vertical: Gap.s12,
                ),
                child: ExcludeSemantics(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.mic_rounded, color: M.onPrimary, size: 28),
                      const SizedBox(width: Gap.s8),
                      Text(
                        ref.t('k_fab'),
                        style: AppText.label(context).copyWith(
                          color: M.onPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
