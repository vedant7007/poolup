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
import 'package:poolup_server/src/generated/protocol.dart' as _iju8kcvb;
import 'package:serverpod/serverpod.dart' as _is;

abstract class Crew implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Crew._({
    this.id,
    required this.name,
    required this.driverId,
    required this.planId,
    required this.memberIds,
    int? streak,
    int? bestStreak,
    this.lastCompletedDate,
    bool? active,
  }) : streak = streak ?? 0,
       bestStreak = bestStreak ?? 0,
       active = active ?? true;

  factory Crew({
    int? id,
    required String name,
    required int driverId,
    required int planId,
    required List<int> memberIds,
    int? streak,
    int? bestStreak,
    DateTime? lastCompletedDate,
    bool? active,
  }) = _CrewImpl;

  factory Crew.fromJson(Map<String, dynamic> jsonSerialization) {
    return Crew(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      driverId: jsonSerialization['driverId'] as int,
      planId: jsonSerialization['planId'] as int,
      memberIds: _iju8kcvb.Protocol().deserialize<List<int>>(
        jsonSerialization['memberIds'],
      ),
      streak: jsonSerialization['streak'] as int?,
      bestStreak: jsonSerialization['bestStreak'] as int?,
      lastCompletedDate: jsonSerialization['lastCompletedDate'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['lastCompletedDate'],
            ),
      active: jsonSerialization['active'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['active']),
    );
  }

  static final t = CrewTable();

  static const db = CrewRepository._();

  @override
  int? id;

  String name;

  int driverId;

  int planId;

  List<int> memberIds;

  int streak;

  int bestStreak;

  DateTime? lastCompletedDate;

  bool active;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Crew]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Crew copyWith({
    int? id,
    String? name,
    int? driverId,
    int? planId,
    List<int>? memberIds,
    int? streak,
    int? bestStreak,
    DateTime? lastCompletedDate = const _is.$UndefinedDateTime(),
    bool? active,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Crew',
      if (id != null) 'id': id,
      'name': name,
      'driverId': driverId,
      'planId': planId,
      'memberIds': memberIds.toJson(),
      'streak': streak,
      'bestStreak': bestStreak,
      if (lastCompletedDate != null)
        'lastCompletedDate': lastCompletedDate?.toJson(),
      'active': active,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Crew',
      if (id != null) 'id': id,
      'name': name,
      'driverId': driverId,
      'planId': planId,
      'memberIds': memberIds.toJson(),
      'streak': streak,
      'bestStreak': bestStreak,
      if (lastCompletedDate != null)
        'lastCompletedDate': lastCompletedDate?.toJson(),
      'active': active,
    };
  }

  static CrewInclude include() {
    return CrewInclude._();
  }

  static CrewIncludeList includeList({
    _is.WhereExpressionBuilder<CrewTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CrewTable>? orderBy,
    _is.OrderByListBuilder<CrewTable>? orderByList,
    CrewInclude? include,
  }) {
    return CrewIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Crew.t),
      orderByList: orderByList?.call(Crew.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CrewImpl extends Crew {
  _CrewImpl({
    int? id,
    required String name,
    required int driverId,
    required int planId,
    required List<int> memberIds,
    int? streak,
    int? bestStreak,
    DateTime? lastCompletedDate,
    bool? active,
  }) : super._(
         id: id,
         name: name,
         driverId: driverId,
         planId: planId,
         memberIds: memberIds,
         streak: streak,
         bestStreak: bestStreak,
         lastCompletedDate: lastCompletedDate,
         active: active,
       );

  /// Returns a shallow copy of this [Crew]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Crew copyWith({
    Object? id = _Undefined,
    String? name,
    int? driverId,
    int? planId,
    List<int>? memberIds,
    int? streak,
    int? bestStreak,
    DateTime? lastCompletedDate = const _is.$UndefinedDateTime(),
    bool? active,
  }) {
    return Crew(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      driverId: driverId ?? this.driverId,
      planId: planId ?? this.planId,
      memberIds: memberIds ?? this.memberIds.map((e0) => e0).toList(),
      streak: streak ?? this.streak,
      bestStreak: bestStreak ?? this.bestStreak,
      lastCompletedDate: lastCompletedDate is _is.UndefinedSentinel
          ? this.lastCompletedDate
          : lastCompletedDate,
      active: active ?? this.active,
    );
  }
}

class CrewUpdateTable extends _is.UpdateTable<CrewTable> {
  CrewUpdateTable(super.table);

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<int, int> driverId(int value) => _is.ColumnValue(
    table.driverId,
    value,
  );

  _is.ColumnValue<int, int> planId(int value) => _is.ColumnValue(
    table.planId,
    value,
  );

  _is.ColumnValue<List<int>, List<int>> memberIds(List<int> value) =>
      _is.ColumnValue(
        table.memberIds,
        value,
      );

  _is.ColumnValue<int, int> streak(int value) => _is.ColumnValue(
    table.streak,
    value,
  );

  _is.ColumnValue<int, int> bestStreak(int value) => _is.ColumnValue(
    table.bestStreak,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> lastCompletedDate(DateTime? value) =>
      _is.ColumnValue(
        table.lastCompletedDate,
        value,
      );

  _is.ColumnValue<bool, bool> active(bool value) => _is.ColumnValue(
    table.active,
    value,
  );
}

class CrewTable extends _is.Table<int?> {
  CrewTable({super.tableRelation}) : super(tableName: 'crew') {
    updateTable = CrewUpdateTable(this);
    name = _is.ColumnString(
      'name',
      this,
    );
    driverId = _is.ColumnInt(
      'driverId',
      this,
    );
    planId = _is.ColumnInt(
      'planId',
      this,
    );
    memberIds = _is.ColumnSerializable<List<int>>(
      'memberIds',
      this,
    );
    streak = _is.ColumnInt(
      'streak',
      this,
      hasDefault: true,
    );
    bestStreak = _is.ColumnInt(
      'bestStreak',
      this,
      hasDefault: true,
    );
    lastCompletedDate = _is.ColumnDateTime(
      'lastCompletedDate',
      this,
    );
    active = _is.ColumnBool(
      'active',
      this,
      hasDefault: true,
    );
  }

  late final CrewUpdateTable updateTable;

  late final _is.ColumnString name;

  late final _is.ColumnInt driverId;

  late final _is.ColumnInt planId;

  late final _is.ColumnSerializable<List<int>> memberIds;

  late final _is.ColumnInt streak;

  late final _is.ColumnInt bestStreak;

  late final _is.ColumnDateTime lastCompletedDate;

  late final _is.ColumnBool active;

  @override
  List<_is.Column> get columns => [
    id,
    name,
    driverId,
    planId,
    memberIds,
    streak,
    bestStreak,
    lastCompletedDate,
    active,
  ];
}

class CrewInclude extends _is.IncludeObject {
  CrewInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Crew.t;
}

class CrewIncludeList extends _is.IncludeList {
  CrewIncludeList._({
    _is.WhereExpressionBuilder<CrewTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Crew.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Crew.t;
}

class CrewRepository {
  const CrewRepository._();

  /// Returns a list of [Crew]s matching the given query parameters.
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
  Future<List<Crew>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CrewTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CrewTable>? orderBy,
    _is.OrderByListBuilder<CrewTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Crew>(
      where: where?.call(Crew.t),
      orderBy: orderBy?.call(Crew.t),
      orderByList: orderByList?.call(Crew.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Crew]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Crew.t`.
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
  _ida.Stream<List<Crew>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CrewTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CrewTable>? orderBy,
    _is.OrderByListBuilder<CrewTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Crew>(
      where: where?.call(Crew.t),
      orderBy: orderBy?.call(Crew.t),
      orderByList: orderByList?.call(Crew.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Crew] matching the given query parameters.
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
  Future<Crew?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CrewTable>? where,
    int? offset,
    _is.OrderByBuilder<CrewTable>? orderBy,
    _is.OrderByListBuilder<CrewTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Crew>(
      where: where?.call(Crew.t),
      orderBy: orderBy?.call(Crew.t),
      orderByList: orderByList?.call(Crew.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Crew] by its [id] or null if no such row exists.
  Future<Crew?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Crew>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Crew]s in the list and returns the inserted rows.
  ///
  /// The returned [Crew]s will have their `id` fields set.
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
  Future<List<Crew>> insert(
    _is.DatabaseSession session,
    List<Crew> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Crew>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Crew] and returns the inserted row.
  ///
  /// The returned [Crew] will have its `id` field set.
  Future<Crew> insertRow(
    _is.DatabaseSession session,
    Crew row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Crew>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Crew]s in the list and returns the resulting rows.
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
  /// The returned [Crew]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Crew>> upsert(
    _is.DatabaseSession session,
    List<Crew> rows, {
    required _is.ColumnSelections<CrewTable> conflictColumns,
    _is.ColumnSelections<CrewTable>? updateColumns,
    _is.WhereExpressionBuilder<CrewTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Crew>(
      rows,
      conflictColumns: conflictColumns(Crew.t),
      updateColumns: updateColumns?.call(Crew.t),
      updateWhere: updateWhere?.call(Crew.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Crew] and returns the resulting row.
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
  /// The returned [Crew] will have its `id` field set.
  Future<Crew?> upsertRow(
    _is.DatabaseSession session,
    Crew row, {
    required _is.ColumnSelections<CrewTable> conflictColumns,
    _is.ColumnSelections<CrewTable>? updateColumns,
    _is.WhereExpressionBuilder<CrewTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Crew>(
      row,
      conflictColumns: conflictColumns(Crew.t),
      updateColumns: updateColumns?.call(Crew.t),
      updateWhere: updateWhere?.call(Crew.t),
      transaction: transaction,
    );
  }

  /// Updates all [Crew]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Crew>> update(
    _is.DatabaseSession session,
    List<Crew> rows, {
    _is.ColumnSelections<CrewTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Crew>(
      rows,
      columns: columns?.call(Crew.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Crew]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Crew> updateRow(
    _is.DatabaseSession session,
    Crew row, {
    _is.ColumnSelections<CrewTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Crew>(
      row,
      columns: columns?.call(Crew.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Crew] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Crew?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<CrewUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Crew>(
      id,
      columnValues: columnValues(Crew.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Crew]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Crew>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<CrewUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<CrewTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CrewTable>? orderBy,
    _is.OrderByListBuilder<CrewTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Crew>(
      columnValues: columnValues(Crew.t.updateTable),
      where: where(Crew.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Crew.t),
      orderByList: orderByList?.call(Crew.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Crew]s in the list and returns the deleted rows.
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
  Future<List<Crew>> delete(
    _is.DatabaseSession session,
    List<Crew> rows, {
    _is.OrderByBuilder<CrewTable>? orderBy,
    _is.OrderByListBuilder<CrewTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Crew>(
      rows,
      orderBy: orderBy?.call(Crew.t),
      orderByList: orderByList?.call(Crew.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Crew].
  Future<Crew> deleteRow(
    _is.DatabaseSession session,
    Crew row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Crew>(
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
  Future<List<Crew>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CrewTable> where,
    _is.OrderByBuilder<CrewTable>? orderBy,
    _is.OrderByListBuilder<CrewTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Crew>(
      where: where(Crew.t),
      orderBy: orderBy?.call(Crew.t),
      orderByList: orderByList?.call(Crew.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CrewTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Crew>(
      where: where?.call(Crew.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Crew] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CrewTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Crew>(
      where: where(Crew.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
