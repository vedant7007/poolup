import 'package:poolup_client/poolup_client.dart' as p;

import '../models/models.dart';
import 'api_repo.dart';

/// Toggle between local Hyderabad demo data and live Serverpod `poolup_client`.
const bool useMock = bool.fromEnvironment('USE_MOCK');

abstract class Repo {
  // Auth
  Future<bool> requestOtp(String phone);
  Future<Rider?> verifyOtp(String phone, String otp);
  Future<Rider> register({
    required String phone,
    required String name,
    String? gender,
    int? orgId,
    required VehicleType vehicle,
    double? mileageKmpl,
    String? upiVpa,
    String? referralCode,
  });
  Future<List<Org>> listOrgs();
  Future<Rider> verifyOrgEmail(int riderId, String email);
  Future<Rider> updateProfile(Rider rider);
  Future<Rider> getRider(int riderId);

  // Plan
  Future<CommutePlan> savePlan(CommutePlan plan);
  Future<List<CommutePlan>> myPlans(int riderId);
  Future<bool> deletePlan(int planId);
  Future<List<MatchResult>> findMatches(int planId, {int? overrideFlexMinutes});

  // Crew
  Future<Crew> createCrew(int driverId, int planId, String? name);
  Future<JoinRequest> requestJoin(int crewId, int riderId, int planId);
  Future<List<JoinRequest>> pendingRequests(int driverId);
  Future<JoinRequest> respondJoinRequest(int requestId, bool accept);
  Future<Crew?> myCrew(int riderId);
  Future<Crew> getCrew(int crewId);
  Future<List<Rider>> crewMembers(int crewId);
  Future<bool> leaveCrew(int crewId, int riderId);

  // Ride
  Future<Dashboard> dashboard(int riderId);
  Future<Ride> todayRide(int crewId);
  Future<Ride> getRide(int rideId);
  Future<RideMember> confirmTomorrow(int riderId, bool coming, String via);
  Future<Ride> startRide(int rideId, int driverId);
  Future<RideMember> checkIn(int rideId, int riderId, String pin);
  Future<List<RideSummary>> completeRide(
    int rideId,
    int driverId,
    double tollCost,
    double detourKm,
  );
  Future<BackupCancelResult> cancelRide(int rideId, int riderId);
  Future<RideMember> markNoShow(int rideId, int riderId, int driverId);
  Future<List<Ride>> rideHistory(int riderId);
  Future<List<RideMember>> rideMembers(int rideId);

  // Payment
  Future<List<Split>> mySplits(int riderId);
  Future<Split> getSplit(int splitId);
  Future<Split> markPaid(int splitId, int riderId);
  Future<Split> confirmReceived(int splitId, int driverId);
  Future<Dispute> raiseDispute(
    int splitId,
    int riderId,
    String reason,
    String? note,
  );
  Future<Dispute> respondDispute(
    int disputeId,
    bool accept,
    String? resolution,
  );
  Future<List<Dispute>> myDisputes(int riderId);

  // Game
  Future<List<PointsEntry>> pointsHistory(int riderId);
  Future<List<RiderBadge>> riderBadges(int riderId);
  Future<List<Badge>> allBadges();
  Future<List<QuestProgress>> quests(int riderId);
  Future<List<LeaderboardEntry>> leaderboard(
    String scope,
    int riderId, {
    bool weekly = true,
  });
  Future<List<Reward>> rewards();
  Future<Redemption> redeem(int riderId, int rewardId);
  Future<ImpactStats> impact(int riderId);
  Future<ImpactStats> orgImpact(int orgId);
  Future<Org> getOrg(int orgId);
  Future<int> referralStats(int riderId);

  // Live pool ("missed my bus") and safety. These use the server types
  // directly; the demo repo only supports contacts and invite offline.
  Future<p.LivePoolView> liveRequestNow(
    int riderId,
    String fromLabel,
    double fromLat,
    double fromLng,
    String toLabel,
    double toLat,
    double toLng,
  );
  Future<p.LivePoolView> liveStatus(int riderId, int requestId);
  Future<p.LivePoolView?> liveCurrent(int riderId);
  Future<p.LivePoolView> liveCancel(int riderId, int requestId);
  Future<List<p.LivePoolView>> liveOpenForDriver(int driverId);
  Future<p.LivePoolView> liveAccept(int driverId, int requestId);
  Future<p.DriverProfile> liveSetDrivingNow(int driverId, bool on);
  Future<p.LivePoolView?> liveDriving(int driverId);
  Future<p.LiveRequest> liveComplete(int riderId, int requestId);
  Future<p.TripSafety> safetyPing(
    int driverId,
    String tripKey,
    double lat,
    double lng,
    double speedKmh,
  );
  // Scheduled trips (one-time future pools)
  Future<p.CommutePlan> scheduleSave(p.CommutePlan plan);
  Future<List<p.ScheduledTrip>> scheduleUpcoming(int riderId);
  Future<List<p.MatchResult>> scheduleMatches(int planId);
  Future<p.TripRequest> scheduleRequest(
    int riderId,
    int myPlanId,
    int theirPlanId,
  );
  Future<p.TripRequest> scheduleRespond(
    int riderId,
    int requestId,
    bool accept,
  );
  Future<bool> scheduleCancel(int riderId, int planId);
  Future<List<p.EmergencyContact>> emergencyContacts(int riderId);
  Future<List<p.EmergencyContact>> addEmergencyContact(
    int riderId,
    String name,
    String phone,
    String? relation,
  );
  Future<List<p.EmergencyContact>> removeEmergencyContact(
    int riderId,
    int contactId,
  );
  Future<p.SosResult> sos(int riderId, String tripKey, double lat, double lng);
  Future<p.TripShare> shareTrip(int riderId, String tripKey);
  Future<p.DriverCard> driverCard(int driverId);
  Future<p.InviteInfo> invite(int riderId);

  // Conversational assistant (voice and text)
  Future<p.AssistantReply> assistantChat(
    int riderId,
    String text,
    String language, {
    double? lat,
    double? lng,
  });
  Future<void> assistantReset(int riderId);

  /// Natural server voice for [text]: base64 WAV, or '' when unavailable.
  Future<String> assistantSpeak(String text, String language);

  /// Server transcription of a short recording, or '' on failure.
  Future<String> assistantListen(
    String audioBase64,
    String mimeType,
    String language,
  );

  // Admin
  Future<Map<String, double>> adminMetrics();
}

Repo createRepo() => useMock ? MockRepo() : ApiRepo();

/// Realistic Hyderabad demo repository implementing the complete PoolUp flow.
class MockRepo implements Repo {
  static final MockRepo _instance = MockRepo._internal();
  factory MockRepo() => _instance;

  MockRepo._internal() {
    _seedInitialData();
  }

  final List<Org> _orgs = const [
    Org(
      id: 1,
      name: 'CMR Technical Campus',
      type: 'college',
      emailDomain: 'cmrtc.ac.in',
      area: 'Kandlakoya',
    ),
    Org(
      id: 2,
      name: 'Infosys Gachibowli',
      type: 'office',
      emailDomain: 'infosys.com',
      area: 'Gachibowli',
    ),
    Org(
      id: 3,
      name: 'TCS Synergy Park',
      type: 'office',
      emailDomain: 'tcs.com',
      area: 'Gachibowli',
    ),
    Org(
      id: 4,
      name: 'Deloitte HITEC',
      type: 'office',
      emailDomain: 'deloitte.com',
      area: 'HITEC City',
    ),
    Org(
      id: 5,
      name: 'Vasavi College',
      type: 'college',
      emailDomain: 'vce.ac.in',
      area: 'Ibrahimbagh',
    ),
  ];

  late Map<int, Rider> _riders;
  late List<CommutePlan> _plans;
  late Crew _crew;
  bool _inCrew = true;
  late Ride _todayRide;
  late List<RideMember> _rideMembers;
  late List<JoinRequest> _joinRequests;
  late List<Split> _splits;
  late List<Dispute> _disputes;
  late List<PointsEntry> _pointsEntries;
  late List<Badge> _badges;
  late List<RiderBadge> _riderBadges;
  late List<QuestProgress> _quests;
  late List<Reward> _rewards;
  final Set<int> _requestedPlanIds = {};
  int _nextId = 100;

  void _seedInitialData() {
    final now = DateTime.now();
    _riders = {
      1: Rider(
        id: 1,
        name: 'Ravi Kumar',
        phone: '9876543210',
        gender: 'Male',
        orgId: 1,
        orgVerified: true,
        vehicle: VehicleType.bike,
        mileageKmpl: 45.0,
        upiVpa: 'ravi.kumar@okaxis',
        homeLabel: 'Kompally',
        homeLat: 17.5406,
        homeLng: 78.4867,
        workLabel: 'CMR Technical Campus, Kandlakoya',
        workLat: 17.5946,
        workLng: 78.4875,
        womenOnly: false,
        points: 420,
        lifetimePoints: 420,
        reliability: 86,
        currentStreak: 6,
        bestStreak: 9,
        lastRideDate: now.subtract(const Duration(days: 1)),
        streakFreezes: 1,
        moneySaved: 1240.0,
        co2SavedKg: 18.4,
        kmPooled: 158.0,
        ridesCompleted: 14,
        referralCode: 'RAVI42',
        isAmbassador: true,
        createdAt: now.subtract(const Duration(days: 30)),
      ),
      2: Rider(
        id: 2,
        name: 'Sai Teja',
        phone: '98xxxx1122',
        gender: 'Male',
        orgId: 1,
        orgVerified: true,
        vehicle: VehicleType.bike,
        mileageKmpl: 45.0,
        upiVpa: 'saiteja@okicici',
        homeLabel: 'Kompally',
        homeLat: 17.5406,
        homeLng: 78.4867,
        workLabel: 'CMR Technical Campus, Kandlakoya',
        workLat: 17.5946,
        workLng: 78.4875,
        womenOnly: false,
        points: 790,
        lifetimePoints: 790,
        reliability: 94,
        currentStreak: 6,
        bestStreak: 12,
        lastRideDate: now.subtract(const Duration(days: 1)),
        streakFreezes: 2,
        moneySaved: 2150.0,
        co2SavedKg: 26.2,
        kmPooled: 225.0,
        ridesCompleted: 21,
        referralCode: 'SAIT09',
        isAmbassador: false,
        createdAt: now.subtract(const Duration(days: 45)),
      ),
      3: Rider(
        id: 3,
        name: 'Ananya Reddy',
        phone: '91xxxx3344',
        gender: 'Female',
        orgId: 1,
        orgVerified: true,
        vehicle: VehicleType.none,
        womenOnly: false,
        points: 510,
        lifetimePoints: 510,
        reliability: 91,
        currentStreak: 5,
        bestStreak: 8,
        streakFreezes: 1,
        moneySaved: 980.0,
        co2SavedKg: 14.1,
        kmPooled: 122.0,
        ridesCompleted: 11,
        referralCode: 'ANAN18',
        isAmbassador: false,
        createdAt: now.subtract(const Duration(days: 20)),
      ),
      4: Rider(
        id: 4,
        name: 'Karthik Rao',
        phone: '90xxxx5566',
        gender: 'Male',
        orgId: 2,
        orgVerified: true,
        vehicle: VehicleType.car,
        mileageKmpl: 15.0,
        upiVpa: 'karthik.rao@ybl',
        womenOnly: false,
        points: 630,
        lifetimePoints: 630,
        reliability: 88,
        currentStreak: 4,
        bestStreak: 10,
        streakFreezes: 1,
        moneySaved: 1840.0,
        co2SavedKg: 21.8,
        kmPooled: 188.0,
        ridesCompleted: 16,
        referralCode: 'KART77',
        isAmbassador: false,
        createdAt: now.subtract(const Duration(days: 25)),
      ),
      5: Rider(
        id: 5,
        name: 'Sneha Nair',
        phone: '99xxxx7788',
        gender: 'Female',
        orgId: 3,
        orgVerified: true,
        vehicle: VehicleType.car,
        mileageKmpl: 16.0,
        upiVpa: 'sneha.nair@okhdfcbank',
        womenOnly: true,
        points: 880,
        lifetimePoints: 880,
        reliability: 96,
        currentStreak: 8,
        bestStreak: 14,
        streakFreezes: 2,
        moneySaved: 2620.0,
        co2SavedKg: 31.0,
        kmPooled: 267.0,
        ridesCompleted: 23,
        referralCode: 'SNEH21',
        isAmbassador: true,
        createdAt: now.subtract(const Duration(days: 50)),
      ),
      6: Rider(
        id: 6,
        name: 'Vikram Joshi',
        phone: '97xxxx9900',
        gender: 'Male',
        orgId: 1,
        orgVerified: false,
        vehicle: VehicleType.bike,
        mileageKmpl: 42.0,
        womenOnly: false,
        points: 260,
        lifetimePoints: 260,
        reliability: 79,
        currentStreak: 2,
        bestStreak: 5,
        streakFreezes: 0,
        moneySaved: 540.0,
        co2SavedKg: 7.4,
        kmPooled: 64.0,
        ridesCompleted: 6,
        referralCode: 'VIKR33',
        isAmbassador: false,
        createdAt: now.subtract(const Duration(days: 12)),
      ),
      7: Rider(
        id: 7,
        name: 'Meghana Sharma',
        phone: '96xxxx2211',
        gender: 'Female',
        orgId: 4,
        orgVerified: true,
        vehicle: VehicleType.car,
        mileageKmpl: 15.0,
        womenOnly: false,
        points: 470,
        lifetimePoints: 470,
        reliability: 84,
        currentStreak: 3,
        bestStreak: 7,
        streakFreezes: 1,
        moneySaved: 1120.0,
        co2SavedKg: 15.5,
        kmPooled: 134.0,
        ridesCompleted: 12,
        referralCode: 'MEGH11',
        isAmbassador: false,
        createdAt: now.subtract(const Duration(days: 18)),
      ),
    };

    _plans = [
      const CommutePlan(
        id: 1,
        riderId: 1,
        role: PlanRole.seeking,
        type: PlanType.daily,
        vehicle: VehicleType.bike,
        seats: 1,
        pickupLabel: 'Kompally',
        pickupLat: 17.5406,
        pickupLng: 78.4867,
        dropLabel: 'CMR Technical Campus, Kandlakoya',
        dropLat: 17.5946,
        dropLng: 78.4875,
        departMinutes: 510, // 8:30 AM
        flexMinutes: 15,
        days: [1, 2, 3, 4, 5],
        distanceKm: 11.8,
        active: true,
      ),
    ];

    _crew = Crew(
      id: 1,
      name: 'Kompally → CMRTC 8:30',
      driverId: 2, // Sai Teja
      planId: 1,
      memberIds: const [1], // Ravi Kumar
      streak: 6,
      bestStreak: 9,
      lastCompletedDate: now.subtract(const Duration(days: 1)),
      active: true,
    );

    _todayRide = Ride(
      id: 101,
      crewId: 1,
      date: now,
      status: RideStatus.scheduled,
      pin: '4829',
      distanceKm: 11.8,
      tollCost: 0.0,
      detourKm: 0.0,
      petrolPrice: 115.69,
      totalCost: 30.34,
      perHead: 15.17,
    );

    _rideMembers = [
      RideMember(
        id: 1,
        rideId: 101,
        riderId: 2,
        status: MemberStatus.confirmed,
        confirmedVia: 'app',
        rider: _riders[2],
      ),
      RideMember(
        id: 2,
        rideId: 101,
        riderId: 1,
        status: MemberStatus.confirmed,
        confirmedVia: 'app',
        rider: _riders[1],
      ),
    ];

    _joinRequests = [
      JoinRequest(
        id: 11,
        crewId: 1,
        riderId: 6,
        planId: 20,
        status: 'pending',
        createdAt: now.subtract(const Duration(hours: 2)),
        rider: _riders[6],
        orgName: 'CMR Technical Campus',
        matchScore: 85,
      ),
      JoinRequest(
        id: 12,
        crewId: 1,
        riderId: 3,
        planId: 21,
        status: 'pending',
        createdAt: now.subtract(const Duration(hours: 5)),
        rider: _riders[3],
        orgName: 'CMR Technical Campus',
        matchScore: 88,
      ),
    ];

    final completedRideSample = Ride(
      id: 99,
      crewId: 1,
      date: now.subtract(const Duration(days: 1)),
      status: RideStatus.completed,
      pin: '7314',
      distanceKm: 18.6,
      tollCost: 0.0,
      detourKm: 0.5,
      petrolPrice: 115.69,
      totalCost: 96.0,
      perHead: 48.0,
      completedAt: now.subtract(const Duration(days: 1)),
    );

    _splits = [
      Split(
        id: 501,
        rideId: 99,
        payerId: 1,
        payeeId: 2,
        amount: 48.0,
        status: SplitStatus.unpaid,
        upiLink:
            'upi://pay?pa=saiteja@okicici&pn=Sai%20Teja&am=48.00&cu=INR&tn=PoolUp%20Kompally%20CMRTC',
        rideLabel: 'Kompally → CMRTC 8:30',
        counterpartyName: 'Sai Teja',
        ride: completedRideSample,
        vehicleMileage: 45.0,
        participantCount: 2,
      ),
      Split(
        id: 502,
        rideId: 98,
        payerId: 3,
        payeeId: 1,
        amount: 34.50,
        status: SplitStatus.paidClaimed,
        upiLink:
            'upi://pay?pa=ravi.kumar@okaxis&pn=Ravi%20Kumar&am=34.50&cu=INR&tn=PoolUp%20Return',
        paidAt: now.subtract(const Duration(hours: 3)),
        rideLabel: 'CMRTC → Kompally 5:15',
        counterpartyName: 'Ananya Reddy',
        ride: completedRideSample,
        vehicleMileage: 45.0,
        participantCount: 2,
      ),
    ];

    _disputes = [
      Dispute(
        id: 301,
        splitId: 502,
        raisedById: 3,
        reason: 'tollNotTaken',
        note: 'Took the service road instead of ORR toll gate.',
        status: DisputeStatus.open,
        createdAt: now.subtract(const Duration(hours: 1)),
        raisedByName: 'Ananya Reddy',
        splitAmount: 34.50,
      ),
    ];

    _pointsEntries = [
      PointsEntry(
        id: 1,
        riderId: 1,
        delta: 15,
        reason: 'ride + on-time check-in',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      PointsEntry(
        id: 2,
        riderId: 1,
        delta: 25,
        reason: '5-day streak milestone',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      PointsEntry(
        id: 3,
        riderId: 1,
        delta: 100,
        reason: 'referral: Ananya joined',
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      PointsEntry(
        id: 4,
        riderId: 1,
        delta: 15,
        reason: 'ride + on-time check-in',
        createdAt: now.subtract(const Duration(days: 6)),
      ),
    ];

    _badges = const [
      Badge(
        code: 'FIRST_POOL',
        title: 'First Pool',
        description: 'Completed your very first PoolUp ride.',
        icon: '🚗',
        requirement: 'Complete 1 pooled ride',
      ),
      Badge(
        code: 'STREAK_7',
        title: '7 Day Warrior',
        description: 'Pooled 7 working days in a row without breaking.',
        icon: '🏆',
        requirement: 'Reach a 7-day personal streak',
      ),
      Badge(
        code: 'ZERO_NOSHOW_WEEK',
        title: 'Zero No-Show Week',
        description: 'Showed up on time for every single crew ride all week.',
        icon: '✅',
        requirement: '5/5 on-time check-ins in a week',
      ),
      Badge(
        code: 'CREW_CAPTAIN',
        title: 'Crew Captain',
        description: 'Kept a crew streak alive for 5+ consecutive days.',
        icon: '🧭',
        requirement: '5-day crew streak',
      ),
      Badge(
        code: 'CAMPUS_CHAMP',
        title: 'Campus Champion',
        description: 'Referred fellow commuters from your college or office.',
        icon: '🎓',
        requirement: 'Refer 2 verified riders',
      ),
      Badge(
        code: 'CO2_100',
        title: '100 kg CO₂ Saved',
        description: 'Avoided 100 kg of tailpipe CO₂ emissions together.',
        icon: '🌿',
        requirement: 'Save 100 kg CO₂',
      ),
      Badge(
        code: 'EARLY_BIRD',
        title: 'Early Bird',
        description: 'Checked in before 8:00 AM five times.',
        icon: '🌅',
        requirement: '5 rides before 8:00 AM',
      ),
      Badge(
        code: 'STREAK_30',
        title: '30-Day Legend',
        description: 'An unstoppable monthly pooling habit.',
        icon: '🔥',
        requirement: 'Reach a 30-day personal streak',
      ),
    ];

    _riderBadges = [
      RiderBadge(
        riderId: 1,
        badgeCode: 'FIRST_POOL',
        earnedAt: now.subtract(const Duration(days: 14)),
      ),
      RiderBadge(
        riderId: 1,
        badgeCode: 'ZERO_NOSHOW_WEEK',
        earnedAt: now.subtract(const Duration(days: 7)),
      ),
      RiderBadge(
        riderId: 1,
        badgeCode: 'CREW_CAPTAIN',
        earnedAt: now.subtract(const Duration(days: 2)),
      ),
    ];

    _quests = const [
      QuestProgress(
        quest: Quest(
          code: 'POOL_3_RIDES',
          title: 'Complete 3 rides',
          target: 3,
          rewardPoints: 40,
        ),
        progress: 2,
        completed: false,
      ),
      QuestProgress(
        quest: Quest(
          code: 'POOL_5_DAYS',
          title: 'Ride 5 days this week',
          target: 5,
          rewardPoints: 75,
        ),
        progress: 4,
        completed: false,
      ),
      QuestProgress(
        quest: Quest(
          code: 'KEEP_CREW_STREAK',
          title: 'Keep your crew streak',
          target: 7,
          rewardPoints: 100,
        ),
        progress: 6,
        completed: false,
      ),
    ];

    _rewards = const [
      Reward(
        id: 1,
        title: '₹100 Fuel Voucher',
        partner: 'IndianOil XP95',
        cost: 300,
        icon: '⛽',
        stock: 25,
      ),
      Reward(
        id: 2,
        title: 'Chai on Us',
        partner: 'Niloufer Café',
        cost: 80,
        icon: '☕',
        stock: 50,
      ),
      Reward(
        id: 3,
        title: 'Metro Card ₹50',
        partner: 'Hyderabad Metro',
        cost: 150,
        icon: '🚇',
        stock: 40,
      ),
      Reward(
        id: 4,
        title: 'Priority Matching (7d)',
        partner: 'PoolUp Plus',
        cost: 200,
        icon: '⚡',
        stock: 99,
      ),
      Reward(
        id: 5,
        title: 'PoolUp T-Shirt',
        partner: 'YUGMORA Edition',
        cost: 600,
        icon: '👕',
        stock: 12,
      ),
    ];
  }

  Future<void> _delay([int ms = 250]) =>
      Future.delayed(Duration(milliseconds: ms));

  @override
  Future<bool> requestOtp(String phone) async {
    await _delay(300);
    return true;
  }

  @override
  Future<Rider?> verifyOtp(String phone, String otp) async {
    await _delay(350);
    if (otp != '1234') {
      throw Exception('Invalid OTP. Use demo OTP 1234.');
    }
    final cleaned = phone.replaceAll(RegExp(r'\D'), '');
    for (final r in _riders.values) {
      if (r.phone == cleaned || cleaned == '9876543210') {
        return _riders[1];
      }
    }
    return null; // New user goes to /signup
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
    await _delay(400);
    final id = ++_nextId;
    final hasRef = referralCode != null && referralCode.trim().isNotEmpty;
    final rider = Rider(
      id: id,
      name: name.trim(),
      phone: phone,
      gender: gender,
      orgId: orgId,
      orgVerified: false,
      vehicle: vehicle,
      mileageKmpl: mileageKmpl,
      upiVpa: upiVpa,
      womenOnly: false,
      points: hasRef ? 100 : 0,
      lifetimePoints: hasRef ? 100 : 0,
      reliability: 80,
      currentStreak: 0,
      bestStreak: 0,
      streakFreezes: 0,
      moneySaved: 0,
      co2SavedKg: 0,
      kmPooled: 0,
      ridesCompleted: 0,
      referralCode:
          '${name.trim().toUpperCase().padRight(4, 'X').substring(0, 4)}$id',
      isAmbassador: false,
      createdAt: DateTime.now(),
    );
    _riders[id] = rider;
    return rider;
  }

  @override
  Future<List<Org>> listOrgs() async {
    await _delay(150);
    return _orgs;
  }

  @override
  Future<Rider> verifyOrgEmail(int riderId, String email) async {
    await _delay(350);
    final rider = _riders[riderId] ?? _riders[1]!;
    final updated = rider.copyWith(orgVerified: true);
    _riders[rider.id] = updated;
    return updated;
  }

  @override
  Future<Rider> updateProfile(Rider rider) async {
    await _delay(250);
    _riders[rider.id] = rider;
    return rider;
  }

  @override
  Future<Rider> getRider(int riderId) async {
    await _delay(150);
    return _riders[riderId] ?? _riders[1]!;
  }

  @override
  Future<CommutePlan> savePlan(CommutePlan plan) async {
    await _delay(300);
    final saved = CommutePlan(
      id: plan.id == 0 ? ++_nextId : plan.id,
      riderId: plan.riderId,
      role: plan.role,
      type: plan.type,
      vehicle: plan.vehicle,
      seats: plan.seats,
      pickupLabel: plan.pickupLabel,
      pickupLat: plan.pickupLat,
      pickupLng: plan.pickupLng,
      dropLabel: plan.dropLabel,
      dropLat: plan.dropLat,
      dropLng: plan.dropLng,
      departMinutes: plan.departMinutes,
      flexMinutes: plan.flexMinutes,
      days: plan.days,
      oneTimeDate: plan.oneTimeDate,
      distanceKm: 11.8,
      active: true,
    );
    _plans.add(saved);
    return saved;
  }

  @override
  Future<List<CommutePlan>> myPlans(int riderId) async {
    await _delay(150);
    return _plans.where((p) => p.riderId == riderId).toList();
  }

  @override
  Future<bool> deletePlan(int planId) async {
    await _delay(150);
    _plans.removeWhere((p) => p.id == planId);
    return true;
  }

  @override
  Future<List<MatchResult>> findMatches(
    int planId, {
    int? overrideFlexMinutes,
  }) async {
    await _delay(450);
    // Six matches with server-returned scores: 92, 85, 78, 71, 64, 52
    return [
      MatchResult(
        plan: const CommutePlan(
          id: 201,
          riderId: 2,
          role: PlanRole.offering,
          type: PlanType.daily,
          vehicle: VehicleType.bike,
          seats: 1,
          pickupLabel: 'Kompally',
          pickupLat: 17.5406,
          pickupLng: 78.4867,
          dropLabel: 'CMR Technical Campus, Kandlakoya',
          dropLat: 17.5946,
          dropLng: 78.4875,
          departMinutes: 510,
          flexMinutes: 15,
          days: [1, 2, 3, 4, 5],
          distanceKm: 11.8,
          active: true,
        ),
        rider: _riders[2]!,
        crewId: 1,
        score: 92,
        pickupKm: 0.4,
        dropKm: 0.2,
        timeDiffMin: 5,
        sharedDays: const [1, 2, 3, 4, 5],
        sameOrg: true,
        estShare: 48.0,
        pickupPct: 96,
        dropPct: 95,
        timePct: 94,
        daysPct: 100,
        orgPct: 100,
        reliabilityPct: 94,
        orgName: 'CMR Technical Campus',
      ),
      MatchResult(
        plan: const CommutePlan(
          id: 202,
          riderId: 4,
          role: PlanRole.offering,
          type: PlanType.daily,
          vehicle: VehicleType.car,
          seats: 3,
          pickupLabel: 'Kompally',
          pickupLat: 17.5406,
          pickupLng: 78.4867,
          dropLabel: 'CMR Technical Campus, Kandlakoya',
          dropLat: 17.5946,
          dropLng: 78.4875,
          departMinutes: 520,
          flexMinutes: 30,
          days: [1, 2, 3, 4, 5],
          distanceKm: 12.2,
          active: true,
        ),
        rider: _riders[4]!,
        crewId: 2,
        score: 85,
        pickupKm: 0.8,
        dropKm: 0.7,
        timeDiffMin: 10,
        sharedDays: const [1, 2, 3, 4, 5],
        sameOrg: false,
        estShare: 52.0,
        pickupPct: 88,
        dropPct: 86,
        timePct: 85,
        daysPct: 100,
        orgPct: 0,
        reliabilityPct: 88,
        orgName: 'Infosys Gachibowli',
      ),
      MatchResult(
        plan: const CommutePlan(
          id: 203,
          riderId: 5,
          role: PlanRole.offering,
          type: PlanType.daily,
          vehicle: VehicleType.car,
          seats: 2,
          pickupLabel: 'Secunderabad',
          pickupLat: 17.4399,
          pickupLng: 78.4983,
          dropLabel: 'CMR Technical Campus, Kandlakoya',
          dropLat: 17.5946,
          dropLng: 78.4875,
          departMinutes: 500,
          flexMinutes: 30,
          days: [1, 2, 3, 4],
          distanceKm: 18.4,
          active: true,
        ),
        rider: _riders[5]!,
        crewId: 3,
        score: 78,
        pickupKm: 1.2,
        dropKm: 0.9,
        timeDiffMin: 10,
        sharedDays: const [1, 2, 3, 4],
        sameOrg: false,
        estShare: 64.0,
        pickupPct: 79,
        dropPct: 80,
        timePct: 78,
        daysPct: 80,
        orgPct: 0,
        reliabilityPct: 96,
        orgName: 'TCS Synergy Park',
      ),
      MatchResult(
        plan: const CommutePlan(
          id: 204,
          riderId: 3,
          role: PlanRole.seeking,
          type: PlanType.daily,
          vehicle: VehicleType.none,
          seats: 1,
          pickupLabel: 'Kompally',
          pickupLat: 17.5406,
          pickupLng: 78.4867,
          dropLabel: 'CMR Technical Campus, Kandlakoya',
          dropLat: 17.5946,
          dropLng: 78.4875,
          departMinutes: 525,
          flexMinutes: 15,
          days: [1, 2, 3, 4, 5],
          distanceKm: 11.5,
          active: true,
        ),
        rider: _riders[3]!,
        crewId: 4,
        score: 71,
        pickupKm: 1.4,
        dropKm: 1.1,
        timeDiffMin: 15,
        sharedDays: const [1, 2, 3, 5],
        sameOrg: true,
        estShare: 44.0,
        pickupPct: 68,
        dropPct: 72,
        timePct: 66,
        daysPct: 80,
        orgPct: 100,
        reliabilityPct: 91,
        orgName: 'CMR Technical Campus',
      ),
      MatchResult(
        plan: const CommutePlan(
          id: 205,
          riderId: 6,
          role: PlanRole.offering,
          type: PlanType.daily,
          vehicle: VehicleType.bike,
          seats: 1,
          pickupLabel: 'Medchal',
          pickupLat: 17.6297,
          pickupLng: 78.4814,
          dropLabel: 'CMR Technical Campus, Kandlakoya',
          dropLat: 17.5946,
          dropLng: 78.4875,
          departMinutes: 530,
          flexMinutes: 30,
          days: [1, 3, 5],
          distanceKm: 9.2,
          active: true,
        ),
        rider: _riders[6]!,
        crewId: 5,
        score: 64,
        pickupKm: 1.9,
        dropKm: 1.5,
        timeDiffMin: 20,
        sharedDays: const [1, 3, 5],
        sameOrg: true,
        estShare: 38.0,
        pickupPct: 58,
        dropPct: 62,
        timePct: 55,
        daysPct: 60,
        orgPct: 100,
        reliabilityPct: 79,
        orgName: 'CMR Technical Campus',
      ),
      MatchResult(
        plan: const CommutePlan(
          id: 206,
          riderId: 7,
          role: PlanRole.offering,
          type: PlanType.daily,
          vehicle: VehicleType.car,
          seats: 3,
          pickupLabel: 'Ameerpet',
          pickupLat: 17.4375,
          pickupLng: 78.4483,
          dropLabel: 'HITEC City',
          dropLat: 17.4435,
          dropLng: 78.3772,
          departMinutes: 540,
          flexMinutes: 45,
          days: [2, 4],
          distanceKm: 14.0,
          active: true,
        ),
        rider: _riders[7]!,
        crewId: 6,
        score: 52,
        pickupKm: 2.5,
        dropKm: 2.2,
        timeDiffMin: 30,
        sharedDays: const [2, 4],
        sameOrg: false,
        estShare: 58.0,
        pickupPct: 44,
        dropPct: 48,
        timePct: 42,
        daysPct: 40,
        orgPct: 0,
        reliabilityPct: 84,
        orgName: 'Deloitte HITEC',
      ),
    ];
  }

  bool isPlanRequested(int planId) => _requestedPlanIds.contains(planId);

  @override
  Future<Crew> createCrew(int driverId, int planId, String? name) async {
    await _delay(250);
    _inCrew = true;
    return _crew;
  }

  @override
  Future<JoinRequest> requestJoin(int crewId, int riderId, int planId) async {
    await _delay(300);
    _requestedPlanIds.add(planId);
    _inCrew = true;
    return JoinRequest(
      id: ++_nextId,
      crewId: crewId,
      riderId: riderId,
      planId: planId,
      status: 'pending',
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<List<JoinRequest>> pendingRequests(int driverId) async {
    await _delay(250);
    return _joinRequests.where((r) => r.status == 'pending').toList();
  }

  @override
  Future<JoinRequest> respondJoinRequest(int requestId, bool accept) async {
    await _delay(250);
    final idx = _joinRequests.indexWhere((r) => r.id == requestId);
    if (idx != -1) {
      final old = _joinRequests[idx];
      final updated = JoinRequest(
        id: old.id,
        crewId: old.crewId,
        riderId: old.riderId,
        planId: old.planId,
        status: accept ? 'accepted' : 'rejected',
        createdAt: old.createdAt,
        rider: old.rider,
        orgName: old.orgName,
        matchScore: old.matchScore,
      );
      _joinRequests[idx] = updated;
      return updated;
    }
    throw Exception('Request not found');
  }

  @override
  Future<Crew?> myCrew(int riderId) async {
    await _delay(200);
    return _inCrew ? _crew : null;
  }

  @override
  Future<Crew> getCrew(int crewId) async {
    await _delay(200);
    return _crew;
  }

  @override
  Future<List<Rider>> crewMembers(int crewId) async {
    await _delay(200);
    return [_riders[2]!, _riders[1]!];
  }

  @override
  Future<bool> leaveCrew(int crewId, int riderId) async {
    await _delay(300);
    _inCrew = false;
    return true;
  }

  @override
  Future<Dashboard> dashboard(int riderId) async {
    await _delay(300);
    final rider = _riders[riderId] ?? _riders[1]!;
    final myMember = _rideMembers.firstWhere(
      (m) => m.riderId == rider.id,
      orElse: () => _rideMembers.last,
    );
    final tier = rider.lifetimePoints >= 4000
        ? 'Green Hero'
        : rider.lifetimePoints >= 1500
        ? 'Gold'
        : rider.lifetimePoints >= 500
        ? 'Silver'
        : 'Bronze';
    final nextTierAt = rider.lifetimePoints >= 4000
        ? 4000
        : rider.lifetimePoints >= 1500
        ? 4000
        : rider.lifetimePoints >= 500
        ? 1500
        : 500;

    return Dashboard(
      rider: rider,
      tier: tier,
      nextTierAt: nextTierAt,
      crew: _inCrew ? _crew : null,
      todayRide: _inCrew ? _todayRide : null,
      myMemberStatus: _inCrew ? myMember.status : null,
      nudges: [
        const Nudge(
          type: 'streak',
          title: '🔥 1 ride to a 7-day streak!',
          body:
              'Check in with Sai Teja today to unlock the 7 Day Warrior badge.',
          action: '/ride/101',
        ),
        Nudge(
          type: 'quest',
          title:
              '🏆 ${500 - rider.lifetimePoints > 0 ? 500 - rider.lifetimePoints : 0} pts away from Silver',
          body: 'Complete today\'s pool and settle your UPI split to level up.',
          action: '/rewards',
        ),
        const Nudge(
          type: 'savings',
          title: '💚 Your crew saved 18 kg CO₂ this week',
          body: 'Keep your Kompally → CMRTC streak going.',
          action: '/leaderboard',
        ),
      ],
      weekQuests: _quests,
      weekDaysRidden: const [true, true, true, true, true, true, false],
    );
  }

  @override
  Future<Ride> todayRide(int crewId) async {
    await _delay(200);
    return _todayRide;
  }

  @override
  Future<Ride> getRide(int rideId) async {
    await _delay(150);
    return _todayRide;
  }

  @override
  Future<RideMember> confirmTomorrow(
    int riderId,
    bool coming,
    String via,
  ) async {
    await _delay(250);
    final idx = _rideMembers.indexWhere((m) => m.riderId == riderId);
    final updated = RideMember(
      id: idx >= 0 ? _rideMembers[idx].id : 99,
      rideId: _todayRide.id,
      riderId: riderId,
      status: coming ? MemberStatus.confirmed : MemberStatus.cancelled,
      confirmedVia: via,
      rider: _riders[riderId],
    );
    if (idx >= 0) {
      _rideMembers[idx] = updated;
    }
    return updated;
  }

  @override
  Future<Ride> startRide(int rideId, int driverId) async {
    await _delay(250);
    _todayRide = Ride(
      id: _todayRide.id,
      crewId: _todayRide.crewId,
      date: _todayRide.date,
      status: RideStatus.inProgress,
      pin: _todayRide.pin,
      distanceKm: _todayRide.distanceKm,
      tollCost: _todayRide.tollCost,
      detourKm: _todayRide.detourKm,
      petrolPrice: _todayRide.petrolPrice,
      totalCost: _todayRide.totalCost,
      perHead: _todayRide.perHead,
    );
    return _todayRide;
  }

  @override
  Future<RideMember> checkIn(int rideId, int riderId, String pin) async {
    await _delay(300);
    if (pin != _todayRide.pin) {
      throw Exception(
        'Incorrect Ride PIN. Ask your driver for the 4-digit PIN.',
      );
    }
    final idx = _rideMembers.indexWhere((m) => m.riderId == riderId);
    final updated = RideMember(
      id: idx >= 0 ? _rideMembers[idx].id : 99,
      rideId: rideId,
      riderId: riderId,
      status: MemberStatus.checkedIn,
      checkedInAt: DateTime.now(),
      confirmedVia: 'app',
      rider: _riders[riderId],
    );
    if (idx >= 0) {
      _rideMembers[idx] = updated;
    }
    return updated;
  }

  @override
  Future<List<RideSummary>> completeRide(
    int rideId,
    int driverId,
    double tollCost,
    double detourKm,
  ) async {
    await _delay(450);
    _todayRide = Ride(
      id: _todayRide.id,
      crewId: _todayRide.crewId,
      date: _todayRide.date,
      status: RideStatus.completed,
      pin: _todayRide.pin,
      distanceKm: 18.6,
      tollCost: tollCost,
      detourKm: detourKm,
      petrolPrice: 115.69,
      totalCost: 96.0 + tollCost,
      perHead: 48.0 + (tollCost / 2),
      completedAt: DateTime.now(),
    );

    final ravi = _riders[1]!;
    final updatedRavi = ravi.copyWith(
      points: ravi.points + 15,
      lifetimePoints: ravi.lifetimePoints + 15,
      currentStreak: 7,
      bestStreak: 9,
      reliability: (ravi.reliability + 2).clamp(0, 100),
      moneySaved: ravi.moneySaved + 102.0,
      co2SavedKg: ravi.co2SavedKg + 3.5,
      kmPooled: ravi.kmPooled + 18.6,
      ridesCompleted: ravi.ridesCompleted + 1,
    );
    _riders[1] = updatedRavi;

    _crew = Crew(
      id: _crew.id,
      name: _crew.name,
      driverId: _crew.driverId,
      planId: _crew.planId,
      memberIds: _crew.memberIds,
      streak: 7,
      bestStreak: _crew.bestStreak,
      lastCompletedDate: DateTime.now(),
      active: true,
    );

    if (!_riderBadges.any((b) => b.badgeCode == 'STREAK_7')) {
      _riderBadges.add(
        RiderBadge(
          riderId: 1,
          badgeCode: 'STREAK_7',
          earnedAt: DateTime.now(),
        ),
      );
    }

    return [
      RideSummary(
        ride: _todayRide,
        myShare: _todayRide.perHead,
        pointsEarned: 15,
        newStreak: 7,
        crewStreak: 7,
        moneySaved: 102.0,
        co2SavedKg: 3.5,
        newBadges: [_badges.firstWhere((b) => b.code == 'STREAK_7')],
        split: _splits.first,
      ),
    ];
  }

  @override
  Future<BackupCancelResult> cancelRide(int rideId, int riderId) async {
    await _delay(500);
    final rider = _riders[riderId] ?? _riders[1]!;
    final updated = rider.copyWith(
      reliability: (rider.reliability - 5).clamp(0, 100),
    );
    _riders[rider.id] = updated;
    final allMatches = await findMatches(1);
    return BackupCancelResult(
      reliabilityDelta: -5,
      newReliability: updated.reliability,
      reason: 'Cancelled less than 2 hours before departure.',
      matches: allMatches.take(3).toList(),
    );
  }

  @override
  Future<RideMember> markNoShow(int rideId, int riderId, int driverId) async {
    await _delay(250);
    final idx = _rideMembers.indexWhere((m) => m.riderId == riderId);
    final updated = RideMember(
      id: idx >= 0 ? _rideMembers[idx].id : 99,
      rideId: rideId,
      riderId: riderId,
      status: MemberStatus.noShow,
      rider: _riders[riderId],
    );
    if (idx >= 0) _rideMembers[idx] = updated;
    return updated;
  }

  @override
  Future<List<Ride>> rideHistory(int riderId) async {
    await _delay(200);
    return [_todayRide];
  }

  @override
  Future<List<RideMember>> rideMembers(int rideId) async {
    await _delay(120);
    return List<RideMember>.from(_rideMembers);
  }

  @override
  Future<List<Split>> mySplits(int riderId) async {
    await _delay(250);
    return List<Split>.from(_splits);
  }

  @override
  Future<Split> getSplit(int splitId) async {
    await _delay(200);
    return _splits.firstWhere(
      (s) => s.id == splitId,
      orElse: () => _splits.first,
    );
  }

  @override
  Future<Split> markPaid(int splitId, int riderId) async {
    await _delay(300);
    final idx = _splits.indexWhere((s) => s.id == splitId);
    if (idx != -1) {
      final s = _splits[idx];
      final updated = Split(
        id: s.id,
        rideId: s.rideId,
        payerId: s.payerId,
        payeeId: s.payeeId,
        amount: s.amount,
        status: SplitStatus.paidClaimed,
        upiLink: s.upiLink,
        paidAt: DateTime.now(),
        rideLabel: s.rideLabel,
        counterpartyName: s.counterpartyName,
        ride: s.ride,
        vehicleMileage: s.vehicleMileage,
        participantCount: s.participantCount,
      );
      _splits[idx] = updated;
      return updated;
    }
    return _splits.first;
  }

  @override
  Future<Split> confirmReceived(int splitId, int driverId) async {
    await _delay(300);
    final idx = _splits.indexWhere((s) => s.id == splitId);
    if (idx != -1) {
      final s = _splits[idx];
      final updated = Split(
        id: s.id,
        rideId: s.rideId,
        payerId: s.payerId,
        payeeId: s.payeeId,
        amount: s.amount,
        status: SplitStatus.settled,
        upiLink: s.upiLink,
        paidAt: s.paidAt ?? DateTime.now(),
        rideLabel: s.rideLabel,
        counterpartyName: s.counterpartyName,
        ride: s.ride,
        vehicleMileage: s.vehicleMileage,
        participantCount: s.participantCount,
      );
      _splits[idx] = updated;
      return updated;
    }
    return _splits.first;
  }

  @override
  Future<Dispute> raiseDispute(
    int splitId,
    int riderId,
    String reason,
    String? note,
  ) async {
    await _delay(300);
    final d = Dispute(
      id: ++_nextId,
      splitId: splitId,
      raisedById: riderId,
      reason: reason,
      note: note,
      status: DisputeStatus.open,
      createdAt: DateTime.now(),
      raisedByName: _riders[riderId]?.name ?? 'Ravi Kumar',
      splitAmount: 48.0,
    );
    _disputes.insert(0, d);
    return d;
  }

  @override
  Future<Dispute> respondDispute(
    int disputeId,
    bool accept,
    String? resolution,
  ) async {
    await _delay(300);
    final idx = _disputes.indexWhere((d) => d.id == disputeId);
    if (idx != -1) {
      final old = _disputes[idx];
      final updated = Dispute(
        id: old.id,
        splitId: old.splitId,
        raisedById: old.raisedById,
        reason: old.reason,
        note: old.note,
        status: accept ? DisputeStatus.accepted : DisputeStatus.rejected,
        resolution: resolution,
        createdAt: old.createdAt,
        raisedByName: old.raisedByName,
        splitAmount: old.splitAmount,
      );
      _disputes[idx] = updated;
      return updated;
    }
    throw Exception('Dispute not found');
  }

  @override
  Future<List<Dispute>> myDisputes(int riderId) async {
    await _delay(200);
    return List<Dispute>.from(_disputes);
  }

  @override
  Future<List<PointsEntry>> pointsHistory(int riderId) async {
    await _delay(200);
    return List<PointsEntry>.from(_pointsEntries);
  }

  @override
  Future<List<RiderBadge>> riderBadges(int riderId) async {
    await _delay(150);
    return List<RiderBadge>.from(_riderBadges);
  }

  @override
  Future<List<Badge>> allBadges() async {
    await _delay(150);
    return _badges;
  }

  @override
  Future<List<QuestProgress>> quests(int riderId) async {
    await _delay(150);
    return _quests;
  }

  @override
  Future<List<LeaderboardEntry>> leaderboard(
    String scope,
    int riderId, {
    bool weekly = true,
  }) async {
    await _delay(250);
    final mult = weekly ? 1 : 4;
    switch (scope) {
      case 'orgs':
        return [
          LeaderboardEntry(
            rank: 1,
            id: 2,
            name: 'Infosys Gachibowli',
            subtitle: '142 active riders · Gachibowli',
            value: 4820 * mult,
            isMe: false,
          ),
          LeaderboardEntry(
            rank: 2,
            id: 1,
            name: 'CMR Technical Campus',
            subtitle: '118 active riders · Kandlakoya',
            value: 4310 * mult,
            isMe: true,
          ),
          LeaderboardEntry(
            rank: 3,
            id: 3,
            name: 'TCS Synergy Park',
            subtitle: '96 active riders · Gachibowli',
            value: 3890 * mult,
            isMe: false,
          ),
          LeaderboardEntry(
            rank: 4,
            id: 4,
            name: 'Deloitte HITEC',
            subtitle: '74 active riders · HITEC City',
            value: 3120 * mult,
            isMe: false,
          ),
          LeaderboardEntry(
            rank: 5,
            id: 5,
            name: 'Vasavi College',
            subtitle: '61 active riders · Ibrahimbagh',
            value: 2640 * mult,
            isMe: false,
          ),
        ];
      case 'crews':
        return [
          LeaderboardEntry(
            rank: 1,
            id: 10,
            name: 'Miyapur → HITEC 9:00',
            subtitle: '4 members · Car pool',
            value: 14 * mult,
            isMe: false,
          ),
          LeaderboardEntry(
            rank: 2,
            id: 11,
            name: 'Kukatpally → Gachibowli 8:45',
            subtitle: '3 members · Car pool',
            value: 11 * mult,
            isMe: false,
          ),
          LeaderboardEntry(
            rank: 3,
            id: 1,
            name: 'Kompally → CMRTC 8:30',
            subtitle: '2 members · Bike pool',
            value: _crew.streak * mult,
            isMe: true,
          ),
          LeaderboardEntry(
            rank: 4,
            id: 12,
            name: 'Secunderabad → Madhapur 9:15',
            subtitle: '3 members · Car pool',
            value: 5 * mult,
            isMe: false,
          ),
        ];
      case 'myOrg':
        return [
          LeaderboardEntry(
            rank: 1,
            id: 2,
            name: 'Sai Teja',
            subtitle: 'CMRTC · 6d streak',
            value: 790 * mult,
            isMe: false,
          ),
          LeaderboardEntry(
            rank: 2,
            id: 3,
            name: 'Ananya Reddy',
            subtitle: 'CMRTC · 5d streak',
            value: 510 * mult,
            isMe: false,
          ),
          LeaderboardEntry(
            rank: 3,
            id: 1,
            name: 'Ravi Kumar',
            subtitle: 'CMRTC · 6d streak',
            value: (_riders[1]?.points ?? 420) * mult,
            isMe: true,
          ),
          LeaderboardEntry(
            rank: 4,
            id: 6,
            name: 'Vikram Joshi',
            subtitle: 'CMRTC · 2d streak',
            value: 260 * mult,
            isMe: false,
          ),
        ];
      default: // city
        return [
          LeaderboardEntry(
            rank: 1,
            id: 5,
            name: 'Sneha Nair',
            subtitle: 'TCS Synergy Park · 8d streak',
            value: 880 * mult,
            isMe: false,
          ),
          LeaderboardEntry(
            rank: 2,
            id: 2,
            name: 'Sai Teja',
            subtitle: 'CMRTC · 6d streak',
            value: 790 * mult,
            isMe: false,
          ),
          LeaderboardEntry(
            rank: 3,
            id: 4,
            name: 'Karthik Rao',
            subtitle: 'Infosys Gachibowli · 4d streak',
            value: 630 * mult,
            isMe: false,
          ),
          LeaderboardEntry(
            rank: 4,
            id: 3,
            name: 'Ananya Reddy',
            subtitle: 'CMRTC · 5d streak',
            value: 510 * mult,
            isMe: false,
          ),
          LeaderboardEntry(
            rank: 5,
            id: 7,
            name: 'Meghana Sharma',
            subtitle: 'Deloitte HITEC · 3d streak',
            value: 470 * mult,
            isMe: false,
          ),
          LeaderboardEntry(
            rank: 6,
            id: 1,
            name: 'Ravi Kumar',
            subtitle: 'CMRTC · 6d streak',
            value: (_riders[1]?.points ?? 420) * mult,
            isMe: true,
          ),
        ];
    }
  }

  @override
  Future<List<Reward>> rewards() async {
    await _delay(200);
    return _rewards;
  }

  @override
  Future<Redemption> redeem(int riderId, int rewardId) async {
    await _delay(350);
    final reward = _rewards.firstWhere((r) => r.id == rewardId);
    final rider = _riders[riderId] ?? _riders[1]!;
    if (rider.points < reward.cost) {
      throw Exception('Not enough PoolPoints');
    }
    _riders[rider.id] = rider.copyWith(points: rider.points - reward.cost);
    return Redemption(
      id: ++_nextId,
      riderId: rider.id,
      rewardId: reward.id,
      code: 'POOL-${reward.id}0${_nextId % 99}-HYD',
      createdAt: DateTime.now(),
      reward: reward,
    );
  }

  @override
  Future<ImpactStats> impact(int riderId) async {
    await _delay(150);
    final r = _riders[riderId] ?? _riders[1]!;
    return ImpactStats(
      rides: r.ridesCompleted,
      moneySaved: r.moneySaved,
      co2SavedKg: r.co2SavedKg,
      kmPooled: r.kmPooled,
    );
  }

  @override
  Future<ImpactStats> orgImpact(int orgId) async {
    await _delay(200);
    return const ImpactStats(
      rides: 486,
      moneySaved: 42680.0,
      co2SavedKg: 618.4,
      kmPooled: 5330.0,
    );
  }

  @override
  Future<Org> getOrg(int orgId) async {
    await _delay(150);
    return _orgs.firstWhere((o) => o.id == orgId, orElse: () => _orgs.first);
  }

  @override
  Future<int> referralStats(int riderId) async {
    await _delay(150);
    return 2;
  }

  @override
  Future<Map<String, double>> adminMetrics() async {
    await _delay(200);
    return const {
      'rides': 1284.0,
      'activeRiders': 312.0,
      'noShowRate': 3.4,
      'settlementRate': 94.2,
    };
  }

  // ---------- live pool and safety (demo) ----------
  final List<p.EmergencyContact> _contacts = [
    p.EmergencyContact(
      id: 1,
      riderId: 1,
      name: 'Lakshmi Kumar',
      phone: '9849012345',
      relation: 'Mother',
    ),
    p.EmergencyContact(
      id: 2,
      riderId: 1,
      name: 'Suresh Kumar',
      phone: '9848022338',
      relation: 'Brother',
    ),
  ];

  Never _needsServer() => throw p.PoolUpException(
    code: 'not_allowed',
    message: 'Ride now needs the live server',
  );

  @override
  Future<p.LivePoolView> liveRequestNow(
    int riderId,
    String fromLabel,
    double fromLat,
    double fromLng,
    String toLabel,
    double toLat,
    double toLng,
  ) async => _needsServer();

  @override
  Future<p.LivePoolView> liveStatus(int riderId, int requestId) async =>
      _needsServer();

  @override
  Future<p.LivePoolView?> liveCurrent(int riderId) async => null;

  @override
  Future<p.LivePoolView> liveCancel(int riderId, int requestId) async =>
      _needsServer();

  @override
  Future<List<p.LivePoolView>> liveOpenForDriver(int driverId) async => [];

  @override
  Future<p.LivePoolView> liveAccept(int driverId, int requestId) async =>
      _needsServer();

  @override
  Future<p.LivePoolView?> liveDriving(int driverId) async => null;

  @override
  Future<p.LiveRequest> liveComplete(int riderId, int requestId) async =>
      _needsServer();

  @override
  Future<p.TripSafety> safetyPing(
    int driverId,
    String tripKey,
    double lat,
    double lng,
    double speedKmh,
  ) async => p.TripSafety(
    tripKey: tripKey,
    driverId: driverId,
    lastSpeedKmh: speedKmh,
    maxSpeedKmh: speedKmh,
    overspeedActive: speedKmh > 80,
  );

  @override
  Future<p.DriverProfile> liveSetDrivingNow(int driverId, bool on) async =>
      p.DriverProfile(
        riderId: driverId,
        drivingNowUntil: on
            ? DateTime.now().toUtc().add(const Duration(minutes: 60))
            : null,
      );

  final List<p.CommutePlan> _trips = [];

  @override
  Future<p.CommutePlan> scheduleSave(p.CommutePlan plan) async {
    final saved = plan.copyWith(id: 900 + _trips.length, active: true);
    _trips.add(saved);
    return saved;
  }

  @override
  Future<List<p.ScheduledTrip>> scheduleUpcoming(int riderId) async => [
    for (final t in _trips)
      if (t.riderId == riderId && t.active)
        p.ScheduledTrip(plan: t, requests: [], seatsTaken: 0),
  ];

  @override
  Future<List<p.MatchResult>> scheduleMatches(int planId) async => [];

  @override
  Future<p.TripRequest> scheduleRequest(
    int riderId,
    int myPlanId,
    int theirPlanId,
  ) async => p.TripRequest(
    requesterId: riderId,
    requesterPlanId: myPlanId,
    ownerId: 0,
    ownerPlanId: theirPlanId,
    status: 'pending',
    createdAt: DateTime.now().toUtc(),
  );

  @override
  Future<p.TripRequest> scheduleRespond(
    int riderId,
    int requestId,
    bool accept,
  ) async => throw p.PoolUpException(
    code: 'not_found',
    message: 'Request not found',
  );

  @override
  Future<bool> scheduleCancel(int riderId, int planId) async {
    final i = _trips.indexWhere((t) => t.id == planId);
    if (i < 0) return false;
    _trips[i] = _trips[i].copyWith(active: false);
    return true;
  }

  @override
  Future<List<p.EmergencyContact>> emergencyContacts(int riderId) async =>
      List.of(_contacts);

  @override
  Future<List<p.EmergencyContact>> addEmergencyContact(
    int riderId,
    String name,
    String phone,
    String? relation,
  ) async {
    if (_contacts.length >= 3) {
      throw p.PoolUpException(
        code: 'not_allowed',
        message: 'You can add up to 3 contacts',
      );
    }
    _contacts.add(
      p.EmergencyContact(
        id: _contacts.length + 10,
        riderId: riderId,
        name: name,
        phone: phone,
        relation: relation,
      ),
    );
    return List.of(_contacts);
  }

  @override
  Future<List<p.EmergencyContact>> removeEmergencyContact(
    int riderId,
    int contactId,
  ) async {
    _contacts.removeWhere((c) => c.id == contactId);
    return List.of(_contacts);
  }

  @override
  Future<p.SosResult> sos(
    int riderId,
    String tripKey,
    double lat,
    double lng,
  ) async => p.SosResult(
    event: p.SosEvent(
      tripKey: tripKey,
      riderId: riderId,
      lat: lat,
      lng: lng,
      createdAt: DateTime.now().toUtc(),
    ),
    contacts: List.of(_contacts),
    helplines: [
      p.Helpline(label: 'National emergency', number: '112'),
      p.Helpline(label: 'Police', number: '100'),
    ],
    shareToken: 'demo',
  );

  @override
  Future<p.TripShare> shareTrip(int riderId, String tripKey) async =>
      _needsServer();

  @override
  Future<p.DriverCard> driverCard(int driverId) async => _needsServer();

  @override
  Future<p.InviteInfo> invite(int riderId) async => p.InviteInfo(
    code: 'RAVI42',
    shareText:
        'Ravi invited you to PoolUp, daily car pooling in Hyderabad. Use code '
        'RAVI42 when you sign up and we both get 100 PoolPoints.',
    joined: 1,
    goal: 5,
    pointsEach: 100,
    firstRideFuelShareFree: true,
    joinedNames: const ['Karthik'],
  );

  @override
  Future<p.AssistantReply> assistantChat(
    int riderId,
    String text,
    String language, {
    double? lat,
    double? lng,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final t = text.toLowerCase();
    final lang = const {'en', 'hi', 'te'}.contains(language) ? language : 'en';
    String pick(String en, String hi, String te) =>
        lang == 'hi' ? hi : (lang == 'te' ? te : en);
    final danger = RegExp(
      r'help|unsafe|not safe|danger|sos|bachao|madad|khatra|sahayam|ప్రమాదం|సహాయం|बचाओ|मदद|खतरा',
    ).hasMatch(t);
    if (danger) {
      return p.AssistantReply(
        text: pick(
          'I am alerting your emergency contacts now. Stay where people can see you. You can call 112 right away.',
          'मैं अभी आपके इमरजेंसी संपर्कों को सूचना दे रहा हूँ। भीड़ वाली जगह पर रहें। आप तुरंत 112 पर कॉल कर सकते हैं।',
          'మీ అత్యవసర కాంటాక్ట్‌లకు ఇప్పుడే తెలియజేస్తున్నాను. జనం ఉన్న చోట ఉండండి. వెంటనే 112 కి కాల్ చేయవచ్చు.',
        ),
        language: lang,
        action: 'open_sos',
        sosRaised: true,
      );
    }
    if (RegExp(r'miss|bus|now|abhi|ippudu|ఇప్పుడు|अभी').hasMatch(t)) {
      return p.AssistantReply(
        text: pick(
          'No worries. I am finding a car going your way right now. Opening live pooling for you.',
          'कोई बात नहीं। मैं अभी आपके रास्ते की गाड़ी ढूंढ रहा हूँ। लाइव पूलिंग खोल रहा हूँ।',
          'పర్వాలేదు. మీ దారిలో వెళ్లే కారును ఇప్పుడే వెతుకుతున్నాను. లైవ్ పూలింగ్ తెరుస్తున్నాను.',
        ),
        language: lang,
        action: 'open_live',
        sosRaised: false,
      );
    }
    if (RegExp(r'book|schedule|college|tomorrow|kal|repu|రేపు|कल').hasMatch(t)) {
      return p.AssistantReply(
        text: pick(
          'Sure. I will set up that ride. Opening your schedule so you can check the time.',
          'ठीक है। मैं वह राइड तय कर रहा हूँ। समय देखने के लिए शेड्यूल खोल रहा हूँ।',
          'సరే. ఆ రైడ్ సెట్ చేస్తున్నాను. సమయం చూసుకోవడానికి షెడ్యూల్ తెరుస్తున్నాను.',
        ),
        language: lang,
        action: 'open_schedule',
        sosRaised: false,
      );
    }
    if (RegExp(r'save|saving|bachat|money|paisa|డబ్బు|बचत').hasMatch(t)) {
      final s = await impact(riderId);
      return p.AssistantReply(
        text: pick(
          'You have saved ${s.moneySaved.round()} rupees across ${s.rides} rides. Well done.',
          'आपने ${s.rides} राइड में ${s.moneySaved.round()} रुपये बचाए हैं। बहुत बढ़िया।',
          'మీరు ${s.rides} రైడ్లలో ${s.moneySaved.round()} రూపాయలు ఆదా చేశారు. చాలా బాగుంది.',
        ),
        language: lang,
        sosRaised: false,
      );
    }
    if (RegExp(r'when|ride|kab|eppudu|ఎప్పుడు|कब').hasMatch(t)) {
      return p.AssistantReply(
        text: pick(
          'Your next ride is tomorrow at 8:15 in the morning with Sai Teja. I will remind you before it.',
          'आपकी अगली राइड कल सुबह 8:15 बजे साई तेजा के साथ है। मैं पहले याद दिला दूँगा।',
          'మీ తదుపరి రైడ్ రేపు ఉదయం 8:15 కి సాయి తేజతో ఉంది. ముందే గుర్తు చేస్తాను.',
        ),
        language: lang,
        sosRaised: false,
      );
    }
    return p.AssistantReply(
      text: pick(
        'I can find you a ride now, book one for later, tell you when your ride is, or get help if you feel unsafe. What would you like?',
        'मैं अभी राइड ढूंढ सकता हूँ, बाद की राइड बुक कर सकता हूँ, आपकी राइड का समय बता सकता हूँ, या असुरक्षित लगे तो मदद बुला सकता हूँ। क्या करूँ?',
        'నేను ఇప్పుడే రైడ్ వెతకగలను, తర్వాతి రైడ్ బుక్ చేయగలను, మీ రైడ్ సమయం చెప్పగలను, లేదా అసురక్షితంగా అనిపిస్తే సహాయం పిలవగలను. ఏం చేయమంటారు?',
      ),
      language: lang,
      sosRaised: false,
    );
  }

  @override
  Future<void> assistantReset(int riderId) async {}

  // Offline demo: no server voice, so the device voice and recognizer
  // are used.
  @override
  Future<String> assistantSpeak(String text, String language) async => '';

  @override
  Future<String> assistantListen(
    String audioBase64,
    String mimeType,
    String language,
  ) async => '';
}
