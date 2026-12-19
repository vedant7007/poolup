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

/// Read-only live trip link. Expires when the trip ends.
abstract class TripShare
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  TripShare._({
    this.id,
    required this.token,
    required this.tripKey,
    required this.riderId,
    required this.createdAt,
    bool? active,
  }) : active = active ?? true;

  factory TripShare({
    int? id,
    required String token,
    required String tripKey,
    required int riderId,
    required DateTime createdAt,
    bool? active,
  }) = _TripShareImpl;

  factory TripShare.fromJson(Map<String, dynamic> jsonSerialization) {
    return TripShare(
      id: jsonSerialization['id'] as int?,
      token: jsonSerialization['token'] as String,
      tripKey: jsonSerialization['tripKey'] as String,
      riderId: jsonSerialization['riderId'] as int,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      active: jsonSerialization['active'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['active']),
    );
  }

  static final t = TripShareTable();

  static const db = TripShareRepository._();

  @override
  int? id;

  String token;

  String tripKey;

  int riderId;

  DateTime createdAt;

  bool active;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [TripShare]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  TripShare copyWith({
    int? id,
    String? token,
    String? tripKey,
    int? riderId,
    DateTime? createdAt,
    bool? active,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TripShare',
      if (id != null) 'id': id,
      'token': token,
      'tripKey': tripKey,
      'riderId': riderId,
      'createdAt': createdAt.toJson(),
      'active': active,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TripShare',
      if (id != null) 'id': id,
      'token': token,
      'tripKey': tripKey,
      'riderId': riderId,
      'createdAt': createdAt.toJson(),
      'active': active,
    };
  }

  static TripShareInclude include() {
    return TripShareInclude._();
  }

  static TripShareIncludeList includeList({
    _is.WhereExpressionBuilder<TripShareTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TripShareTable>? orderBy,
    _is.OrderByListBuilder<TripShareTable>? orderByList,
    TripShareInclude? include,
  }) {
    return TripShareIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(TripShare.t),
      orderByList: orderByList?.call(TripShare.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TripShareImpl extends TripShare {
  _TripShareImpl({
    int? id,
    required String token,
    required String tripKey,
    required int riderId,
    required DateTime createdAt,
    bool? active,
  }) : super._(
         id: id,
         token: token,
         tripKey: tripKey,
         riderId: riderId,
         createdAt: createdAt,
         active: active,
       );

  /// Returns a shallow copy of this [TripShare]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  TripShare copyWith({
    Object? id = _Undefined,
    String? token,
    String? tripKey,
    int? riderId,
    DateTime? createdAt,
    bool? active,
  }) {
    return TripShare(
      id: id is int? ? id : this.id,
      token: token ?? this.token,
      tripKey: tripKey ?? this.tripKey,
      riderId: riderId ?? this.riderId,
      createdAt: createdAt ?? this.createdAt,
      active: active ?? this.active,
    );
  }
}

class TripShareUpdateTable extends _is.UpdateTable<TripShareTable> {
  TripShareUpdateTable(super.table);

  _is.ColumnValue<String, String> token(String value) => _is.ColumnValue(
    table.token,
    value,
  );

  _is.ColumnValue<String, String> tripKey(String value) => _is.ColumnValue(
    table.tripKey,
    value,
  );

  _is.ColumnValue<int, int> riderId(int value) => _is.ColumnValue(
    table.riderId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<bool, bool> active(bool value) => _is.ColumnValue(
    table.active,
    value,
  );
}

class TripShareTable extends _is.Table<int?> {
  TripShareTable({super.tableRelation}) : super(tableName: 'trip_share') {
    updateTable = TripShareUpdateTable(this);
    token = _is.ColumnString(
      'token',
      this,
    );
    tripKey = _is.ColumnString(
      'tripKey',
      this,
    );
    riderId = _is.ColumnInt(
      'riderId',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
    active = _is.ColumnBool(
      'active',
      this,
      hasDefault: true,
    );
  }

  late final TripShareUpdateTable updateTable;

  late final _is.ColumnString token;

  late final _is.ColumnString tripKey;

  late final _is.ColumnInt riderId;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnBool active;

  @override
  List<_is.Column> get columns => [
    id,
    token,
    tripKey,
    riderId,
    createdAt,
    active,
  ];
}

class TripShareInclude extends _is.IncludeObject {
  TripShareInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => TripShare.t;
}

class TripShareIncludeList extends _is.IncludeList {
  TripShareIncludeList._({
    _is.WhereExpressionBuilder<TripShareTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(TripShare.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => TripShare.t;
}

class TripShareRepository {
  const TripShareRepository._();

  /// Returns a list of [TripShare]s matching the given query parameters.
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
  Future<List<TripShare>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TripShareTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TripShareTable>? orderBy,
    _is.OrderByListBuilder<TripShareTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<TripShare>(
      where: where?.call(TripShare.t),
      orderBy: orderBy?.call(TripShare.t),
      orderByList: orderByList?.call(TripShare.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [TripShare]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `TripShare.t`.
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
  _ida.Stream<List<TripShare>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TripShareTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TripShareTable>? orderBy,
    _is.OrderByListBuilder<TripShareTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<TripShare>(
      where: where?.call(TripShare.t),
      orderBy: orderBy?.call(TripShare.t),
      orderByList: orderByList?.call(TripShare.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [TripShare] matching the given query parameters.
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
  Future<TripShare?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TripShareTable>? where,
    int? offset,
    _is.OrderByBuilder<TripShareTable>? orderBy,
    _is.OrderByListBuilder<TripShareTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<TripShare>(
      where: where?.call(TripShare.t),
      orderBy: orderBy?.call(TripShare.t),
      orderByList: orderByList?.call(TripShare.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [TripShare] by its [id] or null if no such row exists.
  Future<TripShare?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<TripShare>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [TripShare]s in the list and returns the inserted rows.
  ///
  /// The returned [TripShare]s will have their `id` fields set.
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
  Future<List<TripShare>> insert(
    _is.DatabaseSession session,
    List<TripShare> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<TripShare>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [TripShare] and returns the inserted row.
  ///
  /// The returned [TripShare] will have its `id` field set.
  Future<TripShare> insertRow(
    _is.DatabaseSession session,
    TripShare row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<TripShare>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [TripShare]s in the list and returns the resulting rows.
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
  /// The returned [TripShare]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TripShare>> upsert(
    _is.DatabaseSession session,
    List<TripShare> rows, {
    required _is.ColumnSelections<TripShareTable> conflictColumns,
    _is.ColumnSelections<TripShareTable>? updateColumns,
    _is.WhereExpressionBuilder<TripShareTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<TripShare>(
      rows,
      conflictColumns: conflictColumns(TripShare.t),
      updateColumns: updateColumns?.call(TripShare.t),
      updateWhere: updateWhere?.call(TripShare.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [TripShare] and returns the resulting row.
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
  /// The returned [TripShare] will have its `id` field set.
  Future<TripShare?> upsertRow(
    _is.DatabaseSession session,
    TripShare row, {
    required _is.ColumnSelections<TripShareTable> conflictColumns,
    _is.ColumnSelections<TripShareTable>? updateColumns,
    _is.WhereExpressionBuilder<TripShareTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<TripShare>(
      row,
      conflictColumns: conflictColumns(TripShare.t),
      updateColumns: updateColumns?.call(TripShare.t),
      updateWhere: updateWhere?.call(TripShare.t),
      transaction: transaction,
    );
  }

  /// Updates all [TripShare]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TripShare>> update(
    _is.DatabaseSession session,
    List<TripShare> rows, {
    _is.ColumnSelections<TripShareTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<TripShare>(
      rows,
      columns: columns?.call(TripShare.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [TripShare]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<TripShare> updateRow(
    _is.DatabaseSession session,
    TripShare row, {
    _is.ColumnSelections<TripShareTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<TripShare>(
      row,
      columns: columns?.call(TripShare.t),
      transaction: transaction,
    );
  }

  /// Updates a single [TripShare] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<TripShare?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<TripShareUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<TripShare>(
      id,
      columnValues: columnValues(TripShare.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [TripShare]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TripShare>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<TripShareUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<TripShareTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TripShareTable>? orderBy,
    _is.OrderByListBuilder<TripShareTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<TripShare>(
      columnValues: columnValues(TripShare.t.updateTable),
      where: where(TripShare.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(TripShare.t),
      orderByList: orderByList?.call(TripShare.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [TripShare]s in the list and returns the deleted rows.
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
  Future<List<TripShare>> delete(
    _is.DatabaseSession session,
    List<TripShare> rows, {
    _is.OrderByBuilder<TripShareTable>? orderBy,
    _is.OrderByListBuilder<TripShareTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<TripShare>(
      rows,
      orderBy: orderBy?.call(TripShare.t),
      orderByList: orderByList?.call(TripShare.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [TripShare].
  Future<TripShare> deleteRow(
    _is.DatabaseSession session,
    TripShare row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<TripShare>(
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
  Future<List<TripShare>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<TripShareTable> where,
    _is.OrderByBuilder<TripShareTable>? orderBy,
    _is.OrderByListBuilder<TripShareTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<TripShare>(
      where: where(TripShare.t),
      orderBy: orderBy?.call(TripShare.t),
      orderByList: orderByList?.call(TripShare.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TripShareTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<TripShare>(
      where: where?.call(TripShare.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [TripShare] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<TripShareTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<TripShare>(
      where: where(TripShare.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
