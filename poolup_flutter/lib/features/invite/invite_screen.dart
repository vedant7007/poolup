import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:poolup_client/poolup_client.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../../design/metro.dart';
import '../../l10n/locale_provider.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/state_views.dart';
import '../../widgets/whatsapp.dart';

final _inviteProvider = FutureProvider.autoDispose<p.InviteInfo>((ref) {
  final id = ref.watch(sessionProvider).riderId ?? 1;
  return ref.watch(repoProvider).invite(id);
});

/// Referral code, share text, what both people get, and progress.
class InviteScreen extends ConsumerWidget {
  const InviteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(_inviteProvider);
    return AppScaffold(
      title: ref.t('f_invite'),
      onRefresh: () => ref.refresh(_inviteProvider.future),
      children: [
        info.when(
          loading: () => const Column(
            children: [
              SkeletonBox(height: 150),
              SizedBox(height: Gap.s12),
              SkeletonBox(height: 110),
              SizedBox(height: Gap.s16),
              SkeletonBox(height: Gap.buttonHeight),
            ],
          ),
          error: (_, _) => SizedBox(
            height: 360,
            child: ErrorStateView(
              title: ref.t('f_load_failed'),
              onRetry: () => ref.invalidate(_inviteProvider),
            ),
          ),
          data: (i) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ref.t('f_your_code'),
                      style: AppText.sectionLabel(context),
                    ),
                    const SizedBox(height: Gap.s8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            i.code,
                            style: AppText.heroNumber(size: 36),
                          ),
                        ),
                        IconButton(
                          tooltip: ref.t('f_copied'),
                          icon: const Icon(Icons.copy_rounded),
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            Clipboard.setData(ClipboardData(text: i.code));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(ref.t('f_copied'))),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: Gap.s12),
                    Text(
                      ref.t('f_both_get', {'n': i.pointsEach}),
                      style: AppText.body(context),
                    ),
                    if (i.firstRideFuelShareFree) ...[
                      const SizedBox(height: Gap.s4),
                      Text(
                        ref.t('f_first_free'),
                        style: AppText.caption(context),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: Gap.s12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ref.t('f_progress', {'n': i.joined, 'goal': i.goal}),
                      style: AppText.headline(context),
                    ),
                    const SizedBox(height: Gap.s12),
                    ProgressBar(
                      value: i.goal == 0
                          ? 0
                          : (i.joined / i.goal).clamp(0, 1).toDouble(),
                    ),
                    if (i.joinedNames.isNotEmpty) ...[
                      const SizedBox(height: Gap.s12),
                      Wrap(
                        spacing: Gap.s8,
                        runSpacing: Gap.s8,
                        children: [
                          for (final n in i.joinedNames)
                            StatusChip(n, icon: Icons.person_outline),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: Gap.s16),
              PrimaryButton(
                label: ref.t('m_whatsapp_invite'),
                icon: Icons.chat_rounded,
                onPressed: () => shareOnWhatsApp(
                  ref.t('m_invite_msg', {
                    'code': i.code,
                    'n': i.pointsEach,
                    'link': appLink(),
                  }),
                  fallbackMessage: ref.t('m_whatsapp_failed'),
                ),
              ),
              const SizedBox(height: Gap.s12),
              SecondaryButton(
                label: ref.t('f_share_invite'),
                icon: Icons.share_outlined,
                onPressed: () => SharePlus.instance.share(
                  ShareParams(text: i.shareText),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
