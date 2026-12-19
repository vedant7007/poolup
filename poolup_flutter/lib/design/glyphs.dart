import 'package:flutter/material.dart';

import 'metro.dart';

/// Server data still carries emoji icons (badges, rewards). Show them as
/// Material glyphs in the Metro style instead.
IconData glyphFor(String icon) => switch (icon) {
  '🚀' => Icons.rocket_launch_rounded,
  '🔥' => Icons.local_fire_department_rounded,
  '🏆' => Icons.emoji_events_rounded,
  '✅' => Icons.verified_rounded,
  '🧑‍✈️' => Icons.airline_seat_recline_normal_rounded,
  '🎓' => Icons.school_rounded,
  '🌱' => Icons.eco_rounded,
  '🌅' => Icons.wb_twilight_rounded,
  '⛽' => Icons.local_gas_station_rounded,
  '☕' => Icons.local_cafe_rounded,
  '🚇' => Icons.directions_subway_rounded,
  '⚡' => Icons.bolt_rounded,
  '👕' => Icons.checkroom_rounded,
  '🚗' => Icons.directions_car_rounded,
  '💰' => Icons.savings_rounded,
  '🎁' => Icons.redeem_rounded,
  '🥇' || '🥈' || '🥉' => Icons.military_tech_rounded,
  '📊' => Icons.insights_rounded,
  '🔍' => Icons.search_rounded,
  '👥' => Icons.groups_rounded,
  '🏛️' => Icons.account_balance_rounded,
  '💸' => Icons.payments_rounded,
  '🤝' => Icons.handshake_rounded,
  '📬' => Icons.inbox_rounded,
  '🧾' => Icons.receipt_long_rounded,
  '🧭' => Icons.explore_rounded,
  '🌿' => Icons.eco_rounded,
  '💚' => Icons.favorite_rounded,
  _ => Icons.star_rounded,
};

/// Glyph in a tinted circle with a hairline ring.
class GlyphBadge extends StatelessWidget {
  const GlyphBadge(
    this.icon, {
    super.key,
    this.color = M.primaryGreen,
    this.size = 44,
    this.dimmed = false,
  });

  /// Emoji string from the server or any key [glyphFor] knows.
  final String icon;
  final Color color;
  final double size;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final c = dimmed ? M.textMuted : color;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.withAlpha(28),
        shape: BoxShape.circle,
        border: Border.all(color: c.withAlpha(100)),
      ),
      child: Icon(glyphFor(icon), color: c, size: size * 0.5),
    );
  }
}
