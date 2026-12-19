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

abstract class PointsEntry
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  PointsEntry._({
    this.id,
    required this.riderId,
    required this.delta,
    required this.reason,
    required this.createdAt,
  });

  factory PointsEntry({
    int? id,
    required int riderId,
    required int delta,
    required String reason,
    required DateTime createdAt,
  }) = _PointsEntryImpl;

  factory PointsEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return PointsEntry(
      id: jsonSerialization['id'] as int?,
      riderId: jsonSerialization['riderId'] as int,
      delta: jsonSerialization['delta'] as int,
      reason: jsonSerialization['reason'] as String,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = PointsEntryTable();

  static const db = PointsEntryRepository._();

  @override
  int? id;

  int riderId;

  int delta;

  String reason;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [PointsEntry]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  PointsEntry copyWith({
    int? id,
    int? riderId,
    int? delta,
    String? reason,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PointsEntry',
      if (id != null) 'id': id,
      'riderId': riderId,
      'delta': delta,
      'reason': reason,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PointsEntry',
      if (id != null) 'id': id,
      'riderId': riderId,
      'delta': delta,
      'reason': reason,
      'createdAt': createdAt.toJson(),
    };
  }

  static PointsEntryInclude include() {
    return PointsEntryInclude._();
  }

  static PointsEntryIncludeList includeList({
    _is.WhereExpressionBuilder<PointsEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PointsEntryTable>? orderBy,
    _is.OrderByListBuilder<PointsEntryTable>? orderByList,
    PointsEntryInclude? include,
  }) {
    return PointsEntryIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PointsEntry.t),
      orderByList: orderByList?.call(PointsEntry.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PointsEntryImpl extends PointsEntry {
  _PointsEntryImpl({
    int? id,
    required int riderId,
    required int delta,
    required String reason,
    required DateTime createdAt,
  }) : super._(
         id: id,
         riderId: riderId,
         delta: delta,
         reason: reason,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [PointsEntry]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  PointsEntry copyWith({
    Object? id = _Undefined,
    int? riderId,
    int? delta,
    String? reason,
    DateTime? createdAt,
  }) {
    return PointsEntry(
      id: id is int? ? id : this.id,
      riderId: riderId ?? this.riderId,
      delta: delta ?? this.delta,
      reason: reason ?? this.reason,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class PointsEntryUpdateTable extends _is.UpdateTable<PointsEntryTable> {
  PointsEntryUpdateTable(super.table);

  _is.ColumnValue<int, int> riderId(int value) => _is.ColumnValue(
    table.riderId,
    value,
  );

  _is.ColumnValue<int, int> delta(int value) => _is.ColumnValue(
    table.delta,
    value,
  );

  _is.ColumnValue<String, String> reason(String value) => _is.ColumnValue(
    table.reason,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class PointsEntryTable extends _is.Table<int?> {
  PointsEntryTable({super.tableRelation}) : super(tableName: 'points_entry') {
    updateTable = PointsEntryUpdateTable(this);
    riderId = _is.ColumnInt(
      'riderId',
      this,
    );
    delta = _is.ColumnInt(
      'delta',
      this,
    );
    reason = _is.ColumnString(
      'reason',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final PointsEntryUpdateTable updateTable;

  late final _is.ColumnInt riderId;

  late final _is.ColumnInt delta;

  late final _is.ColumnString reason;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    riderId,
    delta,
    reason,
    createdAt,
  ];
}

class PointsEntryInclude extends _is.IncludeObject {
  PointsEntryInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => PointsEntry.t;
}

class PointsEntryIncludeList extends _is.IncludeList {
  PointsEntryIncludeList._({
    _is.WhereExpressionBuilder<PointsEntryTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(PointsEntry.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => PointsEntry.t;
}

class PointsEntryRepository {
  const PointsEntryRepository._();

  /// Returns a list of [PointsEntry]s matching the given query parameters.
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
  Future<List<PointsEntry>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PointsEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PointsEntryTable>? orderBy,
    _is.OrderByListBuilder<PointsEntryTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<PointsEntry>(
      where: where?.call(PointsEntry.t),
      orderBy: orderBy?.call(PointsEntry.t),
      orderByList: orderByList?.call(PointsEntry.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [PointsEntry]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `PointsEntry.t`.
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
  _ida.Stream<List<PointsEntry>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PointsEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PointsEntryTable>? orderBy,
    _is.OrderByListBuilder<PointsEntryTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<PointsEntry>(
      where: where?.call(PointsEntry.t),
      orderBy: orderBy?.call(PointsEntry.t),
      orderByList: orderByList?.call(PointsEntry.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [PointsEntry] matching the given query parameters.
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
  Future<PointsEntry?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PointsEntryTable>? where,
    int? offset,
    _is.OrderByBuilder<PointsEntryTable>? orderBy,
    _is.OrderByListBuilder<PointsEntryTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<PointsEntry>(
      where: where?.call(PointsEntry.t),
      orderBy: orderBy?.call(PointsEntry.t),
      orderByList: orderByList?.call(PointsEntry.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [PointsEntry] by its [id] or null if no such row exists.
  Future<PointsEntry?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<PointsEntry>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [PointsEntry]s in the list and returns the inserted rows.
  ///
  /// The returned [PointsEntry]s will have their `id` fields set.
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
  Future<List<PointsEntry>> insert(
    _is.DatabaseSession session,
    List<PointsEntry> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<PointsEntry>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [PointsEntry] and returns the inserted row.
  ///
  /// The returned [PointsEntry] will have its `id` field set.
  Future<PointsEntry> insertRow(
    _is.DatabaseSession session,
    PointsEntry row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<PointsEntry>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [PointsEntry]s in the list and returns the resulting rows.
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
  /// The returned [PointsEntry]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PointsEntry>> upsert(
    _is.DatabaseSession session,
    List<PointsEntry> rows, {
    required _is.ColumnSelections<PointsEntryTable> conflictColumns,
    _is.ColumnSelections<PointsEntryTable>? updateColumns,
    _is.WhereExpressionBuilder<PointsEntryTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<PointsEntry>(
      rows,
      conflictColumns: conflictColumns(PointsEntry.t),
      updateColumns: updateColumns?.call(PointsEntry.t),
      updateWhere: updateWhere?.call(PointsEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [PointsEntry] and returns the resulting row.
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
  /// The returned [PointsEntry] will have its `id` field set.
  Future<PointsEntry?> upsertRow(
    _is.DatabaseSession session,
    PointsEntry row, {
    required _is.ColumnSelections<PointsEntryTable> conflictColumns,
    _is.ColumnSelections<PointsEntryTable>? updateColumns,
    _is.WhereExpressionBuilder<PointsEntryTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<PointsEntry>(
      row,
      conflictColumns: conflictColumns(PointsEntry.t),
      updateColumns: updateColumns?.call(PointsEntry.t),
      updateWhere: updateWhere?.call(PointsEntry.t),
      transaction: transaction,
    );
  }

  /// Updates all [PointsEntry]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PointsEntry>> update(
    _is.DatabaseSession session,
    List<PointsEntry> rows, {
    _is.ColumnSelections<PointsEntryTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<PointsEntry>(
      rows,
      columns: columns?.call(PointsEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [PointsEntry]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<PointsEntry> updateRow(
    _is.DatabaseSession session,
    PointsEntry row, {
    _is.ColumnSelections<PointsEntryTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<PointsEntry>(
      row,
      columns: columns?.call(PointsEntry.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PointsEntry] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<PointsEntry?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PointsEntryUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<PointsEntry>(
      id,
      columnValues: columnValues(PointsEntry.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [PointsEntry]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PointsEntry>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PointsEntryUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<PointsEntryTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PointsEntryTable>? orderBy,
    _is.OrderByListBuilder<PointsEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<PointsEntry>(
      columnValues: columnValues(PointsEntry.t.updateTable),
      where: where(PointsEntry.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PointsEntry.t),
      orderByList: orderByList?.call(PointsEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [PointsEntry]s in the list and returns the deleted rows.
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
  Future<List<PointsEntry>> delete(
    _is.DatabaseSession session,
    List<PointsEntry> rows, {
    _is.OrderByBuilder<PointsEntryTable>? orderBy,
    _is.OrderByListBuilder<PointsEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<PointsEntry>(
      rows,
      orderBy: orderBy?.call(PointsEntry.t),
      orderByList: orderByList?.call(PointsEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [PointsEntry].
  Future<PointsEntry> deleteRow(
    _is.DatabaseSession session,
    PointsEntry row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<PointsEntry>(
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
  Future<List<PointsEntry>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PointsEntryTable> where,
    _is.OrderByBuilder<PointsEntryTable>? orderBy,
    _is.OrderByListBuilder<PointsEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<PointsEntry>(
      where: where(PointsEntry.t),
      orderBy: orderBy?.call(PointsEntry.t),
      orderByList: orderByList?.call(PointsEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PointsEntryTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<PointsEntry>(
      where: where?.call(PointsEntry.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [PointsEntry] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PointsEntryTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<PointsEntry>(
      where: where(PointsEntry.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
