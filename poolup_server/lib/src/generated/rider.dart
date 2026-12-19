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
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;
import 'vehicle_type.dart' as _ipxcwtjv;

abstract class Rider implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
          : _is.BoolJsonExtension.fromJson(jsonSerialization['orgVerified']),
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
          : _is.BoolJsonExtension.fromJson(jsonSerialization['womenOnly']),
      verifiedOnly: jsonSerialization['verifiedOnly'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['verifiedOnly']),
      points: jsonSerialization['points'] as int?,
      lifetimePoints: jsonSerialization['lifetimePoints'] as int?,
      reliability: jsonSerialization['reliability'] as int?,
      currentStreak: jsonSerialization['currentStreak'] as int?,
      bestStreak: jsonSerialization['bestStreak'] as int?,
      lastRideDate: jsonSerialization['lastRideDate'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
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
          : _is.BoolJsonExtension.fromJson(jsonSerialization['isAmbassador']),
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = RiderTable();

  static const db = RiderRepository._();

  @override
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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Rider]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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
    DateTime? lastRideDate = const _is.$UndefinedDateTime(),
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

  static RiderInclude include() {
    return RiderInclude._();
  }

  static RiderIncludeList includeList({
    _is.WhereExpressionBuilder<RiderTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RiderTable>? orderBy,
    _is.OrderByListBuilder<RiderTable>? orderByList,
    RiderInclude? include,
  }) {
    return RiderIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Rider.t),
      orderByList: orderByList?.call(Rider.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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
    DateTime? lastRideDate = const _is.$UndefinedDateTime(),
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
      lastRideDate: lastRideDate is _is.UndefinedSentinel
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

class RiderUpdateTable extends _is.UpdateTable<RiderTable> {
  RiderUpdateTable(super.table);

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<String, String> phone(String value) => _is.ColumnValue(
    table.phone,
    value,
  );

  _is.ColumnValue<String, String> gender(String? value) => _is.ColumnValue(
    table.gender,
    value,
  );

  _is.ColumnValue<int, int> orgId(int? value) => _is.ColumnValue(
    table.orgId,
    value,
  );

  _is.ColumnValue<bool, bool> orgVerified(bool value) => _is.ColumnValue(
    table.orgVerified,
    value,
  );

  _is.ColumnValue<_ipxcwtjv.VehicleType, _ipxcwtjv.VehicleType> vehicle(
    _ipxcwtjv.VehicleType value,
  ) => _is.ColumnValue(
    table.vehicle,
    value,
  );

  _is.ColumnValue<double, double> mileageKmpl(double? value) => _is.ColumnValue(
    table.mileageKmpl,
    value,
  );

  _is.ColumnValue<String, String> upiVpa(String? value) => _is.ColumnValue(
    table.upiVpa,
    value,
  );

  _is.ColumnValue<String, String> homeLabel(String? value) => _is.ColumnValue(
    table.homeLabel,
    value,
  );

  _is.ColumnValue<double, double> homeLat(double? value) => _is.ColumnValue(
    table.homeLat,
    value,
  );

  _is.ColumnValue<double, double> homeLng(double? value) => _is.ColumnValue(
    table.homeLng,
    value,
  );

  _is.ColumnValue<String, String> workLabel(String? value) => _is.ColumnValue(
    table.workLabel,
    value,
  );

  _is.ColumnValue<double, double> workLat(double? value) => _is.ColumnValue(
    table.workLat,
    value,
  );

  _is.ColumnValue<double, double> workLng(double? value) => _is.ColumnValue(
    table.workLng,
    value,
  );

  _is.ColumnValue<bool, bool> womenOnly(bool value) => _is.ColumnValue(
    table.womenOnly,
    value,
  );

  _is.ColumnValue<bool, bool> verifiedOnly(bool value) => _is.ColumnValue(
    table.verifiedOnly,
    value,
  );

  _is.ColumnValue<int, int> points(int value) => _is.ColumnValue(
    table.points,
    value,
  );

  _is.ColumnValue<int, int> lifetimePoints(int value) => _is.ColumnValue(
    table.lifetimePoints,
    value,
  );

  _is.ColumnValue<int, int> reliability(int value) => _is.ColumnValue(
    table.reliability,
    value,
  );

  _is.ColumnValue<int, int> currentStreak(int value) => _is.ColumnValue(
    table.currentStreak,
    value,
  );

  _is.ColumnValue<int, int> bestStreak(int value) => _is.ColumnValue(
    table.bestStreak,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> lastRideDate(DateTime? value) =>
      _is.ColumnValue(
        table.lastRideDate,
        value,
      );

  _is.ColumnValue<int, int> streakFreezes(int value) => _is.ColumnValue(
    table.streakFreezes,
    value,
  );

  _is.ColumnValue<double, double> moneySaved(double value) => _is.ColumnValue(
    table.moneySaved,
    value,
  );

  _is.ColumnValue<double, double> co2SavedKg(double value) => _is.ColumnValue(
    table.co2SavedKg,
    value,
  );

  _is.ColumnValue<double, double> kmPooled(double value) => _is.ColumnValue(
    table.kmPooled,
    value,
  );

  _is.ColumnValue<int, int> ridesCompleted(int value) => _is.ColumnValue(
    table.ridesCompleted,
    value,
  );

  _is.ColumnValue<String, String> referralCode(String value) => _is.ColumnValue(
    table.referralCode,
    value,
  );

  _is.ColumnValue<int, int> referredById(int? value) => _is.ColumnValue(
    table.referredById,
    value,
  );

  _is.ColumnValue<bool, bool> isAmbassador(bool value) => _is.ColumnValue(
    table.isAmbassador,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class RiderTable extends _is.Table<int?> {
  RiderTable({super.tableRelation}) : super(tableName: 'rider') {
    updateTable = RiderUpdateTable(this);
    name = _is.ColumnString(
      'name',
      this,
    );
    phone = _is.ColumnString(
      'phone',
      this,
    );
    gender = _is.ColumnString(
      'gender',
      this,
    );
    orgId = _is.ColumnInt(
      'orgId',
      this,
    );
    orgVerified = _is.ColumnBool(
      'orgVerified',
      this,
      hasDefault: true,
    );
    vehicle = _is.ColumnEnum(
      'vehicle',
      this,
      _is.EnumSerialization.byName,
    );
    mileageKmpl = _is.ColumnDouble(
      'mileageKmpl',
      this,
    );
    upiVpa = _is.ColumnString(
      'upiVpa',
      this,
    );
    homeLabel = _is.ColumnString(
      'homeLabel',
      this,
    );
    homeLat = _is.ColumnDouble(
      'homeLat',
      this,
    );
    homeLng = _is.ColumnDouble(
      'homeLng',
      this,
    );
    workLabel = _is.ColumnString(
      'workLabel',
      this,
    );
    workLat = _is.ColumnDouble(
      'workLat',
      this,
    );
    workLng = _is.ColumnDouble(
      'workLng',
      this,
    );
    womenOnly = _is.ColumnBool(
      'womenOnly',
      this,
      hasDefault: true,
    );
    verifiedOnly = _is.ColumnBool(
      'verifiedOnly',
      this,
      hasDefault: true,
    );
    points = _is.ColumnInt(
      'points',
      this,
      hasDefault: true,
    );
    lifetimePoints = _is.ColumnInt(
      'lifetimePoints',
      this,
      hasDefault: true,
    );
    reliability = _is.ColumnInt(
      'reliability',
      this,
      hasDefault: true,
    );
    currentStreak = _is.ColumnInt(
      'currentStreak',
      this,
      hasDefault: true,
    );
    bestStreak = _is.ColumnInt(
      'bestStreak',
      this,
      hasDefault: true,
    );
    lastRideDate = _is.ColumnDateTime(
      'lastRideDate',
      this,
    );
    streakFreezes = _is.ColumnInt(
      'streakFreezes',
      this,
      hasDefault: true,
    );
    moneySaved = _is.ColumnDouble(
      'moneySaved',
      this,
      hasDefault: true,
    );
    co2SavedKg = _is.ColumnDouble(
      'co2SavedKg',
      this,
      hasDefault: true,
    );
    kmPooled = _is.ColumnDouble(
      'kmPooled',
      this,
      hasDefault: true,
    );
    ridesCompleted = _is.ColumnInt(
      'ridesCompleted',
      this,
      hasDefault: true,
    );
    referralCode = _is.ColumnString(
      'referralCode',
      this,
    );
    referredById = _is.ColumnInt(
      'referredById',
      this,
    );
    isAmbassador = _is.ColumnBool(
      'isAmbassador',
      this,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final RiderUpdateTable updateTable;

  late final _is.ColumnString name;

  late final _is.ColumnString phone;

  late final _is.ColumnString gender;

  late final _is.ColumnInt orgId;

  late final _is.ColumnBool orgVerified;

  late final _is.ColumnEnum<_ipxcwtjv.VehicleType> vehicle;

  late final _is.ColumnDouble mileageKmpl;

  late final _is.ColumnString upiVpa;

  late final _is.ColumnString homeLabel;

  late final _is.ColumnDouble homeLat;

  late final _is.ColumnDouble homeLng;

  late final _is.ColumnString workLabel;

  late final _is.ColumnDouble workLat;

  late final _is.ColumnDouble workLng;

  late final _is.ColumnBool womenOnly;

  late final _is.ColumnBool verifiedOnly;

  late final _is.ColumnInt points;

  late final _is.ColumnInt lifetimePoints;

  late final _is.ColumnInt reliability;

  late final _is.ColumnInt currentStreak;

  late final _is.ColumnInt bestStreak;

  late final _is.ColumnDateTime lastRideDate;

  late final _is.ColumnInt streakFreezes;

  late final _is.ColumnDouble moneySaved;

  late final _is.ColumnDouble co2SavedKg;

  late final _is.ColumnDouble kmPooled;

  late final _is.ColumnInt ridesCompleted;

  late final _is.ColumnString referralCode;

  late final _is.ColumnInt referredById;

  late final _is.ColumnBool isAmbassador;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    name,
    phone,
    gender,
    orgId,
    orgVerified,
    vehicle,
    mileageKmpl,
    upiVpa,
    homeLabel,
    homeLat,
    homeLng,
    workLabel,
    workLat,
    workLng,
    womenOnly,
    verifiedOnly,
    points,
    lifetimePoints,
    reliability,
    currentStreak,
    bestStreak,
    lastRideDate,
    streakFreezes,
    moneySaved,
    co2SavedKg,
    kmPooled,
    ridesCompleted,
    referralCode,
    referredById,
    isAmbassador,
    createdAt,
  ];
}

class RiderInclude extends _is.IncludeObject {
  RiderInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Rider.t;
}

class RiderIncludeList extends _is.IncludeList {
  RiderIncludeList._({
    _is.WhereExpressionBuilder<RiderTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Rider.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Rider.t;
}

class RiderRepository {
  const RiderRepository._();

  /// Returns a list of [Rider]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<Rider>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RiderTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RiderTable>? orderBy,
    _is.OrderByListBuilder<RiderTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Rider>(
      where: where?.call(Rider.t),
      orderBy: orderBy?.call(Rider.t),
      orderByList: orderByList?.call(Rider.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Rider]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `Rider.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<Rider>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RiderTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RiderTable>? orderBy,
    _is.OrderByListBuilder<RiderTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Rider>(
      where: where?.call(Rider.t),
      orderBy: orderBy?.call(Rider.t),
      orderByList: orderByList?.call(Rider.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Rider] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<Rider?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RiderTable>? where,
    int? offset,
    _is.OrderByBuilder<RiderTable>? orderBy,
    _is.OrderByListBuilder<RiderTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Rider>(
      where: where?.call(Rider.t),
      orderBy: orderBy?.call(Rider.t),
      orderByList: orderByList?.call(Rider.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Rider] by its [id] or null if no such row exists.
  Future<Rider?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Rider>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Rider]s in the list and returns the inserted rows.
  ///
  /// The returned [Rider]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Rider>> insert(
    _is.DatabaseSession session,
    List<Rider> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Rider>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Rider] and returns the inserted row.
  ///
  /// The returned [Rider] will have its `id` field set.
  Future<Rider> insertRow(
    _is.DatabaseSession session,
    Rider row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Rider>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Rider]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [Rider]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Rider>> upsert(
    _is.DatabaseSession session,
    List<Rider> rows, {
    required _is.ColumnSelections<RiderTable> conflictColumns,
    _is.ColumnSelections<RiderTable>? updateColumns,
    _is.WhereExpressionBuilder<RiderTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Rider>(
      rows,
      conflictColumns: conflictColumns(Rider.t),
      updateColumns: updateColumns?.call(Rider.t),
      updateWhere: updateWhere?.call(Rider.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Rider] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [Rider] will have its `id` field set.
  Future<Rider?> upsertRow(
    _is.DatabaseSession session,
    Rider row, {
    required _is.ColumnSelections<RiderTable> conflictColumns,
    _is.ColumnSelections<RiderTable>? updateColumns,
    _is.WhereExpressionBuilder<RiderTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Rider>(
      row,
      conflictColumns: conflictColumns(Rider.t),
      updateColumns: updateColumns?.call(Rider.t),
      updateWhere: updateWhere?.call(Rider.t),
      transaction: transaction,
    );
  }

  /// Updates all [Rider]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Rider>> update(
    _is.DatabaseSession session,
    List<Rider> rows, {
    _is.ColumnSelections<RiderTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Rider>(
      rows,
      columns: columns?.call(Rider.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Rider]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Rider> updateRow(
    _is.DatabaseSession session,
    Rider row, {
    _is.ColumnSelections<RiderTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Rider>(
      row,
      columns: columns?.call(Rider.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Rider] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Rider?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<RiderUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Rider>(
      id,
      columnValues: columnValues(Rider.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Rider]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Rider>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RiderUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<RiderTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RiderTable>? orderBy,
    _is.OrderByListBuilder<RiderTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Rider>(
      columnValues: columnValues(Rider.t.updateTable),
      where: where(Rider.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Rider.t),
      orderByList: orderByList?.call(Rider.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Rider]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Rider>> delete(
    _is.DatabaseSession session,
    List<Rider> rows, {
    _is.OrderByBuilder<RiderTable>? orderBy,
    _is.OrderByListBuilder<RiderTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Rider>(
      rows,
      orderBy: orderBy?.call(Rider.t),
      orderByList: orderByList?.call(Rider.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Rider].
  Future<Rider> deleteRow(
    _is.DatabaseSession session,
    Rider row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Rider>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Rider>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RiderTable> where,
    _is.OrderByBuilder<RiderTable>? orderBy,
    _is.OrderByListBuilder<RiderTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Rider>(
      where: where(Rider.t),
      orderBy: orderBy?.call(Rider.t),
      orderByList: orderByList?.call(Rider.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RiderTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Rider>(
      where: where?.call(Rider.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Rider] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RiderTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Rider>(
      where: where(Rider.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
