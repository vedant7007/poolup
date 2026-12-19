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

abstract class Redemption
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Redemption._({
    this.id,
    required this.riderId,
    required this.rewardId,
    required this.code,
    required this.createdAt,
  });

  factory Redemption({
    int? id,
    required int riderId,
    required int rewardId,
    required String code,
    required DateTime createdAt,
  }) = _RedemptionImpl;

  factory Redemption.fromJson(Map<String, dynamic> jsonSerialization) {
    return Redemption(
      id: jsonSerialization['id'] as int?,
      riderId: jsonSerialization['riderId'] as int,
      rewardId: jsonSerialization['rewardId'] as int,
      code: jsonSerialization['code'] as String,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = RedemptionTable();

  static const db = RedemptionRepository._();

  @override
  int? id;

  int riderId;

  int rewardId;

  String code;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Redemption]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Redemption copyWith({
    int? id,
    int? riderId,
    int? rewardId,
    String? code,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Redemption',
      if (id != null) 'id': id,
      'riderId': riderId,
      'rewardId': rewardId,
      'code': code,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Redemption',
      if (id != null) 'id': id,
      'riderId': riderId,
      'rewardId': rewardId,
      'code': code,
      'createdAt': createdAt.toJson(),
    };
  }

  static RedemptionInclude include() {
    return RedemptionInclude._();
  }

  static RedemptionIncludeList includeList({
    _is.WhereExpressionBuilder<RedemptionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RedemptionTable>? orderBy,
    _is.OrderByListBuilder<RedemptionTable>? orderByList,
    RedemptionInclude? include,
  }) {
    return RedemptionIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Redemption.t),
      orderByList: orderByList?.call(Redemption.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RedemptionImpl extends Redemption {
  _RedemptionImpl({
    int? id,
    required int riderId,
    required int rewardId,
    required String code,
    required DateTime createdAt,
  }) : super._(
         id: id,
         riderId: riderId,
         rewardId: rewardId,
         code: code,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Redemption]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Redemption copyWith({
    Object? id = _Undefined,
    int? riderId,
    int? rewardId,
    String? code,
    DateTime? createdAt,
  }) {
    return Redemption(
      id: id is int? ? id : this.id,
      riderId: riderId ?? this.riderId,
      rewardId: rewardId ?? this.rewardId,
      code: code ?? this.code,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class RedemptionUpdateTable extends _is.UpdateTable<RedemptionTable> {
  RedemptionUpdateTable(super.table);

  _is.ColumnValue<int, int> riderId(int value) => _is.ColumnValue(
    table.riderId,
    value,
  );

  _is.ColumnValue<int, int> rewardId(int value) => _is.ColumnValue(
    table.rewardId,
    value,
  );

  _is.ColumnValue<String, String> code(String value) => _is.ColumnValue(
    table.code,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class RedemptionTable extends _is.Table<int?> {
  RedemptionTable({super.tableRelation}) : super(tableName: 'redemption') {
    updateTable = RedemptionUpdateTable(this);
    riderId = _is.ColumnInt(
      'riderId',
      this,
    );
    rewardId = _is.ColumnInt(
      'rewardId',
      this,
    );
    code = _is.ColumnString(
      'code',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final RedemptionUpdateTable updateTable;

  late final _is.ColumnInt riderId;

  late final _is.ColumnInt rewardId;

  late final _is.ColumnString code;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    riderId,
    rewardId,
    code,
    createdAt,
  ];
}

class RedemptionInclude extends _is.IncludeObject {
  RedemptionInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Redemption.t;
}

class RedemptionIncludeList extends _is.IncludeList {
  RedemptionIncludeList._({
    _is.WhereExpressionBuilder<RedemptionTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Redemption.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Redemption.t;
}

class RedemptionRepository {
  const RedemptionRepository._();

  /// Returns a list of [Redemption]s matching the given query parameters.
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
  Future<List<Redemption>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RedemptionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RedemptionTable>? orderBy,
    _is.OrderByListBuilder<RedemptionTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Redemption>(
      where: where?.call(Redemption.t),
      orderBy: orderBy?.call(Redemption.t),
      orderByList: orderByList?.call(Redemption.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Redemption]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Redemption.t`.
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
  _ida.Stream<List<Redemption>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RedemptionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RedemptionTable>? orderBy,
    _is.OrderByListBuilder<RedemptionTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Redemption>(
      where: where?.call(Redemption.t),
      orderBy: orderBy?.call(Redemption.t),
      orderByList: orderByList?.call(Redemption.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Redemption] matching the given query parameters.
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
  Future<Redemption?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RedemptionTable>? where,
    int? offset,
    _is.OrderByBuilder<RedemptionTable>? orderBy,
    _is.OrderByListBuilder<RedemptionTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Redemption>(
      where: where?.call(Redemption.t),
      orderBy: orderBy?.call(Redemption.t),
      orderByList: orderByList?.call(Redemption.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Redemption] by its [id] or null if no such row exists.
  Future<Redemption?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Redemption>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Redemption]s in the list and returns the inserted rows.
  ///
  /// The returned [Redemption]s will have their `id` fields set.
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
  Future<List<Redemption>> insert(
    _is.DatabaseSession session,
    List<Redemption> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Redemption>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Redemption] and returns the inserted row.
  ///
  /// The returned [Redemption] will have its `id` field set.
  Future<Redemption> insertRow(
    _is.DatabaseSession session,
    Redemption row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Redemption>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Redemption]s in the list and returns the resulting rows.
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
  /// The returned [Redemption]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Redemption>> upsert(
    _is.DatabaseSession session,
    List<Redemption> rows, {
    required _is.ColumnSelections<RedemptionTable> conflictColumns,
    _is.ColumnSelections<RedemptionTable>? updateColumns,
    _is.WhereExpressionBuilder<RedemptionTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Redemption>(
      rows,
      conflictColumns: conflictColumns(Redemption.t),
      updateColumns: updateColumns?.call(Redemption.t),
      updateWhere: updateWhere?.call(Redemption.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Redemption] and returns the resulting row.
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
  /// The returned [Redemption] will have its `id` field set.
  Future<Redemption?> upsertRow(
    _is.DatabaseSession session,
    Redemption row, {
    required _is.ColumnSelections<RedemptionTable> conflictColumns,
    _is.ColumnSelections<RedemptionTable>? updateColumns,
    _is.WhereExpressionBuilder<RedemptionTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Redemption>(
      row,
      conflictColumns: conflictColumns(Redemption.t),
      updateColumns: updateColumns?.call(Redemption.t),
      updateWhere: updateWhere?.call(Redemption.t),
      transaction: transaction,
    );
  }

  /// Updates all [Redemption]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Redemption>> update(
    _is.DatabaseSession session,
    List<Redemption> rows, {
    _is.ColumnSelections<RedemptionTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Redemption>(
      rows,
      columns: columns?.call(Redemption.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Redemption]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Redemption> updateRow(
    _is.DatabaseSession session,
    Redemption row, {
    _is.ColumnSelections<RedemptionTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Redemption>(
      row,
      columns: columns?.call(Redemption.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Redemption] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Redemption?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<RedemptionUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Redemption>(
      id,
      columnValues: columnValues(Redemption.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Redemption]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Redemption>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RedemptionUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<RedemptionTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RedemptionTable>? orderBy,
    _is.OrderByListBuilder<RedemptionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Redemption>(
      columnValues: columnValues(Redemption.t.updateTable),
      where: where(Redemption.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Redemption.t),
      orderByList: orderByList?.call(Redemption.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Redemption]s in the list and returns the deleted rows.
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
  Future<List<Redemption>> delete(
    _is.DatabaseSession session,
    List<Redemption> rows, {
    _is.OrderByBuilder<RedemptionTable>? orderBy,
    _is.OrderByListBuilder<RedemptionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Redemption>(
      rows,
      orderBy: orderBy?.call(Redemption.t),
      orderByList: orderByList?.call(Redemption.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Redemption].
  Future<Redemption> deleteRow(
    _is.DatabaseSession session,
    Redemption row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Redemption>(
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
  Future<List<Redemption>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RedemptionTable> where,
    _is.OrderByBuilder<RedemptionTable>? orderBy,
    _is.OrderByListBuilder<RedemptionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Redemption>(
      where: where(Redemption.t),
      orderBy: orderBy?.call(Redemption.t),
      orderByList: orderByList?.call(Redemption.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RedemptionTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Redemption>(
      where: where?.call(Redemption.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Redemption] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RedemptionTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Redemption>(
      where: where(Redemption.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
