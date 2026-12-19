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
import 'ride_status.dart' as _i68drtv8;

abstract class Ride implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Ride._({
    this.id,
    required this.crewId,
    required this.date,
    required this.status,
    required this.pin,
    required this.distanceKm,
    double? tollCost,
    double? detourKm,
    double? petrolPrice,
    double? totalCost,
    double? perHead,
    this.completedAt,
  }) : tollCost = tollCost ?? 0.0,
       detourKm = detourKm ?? 0.0,
       petrolPrice = petrolPrice ?? 115.69,
       totalCost = totalCost ?? 0.0,
       perHead = perHead ?? 0.0;

  factory Ride({
    int? id,
    required int crewId,
    required DateTime date,
    required _i68drtv8.RideStatus status,
    required String pin,
    required double distanceKm,
    double? tollCost,
    double? detourKm,
    double? petrolPrice,
    double? totalCost,
    double? perHead,
    DateTime? completedAt,
  }) = _RideImpl;

  factory Ride.fromJson(Map<String, dynamic> jsonSerialization) {
    return Ride(
      id: jsonSerialization['id'] as int?,
      crewId: jsonSerialization['crewId'] as int,
      date: _is.DateTimeJsonExtension.fromJson(jsonSerialization['date']),
      status: _i68drtv8.RideStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      pin: jsonSerialization['pin'] as String,
      distanceKm: (jsonSerialization['distanceKm'] as num).toDouble(),
      tollCost: (jsonSerialization['tollCost'] as num?)?.toDouble(),
      detourKm: (jsonSerialization['detourKm'] as num?)?.toDouble(),
      petrolPrice: (jsonSerialization['petrolPrice'] as num?)?.toDouble(),
      totalCost: (jsonSerialization['totalCost'] as num?)?.toDouble(),
      perHead: (jsonSerialization['perHead'] as num?)?.toDouble(),
      completedAt: jsonSerialization['completedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['completedAt'],
            ),
    );
  }

  static final t = RideTable();

  static const db = RideRepository._();

  @override
  int? id;

  int crewId;

  DateTime date;

  _i68drtv8.RideStatus status;

  String pin;

  double distanceKm;

  double tollCost;

  double detourKm;

  double petrolPrice;

  double totalCost;

  double perHead;

  DateTime? completedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Ride]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Ride copyWith({
    int? id,
    int? crewId,
    DateTime? date,
    _i68drtv8.RideStatus? status,
    String? pin,
    double? distanceKm,
    double? tollCost,
    double? detourKm,
    double? petrolPrice,
    double? totalCost,
    double? perHead,
    DateTime? completedAt = const _is.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Ride',
      if (id != null) 'id': id,
      'crewId': crewId,
      'date': date.toJson(),
      'status': status.toJson(),
      'pin': pin,
      'distanceKm': distanceKm,
      'tollCost': tollCost,
      'detourKm': detourKm,
      'petrolPrice': petrolPrice,
      'totalCost': totalCost,
      'perHead': perHead,
      if (completedAt != null) 'completedAt': completedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Ride',
      if (id != null) 'id': id,
      'crewId': crewId,
      'date': date.toJson(),
      'status': status.toJson(),
      'pin': pin,
      'distanceKm': distanceKm,
      'tollCost': tollCost,
      'detourKm': detourKm,
      'petrolPrice': petrolPrice,
      'totalCost': totalCost,
      'perHead': perHead,
      if (completedAt != null) 'completedAt': completedAt?.toJson(),
    };
  }

  static RideInclude include() {
    return RideInclude._();
  }

  static RideIncludeList includeList({
    _is.WhereExpressionBuilder<RideTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RideTable>? orderBy,
    _is.OrderByListBuilder<RideTable>? orderByList,
    RideInclude? include,
  }) {
    return RideIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Ride.t),
      orderByList: orderByList?.call(Ride.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RideImpl extends Ride {
  _RideImpl({
    int? id,
    required int crewId,
    required DateTime date,
    required _i68drtv8.RideStatus status,
    required String pin,
    required double distanceKm,
    double? tollCost,
    double? detourKm,
    double? petrolPrice,
    double? totalCost,
    double? perHead,
    DateTime? completedAt,
  }) : super._(
         id: id,
         crewId: crewId,
         date: date,
         status: status,
         pin: pin,
         distanceKm: distanceKm,
         tollCost: tollCost,
         detourKm: detourKm,
         petrolPrice: petrolPrice,
         totalCost: totalCost,
         perHead: perHead,
         completedAt: completedAt,
       );

  /// Returns a shallow copy of this [Ride]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Ride copyWith({
    Object? id = _Undefined,
    int? crewId,
    DateTime? date,
    _i68drtv8.RideStatus? status,
    String? pin,
    double? distanceKm,
    double? tollCost,
    double? detourKm,
    double? petrolPrice,
    double? totalCost,
    double? perHead,
    DateTime? completedAt = const _is.$UndefinedDateTime(),
  }) {
    return Ride(
      id: id is int? ? id : this.id,
      crewId: crewId ?? this.crewId,
      date: date ?? this.date,
      status: status ?? this.status,
      pin: pin ?? this.pin,
      distanceKm: distanceKm ?? this.distanceKm,
      tollCost: tollCost ?? this.tollCost,
      detourKm: detourKm ?? this.detourKm,
      petrolPrice: petrolPrice ?? this.petrolPrice,
      totalCost: totalCost ?? this.totalCost,
      perHead: perHead ?? this.perHead,
      completedAt: completedAt is _is.UndefinedSentinel
          ? this.completedAt
          : completedAt,
    );
  }
}

class RideUpdateTable extends _is.UpdateTable<RideTable> {
  RideUpdateTable(super.table);

  _is.ColumnValue<int, int> crewId(int value) => _is.ColumnValue(
    table.crewId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> date(DateTime value) => _is.ColumnValue(
    table.date,
    value,
  );

  _is.ColumnValue<_i68drtv8.RideStatus, _i68drtv8.RideStatus> status(
    _i68drtv8.RideStatus value,
  ) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<String, String> pin(String value) => _is.ColumnValue(
    table.pin,
    value,
  );

  _is.ColumnValue<double, double> distanceKm(double value) => _is.ColumnValue(
    table.distanceKm,
    value,
  );

  _is.ColumnValue<double, double> tollCost(double value) => _is.ColumnValue(
    table.tollCost,
    value,
  );

  _is.ColumnValue<double, double> detourKm(double value) => _is.ColumnValue(
    table.detourKm,
    value,
  );

  _is.ColumnValue<double, double> petrolPrice(double value) => _is.ColumnValue(
    table.petrolPrice,
    value,
  );

  _is.ColumnValue<double, double> totalCost(double value) => _is.ColumnValue(
    table.totalCost,
    value,
  );

  _is.ColumnValue<double, double> perHead(double value) => _is.ColumnValue(
    table.perHead,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> completedAt(DateTime? value) =>
      _is.ColumnValue(
        table.completedAt,
        value,
      );
}

class RideTable extends _is.Table<int?> {
  RideTable({super.tableRelation}) : super(tableName: 'ride') {
    updateTable = RideUpdateTable(this);
    crewId = _is.ColumnInt(
      'crewId',
      this,
    );
    date = _is.ColumnDateTime(
      'date',
      this,
    );
    status = _is.ColumnEnum(
      'status',
      this,
      _is.EnumSerialization.byName,
    );
    pin = _is.ColumnString(
      'pin',
      this,
    );
    distanceKm = _is.ColumnDouble(
      'distanceKm',
      this,
    );
    tollCost = _is.ColumnDouble(
      'tollCost',
      this,
      hasDefault: true,
    );
    detourKm = _is.ColumnDouble(
      'detourKm',
      this,
      hasDefault: true,
    );
    petrolPrice = _is.ColumnDouble(
      'petrolPrice',
      this,
      hasDefault: true,
    );
    totalCost = _is.ColumnDouble(
      'totalCost',
      this,
      hasDefault: true,
    );
    perHead = _is.ColumnDouble(
      'perHead',
      this,
      hasDefault: true,
    );
    completedAt = _is.ColumnDateTime(
      'completedAt',
      this,
    );
  }

  late final RideUpdateTable updateTable;

  late final _is.ColumnInt crewId;

  late final _is.ColumnDateTime date;

  late final _is.ColumnEnum<_i68drtv8.RideStatus> status;

  late final _is.ColumnString pin;

  late final _is.ColumnDouble distanceKm;

  late final _is.ColumnDouble tollCost;

  late final _is.ColumnDouble detourKm;

  late final _is.ColumnDouble petrolPrice;

  late final _is.ColumnDouble totalCost;

  late final _is.ColumnDouble perHead;

  late final _is.ColumnDateTime completedAt;

  @override
  List<_is.Column> get columns => [
    id,
    crewId,
    date,
    status,
    pin,
    distanceKm,
    tollCost,
    detourKm,
    petrolPrice,
    totalCost,
    perHead,
    completedAt,
  ];
}

class RideInclude extends _is.IncludeObject {
  RideInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Ride.t;
}

class RideIncludeList extends _is.IncludeList {
  RideIncludeList._({
    _is.WhereExpressionBuilder<RideTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Ride.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Ride.t;
}

class RideRepository {
  const RideRepository._();

  /// Returns a list of [Ride]s matching the given query parameters.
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
  Future<List<Ride>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RideTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RideTable>? orderBy,
    _is.OrderByListBuilder<RideTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Ride>(
      where: where?.call(Ride.t),
      orderBy: orderBy?.call(Ride.t),
      orderByList: orderByList?.call(Ride.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Ride]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Ride.t`.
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
  _ida.Stream<List<Ride>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RideTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RideTable>? orderBy,
    _is.OrderByListBuilder<RideTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Ride>(
      where: where?.call(Ride.t),
      orderBy: orderBy?.call(Ride.t),
      orderByList: orderByList?.call(Ride.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Ride] matching the given query parameters.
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
  Future<Ride?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RideTable>? where,
    int? offset,
    _is.OrderByBuilder<RideTable>? orderBy,
    _is.OrderByListBuilder<RideTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Ride>(
      where: where?.call(Ride.t),
      orderBy: orderBy?.call(Ride.t),
      orderByList: orderByList?.call(Ride.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Ride] by its [id] or null if no such row exists.
  Future<Ride?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Ride>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Ride]s in the list and returns the inserted rows.
  ///
  /// The returned [Ride]s will have their `id` fields set.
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
  Future<List<Ride>> insert(
    _is.DatabaseSession session,
    List<Ride> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Ride>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Ride] and returns the inserted row.
  ///
  /// The returned [Ride] will have its `id` field set.
  Future<Ride> insertRow(
    _is.DatabaseSession session,
    Ride row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Ride>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Ride]s in the list and returns the resulting rows.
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
  /// The returned [Ride]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Ride>> upsert(
    _is.DatabaseSession session,
    List<Ride> rows, {
    required _is.ColumnSelections<RideTable> conflictColumns,
    _is.ColumnSelections<RideTable>? updateColumns,
    _is.WhereExpressionBuilder<RideTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Ride>(
      rows,
      conflictColumns: conflictColumns(Ride.t),
      updateColumns: updateColumns?.call(Ride.t),
      updateWhere: updateWhere?.call(Ride.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Ride] and returns the resulting row.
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
  /// The returned [Ride] will have its `id` field set.
  Future<Ride?> upsertRow(
    _is.DatabaseSession session,
    Ride row, {
    required _is.ColumnSelections<RideTable> conflictColumns,
    _is.ColumnSelections<RideTable>? updateColumns,
    _is.WhereExpressionBuilder<RideTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Ride>(
      row,
      conflictColumns: conflictColumns(Ride.t),
      updateColumns: updateColumns?.call(Ride.t),
      updateWhere: updateWhere?.call(Ride.t),
      transaction: transaction,
    );
  }

  /// Updates all [Ride]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Ride>> update(
    _is.DatabaseSession session,
    List<Ride> rows, {
    _is.ColumnSelections<RideTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Ride>(
      rows,
      columns: columns?.call(Ride.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Ride]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Ride> updateRow(
    _is.DatabaseSession session,
    Ride row, {
    _is.ColumnSelections<RideTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Ride>(
      row,
      columns: columns?.call(Ride.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Ride] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Ride?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<RideUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Ride>(
      id,
      columnValues: columnValues(Ride.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Ride]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Ride>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RideUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<RideTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RideTable>? orderBy,
    _is.OrderByListBuilder<RideTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Ride>(
      columnValues: columnValues(Ride.t.updateTable),
      where: where(Ride.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Ride.t),
      orderByList: orderByList?.call(Ride.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Ride]s in the list and returns the deleted rows.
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
  Future<List<Ride>> delete(
    _is.DatabaseSession session,
    List<Ride> rows, {
    _is.OrderByBuilder<RideTable>? orderBy,
    _is.OrderByListBuilder<RideTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Ride>(
      rows,
      orderBy: orderBy?.call(Ride.t),
      orderByList: orderByList?.call(Ride.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Ride].
  Future<Ride> deleteRow(
    _is.DatabaseSession session,
    Ride row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Ride>(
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
  Future<List<Ride>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RideTable> where,
    _is.OrderByBuilder<RideTable>? orderBy,
    _is.OrderByListBuilder<RideTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Ride>(
      where: where(Ride.t),
      orderBy: orderBy?.call(Ride.t),
      orderByList: orderByList?.call(Ride.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RideTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Ride>(
      where: where?.call(Ride.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Ride] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RideTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Ride>(
      where: where(Ride.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
