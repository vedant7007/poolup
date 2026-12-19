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

/// Driver verification and vehicle details shown on the driver card.
abstract class DriverProfile
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  DriverProfile._({
    this.id,
    required this.riderId,
    this.vehicleMake,
    this.vehicleModel,
    this.vehicleColour,
    this.plateNumber,
    bool? licenceVerified,
    bool? phoneVerified,
    double? ratingSum,
    int? ratingCount,
    int? safetyScore,
    double? maxSpeedKmh,
    int? overspeedEvents,
    this.drivingNowUntil,
  }) : licenceVerified = licenceVerified ?? false,
       phoneVerified = phoneVerified ?? true,
       ratingSum = ratingSum ?? 0.0,
       ratingCount = ratingCount ?? 0,
       safetyScore = safetyScore ?? 90,
       maxSpeedKmh = maxSpeedKmh ?? 0.0,
       overspeedEvents = overspeedEvents ?? 0;

  factory DriverProfile({
    int? id,
    required int riderId,
    String? vehicleMake,
    String? vehicleModel,
    String? vehicleColour,
    String? plateNumber,
    bool? licenceVerified,
    bool? phoneVerified,
    double? ratingSum,
    int? ratingCount,
    int? safetyScore,
    double? maxSpeedKmh,
    int? overspeedEvents,
    DateTime? drivingNowUntil,
  }) = _DriverProfileImpl;

  factory DriverProfile.fromJson(Map<String, dynamic> jsonSerialization) {
    return DriverProfile(
      id: jsonSerialization['id'] as int?,
      riderId: jsonSerialization['riderId'] as int,
      vehicleMake: jsonSerialization['vehicleMake'] as String?,
      vehicleModel: jsonSerialization['vehicleModel'] as String?,
      vehicleColour: jsonSerialization['vehicleColour'] as String?,
      plateNumber: jsonSerialization['plateNumber'] as String?,
      licenceVerified: jsonSerialization['licenceVerified'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(
              jsonSerialization['licenceVerified'],
            ),
      phoneVerified: jsonSerialization['phoneVerified'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['phoneVerified']),
      ratingSum: (jsonSerialization['ratingSum'] as num?)?.toDouble(),
      ratingCount: jsonSerialization['ratingCount'] as int?,
      safetyScore: jsonSerialization['safetyScore'] as int?,
      maxSpeedKmh: (jsonSerialization['maxSpeedKmh'] as num?)?.toDouble(),
      overspeedEvents: jsonSerialization['overspeedEvents'] as int?,
      drivingNowUntil: jsonSerialization['drivingNowUntil'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['drivingNowUntil'],
            ),
    );
  }

  static final t = DriverProfileTable();

  static const db = DriverProfileRepository._();

  @override
  int? id;

  int riderId;

  String? vehicleMake;

  String? vehicleModel;

  String? vehicleColour;

  String? plateNumber;

  bool licenceVerified;

  bool phoneVerified;

  double ratingSum;

  int ratingCount;

  int safetyScore;

  double maxSpeedKmh;

  int overspeedEvents;

  DateTime? drivingNowUntil;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [DriverProfile]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  DriverProfile copyWith({
    int? id,
    int? riderId,
    String? vehicleMake,
    String? vehicleModel,
    String? vehicleColour,
    String? plateNumber,
    bool? licenceVerified,
    bool? phoneVerified,
    double? ratingSum,
    int? ratingCount,
    int? safetyScore,
    double? maxSpeedKmh,
    int? overspeedEvents,
    DateTime? drivingNowUntil = const _is.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DriverProfile',
      if (id != null) 'id': id,
      'riderId': riderId,
      if (vehicleMake != null) 'vehicleMake': vehicleMake,
      if (vehicleModel != null) 'vehicleModel': vehicleModel,
      if (vehicleColour != null) 'vehicleColour': vehicleColour,
      if (plateNumber != null) 'plateNumber': plateNumber,
      'licenceVerified': licenceVerified,
      'phoneVerified': phoneVerified,
      'ratingSum': ratingSum,
      'ratingCount': ratingCount,
      'safetyScore': safetyScore,
      'maxSpeedKmh': maxSpeedKmh,
      'overspeedEvents': overspeedEvents,
      if (drivingNowUntil != null) 'drivingNowUntil': drivingNowUntil?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DriverProfile',
      if (id != null) 'id': id,
      'riderId': riderId,
      if (vehicleMake != null) 'vehicleMake': vehicleMake,
      if (vehicleModel != null) 'vehicleModel': vehicleModel,
      if (vehicleColour != null) 'vehicleColour': vehicleColour,
      if (plateNumber != null) 'plateNumber': plateNumber,
      'licenceVerified': licenceVerified,
      'phoneVerified': phoneVerified,
      'ratingSum': ratingSum,
      'ratingCount': ratingCount,
      'safetyScore': safetyScore,
      'maxSpeedKmh': maxSpeedKmh,
      'overspeedEvents': overspeedEvents,
      if (drivingNowUntil != null) 'drivingNowUntil': drivingNowUntil?.toJson(),
    };
  }

  static DriverProfileInclude include() {
    return DriverProfileInclude._();
  }

  static DriverProfileIncludeList includeList({
    _is.WhereExpressionBuilder<DriverProfileTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DriverProfileTable>? orderBy,
    _is.OrderByListBuilder<DriverProfileTable>? orderByList,
    DriverProfileInclude? include,
  }) {
    return DriverProfileIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DriverProfile.t),
      orderByList: orderByList?.call(DriverProfile.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DriverProfileImpl extends DriverProfile {
  _DriverProfileImpl({
    int? id,
    required int riderId,
    String? vehicleMake,
    String? vehicleModel,
    String? vehicleColour,
    String? plateNumber,
    bool? licenceVerified,
    bool? phoneVerified,
    double? ratingSum,
    int? ratingCount,
    int? safetyScore,
    double? maxSpeedKmh,
    int? overspeedEvents,
    DateTime? drivingNowUntil,
  }) : super._(
         id: id,
         riderId: riderId,
         vehicleMake: vehicleMake,
         vehicleModel: vehicleModel,
         vehicleColour: vehicleColour,
         plateNumber: plateNumber,
         licenceVerified: licenceVerified,
         phoneVerified: phoneVerified,
         ratingSum: ratingSum,
         ratingCount: ratingCount,
         safetyScore: safetyScore,
         maxSpeedKmh: maxSpeedKmh,
         overspeedEvents: overspeedEvents,
         drivingNowUntil: drivingNowUntil,
       );

  /// Returns a shallow copy of this [DriverProfile]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  DriverProfile copyWith({
    Object? id = _Undefined,
    int? riderId,
    Object? vehicleMake = _Undefined,
    Object? vehicleModel = _Undefined,
    Object? vehicleColour = _Undefined,
    Object? plateNumber = _Undefined,
    bool? licenceVerified,
    bool? phoneVerified,
    double? ratingSum,
    int? ratingCount,
    int? safetyScore,
    double? maxSpeedKmh,
    int? overspeedEvents,
    DateTime? drivingNowUntil = const _is.$UndefinedDateTime(),
  }) {
    return DriverProfile(
      id: id is int? ? id : this.id,
      riderId: riderId ?? this.riderId,
      vehicleMake: vehicleMake is String? ? vehicleMake : this.vehicleMake,
      vehicleModel: vehicleModel is String? ? vehicleModel : this.vehicleModel,
      vehicleColour: vehicleColour is String?
          ? vehicleColour
          : this.vehicleColour,
      plateNumber: plateNumber is String? ? plateNumber : this.plateNumber,
      licenceVerified: licenceVerified ?? this.licenceVerified,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      ratingSum: ratingSum ?? this.ratingSum,
      ratingCount: ratingCount ?? this.ratingCount,
      safetyScore: safetyScore ?? this.safetyScore,
      maxSpeedKmh: maxSpeedKmh ?? this.maxSpeedKmh,
      overspeedEvents: overspeedEvents ?? this.overspeedEvents,
      drivingNowUntil: drivingNowUntil is _is.UndefinedSentinel
          ? this.drivingNowUntil
          : drivingNowUntil,
    );
  }
}

class DriverProfileUpdateTable extends _is.UpdateTable<DriverProfileTable> {
  DriverProfileUpdateTable(super.table);

  _is.ColumnValue<int, int> riderId(int value) => _is.ColumnValue(
    table.riderId,
    value,
  );

  _is.ColumnValue<String, String> vehicleMake(String? value) => _is.ColumnValue(
    table.vehicleMake,
    value,
  );

  _is.ColumnValue<String, String> vehicleModel(String? value) =>
      _is.ColumnValue(
        table.vehicleModel,
        value,
      );

  _is.ColumnValue<String, String> vehicleColour(String? value) =>
      _is.ColumnValue(
        table.vehicleColour,
        value,
      );

  _is.ColumnValue<String, String> plateNumber(String? value) => _is.ColumnValue(
    table.plateNumber,
    value,
  );

  _is.ColumnValue<bool, bool> licenceVerified(bool value) => _is.ColumnValue(
    table.licenceVerified,
    value,
  );

  _is.ColumnValue<bool, bool> phoneVerified(bool value) => _is.ColumnValue(
    table.phoneVerified,
    value,
  );

  _is.ColumnValue<double, double> ratingSum(double value) => _is.ColumnValue(
    table.ratingSum,
    value,
  );

  _is.ColumnValue<int, int> ratingCount(int value) => _is.ColumnValue(
    table.ratingCount,
    value,
  );

  _is.ColumnValue<int, int> safetyScore(int value) => _is.ColumnValue(
    table.safetyScore,
    value,
  );

  _is.ColumnValue<double, double> maxSpeedKmh(double value) => _is.ColumnValue(
    table.maxSpeedKmh,
    value,
  );

  _is.ColumnValue<int, int> overspeedEvents(int value) => _is.ColumnValue(
    table.overspeedEvents,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> drivingNowUntil(DateTime? value) =>
      _is.ColumnValue(
        table.drivingNowUntil,
        value,
      );
}

class DriverProfileTable extends _is.Table<int?> {
  DriverProfileTable({super.tableRelation})
    : super(tableName: 'driver_profile') {
    updateTable = DriverProfileUpdateTable(this);
    riderId = _is.ColumnInt(
      'riderId',
      this,
    );
    vehicleMake = _is.ColumnString(
      'vehicleMake',
      this,
    );
    vehicleModel = _is.ColumnString(
      'vehicleModel',
      this,
    );
    vehicleColour = _is.ColumnString(
      'vehicleColour',
      this,
    );
    plateNumber = _is.ColumnString(
      'plateNumber',
      this,
    );
    licenceVerified = _is.ColumnBool(
      'licenceVerified',
      this,
      hasDefault: true,
    );
    phoneVerified = _is.ColumnBool(
      'phoneVerified',
      this,
      hasDefault: true,
    );
    ratingSum = _is.ColumnDouble(
      'ratingSum',
      this,
      hasDefault: true,
    );
    ratingCount = _is.ColumnInt(
      'ratingCount',
      this,
      hasDefault: true,
    );
    safetyScore = _is.ColumnInt(
      'safetyScore',
      this,
      hasDefault: true,
    );
    maxSpeedKmh = _is.ColumnDouble(
      'maxSpeedKmh',
      this,
      hasDefault: true,
    );
    overspeedEvents = _is.ColumnInt(
      'overspeedEvents',
      this,
      hasDefault: true,
    );
    drivingNowUntil = _is.ColumnDateTime(
      'drivingNowUntil',
      this,
    );
  }

  late final DriverProfileUpdateTable updateTable;

  late final _is.ColumnInt riderId;

  late final _is.ColumnString vehicleMake;

  late final _is.ColumnString vehicleModel;

  late final _is.ColumnString vehicleColour;

  late final _is.ColumnString plateNumber;

  late final _is.ColumnBool licenceVerified;

  late final _is.ColumnBool phoneVerified;

  late final _is.ColumnDouble ratingSum;

  late final _is.ColumnInt ratingCount;

  late final _is.ColumnInt safetyScore;

  late final _is.ColumnDouble maxSpeedKmh;

  late final _is.ColumnInt overspeedEvents;

  late final _is.ColumnDateTime drivingNowUntil;

  @override
  List<_is.Column> get columns => [
    id,
    riderId,
    vehicleMake,
    vehicleModel,
    vehicleColour,
    plateNumber,
    licenceVerified,
    phoneVerified,
    ratingSum,
    ratingCount,
    safetyScore,
    maxSpeedKmh,
    overspeedEvents,
    drivingNowUntil,
  ];
}

class DriverProfileInclude extends _is.IncludeObject {
  DriverProfileInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => DriverProfile.t;
}

class DriverProfileIncludeList extends _is.IncludeList {
  DriverProfileIncludeList._({
    _is.WhereExpressionBuilder<DriverProfileTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(DriverProfile.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => DriverProfile.t;
}

class DriverProfileRepository {
  const DriverProfileRepository._();

  /// Returns a list of [DriverProfile]s matching the given query parameters.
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
  Future<List<DriverProfile>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DriverProfileTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DriverProfileTable>? orderBy,
    _is.OrderByListBuilder<DriverProfileTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<DriverProfile>(
      where: where?.call(DriverProfile.t),
      orderBy: orderBy?.call(DriverProfile.t),
      orderByList: orderByList?.call(DriverProfile.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [DriverProfile]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `DriverProfile.t`.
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
  _ida.Stream<List<DriverProfile>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DriverProfileTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DriverProfileTable>? orderBy,
    _is.OrderByListBuilder<DriverProfileTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<DriverProfile>(
      where: where?.call(DriverProfile.t),
      orderBy: orderBy?.call(DriverProfile.t),
      orderByList: orderByList?.call(DriverProfile.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [DriverProfile] matching the given query parameters.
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
  Future<DriverProfile?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DriverProfileTable>? where,
    int? offset,
    _is.OrderByBuilder<DriverProfileTable>? orderBy,
    _is.OrderByListBuilder<DriverProfileTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<DriverProfile>(
      where: where?.call(DriverProfile.t),
      orderBy: orderBy?.call(DriverProfile.t),
      orderByList: orderByList?.call(DriverProfile.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [DriverProfile] by its [id] or null if no such row exists.
  Future<DriverProfile?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<DriverProfile>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [DriverProfile]s in the list and returns the inserted rows.
  ///
  /// The returned [DriverProfile]s will have their `id` fields set.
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
  Future<List<DriverProfile>> insert(
    _is.DatabaseSession session,
    List<DriverProfile> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<DriverProfile>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [DriverProfile] and returns the inserted row.
  ///
  /// The returned [DriverProfile] will have its `id` field set.
  Future<DriverProfile> insertRow(
    _is.DatabaseSession session,
    DriverProfile row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<DriverProfile>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [DriverProfile]s in the list and returns the resulting rows.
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
  /// The returned [DriverProfile]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DriverProfile>> upsert(
    _is.DatabaseSession session,
    List<DriverProfile> rows, {
    required _is.ColumnSelections<DriverProfileTable> conflictColumns,
    _is.ColumnSelections<DriverProfileTable>? updateColumns,
    _is.WhereExpressionBuilder<DriverProfileTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<DriverProfile>(
      rows,
      conflictColumns: conflictColumns(DriverProfile.t),
      updateColumns: updateColumns?.call(DriverProfile.t),
      updateWhere: updateWhere?.call(DriverProfile.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [DriverProfile] and returns the resulting row.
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
  /// The returned [DriverProfile] will have its `id` field set.
  Future<DriverProfile?> upsertRow(
    _is.DatabaseSession session,
    DriverProfile row, {
    required _is.ColumnSelections<DriverProfileTable> conflictColumns,
    _is.ColumnSelections<DriverProfileTable>? updateColumns,
    _is.WhereExpressionBuilder<DriverProfileTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<DriverProfile>(
      row,
      conflictColumns: conflictColumns(DriverProfile.t),
      updateColumns: updateColumns?.call(DriverProfile.t),
      updateWhere: updateWhere?.call(DriverProfile.t),
      transaction: transaction,
    );
  }

  /// Updates all [DriverProfile]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DriverProfile>> update(
    _is.DatabaseSession session,
    List<DriverProfile> rows, {
    _is.ColumnSelections<DriverProfileTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<DriverProfile>(
      rows,
      columns: columns?.call(DriverProfile.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [DriverProfile]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<DriverProfile> updateRow(
    _is.DatabaseSession session,
    DriverProfile row, {
    _is.ColumnSelections<DriverProfileTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<DriverProfile>(
      row,
      columns: columns?.call(DriverProfile.t),
      transaction: transaction,
    );
  }

  /// Updates a single [DriverProfile] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<DriverProfile?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<DriverProfileUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<DriverProfile>(
      id,
      columnValues: columnValues(DriverProfile.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [DriverProfile]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DriverProfile>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<DriverProfileUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<DriverProfileTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DriverProfileTable>? orderBy,
    _is.OrderByListBuilder<DriverProfileTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<DriverProfile>(
      columnValues: columnValues(DriverProfile.t.updateTable),
      where: where(DriverProfile.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DriverProfile.t),
      orderByList: orderByList?.call(DriverProfile.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [DriverProfile]s in the list and returns the deleted rows.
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
  Future<List<DriverProfile>> delete(
    _is.DatabaseSession session,
    List<DriverProfile> rows, {
    _is.OrderByBuilder<DriverProfileTable>? orderBy,
    _is.OrderByListBuilder<DriverProfileTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<DriverProfile>(
      rows,
      orderBy: orderBy?.call(DriverProfile.t),
      orderByList: orderByList?.call(DriverProfile.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [DriverProfile].
  Future<DriverProfile> deleteRow(
    _is.DatabaseSession session,
    DriverProfile row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<DriverProfile>(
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
  Future<List<DriverProfile>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<DriverProfileTable> where,
    _is.OrderByBuilder<DriverProfileTable>? orderBy,
    _is.OrderByListBuilder<DriverProfileTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<DriverProfile>(
      where: where(DriverProfile.t),
      orderBy: orderBy?.call(DriverProfile.t),
      orderByList: orderByList?.call(DriverProfile.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DriverProfileTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<DriverProfile>(
      where: where?.call(DriverProfile.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [DriverProfile] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<DriverProfileTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<DriverProfile>(
      where: where(DriverProfile.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
