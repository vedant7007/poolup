/// Pure helpers for rider identity: phones, referral codes, org emails and
/// crew names. No database access, so everything here is unit-testable.
library;

import 'dart:math' as math;

class Identity {
  /// Keeps digits only and drops a leading 91 / 0 so "+91 90000 00001",
  /// "09000000001" and "9000000001" are the same rider.
  static String normalizePhone(String phone) {
    var d = phone.replaceAll(RegExp(r'\D'), '');
    if (d.length == 12 && d.startsWith('91')) d = d.substring(2);
    if (d.length == 11 && d.startsWith('0')) d = d.substring(1);
    return d;
  }

  static bool isValidPhone(String phone) =>
      RegExp(r'^[6-9]\d{9}$').hasMatch(normalizePhone(phone));

  /// First four letters of the name in upper case, padded with X.
  static String referralPrefix(String name) {
    final letters = name.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');
    return letters.length >= 4
        ? letters.substring(0, 4)
        : letters.padRight(4, 'X');
  }

  /// A candidate referral code like "RAVI42". After many clashes the
  /// caller can pass a larger [digits] count.
  static String referralCode(String name, math.Random rng, {int digits = 2}) {
    final min = math.pow(10, digits - 1).toInt();
    final n = min + rng.nextInt(9 * min);
    return '${referralPrefix(name)}$n';
  }

  /// True when [email] belongs to [orgDomain] or one of its subdomains.
  static bool emailMatchesDomain(String email, String orgDomain) {
    final e = email.trim().toLowerCase();
    final at = e.lastIndexOf('@');
    if (at <= 0 || at == e.length - 1) return false;
    final domain = e.substring(at + 1);
    final org = orgDomain.trim().toLowerCase();
    return domain == org || domain.endsWith('.$org');
  }

  /// "8:30 AM" from minutes after midnight (IST).
  static String timeLabel(int minutes) {
    final m = minutes % (24 * 60);
    final h24 = m ~/ 60;
    final mm = (m % 60).toString().padLeft(2, '0');
    final suffix = h24 < 12 ? 'AM' : 'PM';
    final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
    return '$h12:$mm $suffix';
  }

  /// Default crew name: "Kompally → CMRTC 8:30 AM".
  static String crewName(String pickup, String drop, int departMinutes) =>
      '$pickup → $drop ${timeLabel(departMinutes)}';
}
