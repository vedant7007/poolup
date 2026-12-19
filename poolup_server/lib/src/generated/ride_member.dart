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
import 'member_status.dart' as _iolegqnm;

abstract class RideMember
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  RideMember._({
    this.id,
    required this.rideId,
    required this.riderId,
    required this.status,
    this.checkedInAt,
    this.confirmedVia,
  });

  factory RideMember({
    int? id,
    required int rideId,
    required int riderId,
    required _iolegqnm.MemberStatus status,
    DateTime? checkedInAt,
    String? confirmedVia,
  }) = _RideMemberImpl;

  factory RideMember.fromJson(Map<String, dynamic> jsonSerialization) {
    return RideMember(
      id: jsonSerialization['id'] as int?,
      rideId: jsonSerialization['rideId'] as int,
      riderId: jsonSerialization['riderId'] as int,
      status: _iolegqnm.MemberStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      checkedInAt: jsonSerialization['checkedInAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['checkedInAt'],
            ),
      confirmedVia: jsonSerialization['confirmedVia'] as String?,
    );
  }

  static final t = RideMemberTable();

  static const db = RideMemberRepository._();

  @override
  int? id;

  int rideId;

  int riderId;

  _iolegqnm.MemberStatus status;

  DateTime? checkedInAt;

  String? confirmedVia;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [RideMember]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RideMember copyWith({
    int? id,
    int? rideId,
    int? riderId,
    _iolegqnm.MemberStatus? status,
    DateTime? checkedInAt = const _is.$UndefinedDateTime(),
    String? confirmedVia,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RideMember',
      if (id != null) 'id': id,
      'rideId': rideId,
      'riderId': riderId,
      'status': status.toJson(),
      if (checkedInAt != null) 'checkedInAt': checkedInAt?.toJson(),
      if (confirmedVia != null) 'confirmedVia': confirmedVia,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RideMember',
      if (id != null) 'id': id,
      'rideId': rideId,
      'riderId': riderId,
      'status': status.toJson(),
      if (checkedInAt != null) 'checkedInAt': checkedInAt?.toJson(),
      if (confirmedVia != null) 'confirmedVia': confirmedVia,
    };
  }

  static RideMemberInclude include() {
    return RideMemberInclude._();
  }

  static RideMemberIncludeList includeList({
    _is.WhereExpressionBuilder<RideMemberTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RideMemberTable>? orderBy,
    _is.OrderByListBuilder<RideMemberTable>? orderByList,
    RideMemberInclude? include,
  }) {
    return RideMemberIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RideMember.t),
      orderByList: orderByList?.call(RideMember.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RideMemberImpl extends RideMember {
  _RideMemberImpl({
    int? id,
    required int rideId,
    required int riderId,
    required _iolegqnm.MemberStatus status,
    DateTime? checkedInAt,
    String? confirmedVia,
  }) : super._(
         id: id,
         rideId: rideId,
         riderId: riderId,
         status: status,
         checkedInAt: checkedInAt,
         confirmedVia: confirmedVia,
       );

  /// Returns a shallow copy of this [RideMember]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RideMember copyWith({
    Object? id = _Undefined,
    int? rideId,
    int? riderId,
    _iolegqnm.MemberStatus? status,
    DateTime? checkedInAt = const _is.$UndefinedDateTime(),
    Object? confirmedVia = _Undefined,
  }) {
    return RideMember(
      id: id is int? ? id : this.id,
      rideId: rideId ?? this.rideId,
      riderId: riderId ?? this.riderId,
      status: status ?? this.status,
      checkedInAt: checkedInAt is _is.UndefinedSentinel
          ? this.checkedInAt
          : checkedInAt,
      confirmedVia: confirmedVia is String? ? confirmedVia : this.confirmedVia,
    );
  }
}

class RideMemberUpdateTable extends _is.UpdateTable<RideMemberTable> {
  RideMemberUpdateTable(super.table);

  _is.ColumnValue<int, int> rideId(int value) => _is.ColumnValue(
    table.rideId,
    value,
  );

  _is.ColumnValue<int, int> riderId(int value) => _is.ColumnValue(
    table.riderId,
    value,
  );

  _is.ColumnValue<_iolegqnm.MemberStatus, _iolegqnm.MemberStatus> status(
    _iolegqnm.MemberStatus value,
  ) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> checkedInAt(DateTime? value) =>
      _is.ColumnValue(
        table.checkedInAt,
        value,
      );

  _is.ColumnValue<String, String> confirmedVia(String? value) =>
      _is.ColumnValue(
        table.confirmedVia,
        value,
      );
}

class RideMemberTable extends _is.Table<int?> {
  RideMemberTable({super.tableRelation}) : super(tableName: 'ride_member') {
    updateTable = RideMemberUpdateTable(this);
    rideId = _is.ColumnInt(
      'rideId',
      this,
    );
    riderId = _is.ColumnInt(
      'riderId',
      this,
    );
    status = _is.ColumnEnum(
      'status',
      this,
      _is.EnumSerialization.byName,
    );
    checkedInAt = _is.ColumnDateTime(
      'checkedInAt',
      this,
    );
    confirmedVia = _is.ColumnString(
      'confirmedVia',
      this,
    );
  }

  late final RideMemberUpdateTable updateTable;

  late final _is.ColumnInt rideId;

  late final _is.ColumnInt riderId;

  late final _is.ColumnEnum<_iolegqnm.MemberStatus> status;

  late final _is.ColumnDateTime checkedInAt;

  late final _is.ColumnString confirmedVia;

  @override
  List<_is.Column> get columns => [
    id,
    rideId,
    riderId,
    status,
    checkedInAt,
    confirmedVia,
  ];
}

class RideMemberInclude extends _is.IncludeObject {
  RideMemberInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => RideMember.t;
}

class RideMemberIncludeList extends _is.IncludeList {
  RideMemberIncludeList._({
    _is.WhereExpressionBuilder<RideMemberTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(RideMember.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => RideMember.t;
}

class RideMemberRepository {
  const RideMemberRepository._();

  /// Returns a list of [RideMember]s matching the given query parameters.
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
  Future<List<RideMember>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RideMemberTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RideMemberTable>? orderBy,
    _is.OrderByListBuilder<RideMemberTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<RideMember>(
      where: where?.call(RideMember.t),
      orderBy: orderBy?.call(RideMember.t),
      orderByList: orderByList?.call(RideMember.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [RideMember]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `RideMember.t`.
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
  _ida.Stream<List<RideMember>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RideMemberTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RideMemberTable>? orderBy,
    _is.OrderByListBuilder<RideMemberTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<RideMember>(
      where: where?.call(RideMember.t),
      orderBy: orderBy?.call(RideMember.t),
      orderByList: orderByList?.call(RideMember.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [RideMember] matching the given query parameters.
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
  Future<RideMember?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RideMemberTable>? where,
    int? offset,
    _is.OrderByBuilder<RideMemberTable>? orderBy,
    _is.OrderByListBuilder<RideMemberTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<RideMember>(
      where: where?.call(RideMember.t),
      orderBy: orderBy?.call(RideMember.t),
      orderByList: orderByList?.call(RideMember.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [RideMember] by its [id] or null if no such row exists.
  Future<RideMember?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<RideMember>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [RideMember]s in the list and returns the inserted rows.
  ///
  /// The returned [RideMember]s will have their `id` fields set.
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
  Future<List<RideMember>> insert(
    _is.DatabaseSession session,
    List<RideMember> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<RideMember>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [RideMember] and returns the inserted row.
  ///
  /// The returned [RideMember] will have its `id` field set.
  Future<RideMember> insertRow(
    _is.DatabaseSession session,
    RideMember row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<RideMember>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [RideMember]s in the list and returns the resulting rows.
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
  /// The returned [RideMember]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RideMember>> upsert(
    _is.DatabaseSession session,
    List<RideMember> rows, {
    required _is.ColumnSelections<RideMemberTable> conflictColumns,
    _is.ColumnSelections<RideMemberTable>? updateColumns,
    _is.WhereExpressionBuilder<RideMemberTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<RideMember>(
      rows,
      conflictColumns: conflictColumns(RideMember.t),
      updateColumns: updateColumns?.call(RideMember.t),
      updateWhere: updateWhere?.call(RideMember.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [RideMember] and returns the resulting row.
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
  /// The returned [RideMember] will have its `id` field set.
  Future<RideMember?> upsertRow(
    _is.DatabaseSession session,
    RideMember row, {
    required _is.ColumnSelections<RideMemberTable> conflictColumns,
    _is.ColumnSelections<RideMemberTable>? updateColumns,
    _is.WhereExpressionBuilder<RideMemberTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<RideMember>(
      row,
      conflictColumns: conflictColumns(RideMember.t),
      updateColumns: updateColumns?.call(RideMember.t),
      updateWhere: updateWhere?.call(RideMember.t),
      transaction: transaction,
    );
  }

  /// Updates all [RideMember]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RideMember>> update(
    _is.DatabaseSession session,
    List<RideMember> rows, {
    _is.ColumnSelections<RideMemberTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<RideMember>(
      rows,
      columns: columns?.call(RideMember.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [RideMember]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<RideMember> updateRow(
    _is.DatabaseSession session,
    RideMember row, {
    _is.ColumnSelections<RideMemberTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<RideMember>(
      row,
      columns: columns?.call(RideMember.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RideMember] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<RideMember?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<RideMemberUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<RideMember>(
      id,
      columnValues: columnValues(RideMember.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [RideMember]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RideMember>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RideMemberUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<RideMemberTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RideMemberTable>? orderBy,
    _is.OrderByListBuilder<RideMemberTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<RideMember>(
      columnValues: columnValues(RideMember.t.updateTable),
      where: where(RideMember.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RideMember.t),
      orderByList: orderByList?.call(RideMember.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [RideMember]s in the list and returns the deleted rows.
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
  Future<List<RideMember>> delete(
    _is.DatabaseSession session,
    List<RideMember> rows, {
    _is.OrderByBuilder<RideMemberTable>? orderBy,
    _is.OrderByListBuilder<RideMemberTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<RideMember>(
      rows,
      orderBy: orderBy?.call(RideMember.t),
      orderByList: orderByList?.call(RideMember.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [RideMember].
  Future<RideMember> deleteRow(
    _is.DatabaseSession session,
    RideMember row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<RideMember>(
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
  Future<List<RideMember>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RideMemberTable> where,
    _is.OrderByBuilder<RideMemberTable>? orderBy,
    _is.OrderByListBuilder<RideMemberTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<RideMember>(
      where: where(RideMember.t),
      orderBy: orderBy?.call(RideMember.t),
      orderByList: orderByList?.call(RideMember.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RideMemberTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<RideMember>(
      where: where?.call(RideMember.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [RideMember] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RideMemberTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<RideMember>(
      where: where(RideMember.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
