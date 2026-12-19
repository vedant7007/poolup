/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'vehicle_type.dart' as _ipxcwtjv;

abstract class Rider
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Rider._({
    this.id,
    required this.name,
    required this.phone,
    this.gender,
    this.orgId,
    bool? orgVerified,
    required this.vehicle,
    this.mileageKmpl,
    this.upiVpa,
    this.homeLabel,
    this.homeLat,
    this.homeLng,
    this.workLabel,
    this.workLat,
    this.workLng,
    bool? womenOnly,
    bool? verifiedOnly,
    int? points,
    int? lifetimePoints,
    int? reliability,
    int? currentStreak,
    int? bestStreak,
    this.lastRideDate,
    int? streakFreezes,
    double? moneySaved,
    double? co2SavedKg,
    double? kmPooled,
    int? ridesCompleted,
    required this.referralCode,
    this.referredById,
    bool? isAmbassador,
    required this.createdAt,
  }) : orgVerified = orgVerified ?? false,
       womenOnly = womenOnly ?? false,
       verifiedOnly = verifiedOnly ?? false,
       points = points ?? 0,
       lifetimePoints = lifetimePoints ?? 0,
       reliability = reliability ?? 80,
       currentStreak = currentStreak ?? 0,
       bestStreak = bestStreak ?? 0,
       streakFreezes = streakFreezes ?? 0,
       moneySaved = moneySaved ?? 0.0,
       co2SavedKg = co2SavedKg ?? 0.0,
       kmPooled = kmPooled ?? 0.0,
       ridesCompleted = ridesCompleted ?? 0,
       isAmbassador = isAmbassador ?? false;

  factory Rider({
    int? id,
    required String name,
    required String phone,
    String? gender,
    int? orgId,
    bool? orgVerified,
    required _ipxcwtjv.VehicleType vehicle,
    double? mileageKmpl,
    String? upiVpa,
    String? homeLabel,
    double? homeLat,
    double? homeLng,
    String? workLabel,
    double? workLat,
    double? workLng,
    bool? womenOnly,
    bool? verifiedOnly,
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
    required String referralCode,
    int? referredById,
    bool? isAmbassador,
    required DateTime createdAt,
  }) = _RiderImpl;

  factory Rider.fromJson(Map<String, dynamic> jsonSerialization) {
    return Rider(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      phone: jsonSerialization['phone'] as String,
      gender: jsonSerialization['gender'] as String?,
      orgId: jsonSerialization['orgId'] as int?,
      orgVerified: jsonSerialization['orgVerified'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['orgVerified']),
      vehicle: _ipxcwtjv.VehicleType.fromJson(
        (jsonSerialization['vehicle'] as String),
      ),
      mileageKmpl: (jsonSerialization['mileageKmpl'] as num?)?.toDouble(),
      upiVpa: jsonSerialization['upiVpa'] as String?,
      homeLabel: jsonSerialization['homeLabel'] as String?,
      homeLat: (jsonSerialization['homeLat'] as num?)?.toDouble(),
      homeLng: (jsonSerialization['homeLng'] as num?)?.toDouble(),
      workLabel: jsonSerialization['workLabel'] as String?,
      workLat: (jsonSerialization['workLat'] as num?)?.toDouble(),
      workLng: (jsonSerialization['workLng'] as num?)?.toDouble(),
      womenOnly: jsonSerialization['womenOnly'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['womenOnly']),
      verifiedOnly: jsonSerialization['verifiedOnly'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['verifiedOnly']),
      points: jsonSerialization['points'] as int?,
      lifetimePoints: jsonSerialization['lifetimePoints'] as int?,
      reliability: jsonSerialization['reliability'] as int?,
      currentStreak: jsonSerialization['currentStreak'] as int?,
      bestStreak: jsonSerialization['bestStreak'] as int?,
      lastRideDate: jsonSerialization['lastRideDate'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['lastRideDate'],
            ),
      streakFreezes: jsonSerialization['streakFreezes'] as int?,
      moneySaved: (jsonSerialization['moneySaved'] as num?)?.toDouble(),
      co2SavedKg: (jsonSerialization['co2SavedKg'] as num?)?.toDouble(),
      kmPooled: (jsonSerialization['kmPooled'] as num?)?.toDouble(),
      ridesCompleted: jsonSerialization['ridesCompleted'] as int?,
      referralCode: jsonSerialization['referralCode'] as String,
      referredById: jsonSerialization['referredById'] as int?,
      isAmbassador: jsonSerialization['isAmbassador'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isAmbassador']),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String name;

  String phone;

  String? gender;

  int? orgId;

  bool orgVerified;

  _ipxcwtjv.VehicleType vehicle;

  double? mileageKmpl;

  String? upiVpa;

  String? homeLabel;

  double? homeLat;

  double? homeLng;

  String? workLabel;

  double? workLat;

  double? workLng;

  bool womenOnly;

  bool verifiedOnly;

  int points;

  int lifetimePoints;

  int reliability;

  int currentStreak;

  int bestStreak;

  DateTime? lastRideDate;

  int streakFreezes;

  double moneySaved;

  double co2SavedKg;

  double kmPooled;

  int ridesCompleted;

  String referralCode;

  int? referredById;

  bool isAmbassador;

  DateTime createdAt;

  /// Returns a shallow copy of this [Rider]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Rider copyWith({
    int? id,
    String? name,
    String? phone,
    String? gender,
    int? orgId,
    bool? orgVerified,
    _ipxcwtjv.VehicleType? vehicle,
    double? mileageKmpl,
    String? upiVpa,
    String? homeLabel,
    double? homeLat,
    double? homeLng,
    String? workLabel,
    double? workLat,
    double? workLng,
    bool? womenOnly,
    bool? verifiedOnly,
    int? points,
    int? lifetimePoints,
    int? reliability,
    int? currentStreak,
    int? bestStreak,
    DateTime? lastRideDate = const _isc.$UndefinedDateTime(),
    int? streakFreezes,
    double? moneySaved,
    double? co2SavedKg,
    double? kmPooled,
    int? ridesCompleted,
    String? referralCode,
    int? referredById,
    bool? isAmbassador,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Rider',
      if (id != null) 'id': id,
      'name': name,
      'phone': phone,
      if (gender != null) 'gender': gender,
      if (orgId != null) 'orgId': orgId,
      'orgVerified': orgVerified,
      'vehicle': vehicle.toJson(),
      if (mileageKmpl != null) 'mileageKmpl': mileageKmpl,
      if (upiVpa != null) 'upiVpa': upiVpa,
      if (homeLabel != null) 'homeLabel': homeLabel,
      if (homeLat != null) 'homeLat': homeLat,
      if (homeLng != null) 'homeLng': homeLng,
      if (workLabel != null) 'workLabel': workLabel,
      if (workLat != null) 'workLat': workLat,
      if (workLng != null) 'workLng': workLng,
      'womenOnly': womenOnly,
      'verifiedOnly': verifiedOnly,
      'points': points,
      'lifetimePoints': lifetimePoints,
      'reliability': reliability,
      'currentStreak': currentStreak,
      'bestStreak': bestStreak,
      if (lastRideDate != null) 'lastRideDate': lastRideDate?.toJson(),
      'streakFreezes': streakFreezes,
      'moneySaved': moneySaved,
      'co2SavedKg': co2SavedKg,
      'kmPooled': kmPooled,
      'ridesCompleted': ridesCompleted,
      'referralCode': referralCode,
      if (referredById != null) 'referredById': referredById,
      'isAmbassador': isAmbassador,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Rider',
      if (id != null) 'id': id,
      'name': name,
      'phone': phone,
      if (gender != null) 'gender': gender,
      if (orgId != null) 'orgId': orgId,
      'orgVerified': orgVerified,
      'vehicle': vehicle.toJson(),
      if (mileageKmpl != null) 'mileageKmpl': mileageKmpl,
      if (upiVpa != null) 'upiVpa': upiVpa,
      if (homeLabel != null) 'homeLabel': homeLabel,
      if (homeLat != null) 'homeLat': homeLat,
      if (homeLng != null) 'homeLng': homeLng,
      if (workLabel != null) 'workLabel': workLabel,
      if (workLat != null) 'workLat': workLat,
      if (workLng != null) 'workLng': workLng,
      'womenOnly': womenOnly,
      'verifiedOnly': verifiedOnly,
      'points': points,
      'lifetimePoints': lifetimePoints,
      'reliability': reliability,
      'currentStreak': currentStreak,
      'bestStreak': bestStreak,
      if (lastRideDate != null) 'lastRideDate': lastRideDate?.toJson(),
      'streakFreezes': streakFreezes,
      'moneySaved': moneySaved,
      'co2SavedKg': co2SavedKg,
      'kmPooled': kmPooled,
      'ridesCompleted': ridesCompleted,
      'referralCode': referralCode,
      if (referredById != null) 'referredById': referredById,
      'isAmbassador': isAmbassador,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RiderImpl extends Rider {
  _RiderImpl({
    int? id,
    required String name,
    required String phone,
    String? gender,
    int? orgId,
    bool? orgVerified,
    required _ipxcwtjv.VehicleType vehicle,
    double? mileageKmpl,
    String? upiVpa,
    String? homeLabel,
    double? homeLat,
    double? homeLng,
    String? workLabel,
    double? workLat,
    double? workLng,
    bool? womenOnly,
    bool? verifiedOnly,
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
    required String referralCode,
    int? referredById,
    bool? isAmbassador,
    required DateTime createdAt,
  }) : super._(
         id: id,
         name: name,
         phone: phone,
         gender: gender,
         orgId: orgId,
         orgVerified: orgVerified,
         vehicle: vehicle,
         mileageKmpl: mileageKmpl,
         upiVpa: upiVpa,
         homeLabel: homeLabel,
         homeLat: homeLat,
         homeLng: homeLng,
         workLabel: workLabel,
         workLat: workLat,
         workLng: workLng,
         womenOnly: womenOnly,
         verifiedOnly: verifiedOnly,
         points: points,
         lifetimePoints: lifetimePoints,
         reliability: reliability,
         currentStreak: currentStreak,
         bestStreak: bestStreak,
         lastRideDate: lastRideDate,
         streakFreezes: streakFreezes,
         moneySaved: moneySaved,
         co2SavedKg: co2SavedKg,
         kmPooled: kmPooled,
         ridesCompleted: ridesCompleted,
         referralCode: referralCode,
         referredById: referredById,
         isAmbassador: isAmbassador,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Rider]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Rider copyWith({
    Object? id = _Undefined,
    String? name,
    String? phone,
    Object? gender = _Undefined,
    Object? orgId = _Undefined,
    bool? orgVerified,
    _ipxcwtjv.VehicleType? vehicle,
    Object? mileageKmpl = _Undefined,
    Object? upiVpa = _Undefined,
    Object? homeLabel = _Undefined,
    Object? homeLat = _Undefined,
    Object? homeLng = _Undefined,
    Object? workLabel = _Undefined,
    Object? workLat = _Undefined,
    Object? workLng = _Undefined,
    bool? womenOnly,
    bool? verifiedOnly,
    int? points,
    int? lifetimePoints,
    int? reliability,
    int? currentStreak,
    int? bestStreak,
    DateTime? lastRideDate = const _isc.$UndefinedDateTime(),
    int? streakFreezes,
    double? moneySaved,
    double? co2SavedKg,
    double? kmPooled,
    int? ridesCompleted,
    String? referralCode,
    Object? referredById = _Undefined,
    bool? isAmbassador,
    DateTime? createdAt,
  }) {
    return Rider(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      gender: gender is String? ? gender : this.gender,
      orgId: orgId is int? ? orgId : this.orgId,
      orgVerified: orgVerified ?? this.orgVerified,
      vehicle: vehicle ?? this.vehicle,
      mileageKmpl: mileageKmpl is double? ? mileageKmpl : this.mileageKmpl,
      upiVpa: upiVpa is String? ? upiVpa : this.upiVpa,
      homeLabel: homeLabel is String? ? homeLabel : this.homeLabel,
      homeLat: homeLat is double? ? homeLat : this.homeLat,
      homeLng: homeLng is double? ? homeLng : this.homeLng,
      workLabel: workLabel is String? ? workLabel : this.workLabel,
      workLat: workLat is double? ? workLat : this.workLat,
      workLng: workLng is double? ? workLng : this.workLng,
      womenOnly: womenOnly ?? this.womenOnly,
      verifiedOnly: verifiedOnly ?? this.verifiedOnly,
      points: points ?? this.points,
      lifetimePoints: lifetimePoints ?? this.lifetimePoints,
      reliability: reliability ?? this.reliability,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      lastRideDate: lastRideDate is _isc.UndefinedSentinel
          ? this.lastRideDate
          : lastRideDate,
      streakFreezes: streakFreezes ?? this.streakFreezes,
      moneySaved: moneySaved ?? this.moneySaved,
      co2SavedKg: co2SavedKg ?? this.co2SavedKg,
      kmPooled: kmPooled ?? this.kmPooled,
      ridesCompleted: ridesCompleted ?? this.ridesCompleted,
      referralCode: referralCode ?? this.referralCode,
      referredById: referredById is int? ? referredById : this.referredById,
      isAmbassador: isAmbassador ?? this.isAmbassador,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
