import 'dart:math' as math;

import 'package:serverpod/serverpod.dart';

import '../core/identity.dart';
import '../core/rewards_engine.dart';
import '../core/rules.dart';
import '../generated/protocol.dart';
import '../core/errors.dart';

/// Demo phone login, sign-up, org verification and profile edits.
class AuthEndpoint extends Endpoint {
  static final _rng = math.Random.secure();

  /// Demo: no SMS is sent, the OTP is always [Rules.demoOtp].
  Future<bool> requestOtp(Session session, String phone) async {
    if (!Identity.isValidPhone(phone)) {
      throw invalid('Enter a valid 10-digit mobile number');
    }
    return true;
  }

  /// Returns the existing rider, or null when the phone is new.
  Future<Rider?> verifyOtp(Session session, String phone, String otp) async {
    if (otp.trim() != Rules.demoOtp) throw invalid('Wrong OTP');
    final p = Identity.normalizePhone(phone);
    return Rider.db.findFirstRow(session, where: (t) => t.phone.equals(p));
  }

  Future<Rider> register(
    Session session,
    String phone,
    String name,
    int? orgId,
    VehicleType vehicle,
    double? mileageKmpl,
    String? upiVpa,
    String? referralCode,
  ) async {
    final p = Identity.normalizePhone(phone);
    if (!Identity.isValidPhone(p)) {
      throw invalid('Enter a valid 10-digit mobile number');
    }
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw invalid('Name is required');
    if (mileageKmpl != null && mileageKmpl <= 0) {
      throw invalid('Mileage must be positive');
    }

    return session.db.transaction((tx) async {
      final existing = await Rider.db.findFirstRow(
        session,
        where: (t) => t.phone.equals(p),
        transaction: tx,
      );
      if (existing != null) {
        throw notAllowed('This phone number is already registered');
      }
      if (orgId != null &&
          await Org.db.findById(session, orgId, transaction: tx) == null) {
        throw invalid('Unknown organisation');
      }

      Rider? referrer;
      final code = referralCode?.trim().toUpperCase();
      if (code != null && code.isNotEmpty) {
        referrer = await Rider.db.findFirstRow(
          session,
          where: (t) => t.referralCode.equals(code),
          transaction: tx,
        );
      }

      var rider = await Rider.db.insertRow(
        session,
        Rider(
          name: cleanName,
          phone: p,
          orgId: orgId,
          orgVerified: false,
          vehicle: vehicle,
          mileageKmpl: vehicle == VehicleType.none ? null : mileageKmpl,
          upiVpa: _cleanVpa(upiVpa),
          reliability: Rules.reliabilityStart,
          referralCode: await _uniqueCode(session, cleanName, tx),
          referredById: referrer?.id,
          createdAt: DateTime.now().toUtc(),
        ),
        transaction: tx,
      );

      if (referrer != null) {
        rider = await RewardsEngine.award(
          session,
          rider.id!,
          Rules.referralPoints,
          'referral',
          transaction: tx,
        );
        await RewardsEngine.award(
          session,
          referrer.id!,
          Rules.referralPoints,
          'referral',
          transaction: tx,
        );
      }
      return rider;
    });
  }

  Future<List<Org>> listOrgs(Session session) =>
      Org.db.find(session, orderBy: (t) => t.name);

  /// Marks the rider's org as verified when the email domain matches.
  Future<Rider> verifyOrgEmail(
    Session session,
    int riderId,
    String email,
  ) async {
    final rider = await _rider(session, riderId);
    if (rider.orgId == null) throw notAllowed('Pick your organisation first');
    final org = await Org.db.findById(session, rider.orgId!);
    if (org == null) throw notFound('Organisation not found');
    if (!Identity.emailMatchesDomain(email, org.emailDomain)) {
      throw invalid('Use your @${org.emailDomain} email to verify');
    }
    return Rider.db.updateRow(session, rider.copyWith(orgVerified: true));
  }

  /// Updates only the fields a rider may edit. Points, streaks,
  /// reliability and impact stats are never taken from the client.
  Future<Rider> updateProfile(Session session, Rider rider) async {
    if (rider.id == null) throw invalid('Rider id is required');
    final current = await _rider(session, rider.id!);
    final name = rider.name.trim();
    if (name.isEmpty) throw invalid('Name is required');
    if (rider.mileageKmpl != null && rider.mileageKmpl! <= 0) {
      throw invalid('Mileage must be positive');
    }
    if (rider.orgId != null &&
        rider.orgId != current.orgId &&
        await Org.db.findById(session, rider.orgId!) == null) {
      throw invalid('Unknown organisation');
    }
    final orgChanged = rider.orgId != current.orgId;
    return Rider.db.updateRow(
      session,
      current.copyWith(
        name: name,
        gender: rider.gender,
        vehicle: rider.vehicle,
        mileageKmpl: rider.vehicle == VehicleType.none
            ? null
            : rider.mileageKmpl,
        upiVpa: _cleanVpa(rider.upiVpa),
        homeLabel: rider.homeLabel,
        homeLat: rider.homeLat,
        homeLng: rider.homeLng,
        workLabel: rider.workLabel,
        workLat: rider.workLat,
        workLng: rider.workLng,
        womenOnly: rider.womenOnly,
        verifiedOnly: rider.verifiedOnly,
        orgId: rider.orgId,
        orgVerified: orgChanged ? false : current.orgVerified,
      ),
    );
  }

  Future<Rider> getRider(Session session, int riderId) =>
      _rider(session, riderId);

  Future<Org> getOrg(Session session, int orgId) async {
    final org = await Org.db.findById(session, orgId);
    if (org == null) throw notFound('Organisation not found');
    return org;
  }

  static Future<Rider> _rider(Session session, int id) async {
    final r = await Rider.db.findById(session, id);
    if (r == null) throw notFound('Rider $id not found');
    return r;
  }

  static String? _cleanVpa(String? vpa) {
    final v = vpa?.trim();
    if (v == null || v.isEmpty) return null;
    if (!RegExp(r'^[\w.\-]{2,}@[a-zA-Z]{2,}$').hasMatch(v)) {
      throw invalid('Enter a valid UPI id, like name@okaxis');
    }
    return v;
  }

  static Future<String> _uniqueCode(
    Session session,
    String name,
    Transaction tx,
  ) async {
    for (var attempt = 0; attempt < 30; attempt++) {
      final code = Identity.referralCode(
        name,
        _rng,
        digits: attempt < 20 ? 2 : 4,
      );
      final clash = await Rider.db.count(
        session,
        where: (t) => t.referralCode.equals(code),
        transaction: tx,
      );
      if (clash == 0) return code;
    }
    throw notAllowed('Could not create a referral code, try again');
  }
}
