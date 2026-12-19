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

/// A seat request on a scheduled (one-time) trip. The requester and the
/// owner hold plans with opposite roles on the same date.
/// status: pending | accepted | declined | cancelled
abstract class TripRequest
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  TripRequest._({
    this.id,
    required this.requesterId,
    required this.requesterPlanId,
    required this.ownerId,
    required this.ownerPlanId,
    required this.status,
    required this.createdAt,
    this.requesterName,
    this.ownerName,
  });

  factory TripRequest({
    int? id,
    required int requesterId,
    required int requesterPlanId,
    required int ownerId,
    required int ownerPlanId,
    required String status,
    required DateTime createdAt,
    String? requesterName,
    String? ownerName,
  }) = _TripRequestImpl;

  factory TripRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return TripRequest(
      id: jsonSerialization['id'] as int?,
      requesterId: jsonSerialization['requesterId'] as int,
      requesterPlanId: jsonSerialization['requesterPlanId'] as int,
      ownerId: jsonSerialization['ownerId'] as int,
      ownerPlanId: jsonSerialization['ownerPlanId'] as int,
      status: jsonSerialization['status'] as String,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      requesterName: jsonSerialization['requesterName'] as String?,
      ownerName: jsonSerialization['ownerName'] as String?,
    );
  }

  static final t = TripRequestTable();

  static const db = TripRequestRepository._();

  @override
  int? id;

  int requesterId;

  int requesterPlanId;

  int ownerId;

  int ownerPlanId;

  String status;

  DateTime createdAt;

  String? requesterName;

  String? ownerName;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [TripRequest]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  TripRequest copyWith({
    int? id,
    int? requesterId,
    int? requesterPlanId,
    int? ownerId,
    int? ownerPlanId,
    String? status,
    DateTime? createdAt,
    String? requesterName,
    String? ownerName,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TripRequest',
      if (id != null) 'id': id,
      'requesterId': requesterId,
      'requesterPlanId': requesterPlanId,
      'ownerId': ownerId,
      'ownerPlanId': ownerPlanId,
      'status': status,
      'createdAt': createdAt.toJson(),
      if (requesterName != null) 'requesterName': requesterName,
      if (ownerName != null) 'ownerName': ownerName,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TripRequest',
      if (id != null) 'id': id,
      'requesterId': requesterId,
      'requesterPlanId': requesterPlanId,
      'ownerId': ownerId,
      'ownerPlanId': ownerPlanId,
      'status': status,
      'createdAt': createdAt.toJson(),
      if (requesterName != null) 'requesterName': requesterName,
      if (ownerName != null) 'ownerName': ownerName,
    };
  }

  static TripRequestInclude include() {
    return TripRequestInclude._();
  }

  static TripRequestIncludeList includeList({
    _is.WhereExpressionBuilder<TripRequestTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TripRequestTable>? orderBy,
    _is.OrderByListBuilder<TripRequestTable>? orderByList,
    TripRequestInclude? include,
  }) {
    return TripRequestIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(TripRequest.t),
      orderByList: orderByList?.call(TripRequest.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TripRequestImpl extends TripRequest {
  _TripRequestImpl({
    int? id,
    required int requesterId,
    required int requesterPlanId,
    required int ownerId,
    required int ownerPlanId,
    required String status,
    required DateTime createdAt,
    String? requesterName,
    String? ownerName,
  }) : super._(
         id: id,
         requesterId: requesterId,
         requesterPlanId: requesterPlanId,
         ownerId: ownerId,
         ownerPlanId: ownerPlanId,
         status: status,
         createdAt: createdAt,
         requesterName: requesterName,
         ownerName: ownerName,
       );

  /// Returns a shallow copy of this [TripRequest]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  TripRequest copyWith({
    Object? id = _Undefined,
    int? requesterId,
    int? requesterPlanId,
    int? ownerId,
    int? ownerPlanId,
    String? status,
    DateTime? createdAt,
    Object? requesterName = _Undefined,
    Object? ownerName = _Undefined,
  }) {
    return TripRequest(
      id: id is int? ? id : this.id,
      requesterId: requesterId ?? this.requesterId,
      requesterPlanId: requesterPlanId ?? this.requesterPlanId,
      ownerId: ownerId ?? this.ownerId,
      ownerPlanId: ownerPlanId ?? this.ownerPlanId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      requesterName: requesterName is String?
          ? requesterName
          : this.requesterName,
      ownerName: ownerName is String? ? ownerName : this.ownerName,
    );
  }
}

class TripRequestUpdateTable extends _is.UpdateTable<TripRequestTable> {
  TripRequestUpdateTable(super.table);

  _is.ColumnValue<int, int> requesterId(int value) => _is.ColumnValue(
    table.requesterId,
    value,
  );

  _is.ColumnValue<int, int> requesterPlanId(int value) => _is.ColumnValue(
    table.requesterPlanId,
    value,
  );

  _is.ColumnValue<int, int> ownerId(int value) => _is.ColumnValue(
    table.ownerId,
    value,
  );

  _is.ColumnValue<int, int> ownerPlanId(int value) => _is.ColumnValue(
    table.ownerPlanId,
    value,
  );

  _is.ColumnValue<String, String> status(String value) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class TripRequestTable extends _is.Table<int?> {
  TripRequestTable({super.tableRelation}) : super(tableName: 'trip_request') {
    updateTable = TripRequestUpdateTable(this);
    requesterId = _is.ColumnInt(
      'requesterId',
      this,
    );
    requesterPlanId = _is.ColumnInt(
      'requesterPlanId',
      this,
    );
    ownerId = _is.ColumnInt(
      'ownerId',
      this,
    );
    ownerPlanId = _is.ColumnInt(
      'ownerPlanId',
      this,
    );
    status = _is.ColumnString(
      'status',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final TripRequestUpdateTable updateTable;

  late final _is.ColumnInt requesterId;

  late final _is.ColumnInt requesterPlanId;

  late final _is.ColumnInt ownerId;

  late final _is.ColumnInt ownerPlanId;

  late final _is.ColumnString status;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    requesterId,
    requesterPlanId,
    ownerId,
    ownerPlanId,
    status,
    createdAt,
  ];
}

class TripRequestInclude extends _is.IncludeObject {
  TripRequestInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => TripRequest.t;
}

class TripRequestIncludeList extends _is.IncludeList {
  TripRequestIncludeList._({
    _is.WhereExpressionBuilder<TripRequestTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(TripRequest.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => TripRequest.t;
}

class TripRequestRepository {
  const TripRequestRepository._();

  /// Returns a list of [TripRequest]s matching the given query parameters.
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
  Future<List<TripRequest>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TripRequestTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TripRequestTable>? orderBy,
    _is.OrderByListBuilder<TripRequestTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<TripRequest>(
      where: where?.call(TripRequest.t),
      orderBy: orderBy?.call(TripRequest.t),
      orderByList: orderByList?.call(TripRequest.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [TripRequest]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `TripRequest.t`.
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
  _ida.Stream<List<TripRequest>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TripRequestTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TripRequestTable>? orderBy,
    _is.OrderByListBuilder<TripRequestTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<TripRequest>(
      where: where?.call(TripRequest.t),
      orderBy: orderBy?.call(TripRequest.t),
      orderByList: orderByList?.call(TripRequest.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [TripRequest] matching the given query parameters.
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
  Future<TripRequest?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TripRequestTable>? where,
    int? offset,
    _is.OrderByBuilder<TripRequestTable>? orderBy,
    _is.OrderByListBuilder<TripRequestTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<TripRequest>(
      where: where?.call(TripRequest.t),
      orderBy: orderBy?.call(TripRequest.t),
      orderByList: orderByList?.call(TripRequest.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [TripRequest] by its [id] or null if no such row exists.
  Future<TripRequest?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<TripRequest>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [TripRequest]s in the list and returns the inserted rows.
  ///
  /// The returned [TripRequest]s will have their `id` fields set.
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
  Future<List<TripRequest>> insert(
    _is.DatabaseSession session,
    List<TripRequest> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<TripRequest>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [TripRequest] and returns the inserted row.
  ///
  /// The returned [TripRequest] will have its `id` field set.
  Future<TripRequest> insertRow(
    _is.DatabaseSession session,
    TripRequest row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<TripRequest>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [TripRequest]s in the list and returns the resulting rows.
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
  /// The returned [TripRequest]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TripRequest>> upsert(
    _is.DatabaseSession session,
    List<TripRequest> rows, {
    required _is.ColumnSelections<TripRequestTable> conflictColumns,
    _is.ColumnSelections<TripRequestTable>? updateColumns,
    _is.WhereExpressionBuilder<TripRequestTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<TripRequest>(
      rows,
      conflictColumns: conflictColumns(TripRequest.t),
      updateColumns: updateColumns?.call(TripRequest.t),
      updateWhere: updateWhere?.call(TripRequest.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [TripRequest] and returns the resulting row.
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
  /// The returned [TripRequest] will have its `id` field set.
  Future<TripRequest?> upsertRow(
    _is.DatabaseSession session,
    TripRequest row, {
    required _is.ColumnSelections<TripRequestTable> conflictColumns,
    _is.ColumnSelections<TripRequestTable>? updateColumns,
    _is.WhereExpressionBuilder<TripRequestTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<TripRequest>(
      row,
      conflictColumns: conflictColumns(TripRequest.t),
      updateColumns: updateColumns?.call(TripRequest.t),
      updateWhere: updateWhere?.call(TripRequest.t),
      transaction: transaction,
    );
  }

  /// Updates all [TripRequest]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TripRequest>> update(
    _is.DatabaseSession session,
    List<TripRequest> rows, {
    _is.ColumnSelections<TripRequestTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<TripRequest>(
      rows,
      columns: columns?.call(TripRequest.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [TripRequest]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<TripRequest> updateRow(
    _is.DatabaseSession session,
    TripRequest row, {
    _is.ColumnSelections<TripRequestTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<TripRequest>(
      row,
      columns: columns?.call(TripRequest.t),
      transaction: transaction,
    );
  }

  /// Updates a single [TripRequest] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<TripRequest?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<TripRequestUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<TripRequest>(
      id,
      columnValues: columnValues(TripRequest.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [TripRequest]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TripRequest>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<TripRequestUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<TripRequestTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TripRequestTable>? orderBy,
    _is.OrderByListBuilder<TripRequestTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<TripRequest>(
      columnValues: columnValues(TripRequest.t.updateTable),
      where: where(TripRequest.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(TripRequest.t),
      orderByList: orderByList?.call(TripRequest.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [TripRequest]s in the list and returns the deleted rows.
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
  Future<List<TripRequest>> delete(
    _is.DatabaseSession session,
    List<TripRequest> rows, {
    _is.OrderByBuilder<TripRequestTable>? orderBy,
    _is.OrderByListBuilder<TripRequestTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<TripRequest>(
      rows,
      orderBy: orderBy?.call(TripRequest.t),
      orderByList: orderByList?.call(TripRequest.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [TripRequest].
  Future<TripRequest> deleteRow(
    _is.DatabaseSession session,
    TripRequest row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<TripRequest>(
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
  Future<List<TripRequest>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<TripRequestTable> where,
    _is.OrderByBuilder<TripRequestTable>? orderBy,
    _is.OrderByListBuilder<TripRequestTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<TripRequest>(
      where: where(TripRequest.t),
      orderBy: orderBy?.call(TripRequest.t),
      orderByList: orderByList?.call(TripRequest.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TripRequestTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<TripRequest>(
      where: where?.call(TripRequest.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [TripRequest] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<TripRequestTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<TripRequest>(
      where: where(TripRequest.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
