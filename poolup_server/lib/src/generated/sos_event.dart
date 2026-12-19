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

/// One SOS press on a live trip. tripKey is "ride:<id>" or "live:<id>".
abstract class SosEvent
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  SosEvent._({
    this.id,
    required this.tripKey,
    required this.riderId,
    required this.lat,
    required this.lng,
    required this.createdAt,
    bool? resolved,
  }) : resolved = resolved ?? false;

  factory SosEvent({
    int? id,
    required String tripKey,
    required int riderId,
    required double lat,
    required double lng,
    required DateTime createdAt,
    bool? resolved,
  }) = _SosEventImpl;

  factory SosEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return SosEvent(
      id: jsonSerialization['id'] as int?,
      tripKey: jsonSerialization['tripKey'] as String,
      riderId: jsonSerialization['riderId'] as int,
      lat: (jsonSerialization['lat'] as num).toDouble(),
      lng: (jsonSerialization['lng'] as num).toDouble(),
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      resolved: jsonSerialization['resolved'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['resolved']),
    );
  }

  static final t = SosEventTable();

  static const db = SosEventRepository._();

  @override
  int? id;

  String tripKey;

  int riderId;

  double lat;

  double lng;

  DateTime createdAt;

  bool resolved;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [SosEvent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  SosEvent copyWith({
    int? id,
    String? tripKey,
    int? riderId,
    double? lat,
    double? lng,
    DateTime? createdAt,
    bool? resolved,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SosEvent',
      if (id != null) 'id': id,
      'tripKey': tripKey,
      'riderId': riderId,
      'lat': lat,
      'lng': lng,
      'createdAt': createdAt.toJson(),
      'resolved': resolved,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SosEvent',
      if (id != null) 'id': id,
      'tripKey': tripKey,
      'riderId': riderId,
      'lat': lat,
      'lng': lng,
      'createdAt': createdAt.toJson(),
      'resolved': resolved,
    };
  }

  static SosEventInclude include() {
    return SosEventInclude._();
  }

  static SosEventIncludeList includeList({
    _is.WhereExpressionBuilder<SosEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SosEventTable>? orderBy,
    _is.OrderByListBuilder<SosEventTable>? orderByList,
    SosEventInclude? include,
  }) {
    return SosEventIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SosEvent.t),
      orderByList: orderByList?.call(SosEvent.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SosEventImpl extends SosEvent {
  _SosEventImpl({
    int? id,
    required String tripKey,
    required int riderId,
    required double lat,
    required double lng,
    required DateTime createdAt,
    bool? resolved,
  }) : super._(
         id: id,
         tripKey: tripKey,
         riderId: riderId,
         lat: lat,
         lng: lng,
         createdAt: createdAt,
         resolved: resolved,
       );

  /// Returns a shallow copy of this [SosEvent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  SosEvent copyWith({
    Object? id = _Undefined,
    String? tripKey,
    int? riderId,
    double? lat,
    double? lng,
    DateTime? createdAt,
    bool? resolved,
  }) {
    return SosEvent(
      id: id is int? ? id : this.id,
      tripKey: tripKey ?? this.tripKey,
      riderId: riderId ?? this.riderId,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      createdAt: createdAt ?? this.createdAt,
      resolved: resolved ?? this.resolved,
    );
  }
}

class SosEventUpdateTable extends _is.UpdateTable<SosEventTable> {
  SosEventUpdateTable(super.table);

  _is.ColumnValue<String, String> tripKey(String value) => _is.ColumnValue(
    table.tripKey,
    value,
  );

  _is.ColumnValue<int, int> riderId(int value) => _is.ColumnValue(
    table.riderId,
    value,
  );

  _is.ColumnValue<double, double> lat(double value) => _is.ColumnValue(
    table.lat,
    value,
  );

  _is.ColumnValue<double, double> lng(double value) => _is.ColumnValue(
    table.lng,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<bool, bool> resolved(bool value) => _is.ColumnValue(
    table.resolved,
    value,
  );
}

class SosEventTable extends _is.Table<int?> {
  SosEventTable({super.tableRelation}) : super(tableName: 'sos_event') {
    updateTable = SosEventUpdateTable(this);
    tripKey = _is.ColumnString(
      'tripKey',
      this,
    );
    riderId = _is.ColumnInt(
      'riderId',
      this,
    );
    lat = _is.ColumnDouble(
      'lat',
      this,
    );
    lng = _is.ColumnDouble(
      'lng',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
    resolved = _is.ColumnBool(
      'resolved',
      this,
      hasDefault: true,
    );
  }

  late final SosEventUpdateTable updateTable;

  late final _is.ColumnString tripKey;

  late final _is.ColumnInt riderId;

  late final _is.ColumnDouble lat;

  late final _is.ColumnDouble lng;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnBool resolved;

  @override
  List<_is.Column> get columns => [
    id,
    tripKey,
    riderId,
    lat,
    lng,
    createdAt,
    resolved,
  ];
}

class SosEventInclude extends _is.IncludeObject {
  SosEventInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => SosEvent.t;
}

class SosEventIncludeList extends _is.IncludeList {
  SosEventIncludeList._({
    _is.WhereExpressionBuilder<SosEventTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(SosEvent.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => SosEvent.t;
}

class SosEventRepository {
  const SosEventRepository._();

  /// Returns a list of [SosEvent]s matching the given query parameters.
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
  Future<List<SosEvent>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SosEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SosEventTable>? orderBy,
    _is.OrderByListBuilder<SosEventTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<SosEvent>(
      where: where?.call(SosEvent.t),
      orderBy: orderBy?.call(SosEvent.t),
      orderByList: orderByList?.call(SosEvent.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [SosEvent]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `SosEvent.t`.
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
  _ida.Stream<List<SosEvent>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SosEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SosEventTable>? orderBy,
    _is.OrderByListBuilder<SosEventTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<SosEvent>(
      where: where?.call(SosEvent.t),
      orderBy: orderBy?.call(SosEvent.t),
      orderByList: orderByList?.call(SosEvent.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [SosEvent] matching the given query parameters.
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
  Future<SosEvent?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SosEventTable>? where,
    int? offset,
    _is.OrderByBuilder<SosEventTable>? orderBy,
    _is.OrderByListBuilder<SosEventTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<SosEvent>(
      where: where?.call(SosEvent.t),
      orderBy: orderBy?.call(SosEvent.t),
      orderByList: orderByList?.call(SosEvent.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [SosEvent] by its [id] or null if no such row exists.
  Future<SosEvent?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<SosEvent>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [SosEvent]s in the list and returns the inserted rows.
  ///
  /// The returned [SosEvent]s will have their `id` fields set.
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
  Future<List<SosEvent>> insert(
    _is.DatabaseSession session,
    List<SosEvent> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<SosEvent>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [SosEvent] and returns the inserted row.
  ///
  /// The returned [SosEvent] will have its `id` field set.
  Future<SosEvent> insertRow(
    _is.DatabaseSession session,
    SosEvent row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<SosEvent>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [SosEvent]s in the list and returns the resulting rows.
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
  /// The returned [SosEvent]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SosEvent>> upsert(
    _is.DatabaseSession session,
    List<SosEvent> rows, {
    required _is.ColumnSelections<SosEventTable> conflictColumns,
    _is.ColumnSelections<SosEventTable>? updateColumns,
    _is.WhereExpressionBuilder<SosEventTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<SosEvent>(
      rows,
      conflictColumns: conflictColumns(SosEvent.t),
      updateColumns: updateColumns?.call(SosEvent.t),
      updateWhere: updateWhere?.call(SosEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [SosEvent] and returns the resulting row.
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
  /// The returned [SosEvent] will have its `id` field set.
  Future<SosEvent?> upsertRow(
    _is.DatabaseSession session,
    SosEvent row, {
    required _is.ColumnSelections<SosEventTable> conflictColumns,
    _is.ColumnSelections<SosEventTable>? updateColumns,
    _is.WhereExpressionBuilder<SosEventTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<SosEvent>(
      row,
      conflictColumns: conflictColumns(SosEvent.t),
      updateColumns: updateColumns?.call(SosEvent.t),
      updateWhere: updateWhere?.call(SosEvent.t),
      transaction: transaction,
    );
  }

  /// Updates all [SosEvent]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SosEvent>> update(
    _is.DatabaseSession session,
    List<SosEvent> rows, {
    _is.ColumnSelections<SosEventTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<SosEvent>(
      rows,
      columns: columns?.call(SosEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [SosEvent]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<SosEvent> updateRow(
    _is.DatabaseSession session,
    SosEvent row, {
    _is.ColumnSelections<SosEventTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<SosEvent>(
      row,
      columns: columns?.call(SosEvent.t),
      transaction: transaction,
    );
  }

  /// Updates a single [SosEvent] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<SosEvent?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<SosEventUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<SosEvent>(
      id,
      columnValues: columnValues(SosEvent.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [SosEvent]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SosEvent>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<SosEventUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<SosEventTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SosEventTable>? orderBy,
    _is.OrderByListBuilder<SosEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<SosEvent>(
      columnValues: columnValues(SosEvent.t.updateTable),
      where: where(SosEvent.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SosEvent.t),
      orderByList: orderByList?.call(SosEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [SosEvent]s in the list and returns the deleted rows.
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
  Future<List<SosEvent>> delete(
    _is.DatabaseSession session,
    List<SosEvent> rows, {
    _is.OrderByBuilder<SosEventTable>? orderBy,
    _is.OrderByListBuilder<SosEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<SosEvent>(
      rows,
      orderBy: orderBy?.call(SosEvent.t),
      orderByList: orderByList?.call(SosEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [SosEvent].
  Future<SosEvent> deleteRow(
    _is.DatabaseSession session,
    SosEvent row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<SosEvent>(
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
  Future<List<SosEvent>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SosEventTable> where,
    _is.OrderByBuilder<SosEventTable>? orderBy,
    _is.OrderByListBuilder<SosEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<SosEvent>(
      where: where(SosEvent.t),
      orderBy: orderBy?.call(SosEvent.t),
      orderByList: orderByList?.call(SosEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SosEventTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<SosEvent>(
      where: where?.call(SosEvent.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [SosEvent] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SosEventTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<SosEvent>(
      where: where(SosEvent.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
