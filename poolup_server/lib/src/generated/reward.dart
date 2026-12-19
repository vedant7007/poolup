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

abstract class Reward implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Reward._({
    this.id,
    required this.title,
    required this.partner,
    required this.cost,
    required this.icon,
    required this.stock,
  });

  factory Reward({
    int? id,
    required String title,
    required String partner,
    required int cost,
    required String icon,
    required int stock,
  }) = _RewardImpl;

  factory Reward.fromJson(Map<String, dynamic> jsonSerialization) {
    return Reward(
      id: jsonSerialization['id'] as int?,
      title: jsonSerialization['title'] as String,
      partner: jsonSerialization['partner'] as String,
      cost: jsonSerialization['cost'] as int,
      icon: jsonSerialization['icon'] as String,
      stock: jsonSerialization['stock'] as int,
    );
  }

  static final t = RewardTable();

  static const db = RewardRepository._();

  @override
  int? id;

  String title;

  String partner;

  int cost;

  String icon;

  int stock;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Reward]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Reward copyWith({
    int? id,
    String? title,
    String? partner,
    int? cost,
    String? icon,
    int? stock,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Reward',
      if (id != null) 'id': id,
      'title': title,
      'partner': partner,
      'cost': cost,
      'icon': icon,
      'stock': stock,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Reward',
      if (id != null) 'id': id,
      'title': title,
      'partner': partner,
      'cost': cost,
      'icon': icon,
      'stock': stock,
    };
  }

  static RewardInclude include() {
    return RewardInclude._();
  }

  static RewardIncludeList includeList({
    _is.WhereExpressionBuilder<RewardTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardTable>? orderBy,
    _is.OrderByListBuilder<RewardTable>? orderByList,
    RewardInclude? include,
  }) {
    return RewardIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Reward.t),
      orderByList: orderByList?.call(Reward.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RewardImpl extends Reward {
  _RewardImpl({
    int? id,
    required String title,
    required String partner,
    required int cost,
    required String icon,
    required int stock,
  }) : super._(
         id: id,
         title: title,
         partner: partner,
         cost: cost,
         icon: icon,
         stock: stock,
       );

  /// Returns a shallow copy of this [Reward]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Reward copyWith({
    Object? id = _Undefined,
    String? title,
    String? partner,
    int? cost,
    String? icon,
    int? stock,
  }) {
    return Reward(
      id: id is int? ? id : this.id,
      title: title ?? this.title,
      partner: partner ?? this.partner,
      cost: cost ?? this.cost,
      icon: icon ?? this.icon,
      stock: stock ?? this.stock,
    );
  }
}

class RewardUpdateTable extends _is.UpdateTable<RewardTable> {
  RewardUpdateTable(super.table);

  _is.ColumnValue<String, String> title(String value) => _is.ColumnValue(
    table.title,
    value,
  );

  _is.ColumnValue<String, String> partner(String value) => _is.ColumnValue(
    table.partner,
    value,
  );

  _is.ColumnValue<int, int> cost(int value) => _is.ColumnValue(
    table.cost,
    value,
  );

  _is.ColumnValue<String, String> icon(String value) => _is.ColumnValue(
    table.icon,
    value,
  );

  _is.ColumnValue<int, int> stock(int value) => _is.ColumnValue(
    table.stock,
    value,
  );
}

class RewardTable extends _is.Table<int?> {
  RewardTable({super.tableRelation}) : super(tableName: 'reward') {
    updateTable = RewardUpdateTable(this);
    title = _is.ColumnString(
      'title',
      this,
    );
    partner = _is.ColumnString(
      'partner',
      this,
    );
    cost = _is.ColumnInt(
      'cost',
      this,
    );
    icon = _is.ColumnString(
      'icon',
      this,
    );
    stock = _is.ColumnInt(
      'stock',
      this,
    );
  }

  late final RewardUpdateTable updateTable;

  late final _is.ColumnString title;

  late final _is.ColumnString partner;

  late final _is.ColumnInt cost;

  late final _is.ColumnString icon;

  late final _is.ColumnInt stock;

  @override
  List<_is.Column> get columns => [
    id,
    title,
    partner,
    cost,
    icon,
    stock,
  ];
}

class RewardInclude extends _is.IncludeObject {
  RewardInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Reward.t;
}

class RewardIncludeList extends _is.IncludeList {
  RewardIncludeList._({
    _is.WhereExpressionBuilder<RewardTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Reward.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Reward.t;
}

class RewardRepository {
  const RewardRepository._();

  /// Returns a list of [Reward]s matching the given query parameters.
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
  Future<List<Reward>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardTable>? orderBy,
    _is.OrderByListBuilder<RewardTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Reward>(
      where: where?.call(Reward.t),
      orderBy: orderBy?.call(Reward.t),
      orderByList: orderByList?.call(Reward.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Reward]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Reward.t`.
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
  _ida.Stream<List<Reward>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardTable>? orderBy,
    _is.OrderByListBuilder<RewardTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Reward>(
      where: where?.call(Reward.t),
      orderBy: orderBy?.call(Reward.t),
      orderByList: orderByList?.call(Reward.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Reward] matching the given query parameters.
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
  Future<Reward?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardTable>? where,
    int? offset,
    _is.OrderByBuilder<RewardTable>? orderBy,
    _is.OrderByListBuilder<RewardTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Reward>(
      where: where?.call(Reward.t),
      orderBy: orderBy?.call(Reward.t),
      orderByList: orderByList?.call(Reward.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Reward] by its [id] or null if no such row exists.
  Future<Reward?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Reward>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Reward]s in the list and returns the inserted rows.
  ///
  /// The returned [Reward]s will have their `id` fields set.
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
  Future<List<Reward>> insert(
    _is.DatabaseSession session,
    List<Reward> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Reward>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Reward] and returns the inserted row.
  ///
  /// The returned [Reward] will have its `id` field set.
  Future<Reward> insertRow(
    _is.DatabaseSession session,
    Reward row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Reward>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Reward]s in the list and returns the resulting rows.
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
  /// The returned [Reward]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Reward>> upsert(
    _is.DatabaseSession session,
    List<Reward> rows, {
    required _is.ColumnSelections<RewardTable> conflictColumns,
    _is.ColumnSelections<RewardTable>? updateColumns,
    _is.WhereExpressionBuilder<RewardTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Reward>(
      rows,
      conflictColumns: conflictColumns(Reward.t),
      updateColumns: updateColumns?.call(Reward.t),
      updateWhere: updateWhere?.call(Reward.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Reward] and returns the resulting row.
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
  /// The returned [Reward] will have its `id` field set.
  Future<Reward?> upsertRow(
    _is.DatabaseSession session,
    Reward row, {
    required _is.ColumnSelections<RewardTable> conflictColumns,
    _is.ColumnSelections<RewardTable>? updateColumns,
    _is.WhereExpressionBuilder<RewardTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Reward>(
      row,
      conflictColumns: conflictColumns(Reward.t),
      updateColumns: updateColumns?.call(Reward.t),
      updateWhere: updateWhere?.call(Reward.t),
      transaction: transaction,
    );
  }

  /// Updates all [Reward]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Reward>> update(
    _is.DatabaseSession session,
    List<Reward> rows, {
    _is.ColumnSelections<RewardTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Reward>(
      rows,
      columns: columns?.call(Reward.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Reward]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Reward> updateRow(
    _is.DatabaseSession session,
    Reward row, {
    _is.ColumnSelections<RewardTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Reward>(
      row,
      columns: columns?.call(Reward.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Reward] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Reward?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<RewardUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Reward>(
      id,
      columnValues: columnValues(Reward.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Reward]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Reward>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RewardUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<RewardTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RewardTable>? orderBy,
    _is.OrderByListBuilder<RewardTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Reward>(
      columnValues: columnValues(Reward.t.updateTable),
      where: where(Reward.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Reward.t),
      orderByList: orderByList?.call(Reward.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Reward]s in the list and returns the deleted rows.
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
  Future<List<Reward>> delete(
    _is.DatabaseSession session,
    List<Reward> rows, {
    _is.OrderByBuilder<RewardTable>? orderBy,
    _is.OrderByListBuilder<RewardTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Reward>(
      rows,
      orderBy: orderBy?.call(Reward.t),
      orderByList: orderByList?.call(Reward.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Reward].
  Future<Reward> deleteRow(
    _is.DatabaseSession session,
    Reward row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Reward>(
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
  Future<List<Reward>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RewardTable> where,
    _is.OrderByBuilder<RewardTable>? orderBy,
    _is.OrderByListBuilder<RewardTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Reward>(
      where: where(Reward.t),
      orderBy: orderBy?.call(Reward.t),
      orderByList: orderByList?.call(Reward.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RewardTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Reward>(
      where: where?.call(Reward.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Reward] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RewardTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Reward>(
      where: where(Reward.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
