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
import 'split_status.dart' as _iq9ucdy6;

abstract class Split implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Split._({
    this.id,
    required this.rideId,
    required this.payerId,
    required this.payeeId,
    required this.amount,
    required this.status,
    required this.upiLink,
    this.paidAt,
  });

  factory Split({
    int? id,
    required int rideId,
    required int payerId,
    required int payeeId,
    required double amount,
    required _iq9ucdy6.SplitStatus status,
    required String upiLink,
    DateTime? paidAt,
  }) = _SplitImpl;

  factory Split.fromJson(Map<String, dynamic> jsonSerialization) {
    return Split(
      id: jsonSerialization['id'] as int?,
      rideId: jsonSerialization['rideId'] as int,
      payerId: jsonSerialization['payerId'] as int,
      payeeId: jsonSerialization['payeeId'] as int,
      amount: (jsonSerialization['amount'] as num).toDouble(),
      status: _iq9ucdy6.SplitStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      upiLink: jsonSerialization['upiLink'] as String,
      paidAt: jsonSerialization['paidAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['paidAt']),
    );
  }

  static final t = SplitTable();

  static const db = SplitRepository._();

  @override
  int? id;

  int rideId;

  int payerId;

  int payeeId;

  double amount;

  _iq9ucdy6.SplitStatus status;

  String upiLink;

  DateTime? paidAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Split]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Split copyWith({
    int? id,
    int? rideId,
    int? payerId,
    int? payeeId,
    double? amount,
    _iq9ucdy6.SplitStatus? status,
    String? upiLink,
    DateTime? paidAt = const _is.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Split',
      if (id != null) 'id': id,
      'rideId': rideId,
      'payerId': payerId,
      'payeeId': payeeId,
      'amount': amount,
      'status': status.toJson(),
      'upiLink': upiLink,
      if (paidAt != null) 'paidAt': paidAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Split',
      if (id != null) 'id': id,
      'rideId': rideId,
      'payerId': payerId,
      'payeeId': payeeId,
      'amount': amount,
      'status': status.toJson(),
      'upiLink': upiLink,
      if (paidAt != null) 'paidAt': paidAt?.toJson(),
    };
  }

  static SplitInclude include() {
    return SplitInclude._();
  }

  static SplitIncludeList includeList({
    _is.WhereExpressionBuilder<SplitTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SplitTable>? orderBy,
    _is.OrderByListBuilder<SplitTable>? orderByList,
    SplitInclude? include,
  }) {
    return SplitIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Split.t),
      orderByList: orderByList?.call(Split.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SplitImpl extends Split {
  _SplitImpl({
    int? id,
    required int rideId,
    required int payerId,
    required int payeeId,
    required double amount,
    required _iq9ucdy6.SplitStatus status,
    required String upiLink,
    DateTime? paidAt,
  }) : super._(
         id: id,
         rideId: rideId,
         payerId: payerId,
         payeeId: payeeId,
         amount: amount,
         status: status,
         upiLink: upiLink,
         paidAt: paidAt,
       );

  /// Returns a shallow copy of this [Split]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Split copyWith({
    Object? id = _Undefined,
    int? rideId,
    int? payerId,
    int? payeeId,
    double? amount,
    _iq9ucdy6.SplitStatus? status,
    String? upiLink,
    DateTime? paidAt = const _is.$UndefinedDateTime(),
  }) {
    return Split(
      id: id is int? ? id : this.id,
      rideId: rideId ?? this.rideId,
      payerId: payerId ?? this.payerId,
      payeeId: payeeId ?? this.payeeId,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      upiLink: upiLink ?? this.upiLink,
      paidAt: paidAt is _is.UndefinedSentinel ? this.paidAt : paidAt,
    );
  }
}

class SplitUpdateTable extends _is.UpdateTable<SplitTable> {
  SplitUpdateTable(super.table);

  _is.ColumnValue<int, int> rideId(int value) => _is.ColumnValue(
    table.rideId,
    value,
  );

  _is.ColumnValue<int, int> payerId(int value) => _is.ColumnValue(
    table.payerId,
    value,
  );

  _is.ColumnValue<int, int> payeeId(int value) => _is.ColumnValue(
    table.payeeId,
    value,
  );

  _is.ColumnValue<double, double> amount(double value) => _is.ColumnValue(
    table.amount,
    value,
  );

  _is.ColumnValue<_iq9ucdy6.SplitStatus, _iq9ucdy6.SplitStatus> status(
    _iq9ucdy6.SplitStatus value,
  ) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<String, String> upiLink(String value) => _is.ColumnValue(
    table.upiLink,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> paidAt(DateTime? value) =>
      _is.ColumnValue(
        table.paidAt,
        value,
      );
}

class SplitTable extends _is.Table<int?> {
  SplitTable({super.tableRelation}) : super(tableName: 'split') {
    updateTable = SplitUpdateTable(this);
    rideId = _is.ColumnInt(
      'rideId',
      this,
    );
    payerId = _is.ColumnInt(
      'payerId',
      this,
    );
    payeeId = _is.ColumnInt(
      'payeeId',
      this,
    );
    amount = _is.ColumnDouble(
      'amount',
      this,
    );
    status = _is.ColumnEnum(
      'status',
      this,
      _is.EnumSerialization.byName,
    );
    upiLink = _is.ColumnString(
      'upiLink',
      this,
    );
    paidAt = _is.ColumnDateTime(
      'paidAt',
      this,
    );
  }

  late final SplitUpdateTable updateTable;

  late final _is.ColumnInt rideId;

  late final _is.ColumnInt payerId;

  late final _is.ColumnInt payeeId;

  late final _is.ColumnDouble amount;

  late final _is.ColumnEnum<_iq9ucdy6.SplitStatus> status;

  late final _is.ColumnString upiLink;

  late final _is.ColumnDateTime paidAt;

  @override
  List<_is.Column> get columns => [
    id,
    rideId,
    payerId,
    payeeId,
    amount,
    status,
    upiLink,
    paidAt,
  ];
}

class SplitInclude extends _is.IncludeObject {
  SplitInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Split.t;
}

class SplitIncludeList extends _is.IncludeList {
  SplitIncludeList._({
    _is.WhereExpressionBuilder<SplitTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Split.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Split.t;
}

class SplitRepository {
  const SplitRepository._();

  /// Returns a list of [Split]s matching the given query parameters.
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
  Future<List<Split>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SplitTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SplitTable>? orderBy,
    _is.OrderByListBuilder<SplitTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Split>(
      where: where?.call(Split.t),
      orderBy: orderBy?.call(Split.t),
      orderByList: orderByList?.call(Split.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Split]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Split.t`.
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
  _ida.Stream<List<Split>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SplitTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SplitTable>? orderBy,
    _is.OrderByListBuilder<SplitTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Split>(
      where: where?.call(Split.t),
      orderBy: orderBy?.call(Split.t),
      orderByList: orderByList?.call(Split.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Split] matching the given query parameters.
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
  Future<Split?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SplitTable>? where,
    int? offset,
    _is.OrderByBuilder<SplitTable>? orderBy,
    _is.OrderByListBuilder<SplitTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Split>(
      where: where?.call(Split.t),
      orderBy: orderBy?.call(Split.t),
      orderByList: orderByList?.call(Split.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Split] by its [id] or null if no such row exists.
  Future<Split?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Split>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Split]s in the list and returns the inserted rows.
  ///
  /// The returned [Split]s will have their `id` fields set.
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
  Future<List<Split>> insert(
    _is.DatabaseSession session,
    List<Split> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Split>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Split] and returns the inserted row.
  ///
  /// The returned [Split] will have its `id` field set.
  Future<Split> insertRow(
    _is.DatabaseSession session,
    Split row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Split>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Split]s in the list and returns the resulting rows.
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
  /// The returned [Split]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Split>> upsert(
    _is.DatabaseSession session,
    List<Split> rows, {
    required _is.ColumnSelections<SplitTable> conflictColumns,
    _is.ColumnSelections<SplitTable>? updateColumns,
    _is.WhereExpressionBuilder<SplitTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Split>(
      rows,
      conflictColumns: conflictColumns(Split.t),
      updateColumns: updateColumns?.call(Split.t),
      updateWhere: updateWhere?.call(Split.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Split] and returns the resulting row.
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
  /// The returned [Split] will have its `id` field set.
  Future<Split?> upsertRow(
    _is.DatabaseSession session,
    Split row, {
    required _is.ColumnSelections<SplitTable> conflictColumns,
    _is.ColumnSelections<SplitTable>? updateColumns,
    _is.WhereExpressionBuilder<SplitTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Split>(
      row,
      conflictColumns: conflictColumns(Split.t),
      updateColumns: updateColumns?.call(Split.t),
      updateWhere: updateWhere?.call(Split.t),
      transaction: transaction,
    );
  }

  /// Updates all [Split]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Split>> update(
    _is.DatabaseSession session,
    List<Split> rows, {
    _is.ColumnSelections<SplitTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Split>(
      rows,
      columns: columns?.call(Split.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Split]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Split> updateRow(
    _is.DatabaseSession session,
    Split row, {
    _is.ColumnSelections<SplitTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Split>(
      row,
      columns: columns?.call(Split.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Split] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Split?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<SplitUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Split>(
      id,
      columnValues: columnValues(Split.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Split]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Split>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<SplitUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<SplitTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SplitTable>? orderBy,
    _is.OrderByListBuilder<SplitTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Split>(
      columnValues: columnValues(Split.t.updateTable),
      where: where(Split.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Split.t),
      orderByList: orderByList?.call(Split.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Split]s in the list and returns the deleted rows.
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
  Future<List<Split>> delete(
    _is.DatabaseSession session,
    List<Split> rows, {
    _is.OrderByBuilder<SplitTable>? orderBy,
    _is.OrderByListBuilder<SplitTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Split>(
      rows,
      orderBy: orderBy?.call(Split.t),
      orderByList: orderByList?.call(Split.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Split].
  Future<Split> deleteRow(
    _is.DatabaseSession session,
    Split row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Split>(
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
  Future<List<Split>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SplitTable> where,
    _is.OrderByBuilder<SplitTable>? orderBy,
    _is.OrderByListBuilder<SplitTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Split>(
      where: where(Split.t),
      orderBy: orderBy?.call(Split.t),
      orderByList: orderByList?.call(Split.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SplitTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Split>(
      where: where?.call(Split.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Split] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SplitTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Split>(
      where: where(Split.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
