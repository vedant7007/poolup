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

abstract class Quest implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Quest._({
    this.id,
    required this.code,
    required this.title,
    required this.target,
    required this.rewardPoints,
  });

  factory Quest({
    int? id,
    required String code,
    required String title,
    required int target,
    required int rewardPoints,
  }) = _QuestImpl;

  factory Quest.fromJson(Map<String, dynamic> jsonSerialization) {
    return Quest(
      id: jsonSerialization['id'] as int?,
      code: jsonSerialization['code'] as String,
      title: jsonSerialization['title'] as String,
      target: jsonSerialization['target'] as int,
      rewardPoints: jsonSerialization['rewardPoints'] as int,
    );
  }

  static final t = QuestTable();

  static const db = QuestRepository._();

  @override
  int? id;

  String code;

  String title;

  int target;

  int rewardPoints;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Quest]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Quest copyWith({
    int? id,
    String? code,
    String? title,
    int? target,
    int? rewardPoints,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Quest',
      if (id != null) 'id': id,
      'code': code,
      'title': title,
      'target': target,
      'rewardPoints': rewardPoints,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Quest',
      if (id != null) 'id': id,
      'code': code,
      'title': title,
      'target': target,
      'rewardPoints': rewardPoints,
    };
  }

  static QuestInclude include() {
    return QuestInclude._();
  }

  static QuestIncludeList includeList({
    _is.WhereExpressionBuilder<QuestTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<QuestTable>? orderBy,
    _is.OrderByListBuilder<QuestTable>? orderByList,
    QuestInclude? include,
  }) {
    return QuestIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Quest.t),
      orderByList: orderByList?.call(Quest.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _QuestImpl extends Quest {
  _QuestImpl({
    int? id,
    required String code,
    required String title,
    required int target,
    required int rewardPoints,
  }) : super._(
         id: id,
         code: code,
         title: title,
         target: target,
         rewardPoints: rewardPoints,
       );

  /// Returns a shallow copy of this [Quest]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Quest copyWith({
    Object? id = _Undefined,
    String? code,
    String? title,
    int? target,
    int? rewardPoints,
  }) {
    return Quest(
      id: id is int? ? id : this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      target: target ?? this.target,
      rewardPoints: rewardPoints ?? this.rewardPoints,
    );
  }
}

class QuestUpdateTable extends _is.UpdateTable<QuestTable> {
  QuestUpdateTable(super.table);

  _is.ColumnValue<String, String> code(String value) => _is.ColumnValue(
    table.code,
    value,
  );

  _is.ColumnValue<String, String> title(String value) => _is.ColumnValue(
    table.title,
    value,
  );

  _is.ColumnValue<int, int> target(int value) => _is.ColumnValue(
    table.target,
    value,
  );

  _is.ColumnValue<int, int> rewardPoints(int value) => _is.ColumnValue(
    table.rewardPoints,
    value,
  );
}

class QuestTable extends _is.Table<int?> {
  QuestTable({super.tableRelation}) : super(tableName: 'quest') {
    updateTable = QuestUpdateTable(this);
    code = _is.ColumnString(
      'code',
      this,
    );
    title = _is.ColumnString(
      'title',
      this,
    );
    target = _is.ColumnInt(
      'target',
      this,
    );
    rewardPoints = _is.ColumnInt(
      'rewardPoints',
      this,
    );
  }

  late final QuestUpdateTable updateTable;

  late final _is.ColumnString code;

  late final _is.ColumnString title;

  late final _is.ColumnInt target;

  late final _is.ColumnInt rewardPoints;

  @override
  List<_is.Column> get columns => [
    id,
    code,
    title,
    target,
    rewardPoints,
  ];
}

class QuestInclude extends _is.IncludeObject {
  QuestInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Quest.t;
}

class QuestIncludeList extends _is.IncludeList {
  QuestIncludeList._({
    _is.WhereExpressionBuilder<QuestTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Quest.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Quest.t;
}

class QuestRepository {
  const QuestRepository._();

  /// Returns a list of [Quest]s matching the given query parameters.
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
  Future<List<Quest>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<QuestTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<QuestTable>? orderBy,
    _is.OrderByListBuilder<QuestTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Quest>(
      where: where?.call(Quest.t),
      orderBy: orderBy?.call(Quest.t),
      orderByList: orderByList?.call(Quest.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Quest]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Quest.t`.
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
  _ida.Stream<List<Quest>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<QuestTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<QuestTable>? orderBy,
    _is.OrderByListBuilder<QuestTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Quest>(
      where: where?.call(Quest.t),
      orderBy: orderBy?.call(Quest.t),
      orderByList: orderByList?.call(Quest.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Quest] matching the given query parameters.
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
  Future<Quest?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<QuestTable>? where,
    int? offset,
    _is.OrderByBuilder<QuestTable>? orderBy,
    _is.OrderByListBuilder<QuestTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Quest>(
      where: where?.call(Quest.t),
      orderBy: orderBy?.call(Quest.t),
      orderByList: orderByList?.call(Quest.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Quest] by its [id] or null if no such row exists.
  Future<Quest?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Quest>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Quest]s in the list and returns the inserted rows.
  ///
  /// The returned [Quest]s will have their `id` fields set.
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
  Future<List<Quest>> insert(
    _is.DatabaseSession session,
    List<Quest> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Quest>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Quest] and returns the inserted row.
  ///
  /// The returned [Quest] will have its `id` field set.
  Future<Quest> insertRow(
    _is.DatabaseSession session,
    Quest row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Quest>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Quest]s in the list and returns the resulting rows.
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
  /// The returned [Quest]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Quest>> upsert(
    _is.DatabaseSession session,
    List<Quest> rows, {
    required _is.ColumnSelections<QuestTable> conflictColumns,
    _is.ColumnSelections<QuestTable>? updateColumns,
    _is.WhereExpressionBuilder<QuestTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Quest>(
      rows,
      conflictColumns: conflictColumns(Quest.t),
      updateColumns: updateColumns?.call(Quest.t),
      updateWhere: updateWhere?.call(Quest.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Quest] and returns the resulting row.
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
  /// The returned [Quest] will have its `id` field set.
  Future<Quest?> upsertRow(
    _is.DatabaseSession session,
    Quest row, {
    required _is.ColumnSelections<QuestTable> conflictColumns,
    _is.ColumnSelections<QuestTable>? updateColumns,
    _is.WhereExpressionBuilder<QuestTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Quest>(
      row,
      conflictColumns: conflictColumns(Quest.t),
      updateColumns: updateColumns?.call(Quest.t),
      updateWhere: updateWhere?.call(Quest.t),
      transaction: transaction,
    );
  }

  /// Updates all [Quest]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Quest>> update(
    _is.DatabaseSession session,
    List<Quest> rows, {
    _is.ColumnSelections<QuestTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Quest>(
      rows,
      columns: columns?.call(Quest.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Quest]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Quest> updateRow(
    _is.DatabaseSession session,
    Quest row, {
    _is.ColumnSelections<QuestTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Quest>(
      row,
      columns: columns?.call(Quest.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Quest] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Quest?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<QuestUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Quest>(
      id,
      columnValues: columnValues(Quest.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Quest]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Quest>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<QuestUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<QuestTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<QuestTable>? orderBy,
    _is.OrderByListBuilder<QuestTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Quest>(
      columnValues: columnValues(Quest.t.updateTable),
      where: where(Quest.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Quest.t),
      orderByList: orderByList?.call(Quest.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Quest]s in the list and returns the deleted rows.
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
  Future<List<Quest>> delete(
    _is.DatabaseSession session,
    List<Quest> rows, {
    _is.OrderByBuilder<QuestTable>? orderBy,
    _is.OrderByListBuilder<QuestTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Quest>(
      rows,
      orderBy: orderBy?.call(Quest.t),
      orderByList: orderByList?.call(Quest.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Quest].
  Future<Quest> deleteRow(
    _is.DatabaseSession session,
    Quest row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Quest>(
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
  Future<List<Quest>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<QuestTable> where,
    _is.OrderByBuilder<QuestTable>? orderBy,
    _is.OrderByListBuilder<QuestTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Quest>(
      where: where(Quest.t),
      orderBy: orderBy?.call(Quest.t),
      orderByList: orderByList?.call(Quest.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<QuestTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Quest>(
      where: where?.call(Quest.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Quest] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<QuestTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Quest>(
      where: where(Quest.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
