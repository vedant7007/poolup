import 'package:poolup_client/poolup_client.dart' as p;

import '../client.dart';
import '../models/models.dart';
import 'repo.dart';

/// Live repository: talks to the PoolUp Serverpod API through the
/// generated client and maps its models to the app's models.
class ApiRepo implements Repo {
  final Map<int, p.CommutePlan> _plans = {};
  List<Org>? _orgs;

  // ---------- converters ----------

  static T _enum<T extends Enum>(List<T> values, Enum v) =>
      values.byName(v.name);

  static Org _org(p.Org o) => Org(
    id: o.id!,
    name: o.name,
    type: o.type,
    emailDomain: o.emailDomain,
    area: o.area,
  );

  static Rider _rider(p.Rider r) => Rider(
    id: r.id!,
    name: r.name,
    phone: r.phone,
    gender: r.gender,
    orgId: r.orgId,
    orgVerified: r.orgVerified,
    vehicle: _enum(VehicleType.values, r.vehicle),
    mileageKmpl: r.mileageKmpl,
    upiVpa: r.upiVpa,
    homeLabel: r.homeLabel,
    homeLat: r.homeLat,
    homeLng: r.homeLng,
    workLabel: r.workLabel,
    workLat: r.workLat,
    workLng: r.workLng,
    womenOnly: r.womenOnly,
    points: r.points,
    lifetimePoints: r.lifetimePoints,
    reliability: r.reliability,
    currentStreak: r.currentStreak,
    bestStreak: r.bestStreak,
    lastRideDate: r.lastRideDate,
    streakFreezes: r.streakFreezes,
    moneySaved: r.moneySaved,
    co2SavedKg: r.co2SavedKg,
    kmPooled: r.kmPooled,
    ridesCompleted: r.ridesCompleted,
    referralCode: r.referralCode,
    referredById: r.referredById,
    isAmbassador: r.isAmbassador,
    createdAt: r.createdAt,
  );

  static CommutePlan _plan(p.CommutePlan c) => CommutePlan(
    id: c.id!,
    riderId: c.riderId,
    role: _enum(PlanRole.values, c.role),
    type: _enum(PlanType.values, c.type),
    vehicle: _enum(VehicleType.values, c.vehicle),
    seats: c.seats,
    pickupLabel: c.pickupLabel,
    pickupLat: c.pickupLat,
    pickupLng: c.pickupLng,
    dropLabel: c.dropLabel,
    dropLat: c.dropLat,
    dropLng: c.dropLng,
    departMinutes: c.departMinutes,
    flexMinutes: c.flexMinutes,
    days: c.days,
    oneTimeDate: c.oneTimeDate,
    distanceKm: c.distanceKm,
    active: c.active,
  );

  static p.CommutePlan _toPlan(CommutePlan c) => p.CommutePlan(
    id: c.id > 0 ? c.id : null,
    riderId: c.riderId,
    role: _enum(p.PlanRole.values, c.role),
    type: _enum(p.PlanType.values, c.type),
    vehicle: _enum(p.VehicleType.values, c.vehicle),
    seats: c.seats,
    pickupLabel: c.pickupLabel,
    pickupLat: c.pickupLat,
    pickupLng: c.pickupLng,
    dropLabel: c.dropLabel,
    dropLat: c.dropLat,
    dropLng: c.dropLng,
    departMinutes: c.departMinutes,
    flexMinutes: c.flexMinutes,
    days: c.days,
    oneTimeDate: c.oneTimeDate,
    distanceKm: c.distanceKm,
    active: c.active,
  );

  MatchResult _match(p.MatchResult m) {
    final orgId = m.rider.orgId;
    String? orgName;
    for (final o in _orgs ?? const <Org>[]) {
      if (o.id == orgId) orgName = o.name;
    }
    return MatchResult(
      plan: _plan(m.plan),
      rider: _rider(m.rider),
      crewId: m.crewId,
      score: m.score,
      pickupKm: m.pickupKm,
      dropKm: m.dropKm,
      timeDiffMin: m.timeDiffMin,
      sharedDays: m.sharedDays,
      sameOrg: m.sameOrg,
      estShare: m.estShare,
      orgName: orgName,
      // Match DNA: each part of the server's score as a percentage
      // (core/matching.dart: pickup/drop within 3 km, time within the
      // combined flex window, shared days, same org, reliability).
      pickupPct: _pct(1 - m.pickupKm / 3),
      dropPct: _pct(1 - m.dropKm / 3),
      timePct: _pct(1 - m.timeDiffMin / (m.plan.flexMinutes * 2)),
      daysPct: _pct(
        m.sharedDays.length / (m.plan.days.isEmpty ? 1 : m.plan.days.length),
      ),
      orgPct: m.sameOrg ? 100 : 0,
      reliabilityPct: m.rider.reliability,
    );
  }

  static int _pct(double x) => (x.clamp(0, 1) * 100).round();

  static Crew _crew(p.Crew c) => Crew(
    id: c.id!,
    name: c.name,
    driverId: c.driverId,
    planId: c.planId,
    memberIds: c.memberIds,
    streak: c.streak,
    bestStreak: c.bestStreak,
    lastCompletedDate: c.lastCompletedDate,
    active: c.active,
  );

  static Ride _ride(p.Ride r) => Ride(
    id: r.id!,
    crewId: r.crewId,
    date: r.date,
    status: _enum(RideStatus.values, r.status),
    pin: r.pin,
    distanceKm: r.distanceKm,
    tollCost: r.tollCost,
    detourKm: r.detourKm,
    petrolPrice: r.petrolPrice,
    totalCost: r.totalCost,
    perHead: r.perHead,
    completedAt: r.completedAt,
  );

  static RideMember _member(p.RideMember m, [Rider? rider]) => RideMember(
    id: m.id!,
    rideId: m.rideId,
    riderId: m.riderId,
    status: _enum(MemberStatus.values, m.status),
    checkedInAt: m.checkedInAt,
    confirmedVia: m.confirmedVia,
    rider: rider,
  );

  static Split _split(
    p.Split s, {
    String? counterpartyName,
    Ride? ride,
    int? participantCount,
    double? mileage,
  }) => Split(
    id: s.id!,
    rideId: s.rideId,
    payerId: s.payerId,
    payeeId: s.payeeId,
    amount: s.amount,
    status: _enum(SplitStatus.values, s.status),
    upiLink: s.upiLink,
    paidAt: s.paidAt,
    rideLabel: ride == null
        ? null
        : 'Ride on ${ride.date.day}/${ride.date.month} · ${ride.distanceKm.toStringAsFixed(1)} km',
    counterpartyName: counterpartyName,
    ride: ride,
    participantCount: participantCount,
    vehicleMileage: mileage,
  );

  static Dispute _dispute(p.Dispute d, {String? by, double? amount}) => Dispute(
    id: d.id!,
    splitId: d.splitId,
    raisedById: d.raisedById,
    reason: d.reason,
    note: d.note,
    status: _enum(DisputeStatus.values, d.status),
    resolution: d.resolution,
    createdAt: d.createdAt,
    raisedByName: by,
    splitAmount: amount,
  );

  static Badge _badge(p.Badge b) => Badge(
    code: b.code,
    title: b.title,
    description: b.description,
    icon: b.icon,
  );

  static QuestProgress _quest(p.QuestProgress q) => QuestProgress(
    quest: Quest(
      code: q.quest.code,
      title: q.quest.title,
      target: q.quest.target,
      rewardPoints: q.quest.rewardPoints,
    ),
    progress: q.progress,
    completed: q.completed,
  );

  static Reward _reward(p.Reward r) => Reward(
    id: r.id!,
    title: r.title,
    partner: r.partner,
    cost: r.cost,
    icon: r.icon,
    stock: r.stock,
  );

  static ImpactStats _impact(p.ImpactStats i) => ImpactStats(
    rides: i.rides,
    moneySaved: i.moneySaved,
    co2SavedKg: i.co2SavedKg,
    kmPooled: i.kmPooled,
  );

  static List<bool> _weekRidden(Rider r) {
    // Mon..Sun of this week, filled up to the last ride day while the
    // streak covers it. Derived from the streak, server has no
    // per-day history in the dashboard.
    final now = DateTime.now();
    final monday = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final last = r.lastRideDate?.toLocal();
    return List.generate(7, (i) {
      final day = monday.add(Duration(days: i));
      if (last == null || r.currentStreak == 0) return false;
      final lastDay = DateTime(last.year, last.month, last.day);
      final diff = lastDay.difference(day).inDays;
      return diff >= 0 && diff < r.currentStreak;
    });
  }

  Future<Map<int, Rider>> _ridersById(Iterable<int> ids) async {
    final out = <int, Rider>{};
    for (final id in ids.toSet()) {
      try {
        out[id] = _rider(await client.auth.getRider(id));
      } catch (_) {}
    }
    return out;
  }

  // ---------- auth ----------

  @override
  Future<bool> requestOtp(String phone) => client.auth.requestOtp(phone);

  @override
  Future<Rider?> verifyOtp(String phone, String otp) async {
    final r = await client.auth.verifyOtp(phone, otp);
    return r == null ? null : _rider(r);
  }

  @override
  Future<Rider> register({
    required String phone,
    required String name,
    String? gender,
    int? orgId,
    required VehicleType vehicle,
    double? mileageKmpl,
    String? upiVpa,
    String? referralCode,
  }) async {
    var r = await client.auth.register(
      phone,
      name,
      orgId,
      _enum(p.VehicleType.values, vehicle),
      mileageKmpl,
      upiVpa,
      referralCode,
    );
    if (gender != null && gender.isNotEmpty) {
      r = await client.auth.updateProfile(r.copyWith(gender: gender));
    }
    return _rider(r);
  }

  @override
  Future<List<Org>> listOrgs() async =>
      _orgs = (await client.auth.listOrgs()).map(_org).toList();

  @override
  Future<Rider> verifyOrgEmail(int riderId, String email) async =>
      _rider(await client.auth.verifyOrgEmail(riderId, email));

  @override
  Future<Rider> updateProfile(Rider rider) async {
    // Start from the server copy so fields the app model lacks
    // (verifiedOnly) are kept.
    final cur = await client.auth.getRider(rider.id);
    final next = cur.copyWith(
      name: rider.name,
      gender: rider.gender,
      orgId: rider.orgId,
      vehicle: _enum(p.VehicleType.values, rider.vehicle),
      mileageKmpl: rider.mileageKmpl,
      upiVpa: rider.upiVpa,
      homeLabel: rider.homeLabel,
      homeLat: rider.homeLat,
      homeLng: rider.homeLng,
      workLabel: rider.workLabel,
      workLat: rider.workLat,
      workLng: rider.workLng,
      womenOnly: rider.womenOnly,
    );
    return _rider(await client.auth.updateProfile(next));
  }

  @override
  Future<Rider> getRider(int riderId) async =>
      _rider(await client.auth.getRider(riderId));

  // ---------- plan ----------

  @override
  Future<CommutePlan> savePlan(CommutePlan plan) async {
    final saved = await client.plan.savePlan(_toPlan(plan));
    _plans[saved.id!] = saved;
    return _plan(saved);
  }

  @override
  Future<List<CommutePlan>> myPlans(int riderId) async {
    final list = await client.plan.myPlans(riderId);
    for (final pl in list) {
      _plans[pl.id!] = pl;
    }
    return list.map(_plan).toList();
  }

  @override
  Future<bool> deletePlan(int planId) => client.plan.deletePlan(planId);

  @override
  Future<List<MatchResult>> findMatches(
    int planId, {
    int? overrideFlexMinutes,
  }) async {
    final cached = _plans[planId];
    if (overrideFlexMinutes != null &&
        cached != null &&
        cached.flexMinutes != overrideFlexMinutes) {
      _plans[planId] = await client.plan.savePlan(
        cached.copyWith(flexMinutes: overrideFlexMinutes),
      );
    }
    if (_orgs == null) await listOrgs();
    return (await client.plan.findMatches(planId)).map(_match).toList();
  }

  // ---------- crew ----------

  @override
  Future<Crew> createCrew(int driverId, int planId, String? name) async =>
      _crew(await client.crew.createCrew(driverId, planId, name));

  JoinRequest _join(p.JoinRequest j, [Rider? rider]) {
    String? orgName;
    for (final o in _orgs ?? const <Org>[]) {
      if (o.id == rider?.orgId) orgName = o.name;
    }
    return JoinRequest(
      id: j.id!,
      crewId: j.crewId,
      riderId: j.riderId,
      planId: j.planId,
      status: j.status,
      createdAt: j.createdAt,
      rider: rider,
      orgName: orgName,
    );
  }

  @override
  Future<JoinRequest> requestJoin(int crewId, int riderId, int planId) async =>
      _join(await client.crew.requestJoin(crewId, riderId, planId));

  @override
  Future<List<JoinRequest>> pendingRequests(int driverId) async {
    final list = await client.crew.pendingRequests(driverId);
    if (_orgs == null) await listOrgs();
    final riders = await _ridersById(list.map((j) => j.riderId));
    return [for (final j in list) _join(j, riders[j.riderId])];
  }

  @override
  Future<JoinRequest> respondJoinRequest(int requestId, bool accept) async =>
      _join(await client.crew.respond(requestId, accept));

  @override
  Future<Crew?> myCrew(int riderId) async {
    final c = await client.crew.myCrew(riderId);
    return c == null ? null : _crew(c);
  }

  @override
  Future<Crew> getCrew(int crewId) async =>
      _crew(await client.crew.getCrew(crewId));

  @override
  Future<List<Rider>> crewMembers(int crewId) async =>
      (await client.crew.crewMembers(crewId)).map(_rider).toList();

  @override
  Future<bool> leaveCrew(int crewId, int riderId) =>
      client.crew.leaveCrew(crewId, riderId);

  // ---------- ride ----------

  @override
  Future<Dashboard> dashboard(int riderId) async {
    final d = await client.ride.dashboard(riderId);
    final rider = _rider(d.rider);
    return Dashboard(
      rider: rider,
      tier: d.tier,
      nextTierAt: d.nextTierAt,
      crew: d.crew == null ? null : _crew(d.crew!),
      todayRide: d.todayRide == null ? null : _ride(d.todayRide!),
      myMemberStatus: d.myMemberStatus == null
          ? null
          : _enum(MemberStatus.values, d.myMemberStatus!),
      nudges: [
        for (final n in d.nudges)
          Nudge(type: n.type, title: n.title, body: n.body, action: n.action),
      ],
      weekQuests: d.weekQuests.map(_quest).toList(),
      weekDaysRidden: _weekRidden(rider),
    );
  }

  @override
  Future<Ride> todayRide(int crewId) async =>
      _ride(await client.ride.todayRide(crewId));

  @override
  Future<Ride> getRide(int rideId) async =>
      _ride(await client.ride.getRide(rideId));

  @override
  Future<RideMember> confirmTomorrow(
    int riderId,
    bool coming,
    String via,
  ) async => _member(await client.ride.confirmTomorrow(riderId, coming, via));

  @override
  Future<Ride> startRide(int rideId, int driverId) async =>
      _ride(await client.ride.startRide(rideId, driverId));

  @override
  Future<RideMember> checkIn(int rideId, int riderId, String pin) async =>
      _member(await client.ride.checkIn(rideId, riderId, pin));

  @override
  Future<List<RideSummary>> completeRide(
    int rideId,
    int driverId,
    double tollCost,
    double detourKm,
  ) async {
    final list = await client.ride.completeRide(
      rideId,
      driverId,
      tollCost,
      detourKm,
    );
    return [
      for (final s in list)
        RideSummary(
          ride: _ride(s.ride),
          myShare: s.myShare,
          pointsEarned: s.pointsEarned,
          newStreak: s.newStreak,
          crewStreak: s.crewStreak,
          moneySaved: s.moneySaved,
          co2SavedKg: s.co2SavedKg,
          newBadges: s.newBadges.map(_badge).toList(),
          split: s.split == null ? null : _split(s.split!),
        ),
    ];
  }

  @override
  Future<BackupCancelResult> cancelRide(int rideId, int riderId) async {
    final before = await client.auth.getRider(riderId);
    final matches = await client.ride.cancel(rideId, riderId);
    final after = await client.auth.getRider(riderId);
    if (_orgs == null) await listOrgs();
    final delta = after.reliability - before.reliability;
    return BackupCancelResult(
      reliabilityDelta: delta,
      newReliability: after.reliability,
      reason: delta < 0
          ? 'Cancelled late: reliability $delta'
          : 'Cancelled in time: no penalty',
      matches: matches.map(_match).toList(),
    );
  }

  @override
  Future<RideMember> markNoShow(int rideId, int riderId, int driverId) async =>
      _member(await client.ride.markNoShow(rideId, riderId, driverId));

  @override
  Future<List<Ride>> rideHistory(int riderId) async =>
      (await client.ride.history(riderId)).map(_ride).toList();

  @override
  Future<List<RideMember>> rideMembers(int rideId) async {
    final list = await client.ride.members(rideId);
    final riders = await _ridersById(list.map((m) => m.riderId));
    return [for (final m in list) _member(m, riders[m.riderId])];
  }

  // ---------- payment ----------

  @override
  Future<List<Split>> mySplits(int riderId) async {
    final list = await client.payment.mySplits(riderId);
    final riders = await _ridersById(
      list.map((s) => s.payerId == riderId ? s.payeeId : s.payerId),
    );
    return [
      for (final s in list)
        _split(
          s,
          counterpartyName:
              riders[s.payerId == riderId ? s.payeeId : s.payerId]?.name,
        ),
    ];
  }

  @override
  Future<Split> getSplit(int splitId) async {
    final s = await client.payment.getSplit(splitId);
    final ride = _ride(await client.ride.getRide(s.rideId));
    final payee = _rider(await client.auth.getRider(s.payeeId));
    final members = await client.ride.members(s.rideId);
    final riding = members
        .where((m) => m.status == p.MemberStatus.checkedIn)
        .length;
    return _split(
      s,
      counterpartyName: payee.name,
      ride: ride,
      participantCount: riding + 1,
      mileage: payee.mileageKmpl,
    );
  }

  @override
  Future<Split> markPaid(int splitId, int riderId) async =>
      _split(await client.payment.markPaid(splitId, riderId));

  @override
  Future<Split> confirmReceived(int splitId, int driverId) async =>
      _split(await client.payment.confirmReceived(splitId, driverId));

  @override
  Future<Dispute> raiseDispute(
    int splitId,
    int riderId,
    String reason,
    String? note,
  ) async => _dispute(
    await client.payment.raiseDispute(splitId, riderId, reason, note),
  );

  @override
  Future<Dispute> respondDispute(
    int disputeId,
    bool accept,
    String? resolution,
  ) async => _dispute(
    await client.payment.respondDispute(disputeId, accept, resolution),
  );

  @override
  Future<List<Dispute>> myDisputes(int riderId) async {
    final list = await client.payment.myDisputes(riderId);
    final riders = await _ridersById(list.map((d) => d.raisedById));
    return [
      for (final d in list) _dispute(d, by: riders[d.raisedById]?.name),
    ];
  }

  // ---------- game ----------

  @override
  Future<List<PointsEntry>> pointsHistory(int riderId) async => [
    for (final e in await client.game.points(riderId))
      PointsEntry(
        id: e.id!,
        riderId: e.riderId,
        delta: e.delta,
        reason: e.reason,
        createdAt: e.createdAt,
      ),
  ];

  @override
  Future<List<RiderBadge>> riderBadges(int riderId) async => [
    for (final b in await client.game.badges(riderId))
      RiderBadge(
        riderId: b.riderId,
        badgeCode: b.badgeCode,
        earnedAt: b.earnedAt,
      ),
  ];

  @override
  Future<List<Badge>> allBadges() async =>
      (await client.game.allBadges()).map(_badge).toList();

  @override
  Future<List<QuestProgress>> quests(int riderId) async =>
      (await client.game.quests(riderId)).map(_quest).toList();

  @override
  Future<List<LeaderboardEntry>> leaderboard(
    String scope,
    int riderId, {
    bool weekly = true,
  }) async => [
    for (final e in await client.game.leaderboard(scope, riderId))
      LeaderboardEntry(
        rank: e.rank,
        id: e.id,
        name: e.name,
        subtitle: e.subtitle,
        value: e.value,
        isMe: e.isMe,
      ),
  ];

  @override
  Future<List<Reward>> rewards() async =>
      (await client.game.rewards()).map(_reward).toList();

  @override
  Future<Redemption> redeem(int riderId, int rewardId) async {
    final r = await client.game.redeem(riderId, rewardId);
    final rewards = await this.rewards();
    return Redemption(
      id: r.id!,
      riderId: r.riderId,
      rewardId: r.rewardId,
      code: r.code,
      createdAt: r.createdAt,
      reward: rewards.where((x) => x.id == r.rewardId).firstOrNull,
    );
  }

  @override
  Future<ImpactStats> impact(int riderId) async =>
      _impact(await client.game.impact(riderId));

  @override
  Future<ImpactStats> orgImpact(int orgId) async =>
      _impact(await client.game.orgImpact(orgId));

  @override
  Future<Org> getOrg(int orgId) async => _org(await client.auth.getOrg(orgId));

  @override
  Future<int> referralStats(int riderId) => client.game.referralStats(riderId);

  // ---------- admin ----------

  @override
  Future<Map<String, double>> adminMetrics() => client.admin.metrics();

  // ---------- live pool and safety ----------
  @override
  Future<p.LivePoolView> liveRequestNow(
    int riderId,
    String fromLabel,
    double fromLat,
    double fromLng,
    String toLabel,
    double toLat,
    double toLng,
  ) => client.live.requestNow(
    riderId,
    fromLabel,
    fromLat,
    fromLng,
    toLabel,
    toLat,
    toLng,
  );

  @override
  Future<p.LivePoolView> liveStatus(int riderId, int requestId) =>
      client.live.status(riderId, requestId);

  @override
  Future<p.LivePoolView?> liveCurrent(int riderId) =>
      client.live.current(riderId);

  @override
  Future<p.LivePoolView> liveCancel(int riderId, int requestId) =>
      client.live.cancel(riderId, requestId);

  @override
  Future<List<p.LivePoolView>> liveOpenForDriver(int driverId) =>
      client.live.openForDriver(driverId);

  @override
  Future<p.LivePoolView> liveAccept(int driverId, int requestId) =>
      client.live.accept(driverId, requestId);

  @override
  Future<p.DriverProfile> liveSetDrivingNow(int driverId, bool on) =>
      client.live.setDrivingNow(driverId, on);

  @override
  Future<p.LivePoolView?> liveDriving(int driverId) =>
      client.live.driving(driverId);

  @override
  Future<p.LiveRequest> liveComplete(int riderId, int requestId) =>
      client.live.complete(riderId, requestId);

  @override
  Future<p.TripSafety> safetyPing(
    int driverId,
    String tripKey,
    double lat,
    double lng,
    double speedKmh,
  ) => client.safety.ping(driverId, tripKey, lat, lng, speedKmh);

  @override
  Future<p.CommutePlan> scheduleSave(p.CommutePlan plan) =>
      client.schedule.saveTrip(plan);

  @override
  Future<List<p.ScheduledTrip>> scheduleUpcoming(int riderId) =>
      client.schedule.upcoming(riderId);

  @override
  Future<List<p.MatchResult>> scheduleMatches(int planId) =>
      client.schedule.matches(planId);

  @override
  Future<p.TripRequest> scheduleRequest(
    int riderId,
    int myPlanId,
    int theirPlanId,
  ) => client.schedule.requestSeat(riderId, myPlanId, theirPlanId);

  @override
  Future<p.TripRequest> scheduleRespond(
    int riderId,
    int requestId,
    bool accept,
  ) => client.schedule.respond(riderId, requestId, accept);

  @override
  Future<bool> scheduleCancel(int riderId, int planId) =>
      client.schedule.cancelTrip(riderId, planId);

  @override
  Future<List<p.EmergencyContact>> emergencyContacts(int riderId) =>
      client.safety.contacts(riderId);

  @override
  Future<List<p.EmergencyContact>> addEmergencyContact(
    int riderId,
    String name,
    String phone,
    String? relation,
  ) => client.safety.addContact(riderId, name, phone, relation);

  @override
  Future<List<p.EmergencyContact>> removeEmergencyContact(
    int riderId,
    int contactId,
  ) => client.safety.removeContact(riderId, contactId);

  @override
  Future<p.SosResult> sos(
    int riderId,
    String tripKey,
    double lat,
    double lng,
  ) => client.safety.sos(riderId, tripKey, lat, lng);

  @override
  Future<p.TripShare> shareTrip(int riderId, String tripKey) =>
      client.safety.shareTrip(riderId, tripKey);

  @override
  Future<p.DriverCard> driverCard(int driverId) =>
      client.safety.driverCard(driverId);

  @override
  Future<p.InviteInfo> invite(int riderId) => client.safety.invite(riderId);

  @override
  Future<p.AssistantReply> assistantChat(
    int riderId,
    String text,
    String language, {
    double? lat,
    double? lng,
  }) => client.assistant.chat(riderId, text, language, lat, lng);

  @override
  Future<void> assistantReset(int riderId) => client.assistant.reset(riderId);

  @override
  Future<String> assistantSpeak(String text, String language) =>
      client.assistant.speak(text, language);

  @override
  Future<String> assistantListen(
    String audioBase64,
    String mimeType,
    String language,
  ) => client.assistant.listen(audioBase64, mimeType, language);
}
