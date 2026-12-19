/// Hyderabad demo data for PoolUp. [Seed.run] wipes every PoolUp table and
/// loads orgs, riders, plans, crews, two weeks of ride history with splits
/// and points, plus the badge, quest and reward catalogues.
///
/// The history is simulated with the same rules the live endpoints use
/// (Rules.split, Rules.nextStreak, points and reliability deltas), so every
/// rider's stats add up to their ledger.
library;

import 'dart:math' as math;

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'geo.dart';
import 'identity.dart';
import 'ride_engine.dart';
import 'rules.dart';

class Seed {
  /// Phone of the demo hero, Ravi Kumar.
  static const heroPhone = '9000000001';

  /// Phone of Ravi's driver, Sai Teja.
  static const driverPhone = '9000000002';

  static const heroPoints = 420;

  /// Working days of history before today.
  static const historyDays = 10;

  /// Wipes and reloads everything in one transaction.
  static Future<void> run(Session session, {DateTime? now}) async {
    await session.db.transaction((tx) async {
      await wipe(session, tx);
      final at = now ?? DateTime.now().toUtc();
      await _Builder(session, tx, at).build();
      // Open today's ride for the hero crew so the demo starts ready.
      final hero = await Crew.db.findFirstRow(
        session,
        where: (t) => t.name.equals('Kompally → CMRTC 8:30 AM'),
        transaction: tx,
      );
      if (hero != null) {
        await RideEngine.ensureRide(
          session,
          hero,
          Rules.todayIst(at),
          transaction: tx,
        );
      }
    });
  }

  /// Deletes every PoolUp row, children before parents.
  static Future<void> wipe(Session session, Transaction tx) async {
    final all = Constant.bool(true);
    await SosEvent.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
    await TripShare.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
    await TripSafety.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
    await LiveRequest.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
    await EmergencyContact.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
    await DriverProfile.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
    await Dispute.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
    await Split.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
    await RideMember.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
    await Ride.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
    await Redemption.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
    await RiderBadge.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
    await PointsEntry.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
    await TripRequest.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
    await JoinRequest.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
    await Crew.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
    await CommutePlan.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
    await Rider.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
    await Org.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
    await Badge.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
    await Quest.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
    await Reward.db.deleteWhere(
      session,
      where: (_) => all,
      transaction: tx,
      noReturn: true,
    );
  }

  // ---------------------------------------------------------------------
  // Catalogues
  // ---------------------------------------------------------------------

  static final badges = [
    Badge(
      code: 'FIRST_POOL',
      title: 'First Pool',
      description: 'Completed your first shared ride.',
      icon: '🚀',
    ),
    Badge(
      code: 'STREAK_7',
      title: '7-Day Streak',
      description: 'Pooled 7 working days in a row.',
      icon: '🔥',
    ),
    Badge(
      code: 'STREAK_30',
      title: '30-Day Streak',
      description: 'Pooled 30 working days in a row.',
      icon: '🏆',
    ),
    Badge(
      code: 'ZERO_NOSHOW_WEEK',
      title: 'Zero No-Show Week',
      description: 'Showed up for every ride you confirmed this week.',
      icon: '✅',
    ),
    Badge(
      code: 'CREW_CAPTAIN',
      title: 'Crew Captain',
      description: 'Started a crew and got your first rider.',
      icon: '🧑‍✈️',
    ),
    Badge(
      code: 'CAMPUS_CHAMP',
      title: 'Campus Champion',
      description: 'Top pooler of your college or office this month.',
      icon: '🎓',
    ),
    Badge(
      code: 'CO2_100',
      title: '100 kg CO₂ Saved',
      description: 'Your pooling has saved 100 kg of CO₂.',
      icon: '🌱',
    ),
    Badge(
      code: 'EARLY_BIRD',
      title: 'Early Bird',
      description: 'Checked in on time, before 8:30 AM, five times.',
      icon: '🌅',
    ),
  ];

  static final quests = [
    Quest(
      code: 'POOL_4_DAYS',
      title: 'Pool 4 days this week',
      target: 4,
      rewardPoints: 50,
    ),
    Quest(
      code: 'BRING_RIDER',
      title: 'Bring a new rider',
      target: 1,
      rewardPoints: 100,
    ),
    Quest(
      code: 'SETTLE_ALL',
      title: 'Settle every split on time',
      target: 1,
      rewardPoints: 30,
    ),
  ];

  static final rewards = [
    Reward(
      title: '₹100 fuel voucher',
      partner: 'HP Petrol',
      cost: 300,
      icon: '⛽',
      stock: 100,
    ),
    Reward(
      title: 'Chai on us',
      partner: 'Chai Point',
      cost: 80,
      icon: '☕',
      stock: 100,
    ),
    Reward(
      title: 'Metro card ₹50',
      partner: 'Hyderabad Metro',
      cost: 150,
      icon: '🚇',
      stock: 100,
    ),
    Reward(
      title: 'Priority matching for a week',
      partner: 'PoolUp',
      cost: 200,
      icon: '⚡',
      stock: 100,
    ),
    Reward(
      title: 'PoolUp T-shirt',
      partner: 'PoolUp',
      cost: 600,
      icon: '👕',
      stock: 100,
    ),
  ];

  static final orgs = [
    Org(
      name: 'CMR Technical Campus',
      type: 'college',
      emailDomain: 'cmrtc.ac.in',
      area: 'Kandlakoya',
    ),
    Org(
      name: 'Infosys Gachibowli',
      type: 'office',
      emailDomain: 'infosys.com',
      area: 'Gachibowli',
    ),
    Org(
      name: 'TCS Synergy Park',
      type: 'office',
      emailDomain: 'tcs.com',
      area: 'Gachibowli',
    ),
    Org(
      name: 'Deloitte HITEC City',
      type: 'office',
      emailDomain: 'deloitte.com',
      area: 'HITEC City',
    ),
    Org(
      name: 'Vasavi College of Engineering',
      type: 'college',
      emailDomain: 'staff.vce.ac.in',
      area: 'Ibrahimbagh',
    ),
  ];

  /// Named places, (lat, lng).
  static const places = <String, (double, double)>{
    'CMRTC': (17.5946, 78.4875),
    'HITEC City': (17.4435, 78.3772),
    'Gachibowli': (17.4401, 78.3489),
    'Kondapur': (17.4647, 78.3639),
    'Madhapur': (17.4483, 78.3915),
    'Ameerpet': (17.4375, 78.4483),
    'Secunderabad': (17.4399, 78.4983),
    'Kukatpally': (17.4849, 78.4138),
    'Miyapur': (17.4969, 78.3578),
    'Kompally': (17.5406, 78.4867),
    'Medchal': (17.6297, 78.4814),
    'Financial District': (17.4156, 78.3426),
    // Extra spots near the hero's route, so matching has variety.
    'Pet Basheerabad': (17.5297, 78.4797),
    'Dulapally': (17.5450, 78.4620),
    'Kandlakoya': (17.5990, 78.4890),
    'Kompally X Roads': (17.5370, 78.4840),
    'Vasavi College': (17.3846, 78.3843),
    'RGIA Airport': (17.2403, 78.4294),
  };
}

// -----------------------------------------------------------------------
// Static demo definitions
// -----------------------------------------------------------------------

const _cmrtc = 0, _infosys = 1, _tcs = 2, _deloitte = 3, _vasavi = 4;

class _RiderDef {
  final String name;
  final String gender;
  final int org;
  final VehicleType vehicle;
  final double? kmpl;
  final String? upi;
  final bool womenOnly;

  /// Rides completed before the two-week window.
  final int priorRides;

  /// Reliability when the two-week window starts.
  final int reliability;
  const _RiderDef(
    this.name,
    this.gender,
    this.org,
    this.vehicle, {
    this.kmpl,
    this.upi,
    this.womenOnly = false,
    this.priorRides = 0,
    this.reliability = Rules.reliabilityStart,
  });
}

/// (car make, car model, bike make, bike model) for seeded driver cards.
const _vehicles = [
  ('Maruti Suzuki', 'Swift', 'Honda', 'Activa 6G'),
  ('Hyundai', 'i20', 'Bajaj', 'Pulsar 150'),
  ('Tata', 'Nexon', 'TVS', 'Jupiter'),
  ('Honda', 'City', 'Royal Enfield', 'Classic 350'),
  ('Kia', 'Seltos', 'Hero', 'Splendor Plus'),
];
const _colours = ['White', 'Silver', 'Grey', 'Blue', 'Red', 'Black'];
const _series = ['EK', 'FA', 'EZ', 'GB', 'HC', 'ED'];

const _none = VehicleType.none,
    _bike = VehicleType.bike,
    _car = VehicleType.car;

/// Index i is phone 90000000(i+1).
const _riders = [
  _RiderDef(
    'Ravi Kumar',
    'male',
    _cmrtc,
    _none,
    priorRides: 8,
    reliability: 78,
  ),
  _RiderDef(
    'Sai Teja',
    'male',
    _cmrtc,
    _bike,
    kmpl: 45,
    upi: 'saiteja@okaxis',
    priorRides: 14,
  ),
  _RiderDef(
    'Priya Reddy',
    'female',
    _cmrtc,
    _car,
    kmpl: 16,
    upi: 'priya@okhdfcbank',
    priorRides: 22,
  ),
  _RiderDef('Ananya Sharma', 'female', _cmrtc, _none, priorRides: 12),
  _RiderDef('Karthik Rao', 'male', _cmrtc, _none, priorRides: 3),
  _RiderDef(
    'Harsha Vardhan',
    'male',
    _cmrtc,
    _bike,
    kmpl: 50,
    upi: 'harsha@ybl',
  ),
  _RiderDef(
    'Meghana Rao',
    'female',
    _cmrtc,
    _car,
    kmpl: 14,
    upi: 'meghana@okicici',
  ),
  _RiderDef(
    'Srinivas Reddy',
    'male',
    _infosys,
    _car,
    kmpl: 15,
    upi: 'srinivas@okaxis',
    priorRides: 30,
  ),
  _RiderDef('Divya Lakshmi', 'female', _infosys, _none, priorRides: 26),
  _RiderDef('Rahul Varma', 'male', _infosys, _none, priorRides: 18),
  _RiderDef(
    'Naveen Kumar',
    'male',
    _tcs,
    _bike,
    kmpl: 42,
    upi: 'naveen@ybl',
    priorRides: 4,
  ),
  _RiderDef('Sravani Goud', 'female', _tcs, _none, priorRides: 2),
  _RiderDef(
    'Aditya Chowdary',
    'male',
    _deloitte,
    _car,
    kmpl: 13,
    upi: 'aditya@okhdfcbank',
    priorRides: 40,
  ),
  _RiderDef('Pooja Nair', 'female', _deloitte, _none, priorRides: 35),
  _RiderDef('Vikram Reddy', 'male', _deloitte, _none, priorRides: 20),
  _RiderDef(
    'Suresh Naidu',
    'male',
    _vasavi,
    _car,
    kmpl: 15,
    upi: 'suresh@okaxis',
  ),
  _RiderDef('Bhavana Kandula', 'female', _deloitte, _none),
  _RiderDef('Kiran Kumar', 'male', _infosys, _none),
  _RiderDef(
    'Anil Kumar',
    'male',
    _cmrtc,
    _car,
    kmpl: 15,
    upi: 'anil@okaxis',
  ),
  _RiderDef('Swathi Reddy', 'female', _vasavi, _none, womenOnly: true),
];

const _ravi = 0, _sai = 1, _priya = 2, _ananya = 3, _karthik = 4;
const _harsha = 5, _meghana = 6, _srinivas = 7, _divya = 8, _rahul = 9;
const _naveen = 10, _sravani = 11, _aditya = 12, _pooja = 13, _vikram = 14;
const _suresh = 15, _bhavana = 16, _kiran = 17, _anil = 18, _swathi = 19;

const _weekdays = [1, 2, 3, 4, 5];

// Hero crew rides every day so the weekend demo always has a ride.
const _everyDay = [1, 2, 3, 4, 5, 6, 7];

class _PlanDef {
  final int rider;
  final PlanRole role;
  final int seats;
  final String pickup;
  final String drop;
  final int depart;
  final int flex;
  final List<int> days;
  const _PlanDef(
    this.rider,
    this.role,
    this.pickup,
    this.drop,
    this.depart, {
    this.seats = 1,
    this.flex = 30,
    this.days = _weekdays,
  });
}

const _off = PlanRole.offering, _seek = PlanRole.seeking;

const _plans = [
  // 0..1: the hero's crew.
  _PlanDef(_ravi, _seek, 'Kompally', 'CMRTC', 510, days: _everyDay),
  _PlanDef(_sai, _off, 'Kompally', 'CMRTC', 510, days: _everyDay),
  // 2..4: Priya's crew, one seat still free.
  _PlanDef(_priya, _off, 'Pet Basheerabad', 'CMRTC', 500, seats: 3),
  _PlanDef(_ananya, _seek, 'Pet Basheerabad', 'CMRTC', 500),
  _PlanDef(_karthik, _seek, 'Pet Basheerabad', 'CMRTC', 505),
  // 5..7: more offers near Kompally, so Ravi sees several matches.
  _PlanDef(_harsha, _off, 'Dulapally', 'Kandlakoya', 525),
  _PlanDef(
    _meghana,
    _off,
    'Kompally',
    'CMRTC',
    540,
    seats: 2,
    flex: 45,
    days: [1, 3, 5],
  ),
  _PlanDef(
    _anil,
    _off,
    'Kompally X Roads',
    'CMRTC',
    515,
    seats: 3,
    days: [1, 2, 3, 4, 5, 6],
  ),
  // 8..11: Infosys crew plus a rider waiting for approval.
  _PlanDef(_srinivas, _off, 'Kondapur', 'Gachibowli', 540, seats: 3),
  _PlanDef(_divya, _seek, 'Kondapur', 'Gachibowli', 540),
  _PlanDef(_rahul, _seek, 'Kondapur', 'Gachibowli', 545),
  _PlanDef(_kiran, _seek, 'Kondapur', 'Gachibowli', 550),
  // 12..13: TCS bike crew.
  _PlanDef(_naveen, _off, 'Miyapur', 'Gachibowli', 525),
  _PlanDef(_sravani, _seek, 'Miyapur', 'Gachibowli', 525),
  // 14..16: Deloitte car crew.
  _PlanDef(_aditya, _off, 'Ameerpet', 'HITEC City', 555, seats: 4),
  _PlanDef(_pooja, _seek, 'Ameerpet', 'HITEC City', 555),
  _PlanDef(_vikram, _seek, 'Ameerpet', 'HITEC City', 560),
  // 17..19: open plans.
  _PlanDef(_bhavana, _seek, 'Madhapur', 'HITEC City', 570),
  _PlanDef(_suresh, _off, 'Secunderabad', 'Vasavi College', 470, seats: 3),
  _PlanDef(_swathi, _seek, 'Secunderabad', 'Vasavi College', 480),
];

class _CrewDef {
  final int plan;
  final List<int> members;

  /// First working-day index (0..9) the crew rode.
  final int startDay;
  const _CrewDef(this.plan, this.members, {this.startDay = 0});
}

const _crews = [
  _CrewDef(1, [_ravi]),
  _CrewDef(2, [_ananya, _karthik], startDay: 2),
  _CrewDef(8, [_divya, _rahul]),
  _CrewDef(12, [_sravani], startDay: 5),
  _CrewDef(14, [_pooja, _vikram], startDay: 1),
];

/// (crew index, working-day index, rider) that did not show up.
const _noShows = [(0, 3, _ravi)];

/// Crew indexes whose last two rides (not just the last) are unpaid.
const _twoUnpaid = {2};

// -----------------------------------------------------------------------
// Builder
// -----------------------------------------------------------------------

class _Stats {
  int points = 0;
  int reliability = Rules.reliabilityStart;
  int streak = 0;
  int best = 0;
  int freezes = 0;
  DateTime? last;
  double money = 0;
  double co2 = 0;
  double km = 0;
  int rides = 0;
  int noShows = 0;
  int windowPoints = 0;
  DateTime? firstRide;
  DateTime? streak7At;
  final rideTimes = <DateTime>[];
}

class _Builder {
  final Session session;
  final Transaction tx;
  final DateTime now;
  final rng = math.Random(42);
  final points = <PointsEntry>[];
  final stats = <int, _Stats>{};
  late final List<int> riderIds;
  late final DateTime today;
  late final List<DateTime> days;
  late final DateTime baseDate;

  _Builder(this.session, this.tx, this.now);

  _Stats _s(int idx) => stats.putIfAbsent(idx, _Stats.new);

  void _award(int idx, int delta, String reason, DateTime at) {
    final s = _s(idx);
    s.points += delta;
    points.add(
      PointsEntry(
        riderId: riderIds[idx],
        delta: delta,
        reason: reason,
        createdAt: at,
      ),
    );
  }

  Future<void> build() async {
    today = Rules.todayIst(now);
    days = [];
    var d = today;
    while (days.length < Seed.historyDays) {
      d = Rules.previousWorkingDay(d);
      days.insert(0, d);
    }
    baseDate = days.first.subtract(const Duration(days: 21));

    await Badge.db.insert(session, Seed.badges, transaction: tx);
    await Quest.db.insert(session, Seed.quests, transaction: tx);
    await Reward.db.insert(session, Seed.rewards, transaction: tx);
    final orgIds = [
      for (final o in await Org.db.insert(session, Seed.orgs, transaction: tx))
        o.id!,
    ];

    // Riders (stats are filled in after the history simulation).
    final home = <int, _PlanDef>{};
    for (final p in _plans) {
      home.putIfAbsent(p.rider, () => p);
    }
    final riderRows = <Rider>[];
    for (var i = 0; i < _riders.length; i++) {
      final r = _riders[i];
      final p = home[i];
      final h = p == null ? null : Seed.places[p.pickup]!;
      final w = p == null ? null : Seed.places[p.drop]!;
      riderRows.add(
        Rider(
          name: r.name,
          phone: '90000000${(i + 1).toString().padLeft(2, '0')}',
          gender: r.gender,
          orgId: orgIds[r.org],
          orgVerified: i != _kiran && i != _bhavana,
          vehicle: r.vehicle,
          mileageKmpl: r.kmpl,
          upiVpa: r.upi,
          homeLabel: p?.pickup,
          homeLat: h?.$1,
          homeLng: h?.$2,
          workLabel: p?.drop,
          workLat: w?.$1,
          workLng: w?.$2,
          womenOnly: r.womenOnly,
          reliability: Rules.reliabilityStart,
          referralCode:
              '${Identity.referralPrefix(r.name)}${(i * 7 + 13) % 90 + 10}',
          referredById: null,
          createdAt: baseDate.subtract(Duration(days: 10 + i)),
        ),
      );
    }
    final riders = await Rider.db.insert(session, riderRows, transaction: tx);
    riderIds = [for (final r in riders) r.id!];
    for (var i = 0; i < _riders.length; i++) {
      _s(i).reliability = _riders[i].reliability;
    }

    // Plans.
    final planRows = [
      for (final p in _plans)
        () {
          final a = Seed.places[p.pickup]!;
          final b = Seed.places[p.drop]!;
          final def = _riders[p.rider];
          return CommutePlan(
            riderId: riderIds[p.rider],
            role: p.role,
            type: PlanType.daily,
            vehicle: p.role == PlanRole.offering ? def.vehicle : _none,
            seats: p.role == PlanRole.offering
                ? (def.vehicle == _bike ? 1 : p.seats)
                : 1,
            pickupLabel: p.pickup,
            pickupLat: a.$1,
            pickupLng: a.$2,
            dropLabel: p.drop,
            dropLat: b.$1,
            dropLng: b.$2,
            departMinutes: p.depart,
            flexMinutes: p.flex,
            days: p.days,
            distanceKm: roadKm(a.$1, a.$2, b.$1, b.$2),
            active: true,
          );
        }(),
    ];
    final plans = await CommutePlan.db.insert(
      session,
      planRows,
      transaction: tx,
    );

    // Crews and their accepted join requests.
    final crewRows = <Crew>[];
    for (final c in _crews) {
      final p = plans[c.plan];
      crewRows.add(
        Crew(
          name: Identity.crewName(p.pickupLabel, p.dropLabel, p.departMinutes),
          driverId: p.riderId,
          planId: p.id!,
          memberIds: [for (final m in c.members) riderIds[m]],
          streak: 0,
          bestStreak: 0,
          active: true,
        ),
      );
    }
    var crews = await Crew.db.insert(session, crewRows, transaction: tx);
    final planOf = <int, int>{
      for (var i = 0; i < _plans.length; i++)
        if (_plans[i].role == _seek) _plans[i].rider: i,
    };
    final joins = <JoinRequest>[];
    for (var ci = 0; ci < _crews.length; ci++) {
      for (final m in _crews[ci].members) {
        joins.add(
          JoinRequest(
            crewId: crews[ci].id!,
            riderId: riderIds[m],
            planId: plans[planOf[m]!].id!,
            status: 'accepted',
            createdAt: _at(days[_crews[ci].startDay], -24 * 60),
          ),
        );
      }
    }
    // Kiran is waiting for Srinivas to accept.
    joins.add(
      JoinRequest(
        crewId: crews[2].id!,
        riderId: riderIds[_kiran],
        planId: plans[planOf[_kiran]!].id!,
        status: 'pending',
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
    );
    await JoinRequest.db.insert(session, joins, transaction: tx);

    // Referral: Ravi brought Karthik.
    final referralAt = baseDate.subtract(const Duration(days: 2));
    _award(_ravi, Rules.referralPoints, 'referral', referralAt);
    _award(_karthik, Rules.referralPoints, 'referral', referralAt);

    crews = await _simulate(crews, plans);
    _weeklyQuests();
    _priorHistory(plans);

    await PointsEntry.db.insert(session, points, transaction: tx);
    await RiderBadge.db.insert(session, _badges(), transaction: tx);

    final updated = <Rider>[];
    for (var i = 0; i < riders.length; i++) {
      final s = _s(i);
      updated.add(
        riders[i].copyWith(
          points: s.points,
          lifetimePoints: s.points,
          reliability: Rules.clampReliability(s.reliability),
          currentStreak: s.streak,
          bestStreak: s.best,
          lastRideDate: s.last,
          streakFreezes: s.freezes,
          moneySaved: round2(s.money),
          co2SavedKg: round2(s.co2),
          kmPooled: round2(s.km),
          ridesCompleted: s.rides,
          referredById: i == _karthik ? riderIds[_ravi] : null,
          isAmbassador: i == _sai || i == _aditya,
        ),
      );
    }
    await Rider.db.update(session, updated, transaction: tx);
    await _safetyData(riderIds);
    await _scheduledTrips(riderIds);
  }

  /// Two scheduled (one-time) trips so the Schedule screen has matches:
  /// Priya drives Kompally to RGIA airport next Saturday 6 PM with 2 free
  /// seats, and Ananya needs a seat Kompally to HITEC City next Sunday
  /// 10 AM. Dates are the next Saturday and Sunday after today (IST).
  Future<void> _scheduledTrips(List<int> riderIds) async {
    DateTime next(int weekday) {
      final ahead = (weekday - today.weekday + 7) % 7;
      return today.add(Duration(days: ahead == 0 ? 7 : ahead));
    }

    CommutePlan trip(
      int rider,
      PlanRole role,
      String from,
      String to,
      DateTime date,
      int depart,
      int seats,
    ) {
      final a = Seed.places[from]!;
      final b = Seed.places[to]!;
      return CommutePlan(
        riderId: riderIds[rider],
        role: role,
        type: PlanType.oneTime,
        vehicle: role == PlanRole.offering ? _riders[rider].vehicle : _none,
        seats: seats,
        pickupLabel: from,
        pickupLat: a.$1,
        pickupLng: a.$2,
        dropLabel: to,
        dropLat: b.$1,
        dropLng: b.$2,
        departMinutes: depart,
        flexMinutes: 30,
        days: [date.weekday],
        oneTimeDate: date,
        distanceKm: roadKm(a.$1, a.$2, b.$1, b.$2),
        active: true,
      );
    }

    await CommutePlan.db.insert(session, [
      trip(
        _priya,
        PlanRole.offering,
        'Kompally',
        'RGIA Airport',
        next(6),
        18 * 60,
        2,
      ),
      trip(
        _ananya,
        PlanRole.seeking,
        'Kompally',
        'HITEC City',
        next(7),
        10 * 60,
        1,
      ),
    ], transaction: tx);
  }

  /// Driver cards for everyone with a vehicle, Ravi's emergency contacts
  /// and one open live request (Ananya, Kompally to CMRTC) for the demo.
  Future<void> _safetyData(List<int> riderIds) async {
    final profiles = <DriverProfile>[];
    for (var i = 0; i < _riders.length; i++) {
      final def = _riders[i];
      if (def.vehicle == _none) continue;
      final car = def.vehicle == _car;
      final v = _vehicles[i % _vehicles.length];
      final ratings = 6 + (i * 5) % 30;
      profiles.add(
        DriverProfile(
          riderId: riderIds[i],
          vehicleMake: car ? v.$1 : v.$3,
          vehicleModel: car ? v.$2 : v.$4,
          vehicleColour: _colours[i % _colours.length],
          plateNumber:
              'TS ${((8 + i * 3) % 40 + 1).toString().padLeft(2, '0')} '
              '${_series[i % _series.length]} ${((1000 + i * 731) % 9000).toString().padLeft(4, '0')}',
          licenceVerified: i % 5 != 4,
          phoneVerified: true,
          ratingSum: ratings * (4.9 - (i % 4) * 0.15),
          ratingCount: ratings,
          safetyScore: 96 - (i % 4) * 3,
        ),
      );
    }
    await DriverProfile.db.insert(session, profiles, transaction: tx);
    await EmergencyContact.db.insert(session, [
      EmergencyContact(
        riderId: riderIds[_ravi],
        name: 'Lakshmi Kumar',
        phone: '9849012345',
        relation: 'Mother',
      ),
      EmergencyContact(
        riderId: riderIds[_ravi],
        name: 'Suresh Kumar',
        phone: '9848022338',
        relation: 'Brother',
      ),
    ], transaction: tx);
    final from = Seed.places['Kompally']!;
    final to = Seed.places['CMRTC']!;
    await LiveRequest.db.insertRow(
      session,
      LiveRequest(
        riderId: riderIds[_ananya],
        fromLabel: 'Kompally',
        fromLat: from.$1,
        fromLng: from.$2,
        toLabel: 'CMR Technical Campus',
        toLat: to.$1,
        toLng: to.$2,
        status: 'searching',
        createdAt: now,
        expiresAt: now.add(const Duration(minutes: 20)),
      ),
      transaction: tx,
    );
  }

  /// UTC instant for [minutes] after midnight IST on [day].
  DateTime _at(DateTime day, int minutes) =>
      day.add(Duration(minutes: minutes - 330));

  Future<List<Crew>> _simulate(
    List<Crew> crews,
    List<CommutePlan> plans,
  ) async {
    final rides = <Ride>[];
    final rideMembers = <List<RideMember>>[];
    final rideSplits = <List<Split>>[];
    final crewStreak = List<int>.filled(_crews.length, 0);
    final crewBest = List<int>.filled(_crews.length, 0);
    final crewLast = List<DateTime?>.filled(_crews.length, null);

    for (var di = 0; di < days.length; di++) {
      final day = days[di];
      for (var ci = 0; ci < _crews.length; ci++) {
        final def = _crews[ci];
        if (di < def.startDay) continue;
        final planDef = _plans[def.plan];
        final plan = plans[def.plan];
        final driverIdx = planDef.rider;
        final driver = _riders[driverIdx];
        final start = _at(day, plan.departMinutes);
        final done = start.add(const Duration(minutes: 50));

        final present = <int>[];
        final members = <RideMember>[];
        for (final m in def.members) {
          final noShow = _noShows.contains((ci, di, m));
          members.add(
            RideMember(
              rideId: 0,
              riderId: riderIds[m],
              status: noShow ? MemberStatus.noShow : MemberStatus.checkedIn,
              checkedInAt: noShow
                  ? null
                  : start.add(Duration(minutes: rng.nextInt(6))),
              confirmedVia: rng.nextInt(4) == 0 ? 'voice' : 'app',
            ),
          );
          if (noShow) {
            _s(m).reliability += Rules.reliabilityNoShow;
            _s(m).noShows++;
          } else {
            present.add(m);
          }
        }

        final split = Rules.split(
          distanceKm: plan.distanceKm,
          detourKm: 0,
          mileageKmpl: Rules.mileageFor(driver.vehicle.name, driver.kmpl),
          tollCost: 0,
          riders: present.length,
        );
        rides.add(
          Ride(
            crewId: crews[ci].id!,
            date: day,
            status: RideStatus.completed,
            pin: (1000 + rng.nextInt(9000)).toString(),
            distanceKm: plan.distanceKm,
            tollCost: 0,
            detourKm: 0,
            petrolPrice: Rules.petrolPrice,
            totalCost: split.total,
            perHead: split.perHead,
            completedAt: done,
          ),
        );
        rideMembers.add(members);

        final lastDay = di == days.length - 1;
        final unpaid =
            lastDay || (_twoUnpaid.contains(ci) && di == days.length - 2);
        final splits = <Split>[];
        for (final m in present) {
          splits.add(
            Split(
              rideId: 0,
              payerId: riderIds[m],
              payeeId: riderIds[driverIdx],
              amount: split.perHead,
              status: unpaid ? SplitStatus.unpaid : SplitStatus.settled,
              upiLink: Rules.upiLink(
                vpa: driver.upi!,
                name: driver.name,
                amount: split.perHead,
                date: day,
              ),
              paidAt: unpaid ? null : done.add(Duration(hours: 2 + di % 5)),
            ),
          );
          _rideDone(m, day, done, plan.distanceKm);
          _award(m, Rules.ridePoints, 'ride', done);
          _award(m, Rules.onTimeCheckInPoints, 'checkin', done);
          final s = _s(m);
          s.money += Rules.soloCost(plan.distanceKm) - split.perHead;
          s.co2 += Rules.co2Saved(plan.distanceKm);
        }
        rideSplits.add(splits);

        if (present.isNotEmpty) {
          _rideDone(driverIdx, day, done, plan.distanceKm);
          _award(driverIdx, Rules.ridePoints, 'ride', done);
          _award(
            driverIdx,
            Rules.driverPerRiderPoints * present.length,
            'driverBonus',
            done,
          );
          _s(driverIdx).money += split.perHead * present.length;
        }

        if (present.length == def.members.length) {
          crewStreak[ci]++;
          crewBest[ci] = math.max(crewBest[ci], crewStreak[ci]);
        } else {
          crewStreak[ci] = 0;
        }
        crewLast[ci] = day;
      }
    }

    final saved = await Ride.db.insert(session, rides, transaction: tx);
    final allMembers = <RideMember>[];
    final allSplits = <Split>[];
    for (var i = 0; i < saved.length; i++) {
      final id = saved[i].id!;
      allMembers.addAll(rideMembers[i].map((m) => m.copyWith(rideId: id)));
      allSplits.addAll(rideSplits[i].map((s) => s.copyWith(rideId: id)));
    }
    await RideMember.db.insert(session, allMembers, transaction: tx);
    await Split.db.insert(session, allSplits, transaction: tx);

    return Crew.db.update(session, [
      for (var ci = 0; ci < crews.length; ci++)
        crews[ci].copyWith(
          streak: crewStreak[ci],
          bestStreak: crewBest[ci],
          lastCompletedDate: crewLast[ci],
        ),
    ], transaction: tx);
  }

  /// Personal streak, milestone bonus, reliability and km for one ride.
  void _rideDone(int idx, DateTime day, DateTime at, double km) {
    final s = _s(idx);
    final next = Rules.nextStreak(
      current: s.streak,
      freezes: s.freezes,
      lastRide: s.last,
      today: day,
    );
    final grew = next.streak > s.streak;
    s.streak = next.streak;
    s.freezes = next.freezes;
    s.best = math.max(s.best, s.streak);
    if (s.streak >= 7) s.streak7At ??= at;
    s.last = day;
    s.reliability = Rules.clampReliability(
      s.reliability + Rules.reliabilityComplete,
    );
    s.km += km;
    s.rides++;
    s.firstRide ??= at;
    s.rideTimes.add(at);
    if (grew) {
      final bonus = Rules.milestoneBonus(s.streak);
      if (bonus > 0) _award(idx, bonus, 'streakBonus', at);
    }
  }

  /// POOL_4_DAYS for every finished Mon–Sun week with 4+ rides.
  void _weeklyQuests() {
    final quest = Seed.quests.first;
    for (final e in stats.entries) {
      final byWeek = <DateTime, List<DateTime>>{};
      for (final t in e.value.rideTimes) {
        final ist = t.add(const Duration(hours: 5, minutes: 30));
        final day = DateTime.utc(ist.year, ist.month, ist.day);
        final monday = day.subtract(Duration(days: day.weekday - 1));
        byWeek.putIfAbsent(monday, () => []).add(t);
      }
      for (final w in byWeek.entries) {
        final weekOver = !w.key.add(const Duration(days: 7)).isAfter(today);
        if (weekOver && w.value.length >= quest.target) {
          _award(
            e.key,
            quest.rewardPoints,
            'quest',
            w.value.last.add(const Duration(minutes: 1)),
          );
        }
      }
    }
  }

  /// Rides before the window, as one ledger line per rider, so totals
  /// look lived-in. Ravi's line is sized to land on [Seed.heroPoints].
  void _priorHistory(List<CommutePlan> plans) {
    final at = baseDate;
    for (var i = 0; i < _riders.length; i++) {
      final prior = _riders[i].priorRides;
      if (prior == 0) continue;
      final s = _s(i);
      final windowRides = s.rides == 0 ? 1 : s.rides;
      // Average per ride inside the window, without referral or quests.
      final ridePts = points
          .where(
            (p) =>
                p.riderId == riderIds[i] &&
                (p.reason == 'ride' ||
                    p.reason == 'checkin' ||
                    p.reason == 'driverBonus'),
          )
          .fold<int>(0, (a, p) => a + p.delta);
      var lump = (ridePts / windowRides * prior).round();
      if (i == _ravi) lump = Seed.heroPoints - s.points;
      s.money += s.money / windowRides * prior;
      s.co2 += s.co2 / windowRides * prior;
      s.km += s.km / windowRides * prior;
      s.rides += prior;
      s.firstRide = at;
      _award(i, lump, 'ride', at);
    }
  }

  List<RiderBadge> _badges() {
    final out = <RiderBadge>[];
    void grant(int idx, String code, DateTime at) => out.add(
      RiderBadge(riderId: riderIds[idx], badgeCode: code, earnedAt: at),
    );
    for (final e in stats.entries) {
      final s = e.value;
      if (s.rides == 0) continue;
      grant(e.key, 'FIRST_POOL', s.firstRide!);
      if (s.streak7At != null) grant(e.key, 'STREAK_7', s.streak7At!);
      if (s.noShows == 0 && s.rideTimes.length >= 5) {
        grant(e.key, 'ZERO_NOSHOW_WEEK', s.rideTimes[4]);
      }
      if (s.co2 >= 100) grant(e.key, 'CO2_100', s.rideTimes.last);
    }
    for (final c in _crews) {
      final driver = _plans[c.plan].rider;
      final first = _s(driver).rideTimes;
      grant(driver, 'CREW_CAPTAIN', first.isEmpty ? baseDate : first.first);
    }
    grant(_sai, 'CAMPUS_CHAMP', _s(_sai).rideTimes.last);
    grant(_priya, 'EARLY_BIRD', _s(_priya).rideTimes.last);
    return out;
  }
}
