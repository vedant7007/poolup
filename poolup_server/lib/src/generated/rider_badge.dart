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

abstract class RiderBadge
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  RiderBadge._({
    this.id,
    required this.riderId,
    required this.badgeCode,
    required this.earnedAt,
  });

  factory RiderBadge({
    int? id,
    required int riderId,
    required String badgeCode,
    required DateTime earnedAt,
  }) = _RiderBadgeImpl;

  factory RiderBadge.fromJson(Map<String, dynamic> jsonSerialization) {
    return RiderBadge(
      id: jsonSerialization['id'] as int?,
      riderId: jsonSerialization['riderId'] as int,
      badgeCode: jsonSerialization['badgeCode'] as String,
      earnedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['earnedAt'],
      ),
    );
  }

  static final t = RiderBadgeTable();

  static const db = RiderBadgeRepository._();

  @override
  int? id;

  int riderId;

  String badgeCode;

  DateTime earnedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [RiderBadge]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RiderBadge copyWith({
    int? id,
    int? riderId,
    String? badgeCode,
    DateTime? earnedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RiderBadge',
      if (id != null) 'id': id,
      'riderId': riderId,
      'badgeCode': badgeCode,
      'earnedAt': earnedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RiderBadge',
      if (id != null) 'id': id,
      'riderId': riderId,
      'badgeCode': badgeCode,
      'earnedAt': earnedAt.toJson(),
    };
  }

  static RiderBadgeInclude include() {
    return RiderBadgeInclude._();
  }

  static RiderBadgeIncludeList includeList({
    _is.WhereExpressionBuilder<RiderBadgeTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RiderBadgeTable>? orderBy,
    _is.OrderByListBuilder<RiderBadgeTable>? orderByList,
    RiderBadgeInclude? include,
  }) {
    return RiderBadgeIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RiderBadge.t),
      orderByList: orderByList?.call(RiderBadge.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RiderBadgeImpl extends RiderBadge {
  _RiderBadgeImpl({
    int? id,
    required int riderId,
    required String badgeCode,
    required DateTime earnedAt,
  }) : super._(
         id: id,
         riderId: riderId,
         badgeCode: badgeCode,
         earnedAt: earnedAt,
       );

  /// Returns a shallow copy of this [RiderBadge]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RiderBadge copyWith({
    Object? id = _Undefined,
    int? riderId,
    String? badgeCode,
    DateTime? earnedAt,
  }) {
    return RiderBadge(
      id: id is int? ? id : this.id,
      riderId: riderId ?? this.riderId,
      badgeCode: badgeCode ?? this.badgeCode,
      earnedAt: earnedAt ?? this.earnedAt,
    );
  }
}

class RiderBadgeUpdateTable extends _is.UpdateTable<RiderBadgeTable> {
  RiderBadgeUpdateTable(super.table);

  _is.ColumnValue<int, int> riderId(int value) => _is.ColumnValue(
    table.riderId,
    value,
  );

  _is.ColumnValue<String, String> badgeCode(String value) => _is.ColumnValue(
    table.badgeCode,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> earnedAt(DateTime value) =>
      _is.ColumnValue(
        table.earnedAt,
        value,
      );
}

class RiderBadgeTable extends _is.Table<int?> {
  RiderBadgeTable({super.tableRelation}) : super(tableName: 'rider_badge') {
    updateTable = RiderBadgeUpdateTable(this);
    riderId = _is.ColumnInt(
      'riderId',
      this,
    );
    badgeCode = _is.ColumnString(
      'badgeCode',
      this,
    );
    earnedAt = _is.ColumnDateTime(
      'earnedAt',
      this,
    );
  }

  late final RiderBadgeUpdateTable updateTable;

  late final _is.ColumnInt riderId;

  late final _is.ColumnString badgeCode;

  late final _is.ColumnDateTime earnedAt;

  @override
  List<_is.Column> get columns => [
    id,
    riderId,
    badgeCode,
    earnedAt,
  ];
}

class RiderBadgeInclude extends _is.IncludeObject {
  RiderBadgeInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => RiderBadge.t;
}

class RiderBadgeIncludeList extends _is.IncludeList {
  RiderBadgeIncludeList._({
    _is.WhereExpressionBuilder<RiderBadgeTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(RiderBadge.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => RiderBadge.t;
}

class RiderBadgeRepository {
  const RiderBadgeRepository._();

  /// Returns a list of [RiderBadge]s matching the given query parameters.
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
  Future<List<RiderBadge>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RiderBadgeTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RiderBadgeTable>? orderBy,
    _is.OrderByListBuilder<RiderBadgeTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<RiderBadge>(
      where: where?.call(RiderBadge.t),
      orderBy: orderBy?.call(RiderBadge.t),
      orderByList: orderByList?.call(RiderBadge.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [RiderBadge]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `RiderBadge.t`.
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
  _ida.Stream<List<RiderBadge>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RiderBadgeTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RiderBadgeTable>? orderBy,
    _is.OrderByListBuilder<RiderBadgeTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<RiderBadge>(
      where: where?.call(RiderBadge.t),
      orderBy: orderBy?.call(RiderBadge.t),
      orderByList: orderByList?.call(RiderBadge.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [RiderBadge] matching the given query parameters.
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
  Future<RiderBadge?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RiderBadgeTable>? where,
    int? offset,
    _is.OrderByBuilder<RiderBadgeTable>? orderBy,
    _is.OrderByListBuilder<RiderBadgeTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<RiderBadge>(
      where: where?.call(RiderBadge.t),
      orderBy: orderBy?.call(RiderBadge.t),
      orderByList: orderByList?.call(RiderBadge.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [RiderBadge] by its [id] or null if no such row exists.
  Future<RiderBadge?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<RiderBadge>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [RiderBadge]s in the list and returns the inserted rows.
  ///
  /// The returned [RiderBadge]s will have their `id` fields set.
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
  Future<List<RiderBadge>> insert(
    _is.DatabaseSession session,
    List<RiderBadge> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<RiderBadge>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [RiderBadge] and returns the inserted row.
  ///
  /// The returned [RiderBadge] will have its `id` field set.
  Future<RiderBadge> insertRow(
    _is.DatabaseSession session,
    RiderBadge row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<RiderBadge>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [RiderBadge]s in the list and returns the resulting rows.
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
  /// The returned [RiderBadge]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RiderBadge>> upsert(
    _is.DatabaseSession session,
    List<RiderBadge> rows, {
    required _is.ColumnSelections<RiderBadgeTable> conflictColumns,
    _is.ColumnSelections<RiderBadgeTable>? updateColumns,
    _is.WhereExpressionBuilder<RiderBadgeTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<RiderBadge>(
      rows,
      conflictColumns: conflictColumns(RiderBadge.t),
      updateColumns: updateColumns?.call(RiderBadge.t),
      updateWhere: updateWhere?.call(RiderBadge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [RiderBadge] and returns the resulting row.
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
  /// The returned [RiderBadge] will have its `id` field set.
  Future<RiderBadge?> upsertRow(
    _is.DatabaseSession session,
    RiderBadge row, {
    required _is.ColumnSelections<RiderBadgeTable> conflictColumns,
    _is.ColumnSelections<RiderBadgeTable>? updateColumns,
    _is.WhereExpressionBuilder<RiderBadgeTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<RiderBadge>(
      row,
      conflictColumns: conflictColumns(RiderBadge.t),
      updateColumns: updateColumns?.call(RiderBadge.t),
      updateWhere: updateWhere?.call(RiderBadge.t),
      transaction: transaction,
    );
  }

  /// Updates all [RiderBadge]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RiderBadge>> update(
    _is.DatabaseSession session,
    List<RiderBadge> rows, {
    _is.ColumnSelections<RiderBadgeTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<RiderBadge>(
      rows,
      columns: columns?.call(RiderBadge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [RiderBadge]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<RiderBadge> updateRow(
    _is.DatabaseSession session,
    RiderBadge row, {
    _is.ColumnSelections<RiderBadgeTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<RiderBadge>(
      row,
      columns: columns?.call(RiderBadge.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RiderBadge] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<RiderBadge?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<RiderBadgeUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<RiderBadge>(
      id,
      columnValues: columnValues(RiderBadge.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [RiderBadge]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RiderBadge>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RiderBadgeUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<RiderBadgeTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RiderBadgeTable>? orderBy,
    _is.OrderByListBuilder<RiderBadgeTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<RiderBadge>(
      columnValues: columnValues(RiderBadge.t.updateTable),
      where: where(RiderBadge.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RiderBadge.t),
      orderByList: orderByList?.call(RiderBadge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [RiderBadge]s in the list and returns the deleted rows.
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
  Future<List<RiderBadge>> delete(
    _is.DatabaseSession session,
    List<RiderBadge> rows, {
    _is.OrderByBuilder<RiderBadgeTable>? orderBy,
    _is.OrderByListBuilder<RiderBadgeTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<RiderBadge>(
      rows,
      orderBy: orderBy?.call(RiderBadge.t),
      orderByList: orderByList?.call(RiderBadge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [RiderBadge].
  Future<RiderBadge> deleteRow(
    _is.DatabaseSession session,
    RiderBadge row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<RiderBadge>(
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
  Future<List<RiderBadge>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RiderBadgeTable> where,
    _is.OrderByBuilder<RiderBadgeTable>? orderBy,
    _is.OrderByListBuilder<RiderBadgeTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<RiderBadge>(
      where: where(RiderBadge.t),
      orderBy: orderBy?.call(RiderBadge.t),
      orderByList: orderByList?.call(RiderBadge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RiderBadgeTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<RiderBadge>(
      where: where?.call(RiderBadge.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [RiderBadge] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RiderBadgeTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<RiderBadge>(
      where: where(RiderBadge.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
