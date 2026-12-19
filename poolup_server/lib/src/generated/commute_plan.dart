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
import 'package:poolup_server/src/generated/protocol.dart' as _iju8kcvb;
import 'package:serverpod/serverpod.dart' as _is;
import 'plan_role.dart' as _idkmmfoz;
import 'plan_type.dart' as _i0thmm5k;
import 'vehicle_type.dart' as _ipxcwtjv;

abstract class CommutePlan
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  CommutePlan._({
    this.id,
    required this.riderId,
    required this.role,
    required this.type,
    required this.vehicle,
    int? seats,
    required this.pickupLabel,
    required this.pickupLat,
    required this.pickupLng,
    required this.dropLabel,
    required this.dropLat,
    required this.dropLng,
    required this.departMinutes,
    int? flexMinutes,
    required this.days,
    this.oneTimeDate,
    double? distanceKm,
    bool? active,
  }) : seats = seats ?? 1,
       flexMinutes = flexMinutes ?? 30,
       distanceKm = distanceKm ?? 0.0,
       active = active ?? true;

  factory CommutePlan({
    int? id,
    required int riderId,
    required _idkmmfoz.PlanRole role,
    required _i0thmm5k.PlanType type,
    required _ipxcwtjv.VehicleType vehicle,
    int? seats,
    required String pickupLabel,
    required double pickupLat,
    required double pickupLng,
    required String dropLabel,
    required double dropLat,
    required double dropLng,
    required int departMinutes,
    int? flexMinutes,
    required List<int> days,
    DateTime? oneTimeDate,
    double? distanceKm,
    bool? active,
  }) = _CommutePlanImpl;

  factory CommutePlan.fromJson(Map<String, dynamic> jsonSerialization) {
    return CommutePlan(
      id: jsonSerialization['id'] as int?,
      riderId: jsonSerialization['riderId'] as int,
      role: _idkmmfoz.PlanRole.fromJson((jsonSerialization['role'] as String)),
      type: _i0thmm5k.PlanType.fromJson((jsonSerialization['type'] as String)),
      vehicle: _ipxcwtjv.VehicleType.fromJson(
        (jsonSerialization['vehicle'] as String),
      ),
      seats: jsonSerialization['seats'] as int?,
      pickupLabel: jsonSerialization['pickupLabel'] as String,
      pickupLat: (jsonSerialization['pickupLat'] as num).toDouble(),
      pickupLng: (jsonSerialization['pickupLng'] as num).toDouble(),
      dropLabel: jsonSerialization['dropLabel'] as String,
      dropLat: (jsonSerialization['dropLat'] as num).toDouble(),
      dropLng: (jsonSerialization['dropLng'] as num).toDouble(),
      departMinutes: jsonSerialization['departMinutes'] as int,
      flexMinutes: jsonSerialization['flexMinutes'] as int?,
      days: _iju8kcvb.Protocol().deserialize<List<int>>(
        jsonSerialization['days'],
      ),
      oneTimeDate: jsonSerialization['oneTimeDate'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['oneTimeDate'],
            ),
      distanceKm: (jsonSerialization['distanceKm'] as num?)?.toDouble(),
      active: jsonSerialization['active'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['active']),
    );
  }

  static final t = CommutePlanTable();

  static const db = CommutePlanRepository._();

  @override
  int? id;

  int riderId;

  _idkmmfoz.PlanRole role;

  _i0thmm5k.PlanType type;

  _ipxcwtjv.VehicleType vehicle;

  int seats;

  String pickupLabel;

  double pickupLat;

  double pickupLng;

  String dropLabel;

  double dropLat;

  double dropLng;

  int departMinutes;

  int flexMinutes;

  List<int> days;

  DateTime? oneTimeDate;

  double distanceKm;

  bool active;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [CommutePlan]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  CommutePlan copyWith({
    int? id,
    int? riderId,
    _idkmmfoz.PlanRole? role,
    _i0thmm5k.PlanType? type,
    _ipxcwtjv.VehicleType? vehicle,
    int? seats,
    String? pickupLabel,
    double? pickupLat,
    double? pickupLng,
    String? dropLabel,
    double? dropLat,
    double? dropLng,
    int? departMinutes,
    int? flexMinutes,
    List<int>? days,
    DateTime? oneTimeDate = const _is.$UndefinedDateTime(),
    double? distanceKm,
    bool? active,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CommutePlan',
      if (id != null) 'id': id,
      'riderId': riderId,
      'role': role.toJson(),
      'type': type.toJson(),
      'vehicle': vehicle.toJson(),
      'seats': seats,
      'pickupLabel': pickupLabel,
      'pickupLat': pickupLat,
      'pickupLng': pickupLng,
      'dropLabel': dropLabel,
      'dropLat': dropLat,
      'dropLng': dropLng,
      'departMinutes': departMinutes,
      'flexMinutes': flexMinutes,
      'days': days.toJson(),
      if (oneTimeDate != null) 'oneTimeDate': oneTimeDate?.toJson(),
      'distanceKm': distanceKm,
      'active': active,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CommutePlan',
      if (id != null) 'id': id,
      'riderId': riderId,
      'role': role.toJson(),
      'type': type.toJson(),
      'vehicle': vehicle.toJson(),
      'seats': seats,
      'pickupLabel': pickupLabel,
      'pickupLat': pickupLat,
      'pickupLng': pickupLng,
      'dropLabel': dropLabel,
      'dropLat': dropLat,
      'dropLng': dropLng,
      'departMinutes': departMinutes,
      'flexMinutes': flexMinutes,
      'days': days.toJson(),
      if (oneTimeDate != null) 'oneTimeDate': oneTimeDate?.toJson(),
      'distanceKm': distanceKm,
      'active': active,
    };
  }

  static CommutePlanInclude include() {
    return CommutePlanInclude._();
  }

  static CommutePlanIncludeList includeList({
    _is.WhereExpressionBuilder<CommutePlanTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CommutePlanTable>? orderBy,
    _is.OrderByListBuilder<CommutePlanTable>? orderByList,
    CommutePlanInclude? include,
  }) {
    return CommutePlanIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CommutePlan.t),
      orderByList: orderByList?.call(CommutePlan.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CommutePlanImpl extends CommutePlan {
  _CommutePlanImpl({
    int? id,
    required int riderId,
    required _idkmmfoz.PlanRole role,
    required _i0thmm5k.PlanType type,
    required _ipxcwtjv.VehicleType vehicle,
    int? seats,
    required String pickupLabel,
    required double pickupLat,
    required double pickupLng,
    required String dropLabel,
    required double dropLat,
    required double dropLng,
    required int departMinutes,
    int? flexMinutes,
    required List<int> days,
    DateTime? oneTimeDate,
    double? distanceKm,
    bool? active,
  }) : super._(
         id: id,
         riderId: riderId,
         role: role,
         type: type,
         vehicle: vehicle,
         seats: seats,
         pickupLabel: pickupLabel,
         pickupLat: pickupLat,
         pickupLng: pickupLng,
         dropLabel: dropLabel,
         dropLat: dropLat,
         dropLng: dropLng,
         departMinutes: departMinutes,
         flexMinutes: flexMinutes,
         days: days,
         oneTimeDate: oneTimeDate,
         distanceKm: distanceKm,
         active: active,
       );

  /// Returns a shallow copy of this [CommutePlan]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  CommutePlan copyWith({
    Object? id = _Undefined,
    int? riderId,
    _idkmmfoz.PlanRole? role,
    _i0thmm5k.PlanType? type,
    _ipxcwtjv.VehicleType? vehicle,
    int? seats,
    String? pickupLabel,
    double? pickupLat,
    double? pickupLng,
    String? dropLabel,
    double? dropLat,
    double? dropLng,
    int? departMinutes,
    int? flexMinutes,
    List<int>? days,
    DateTime? oneTimeDate = const _is.$UndefinedDateTime(),
    double? distanceKm,
    bool? active,
  }) {
    return CommutePlan(
      id: id is int? ? id : this.id,
      riderId: riderId ?? this.riderId,
      role: role ?? this.role,
      type: type ?? this.type,
      vehicle: vehicle ?? this.vehicle,
      seats: seats ?? this.seats,
      pickupLabel: pickupLabel ?? this.pickupLabel,
      pickupLat: pickupLat ?? this.pickupLat,
      pickupLng: pickupLng ?? this.pickupLng,
      dropLabel: dropLabel ?? this.dropLabel,
      dropLat: dropLat ?? this.dropLat,
      dropLng: dropLng ?? this.dropLng,
      departMinutes: departMinutes ?? this.departMinutes,
      flexMinutes: flexMinutes ?? this.flexMinutes,
      days: days ?? this.days.map((e0) => e0).toList(),
      oneTimeDate: oneTimeDate is _is.UndefinedSentinel
          ? this.oneTimeDate
          : oneTimeDate,
      distanceKm: distanceKm ?? this.distanceKm,
      active: active ?? this.active,
    );
  }
}

class CommutePlanUpdateTable extends _is.UpdateTable<CommutePlanTable> {
  CommutePlanUpdateTable(super.table);

  _is.ColumnValue<int, int> riderId(int value) => _is.ColumnValue(
    table.riderId,
    value,
  );

  _is.ColumnValue<_idkmmfoz.PlanRole, _idkmmfoz.PlanRole> role(
    _idkmmfoz.PlanRole value,
  ) => _is.ColumnValue(
    table.role,
    value,
  );

  _is.ColumnValue<_i0thmm5k.PlanType, _i0thmm5k.PlanType> type(
    _i0thmm5k.PlanType value,
  ) => _is.ColumnValue(
    table.type,
    value,
  );

  _is.ColumnValue<_ipxcwtjv.VehicleType, _ipxcwtjv.VehicleType> vehicle(
    _ipxcwtjv.VehicleType value,
  ) => _is.ColumnValue(
    table.vehicle,
    value,
  );

  _is.ColumnValue<int, int> seats(int value) => _is.ColumnValue(
    table.seats,
    value,
  );

  _is.ColumnValue<String, String> pickupLabel(String value) => _is.ColumnValue(
    table.pickupLabel,
    value,
  );

  _is.ColumnValue<double, double> pickupLat(double value) => _is.ColumnValue(
    table.pickupLat,
    value,
  );

  _is.ColumnValue<double, double> pickupLng(double value) => _is.ColumnValue(
    table.pickupLng,
    value,
  );

  _is.ColumnValue<String, String> dropLabel(String value) => _is.ColumnValue(
    table.dropLabel,
    value,
  );

  _is.ColumnValue<double, double> dropLat(double value) => _is.ColumnValue(
    table.dropLat,
    value,
  );

  _is.ColumnValue<double, double> dropLng(double value) => _is.ColumnValue(
    table.dropLng,
    value,
  );

  _is.ColumnValue<int, int> departMinutes(int value) => _is.ColumnValue(
    table.departMinutes,
    value,
  );

  _is.ColumnValue<int, int> flexMinutes(int value) => _is.ColumnValue(
    table.flexMinutes,
    value,
  );

  _is.ColumnValue<List<int>, List<int>> days(List<int> value) =>
      _is.ColumnValue(
        table.days,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> oneTimeDate(DateTime? value) =>
      _is.ColumnValue(
        table.oneTimeDate,
        value,
      );

  _is.ColumnValue<double, double> distanceKm(double value) => _is.ColumnValue(
    table.distanceKm,
    value,
  );

  _is.ColumnValue<bool, bool> active(bool value) => _is.ColumnValue(
    table.active,
    value,
  );
}

class CommutePlanTable extends _is.Table<int?> {
  CommutePlanTable({super.tableRelation}) : super(tableName: 'commute_plan') {
    updateTable = CommutePlanUpdateTable(this);
    riderId = _is.ColumnInt(
      'riderId',
      this,
    );
    role = _is.ColumnEnum(
      'role',
      this,
      _is.EnumSerialization.byName,
    );
    type = _is.ColumnEnum(
      'type',
      this,
      _is.EnumSerialization.byName,
    );
    vehicle = _is.ColumnEnum(
      'vehicle',
      this,
      _is.EnumSerialization.byName,
    );
    seats = _is.ColumnInt(
      'seats',
      this,
      hasDefault: true,
    );
    pickupLabel = _is.ColumnString(
      'pickupLabel',
      this,
    );
    pickupLat = _is.ColumnDouble(
      'pickupLat',
      this,
    );
    pickupLng = _is.ColumnDouble(
      'pickupLng',
      this,
    );
    dropLabel = _is.ColumnString(
      'dropLabel',
      this,
    );
    dropLat = _is.ColumnDouble(
      'dropLat',
      this,
    );
    dropLng = _is.ColumnDouble(
      'dropLng',
      this,
    );
    departMinutes = _is.ColumnInt(
      'departMinutes',
      this,
    );
    flexMinutes = _is.ColumnInt(
      'flexMinutes',
      this,
      hasDefault: true,
    );
    days = _is.ColumnSerializable<List<int>>(
      'days',
      this,
    );
    oneTimeDate = _is.ColumnDateTime(
      'oneTimeDate',
      this,
    );
    distanceKm = _is.ColumnDouble(
      'distanceKm',
      this,
      hasDefault: true,
    );
    active = _is.ColumnBool(
      'active',
      this,
      hasDefault: true,
    );
  }

  late final CommutePlanUpdateTable updateTable;

  late final _is.ColumnInt riderId;

  late final _is.ColumnEnum<_idkmmfoz.PlanRole> role;

  late final _is.ColumnEnum<_i0thmm5k.PlanType> type;

  late final _is.ColumnEnum<_ipxcwtjv.VehicleType> vehicle;

  late final _is.ColumnInt seats;

  late final _is.ColumnString pickupLabel;

  late final _is.ColumnDouble pickupLat;

  late final _is.ColumnDouble pickupLng;

  late final _is.ColumnString dropLabel;

  late final _is.ColumnDouble dropLat;

  late final _is.ColumnDouble dropLng;

  late final _is.ColumnInt departMinutes;

  late final _is.ColumnInt flexMinutes;

  late final _is.ColumnSerializable<List<int>> days;

  late final _is.ColumnDateTime oneTimeDate;

  late final _is.ColumnDouble distanceKm;

  late final _is.ColumnBool active;

  @override
  List<_is.Column> get columns => [
    id,
    riderId,
    role,
    type,
    vehicle,
    seats,
    pickupLabel,
    pickupLat,
    pickupLng,
    dropLabel,
    dropLat,
    dropLng,
    departMinutes,
    flexMinutes,
    days,
    oneTimeDate,
    distanceKm,
    active,
  ];
}

class CommutePlanInclude extends _is.IncludeObject {
  CommutePlanInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => CommutePlan.t;
}

class CommutePlanIncludeList extends _is.IncludeList {
  CommutePlanIncludeList._({
    _is.WhereExpressionBuilder<CommutePlanTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CommutePlan.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => CommutePlan.t;
}

class CommutePlanRepository {
  const CommutePlanRepository._();

  /// Returns a list of [CommutePlan]s matching the given query parameters.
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
  Future<List<CommutePlan>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CommutePlanTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CommutePlanTable>? orderBy,
    _is.OrderByListBuilder<CommutePlanTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<CommutePlan>(
      where: where?.call(CommutePlan.t),
      orderBy: orderBy?.call(CommutePlan.t),
      orderByList: orderByList?.call(CommutePlan.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [CommutePlan]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `CommutePlan.t`.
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
  _ida.Stream<List<CommutePlan>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CommutePlanTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CommutePlanTable>? orderBy,
    _is.OrderByListBuilder<CommutePlanTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<CommutePlan>(
      where: where?.call(CommutePlan.t),
      orderBy: orderBy?.call(CommutePlan.t),
      orderByList: orderByList?.call(CommutePlan.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [CommutePlan] matching the given query parameters.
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
  Future<CommutePlan?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CommutePlanTable>? where,
    int? offset,
    _is.OrderByBuilder<CommutePlanTable>? orderBy,
    _is.OrderByListBuilder<CommutePlanTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<CommutePlan>(
      where: where?.call(CommutePlan.t),
      orderBy: orderBy?.call(CommutePlan.t),
      orderByList: orderByList?.call(CommutePlan.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [CommutePlan] by its [id] or null if no such row exists.
  Future<CommutePlan?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<CommutePlan>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [CommutePlan]s in the list and returns the inserted rows.
  ///
  /// The returned [CommutePlan]s will have their `id` fields set.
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
  Future<List<CommutePlan>> insert(
    _is.DatabaseSession session,
    List<CommutePlan> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<CommutePlan>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [CommutePlan] and returns the inserted row.
  ///
  /// The returned [CommutePlan] will have its `id` field set.
  Future<CommutePlan> insertRow(
    _is.DatabaseSession session,
    CommutePlan row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<CommutePlan>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [CommutePlan]s in the list and returns the resulting rows.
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
  /// The returned [CommutePlan]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CommutePlan>> upsert(
    _is.DatabaseSession session,
    List<CommutePlan> rows, {
    required _is.ColumnSelections<CommutePlanTable> conflictColumns,
    _is.ColumnSelections<CommutePlanTable>? updateColumns,
    _is.WhereExpressionBuilder<CommutePlanTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<CommutePlan>(
      rows,
      conflictColumns: conflictColumns(CommutePlan.t),
      updateColumns: updateColumns?.call(CommutePlan.t),
      updateWhere: updateWhere?.call(CommutePlan.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [CommutePlan] and returns the resulting row.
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
  /// The returned [CommutePlan] will have its `id` field set.
  Future<CommutePlan?> upsertRow(
    _is.DatabaseSession session,
    CommutePlan row, {
    required _is.ColumnSelections<CommutePlanTable> conflictColumns,
    _is.ColumnSelections<CommutePlanTable>? updateColumns,
    _is.WhereExpressionBuilder<CommutePlanTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<CommutePlan>(
      row,
      conflictColumns: conflictColumns(CommutePlan.t),
      updateColumns: updateColumns?.call(CommutePlan.t),
      updateWhere: updateWhere?.call(CommutePlan.t),
      transaction: transaction,
    );
  }

  /// Updates all [CommutePlan]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CommutePlan>> update(
    _is.DatabaseSession session,
    List<CommutePlan> rows, {
    _is.ColumnSelections<CommutePlanTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<CommutePlan>(
      rows,
      columns: columns?.call(CommutePlan.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [CommutePlan]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CommutePlan> updateRow(
    _is.DatabaseSession session,
    CommutePlan row, {
    _is.ColumnSelections<CommutePlanTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<CommutePlan>(
      row,
      columns: columns?.call(CommutePlan.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CommutePlan] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CommutePlan?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<CommutePlanUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<CommutePlan>(
      id,
      columnValues: columnValues(CommutePlan.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CommutePlan]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CommutePlan>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<CommutePlanUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<CommutePlanTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CommutePlanTable>? orderBy,
    _is.OrderByListBuilder<CommutePlanTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<CommutePlan>(
      columnValues: columnValues(CommutePlan.t.updateTable),
      where: where(CommutePlan.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CommutePlan.t),
      orderByList: orderByList?.call(CommutePlan.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [CommutePlan]s in the list and returns the deleted rows.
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
  Future<List<CommutePlan>> delete(
    _is.DatabaseSession session,
    List<CommutePlan> rows, {
    _is.OrderByBuilder<CommutePlanTable>? orderBy,
    _is.OrderByListBuilder<CommutePlanTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<CommutePlan>(
      rows,
      orderBy: orderBy?.call(CommutePlan.t),
      orderByList: orderByList?.call(CommutePlan.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [CommutePlan].
  Future<CommutePlan> deleteRow(
    _is.DatabaseSession session,
    CommutePlan row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CommutePlan>(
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
  Future<List<CommutePlan>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CommutePlanTable> where,
    _is.OrderByBuilder<CommutePlanTable>? orderBy,
    _is.OrderByListBuilder<CommutePlanTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<CommutePlan>(
      where: where(CommutePlan.t),
      orderBy: orderBy?.call(CommutePlan.t),
      orderByList: orderByList?.call(CommutePlan.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CommutePlanTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<CommutePlan>(
      where: where?.call(CommutePlan.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [CommutePlan] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CommutePlanTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CommutePlan>(
      where: where(CommutePlan.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
