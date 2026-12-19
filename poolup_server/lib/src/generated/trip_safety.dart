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

/// Live safety state of one trip (crew ride or live pool): last position,
/// speed monitoring and SOS flag. tripKey is "ride:<id>" or "live:<id>".
abstract class TripSafety
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  TripSafety._({
    this.id,
    required this.tripKey,
    required this.driverId,
    this.lastLat,
    this.lastLng,
    double? lastSpeedKmh,
    this.lastAt,
    double? maxSpeedKmh,
    this.overspeedSince,
    bool? overspeedActive,
    int? overspeedEvents,
    bool? flagged,
    int? sosCount,
    bool? ended,
  }) : lastSpeedKmh = lastSpeedKmh ?? 0.0,
       maxSpeedKmh = maxSpeedKmh ?? 0.0,
       overspeedActive = overspeedActive ?? false,
       overspeedEvents = overspeedEvents ?? 0,
       flagged = flagged ?? false,
       sosCount = sosCount ?? 0,
       ended = ended ?? false;

  factory TripSafety({
    int? id,
    required String tripKey,
    required int driverId,
    double? lastLat,
    double? lastLng,
    double? lastSpeedKmh,
    DateTime? lastAt,
    double? maxSpeedKmh,
    DateTime? overspeedSince,
    bool? overspeedActive,
    int? overspeedEvents,
    bool? flagged,
    int? sosCount,
    bool? ended,
  }) = _TripSafetyImpl;

  factory TripSafety.fromJson(Map<String, dynamic> jsonSerialization) {
    return TripSafety(
      id: jsonSerialization['id'] as int?,
      tripKey: jsonSerialization['tripKey'] as String,
      driverId: jsonSerialization['driverId'] as int,
      lastLat: (jsonSerialization['lastLat'] as num?)?.toDouble(),
      lastLng: (jsonSerialization['lastLng'] as num?)?.toDouble(),
      lastSpeedKmh: (jsonSerialization['lastSpeedKmh'] as num?)?.toDouble(),
      lastAt: jsonSerialization['lastAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['lastAt']),
      maxSpeedKmh: (jsonSerialization['maxSpeedKmh'] as num?)?.toDouble(),
      overspeedSince: jsonSerialization['overspeedSince'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['overspeedSince'],
            ),
      overspeedActive: jsonSerialization['overspeedActive'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(
              jsonSerialization['overspeedActive'],
            ),
      overspeedEvents: jsonSerialization['overspeedEvents'] as int?,
      flagged: jsonSerialization['flagged'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['flagged']),
      sosCount: jsonSerialization['sosCount'] as int?,
      ended: jsonSerialization['ended'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['ended']),
    );
  }

  static final t = TripSafetyTable();

  static const db = TripSafetyRepository._();

  @override
  int? id;

  String tripKey;

  int driverId;

  double? lastLat;

  double? lastLng;

  double lastSpeedKmh;

  DateTime? lastAt;

  double maxSpeedKmh;

  DateTime? overspeedSince;

  bool overspeedActive;

  int overspeedEvents;

  bool flagged;

  int sosCount;

  bool ended;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [TripSafety]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  TripSafety copyWith({
    int? id,
    String? tripKey,
    int? driverId,
    double? lastLat,
    double? lastLng,
    double? lastSpeedKmh,
    DateTime? lastAt = const _is.$UndefinedDateTime(),
    double? maxSpeedKmh,
    DateTime? overspeedSince = const _is.$UndefinedDateTime(),
    bool? overspeedActive,
    int? overspeedEvents,
    bool? flagged,
    int? sosCount,
    bool? ended,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TripSafety',
      if (id != null) 'id': id,
      'tripKey': tripKey,
      'driverId': driverId,
      if (lastLat != null) 'lastLat': lastLat,
      if (lastLng != null) 'lastLng': lastLng,
      'lastSpeedKmh': lastSpeedKmh,
      if (lastAt != null) 'lastAt': lastAt?.toJson(),
      'maxSpeedKmh': maxSpeedKmh,
      if (overspeedSince != null) 'overspeedSince': overspeedSince?.toJson(),
      'overspeedActive': overspeedActive,
      'overspeedEvents': overspeedEvents,
      'flagged': flagged,
      'sosCount': sosCount,
      'ended': ended,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TripSafety',
      if (id != null) 'id': id,
      'tripKey': tripKey,
      'driverId': driverId,
      if (lastLat != null) 'lastLat': lastLat,
      if (lastLng != null) 'lastLng': lastLng,
      'lastSpeedKmh': lastSpeedKmh,
      if (lastAt != null) 'lastAt': lastAt?.toJson(),
      'maxSpeedKmh': maxSpeedKmh,
      if (overspeedSince != null) 'overspeedSince': overspeedSince?.toJson(),
      'overspeedActive': overspeedActive,
      'overspeedEvents': overspeedEvents,
      'flagged': flagged,
      'sosCount': sosCount,
      'ended': ended,
    };
  }

  static TripSafetyInclude include() {
    return TripSafetyInclude._();
  }

  static TripSafetyIncludeList includeList({
    _is.WhereExpressionBuilder<TripSafetyTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TripSafetyTable>? orderBy,
    _is.OrderByListBuilder<TripSafetyTable>? orderByList,
    TripSafetyInclude? include,
  }) {
    return TripSafetyIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(TripSafety.t),
      orderByList: orderByList?.call(TripSafety.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TripSafetyImpl extends TripSafety {
  _TripSafetyImpl({
    int? id,
    required String tripKey,
    required int driverId,
    double? lastLat,
    double? lastLng,
    double? lastSpeedKmh,
    DateTime? lastAt,
    double? maxSpeedKmh,
    DateTime? overspeedSince,
    bool? overspeedActive,
    int? overspeedEvents,
    bool? flagged,
    int? sosCount,
    bool? ended,
  }) : super._(
         id: id,
         tripKey: tripKey,
         driverId: driverId,
         lastLat: lastLat,
         lastLng: lastLng,
         lastSpeedKmh: lastSpeedKmh,
         lastAt: lastAt,
         maxSpeedKmh: maxSpeedKmh,
         overspeedSince: overspeedSince,
         overspeedActive: overspeedActive,
         overspeedEvents: overspeedEvents,
         flagged: flagged,
         sosCount: sosCount,
         ended: ended,
       );

  /// Returns a shallow copy of this [TripSafety]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  TripSafety copyWith({
    Object? id = _Undefined,
    String? tripKey,
    int? driverId,
    Object? lastLat = _Undefined,
    Object? lastLng = _Undefined,
    double? lastSpeedKmh,
    DateTime? lastAt = const _is.$UndefinedDateTime(),
    double? maxSpeedKmh,
    DateTime? overspeedSince = const _is.$UndefinedDateTime(),
    bool? overspeedActive,
    int? overspeedEvents,
    bool? flagged,
    int? sosCount,
    bool? ended,
  }) {
    return TripSafety(
      id: id is int? ? id : this.id,
      tripKey: tripKey ?? this.tripKey,
      driverId: driverId ?? this.driverId,
      lastLat: lastLat is double? ? lastLat : this.lastLat,
      lastLng: lastLng is double? ? lastLng : this.lastLng,
      lastSpeedKmh: lastSpeedKmh ?? this.lastSpeedKmh,
      lastAt: lastAt is _is.UndefinedSentinel ? this.lastAt : lastAt,
      maxSpeedKmh: maxSpeedKmh ?? this.maxSpeedKmh,
      overspeedSince: overspeedSince is _is.UndefinedSentinel
          ? this.overspeedSince
          : overspeedSince,
      overspeedActive: overspeedActive ?? this.overspeedActive,
      overspeedEvents: overspeedEvents ?? this.overspeedEvents,
      flagged: flagged ?? this.flagged,
      sosCount: sosCount ?? this.sosCount,
      ended: ended ?? this.ended,
    );
  }
}

class TripSafetyUpdateTable extends _is.UpdateTable<TripSafetyTable> {
  TripSafetyUpdateTable(super.table);

  _is.ColumnValue<String, String> tripKey(String value) => _is.ColumnValue(
    table.tripKey,
    value,
  );

  _is.ColumnValue<int, int> driverId(int value) => _is.ColumnValue(
    table.driverId,
    value,
  );

  _is.ColumnValue<double, double> lastLat(double? value) => _is.ColumnValue(
    table.lastLat,
    value,
  );

  _is.ColumnValue<double, double> lastLng(double? value) => _is.ColumnValue(
    table.lastLng,
    value,
  );

  _is.ColumnValue<double, double> lastSpeedKmh(double value) => _is.ColumnValue(
    table.lastSpeedKmh,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> lastAt(DateTime? value) =>
      _is.ColumnValue(
        table.lastAt,
        value,
      );

  _is.ColumnValue<double, double> maxSpeedKmh(double value) => _is.ColumnValue(
    table.maxSpeedKmh,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> overspeedSince(DateTime? value) =>
      _is.ColumnValue(
        table.overspeedSince,
        value,
      );

  _is.ColumnValue<bool, bool> overspeedActive(bool value) => _is.ColumnValue(
    table.overspeedActive,
    value,
  );

  _is.ColumnValue<int, int> overspeedEvents(int value) => _is.ColumnValue(
    table.overspeedEvents,
    value,
  );

  _is.ColumnValue<bool, bool> flagged(bool value) => _is.ColumnValue(
    table.flagged,
    value,
  );

  _is.ColumnValue<int, int> sosCount(int value) => _is.ColumnValue(
    table.sosCount,
    value,
  );

  _is.ColumnValue<bool, bool> ended(bool value) => _is.ColumnValue(
    table.ended,
    value,
  );
}

class TripSafetyTable extends _is.Table<int?> {
  TripSafetyTable({super.tableRelation}) : super(tableName: 'trip_safety') {
    updateTable = TripSafetyUpdateTable(this);
    tripKey = _is.ColumnString(
      'tripKey',
      this,
    );
    driverId = _is.ColumnInt(
      'driverId',
      this,
    );
    lastLat = _is.ColumnDouble(
      'lastLat',
      this,
    );
    lastLng = _is.ColumnDouble(
      'lastLng',
      this,
    );
    lastSpeedKmh = _is.ColumnDouble(
      'lastSpeedKmh',
      this,
      hasDefault: true,
    );
    lastAt = _is.ColumnDateTime(
      'lastAt',
      this,
    );
    maxSpeedKmh = _is.ColumnDouble(
      'maxSpeedKmh',
      this,
      hasDefault: true,
    );
    overspeedSince = _is.ColumnDateTime(
      'overspeedSince',
      this,
    );
    overspeedActive = _is.ColumnBool(
      'overspeedActive',
      this,
      hasDefault: true,
    );
    overspeedEvents = _is.ColumnInt(
      'overspeedEvents',
      this,
      hasDefault: true,
    );
    flagged = _is.ColumnBool(
      'flagged',
      this,
      hasDefault: true,
    );
    sosCount = _is.ColumnInt(
      'sosCount',
      this,
      hasDefault: true,
    );
    ended = _is.ColumnBool(
      'ended',
      this,
      hasDefault: true,
    );
  }

  late final TripSafetyUpdateTable updateTable;

  late final _is.ColumnString tripKey;

  late final _is.ColumnInt driverId;

  late final _is.ColumnDouble lastLat;

  late final _is.ColumnDouble lastLng;

  late final _is.ColumnDouble lastSpeedKmh;

  late final _is.ColumnDateTime lastAt;

  late final _is.ColumnDouble maxSpeedKmh;

  late final _is.ColumnDateTime overspeedSince;

  late final _is.ColumnBool overspeedActive;

  late final _is.ColumnInt overspeedEvents;

  late final _is.ColumnBool flagged;

  late final _is.ColumnInt sosCount;

  late final _is.ColumnBool ended;

  @override
  List<_is.Column> get columns => [
    id,
    tripKey,
    driverId,
    lastLat,
    lastLng,
    lastSpeedKmh,
    lastAt,
    maxSpeedKmh,
    overspeedSince,
    overspeedActive,
    overspeedEvents,
    flagged,
    sosCount,
    ended,
  ];
}

class TripSafetyInclude extends _is.IncludeObject {
  TripSafetyInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => TripSafety.t;
}

class TripSafetyIncludeList extends _is.IncludeList {
  TripSafetyIncludeList._({
    _is.WhereExpressionBuilder<TripSafetyTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(TripSafety.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => TripSafety.t;
}

class TripSafetyRepository {
  const TripSafetyRepository._();

  /// Returns a list of [TripSafety]s matching the given query parameters.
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
  Future<List<TripSafety>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TripSafetyTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TripSafetyTable>? orderBy,
    _is.OrderByListBuilder<TripSafetyTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<TripSafety>(
      where: where?.call(TripSafety.t),
      orderBy: orderBy?.call(TripSafety.t),
      orderByList: orderByList?.call(TripSafety.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [TripSafety]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `TripSafety.t`.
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
  _ida.Stream<List<TripSafety>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TripSafetyTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TripSafetyTable>? orderBy,
    _is.OrderByListBuilder<TripSafetyTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<TripSafety>(
      where: where?.call(TripSafety.t),
      orderBy: orderBy?.call(TripSafety.t),
      orderByList: orderByList?.call(TripSafety.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [TripSafety] matching the given query parameters.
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
  Future<TripSafety?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TripSafetyTable>? where,
    int? offset,
    _is.OrderByBuilder<TripSafetyTable>? orderBy,
    _is.OrderByListBuilder<TripSafetyTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<TripSafety>(
      where: where?.call(TripSafety.t),
      orderBy: orderBy?.call(TripSafety.t),
      orderByList: orderByList?.call(TripSafety.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [TripSafety] by its [id] or null if no such row exists.
  Future<TripSafety?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<TripSafety>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [TripSafety]s in the list and returns the inserted rows.
  ///
  /// The returned [TripSafety]s will have their `id` fields set.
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
  Future<List<TripSafety>> insert(
    _is.DatabaseSession session,
    List<TripSafety> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<TripSafety>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [TripSafety] and returns the inserted row.
  ///
  /// The returned [TripSafety] will have its `id` field set.
  Future<TripSafety> insertRow(
    _is.DatabaseSession session,
    TripSafety row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<TripSafety>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [TripSafety]s in the list and returns the resulting rows.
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
  /// The returned [TripSafety]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TripSafety>> upsert(
    _is.DatabaseSession session,
    List<TripSafety> rows, {
    required _is.ColumnSelections<TripSafetyTable> conflictColumns,
    _is.ColumnSelections<TripSafetyTable>? updateColumns,
    _is.WhereExpressionBuilder<TripSafetyTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<TripSafety>(
      rows,
      conflictColumns: conflictColumns(TripSafety.t),
      updateColumns: updateColumns?.call(TripSafety.t),
      updateWhere: updateWhere?.call(TripSafety.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [TripSafety] and returns the resulting row.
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
  /// The returned [TripSafety] will have its `id` field set.
  Future<TripSafety?> upsertRow(
    _is.DatabaseSession session,
    TripSafety row, {
    required _is.ColumnSelections<TripSafetyTable> conflictColumns,
    _is.ColumnSelections<TripSafetyTable>? updateColumns,
    _is.WhereExpressionBuilder<TripSafetyTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<TripSafety>(
      row,
      conflictColumns: conflictColumns(TripSafety.t),
      updateColumns: updateColumns?.call(TripSafety.t),
      updateWhere: updateWhere?.call(TripSafety.t),
      transaction: transaction,
    );
  }

  /// Updates all [TripSafety]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TripSafety>> update(
    _is.DatabaseSession session,
    List<TripSafety> rows, {
    _is.ColumnSelections<TripSafetyTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<TripSafety>(
      rows,
      columns: columns?.call(TripSafety.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [TripSafety]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<TripSafety> updateRow(
    _is.DatabaseSession session,
    TripSafety row, {
    _is.ColumnSelections<TripSafetyTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<TripSafety>(
      row,
      columns: columns?.call(TripSafety.t),
      transaction: transaction,
    );
  }

  /// Updates a single [TripSafety] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<TripSafety?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<TripSafetyUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<TripSafety>(
      id,
      columnValues: columnValues(TripSafety.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [TripSafety]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TripSafety>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<TripSafetyUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<TripSafetyTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TripSafetyTable>? orderBy,
    _is.OrderByListBuilder<TripSafetyTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<TripSafety>(
      columnValues: columnValues(TripSafety.t.updateTable),
      where: where(TripSafety.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(TripSafety.t),
      orderByList: orderByList?.call(TripSafety.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [TripSafety]s in the list and returns the deleted rows.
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
  Future<List<TripSafety>> delete(
    _is.DatabaseSession session,
    List<TripSafety> rows, {
    _is.OrderByBuilder<TripSafetyTable>? orderBy,
    _is.OrderByListBuilder<TripSafetyTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<TripSafety>(
      rows,
      orderBy: orderBy?.call(TripSafety.t),
      orderByList: orderByList?.call(TripSafety.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [TripSafety].
  Future<TripSafety> deleteRow(
    _is.DatabaseSession session,
    TripSafety row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<TripSafety>(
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
  Future<List<TripSafety>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<TripSafetyTable> where,
    _is.OrderByBuilder<TripSafetyTable>? orderBy,
    _is.OrderByListBuilder<TripSafetyTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<TripSafety>(
      where: where(TripSafety.t),
      orderBy: orderBy?.call(TripSafety.t),
      orderByList: orderByList?.call(TripSafety.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TripSafetyTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<TripSafety>(
      where: where?.call(TripSafety.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [TripSafety] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<TripSafetyTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<TripSafety>(
      where: where(TripSafety.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
