// Exact models matching docs/API_CONTRACT.md

enum VehicleType { none, bike, car }

enum PlanRole { offering, seeking }

enum PlanType { daily, oneTime }

enum RideStatus { scheduled, inProgress, completed, cancelled }

enum MemberStatus { pending, confirmed, checkedIn, noShow, cancelled }

enum SplitStatus { unpaid, paidClaimed, settled, disputed }

enum DisputeStatus { open, accepted, rejected, escalated }

class Org {
  final int id;
  final String name;
  final String type; // "college" | "office"
  final String emailDomain;
  final String area;

  const Org({
    required this.id,
    required this.name,
    required this.type,
    required this.emailDomain,
    required this.area,
  });
}

class Rider {
  final int id;
  final String name;
  final String phone;
  final String? gender;
  final int? orgId;
  final bool orgVerified;
  final VehicleType vehicle;
  final double? mileageKmpl;
  final String? upiVpa;
  final String? homeLabel;
  final double? homeLat;
  final double? homeLng;
  final String? workLabel;
  final double? workLat;
  final double? workLng;
  final bool womenOnly;
  final int points;
  final int lifetimePoints;
  final int reliability;
  final int currentStreak;
  final int bestStreak;
  final DateTime? lastRideDate;
  final int streakFreezes;
  final double moneySaved;
  final double co2SavedKg;
  final double kmPooled;
  final int ridesCompleted;
  final String referralCode;
  final int? referredById;
  final bool isAmbassador;
  final DateTime createdAt;

  const Rider({
    required this.id,
    required this.name,
    required this.phone,
    this.gender,
    this.orgId,
    required this.orgVerified,
    required this.vehicle,
    this.mileageKmpl,
    this.upiVpa,
    this.homeLabel,
    this.homeLat,
    this.homeLng,
    this.workLabel,
    this.workLat,
    this.workLng,
    required this.womenOnly,
    required this.points,
    required this.lifetimePoints,
    required this.reliability,
    required this.currentStreak,
    required this.bestStreak,
    this.lastRideDate,
    required this.streakFreezes,
    required this.moneySaved,
    required this.co2SavedKg,
    required this.kmPooled,
    required this.ridesCompleted,
    required this.referralCode,
    this.referredById,
    required this.isAmbassador,
    required this.createdAt,
  });

  Rider copyWith({
    int? id,
    String? name,
    String? phone,
    String? gender,
    int? orgId,
    bool? orgVerified,
    VehicleType? vehicle,
    double? mileageKmpl,
    String? upiVpa,
    String? homeLabel,
    double? homeLat,
    double? homeLng,
    String? workLabel,
    double? workLat,
    double? workLng,
    bool? womenOnly,
    int? points,
    int? lifetimePoints,
    int? reliability,
    int? currentStreak,
    int? bestStreak,
    DateTime? lastRideDate,
    int? streakFreezes,
    double? moneySaved,
    double? co2SavedKg,
    double? kmPooled,
    int? ridesCompleted,
    String? referralCode,
    int? referredById,
    bool? isAmbassador,
    DateTime? createdAt,
  }) {
    return Rider(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      orgId: orgId ?? this.orgId,
      orgVerified: orgVerified ?? this.orgVerified,
      vehicle: vehicle ?? this.vehicle,
      mileageKmpl: mileageKmpl ?? this.mileageKmpl,
      upiVpa: upiVpa ?? this.upiVpa,
      homeLabel: homeLabel ?? this.homeLabel,
      homeLat: homeLat ?? this.homeLat,
      homeLng: homeLng ?? this.homeLng,
      workLabel: workLabel ?? this.workLabel,
      workLat: workLat ?? this.workLat,
      workLng: workLng ?? this.workLng,
      womenOnly: womenOnly ?? this.womenOnly,
      points: points ?? this.points,
      lifetimePoints: lifetimePoints ?? this.lifetimePoints,
      reliability: reliability ?? this.reliability,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      lastRideDate: lastRideDate ?? this.lastRideDate,
      streakFreezes: streakFreezes ?? this.streakFreezes,
      moneySaved: moneySaved ?? this.moneySaved,
      co2SavedKg: co2SavedKg ?? this.co2SavedKg,
      kmPooled: kmPooled ?? this.kmPooled,
      ridesCompleted: ridesCompleted ?? this.ridesCompleted,
      referralCode: referralCode ?? this.referralCode,
      referredById: referredById ?? this.referredById,
      isAmbassador: isAmbassador ?? this.isAmbassador,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class CommutePlan {
  final int id;
  final int riderId;
  final PlanRole role;
  final PlanType type;
  final VehicleType vehicle;
  final int seats;
  final String pickupLabel;
  final double pickupLat;
  final double pickupLng;
  final String dropLabel;
  final double dropLat;
  final double dropLng;
  final int departMinutes;
  final int flexMinutes;
  final List<int> days;
  final DateTime? oneTimeDate;
  final double distanceKm;
  final bool active;

  const CommutePlan({
    required this.id,
    required this.riderId,
    required this.role,
    required this.type,
    required this.vehicle,
    required this.seats,
    required this.pickupLabel,
    required this.pickupLat,
    required this.pickupLng,
    required this.dropLabel,
    required this.dropLat,
    required this.dropLng,
    required this.departMinutes,
    required this.flexMinutes,
    required this.days,
    this.oneTimeDate,
    required this.distanceKm,
    required this.active,
  });
}

class MatchResult {
  final CommutePlan plan;
  final Rider rider;
  final int? crewId;
  final int score;
  final double pickupKm;
  final double dropKm;
  final int timeDiffMin;
  final List<int> sharedDays;
  final bool sameOrg;
  final double estShare;

  // Optional display-only server-provided component percentages (0..100) for Match DNA
  final int? pickupPct;
  final int? dropPct;
  final int? timePct;
  final int? daysPct;
  final int? orgPct;
  final int? reliabilityPct;
  final String? orgName;

  const MatchResult({
    required this.plan,
    required this.rider,
    this.crewId,
    required this.score,
    required this.pickupKm,
    required this.dropKm,
    required this.timeDiffMin,
    required this.sharedDays,
    required this.sameOrg,
    required this.estShare,
    this.pickupPct,
    this.dropPct,
    this.timePct,
    this.daysPct,
    this.orgPct,
    this.reliabilityPct,
    this.orgName,
  });
}

class Crew {
  final int id;
  final String name;
  final int driverId;
  final int planId;
  final List<int> memberIds;
  final int streak;
  final int bestStreak;
  final DateTime? lastCompletedDate;
  final bool active;

  const Crew({
    required this.id,
    required this.name,
    required this.driverId,
    required this.planId,
    required this.memberIds,
    required this.streak,
    required this.bestStreak,
    this.lastCompletedDate,
    required this.active,
  });
}

class JoinRequest {
  final int id;
  final int crewId;
  final int riderId;
  final int planId;
  final String status; // pending | accepted | rejected
  final DateTime createdAt;
  final Rider? rider;
  final String? orgName;
  final int? matchScore;

  const JoinRequest({
    required this.id,
    required this.crewId,
    required this.riderId,
    required this.planId,
    required this.status,
    required this.createdAt,
    this.rider,
    this.orgName,
    this.matchScore,
  });
}

class Ride {
  final int id;
  final int crewId;
  final DateTime date;
  final RideStatus status;
  final String pin;
  final double distanceKm;
  final double tollCost;
  final double detourKm;
  final double petrolPrice;
  final double totalCost;
  final double perHead;
  final DateTime? completedAt;

  const Ride({
    required this.id,
    required this.crewId,
    required this.date,
    required this.status,
    required this.pin,
    required this.distanceKm,
    required this.tollCost,
    required this.detourKm,
    required this.petrolPrice,
    required this.totalCost,
    required this.perHead,
    this.completedAt,
  });
}

class RideMember {
  final int id;
  final int rideId;
  final int riderId;
  final MemberStatus status;
  final DateTime? checkedInAt;
  final String? confirmedVia;
  final Rider? rider;

  const RideMember({
    required this.id,
    required this.rideId,
    required this.riderId,
    required this.status,
    this.checkedInAt,
    this.confirmedVia,
    this.rider,
  });
}

class Split {
  final int id;
  final int rideId;
  final int payerId;
  final int payeeId;
  final double amount;
  final SplitStatus status;
  final String upiLink;
  final DateTime? paidAt;
  final String? rideLabel;
  final String? counterpartyName;
  final Ride? ride;
  final double? vehicleMileage;
  final int? participantCount;

  const Split({
    required this.id,
    required this.rideId,
    required this.payerId,
    required this.payeeId,
    required this.amount,
    required this.status,
    required this.upiLink,
    this.paidAt,
    this.rideLabel,
    this.counterpartyName,
    this.ride,
    this.vehicleMileage,
    this.participantCount,
  });
}

class Dispute {
  final int id;
  final int splitId;
  final int raisedById;
  final String reason; // wrongDistance | tollNotTaken | didNotRide | other
  final String? note;
  final DisputeStatus status;
  final String? resolution;
  final DateTime createdAt;
  final String? raisedByName;
  final double? splitAmount;

  const Dispute({
    required this.id,
    required this.splitId,
    required this.raisedById,
    required this.reason,
    this.note,
    required this.status,
    this.resolution,
    required this.createdAt,
    this.raisedByName,
    this.splitAmount,
  });
}

class PointsEntry {
  final int id;
  final int riderId;
  final int delta;
  final String reason;
  final DateTime createdAt;

  const PointsEntry({
    required this.id,
    required this.riderId,
    required this.delta,
    required this.reason,
    required this.createdAt,
  });
}

class Badge {
  final String code;
  final String title;
  final String description;
  final String icon;
  final String? requirement;

  const Badge({
    required this.code,
    required this.title,
    required this.description,
    required this.icon,
    this.requirement,
  });
}

class RiderBadge {
  final int riderId;
  final String badgeCode;
  final DateTime earnedAt;

  const RiderBadge({
    required this.riderId,
    required this.badgeCode,
    required this.earnedAt,
  });
}

class Quest {
  final String code;
  final String title;
  final int target;
  final int rewardPoints;

  const Quest({
    required this.code,
    required this.title,
    required this.target,
    required this.rewardPoints,
  });
}

class QuestProgress {
  final Quest quest;
  final int progress;
  final bool completed;

  const QuestProgress({
    required this.quest,
    required this.progress,
    required this.completed,
  });
}

class Reward {
  final int id;
  final String title;
  final String partner;
  final int cost;
  final String icon;
  final int stock;

  const Reward({
    required this.id,
    required this.title,
    required this.partner,
    required this.cost,
    required this.icon,
    required this.stock,
  });
}

class Redemption {
  final int id;
  final int riderId;
  final int rewardId;
  final String code;
  final DateTime createdAt;
  final Reward? reward;

  const Redemption({
    required this.id,
    required this.riderId,
    required this.rewardId,
    required this.code,
    required this.createdAt,
    this.reward,
  });
}

class Nudge {
  final String type;
  final String title;
  final String body;
  final String? action;

  const Nudge({
    required this.type,
    required this.title,
    required this.body,
    this.action,
  });
}

class Dashboard {
  final Rider rider;
  final String tier;
  final int nextTierAt;
  final Crew? crew;
  final Ride? todayRide;
  final MemberStatus? myMemberStatus;
  final List<Nudge> nudges;
  final List<QuestProgress> weekQuests;
  final List<bool> weekDaysRidden; // 7 items Mon..Sun from server

  const Dashboard({
    required this.rider,
    required this.tier,
    required this.nextTierAt,
    this.crew,
    this.todayRide,
    this.myMemberStatus,
    required this.nudges,
    required this.weekQuests,
    this.weekDaysRidden = const [true, true, true, true, true, true, false],
  });
}

class RideSummary {
  final Ride ride;
  final double myShare;
  final int pointsEarned;
  final int newStreak;
  final int crewStreak;
  final double moneySaved;
  final double co2SavedKg;
  final List<Badge> newBadges;
  final Split? split;

  const RideSummary({
    required this.ride,
    required this.myShare,
    required this.pointsEarned,
    required this.newStreak,
    required this.crewStreak,
    required this.moneySaved,
    required this.co2SavedKg,
    required this.newBadges,
    this.split,
  });
}

class LeaderboardEntry {
  final int rank;
  final int id;
  final String name;
  final String subtitle;
  final int value;
  final bool isMe;

  const LeaderboardEntry({
    required this.rank,
    required this.id,
    required this.name,
    required this.subtitle,
    required this.value,
    required this.isMe,
  });
}

class ImpactStats {
  final int rides;
  final double moneySaved;
  final double co2SavedKg;
  final double kmPooled;

  const ImpactStats({
    required this.rides,
    required this.moneySaved,
    required this.co2SavedKg,
    required this.kmPooled,
  });
}

class BackupCancelResult {
  final int reliabilityDelta;
  final int newReliability;
  final String reason;
  final List<MatchResult> matches;

  const BackupCancelResult({
    required this.reliabilityDelta,
    required this.newReliability,
    required this.reason,
    required this.matches,
  });
}
