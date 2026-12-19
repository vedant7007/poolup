/// Pure rules for scheduled (one-time) trips: date handling, pairing and
/// seat requests. No database access, so it is unit tested directly.
library;

import '../generated/protocol.dart';
import 'rules.dart';

class ScheduleRules {
  static const pending = 'pending';
  static const accepted = 'accepted';
  static const declined = 'declined';
  static const cancelled = 'cancelled';

  /// How far ahead a trip can be scheduled.
  static const maxDaysAhead = 30;

  /// The calendar date of a trip as a UTC date-only value. The app sends
  /// `DateTime.utc(y, m, d)`, so the UTC parts are the IST calendar date.
  static DateTime dateOf(DateTime d) {
    final u = d.toUtc();
    return DateTime.utc(u.year, u.month, u.day);
  }

  static bool sameDate(DateTime? a, DateTime? b) =>
      a != null && b != null && dateOf(a) == dateOf(b);

  /// A one-time plan that is active and dated today (IST) or later.
  static bool isUpcoming(CommutePlan plan, DateTime nowUtc) {
    if (plan.type != PlanType.oneTime || !plan.active) return false;
    final d = plan.oneTimeDate;
    if (d == null) return false;
    return !dateOf(d).isBefore(Rules.todayIst(nowUtc));
  }

  /// Why [date] cannot be scheduled from [nowUtc], or null when it can.
  static String? dateProblem(DateTime? date, DateTime nowUtc) {
    if (date == null) return 'Pick a date for the trip';
    final day = dateOf(date);
    final today = Rules.todayIst(nowUtc);
    if (day.isBefore(today)) return 'That date has already passed';
    if (day.difference(today).inDays > maxDaysAhead) {
      return 'Trips can be scheduled up to $maxDaysAhead days ahead';
    }
    return null;
  }

  /// Can these two plans be paired as a scheduled trip? Opposite roles,
  /// both one-time, same calendar date. Distance (3 km) and the time
  /// window are checked by Matching.score.
  static bool canPair(CommutePlan a, CommutePlan b) =>
      a.type == PlanType.oneTime &&
      b.type == PlanType.oneTime &&
      a.role != b.role &&
      a.riderId != b.riderId &&
      sameDate(a.oneTimeDate, b.oneTimeDate);

  /// Seats still free on an offering plan given its accepted requests.
  static int seatsLeft(CommutePlan offering, int acceptedCount) =>
      (offering.seats - acceptedCount).clamp(0, offering.seats);

  /// The plan that offers seats in a pair.
  static CommutePlan offeringOf(CommutePlan a, CommutePlan b) =>
      a.role == PlanRole.offering ? a : b;
}
