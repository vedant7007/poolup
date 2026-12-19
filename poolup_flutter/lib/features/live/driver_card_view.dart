import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:poolup_client/poolup_client.dart' as p;

import '../../design/metro.dart';
import '../../l10n/locale_provider.dart';
import '../../theme/app_theme.dart';

/// Driver details a rider sees before and during a live ride.
class DriverCardView extends ConsumerWidget {
  const DriverCardView({super.key, required this.card});
  final p.DriverCard card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicle = [
      card.vehicleColour,
      card.vehicleMake,
      card.vehicleModel,
    ].whereType<String>().join(' ');
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AvatarInitials(card.name),
              const SizedBox(width: Gap.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(card.name, style: AppText.headline(context)),
                    Text(
                      [
                        if (card.rating > 0) card.rating.toStringAsFixed(1),
                        ref.t('f_rides', {'n': card.totalRides}),
                        if (card.orgName != null) card.orgName!,
                      ].join('  ·  '),
                      style: AppText.caption(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (vehicle.isNotEmpty || card.plateNumber != null) ...[
            const SizedBox(height: Gap.s12),
            Text(vehicle, style: AppText.body(context)),
            if (card.plateNumber != null)
              Text(
                card.plateNumber!,
                style: AppText.label(context).copyWith(color: M.secondary),
              ),
          ],
          const SizedBox(height: Gap.s12),
          Wrap(
            spacing: Gap.s8,
            runSpacing: Gap.s8,
            children: [
              if (card.licenceVerified)
                StatusChip(
                  ref.t('f_licence_ok'),
                  icon: Icons.badge_outlined,
                ),
              if (card.orgVerified)
                StatusChip(
                  ref.t('f_org_ok'),
                  icon: Icons.verified_outlined,
                ),
              StatusChip(
                ref.t('f_safety_score', {'n': card.safetyScore}),
                icon: Icons.shield_outlined,
                color: card.safetyScore >= 80 ? M.primaryInk : M.warning,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
