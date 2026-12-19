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

abstract class Badge implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Badge._({
    this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.icon,
  });

  factory Badge({
    int? id,
    required String code,
    required String title,
    required String description,
    required String icon,
  }) = _BadgeImpl;

  factory Badge.fromJson(Map<String, dynamic> jsonSerialization) {
    return Badge(
      id: jsonSerialization['id'] as int?,
      code: jsonSerialization['code'] as String,
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String,
      icon: jsonSerialization['icon'] as String,
    );
  }

  static final t = BadgeTable();

  static const db = BadgeRepository._();

  @override
  int? id;

  String code;

  String title;

  String description;

  String icon;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Badge]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Badge copyWith({
    int? id,
    String? code,
    String? title,
    String? description,
    String? icon,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Badge',
      if (id != null) 'id': id,
      'code': code,
      'title': title,
      'description': description,
      'icon': icon,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Badge',
      if (id != null) 'id': id,
      'code': code,
      'title': title,
      'description': description,
      'icon': icon,
    };
  }

  static BadgeInclude include() {
    return BadgeInclude._();
  }

  static BadgeIncludeList includeList({
    _is.WhereExpressionBuilder<BadgeTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BadgeTable>? orderBy,
    _is.OrderByListBuilder<BadgeTable>? orderByList,
    BadgeInclude? include,
  }) {
    return BadgeIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Badge.t),
      orderByList: orderByList?.call(Badge.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BadgeImpl extends Badge {
  _BadgeImpl({
    int? id,
    required String code,
    required String title,
    required String description,
    required String icon,
  }) : super._(
         id: id,
         code: code,
         title: title,
         description: description,
         icon: icon,
       );

  /// Returns a shallow copy of this [Badge]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Badge copyWith({
    Object? id = _Undefined,
    String? code,
    String? title,
    String? description,
    String? icon,
  }) {
    return Badge(
      id: id is int? ? id : this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
    );
  }
}

class BadgeUpdateTable extends _is.UpdateTable<BadgeTable> {
  BadgeUpdateTable(super.table);

  _is.ColumnValue<String, String> code(String value) => _is.ColumnValue(
    table.code,
    value,
  );

  _is.ColumnValue<String, String> title(String value) => _is.ColumnValue(
    table.title,
    value,
  );

  _is.ColumnValue<String, String> description(String value) => _is.ColumnValue(
    table.description,
    value,
  );

  _is.ColumnValue<String, String> icon(String value) => _is.ColumnValue(
    table.icon,
    value,
  );
}

class BadgeTable extends _is.Table<int?> {
  BadgeTable({super.tableRelation}) : super(tableName: 'badge') {
    updateTable = BadgeUpdateTable(this);
    code = _is.ColumnString(
      'code',
      this,
    );
    title = _is.ColumnString(
      'title',
      this,
    );
    description = _is.ColumnString(
      'description',
      this,
    );
    icon = _is.ColumnString(
      'icon',
      this,
    );
  }

  late final BadgeUpdateTable updateTable;

  late final _is.ColumnString code;

  late final _is.ColumnString title;

  late final _is.ColumnString description;

  late final _is.ColumnString icon;

  @override
  List<_is.Column> get columns => [
    id,
    code,
    title,
    description,
    icon,
  ];
}

class BadgeInclude extends _is.IncludeObject {
  BadgeInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Badge.t;
}

class BadgeIncludeList extends _is.IncludeList {
  BadgeIncludeList._({
    _is.WhereExpressionBuilder<BadgeTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Badge.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Badge.t;
}

class BadgeRepository {
  const BadgeRepository._();

  /// Returns a list of [Badge]s matching the given query parameters.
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
  Future<List<Badge>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BadgeTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BadgeTable>? orderBy,
    _is.OrderByListBuilder<BadgeTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Badge>(
      where: where?.call(Badge.t),
      orderBy: orderBy?.call(Badge.t),
      orderByList: orderByList?.call(Badge.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Badge]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Badge.t`.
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
  _ida.Stream<List<Badge>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BadgeTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BadgeTable>? orderBy,
    _is.OrderByListBuilder<BadgeTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Badge>(
      where: where?.call(Badge.t),
      orderBy: orderBy?.call(Badge.t),
      orderByList: orderByList?.call(Badge.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Badge] matching the given query parameters.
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
  Future<Badge?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BadgeTable>? where,
    int? offset,
    _is.OrderByBuilder<BadgeTable>? orderBy,
    _is.OrderByListBuilder<BadgeTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Badge>(
      where: where?.call(Badge.t),
      orderBy: orderBy?.call(Badge.t),
      orderByList: orderByList?.call(Badge.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Badge] by its [id] or null if no such row exists.
  Future<Badge?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Badge>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Badge]s in the list and returns the inserted rows.
  ///
  /// The returned [Badge]s will have their `id` fields set.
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
  Future<List<Badge>> insert(
    _is.DatabaseSession session,
    List<Badge> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Badge>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Badge] and returns the inserted row.
  ///
  /// The returned [Badge] will have its `id` field set.
  Future<Badge> insertRow(
    _is.DatabaseSession session,
    Badge row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Badge>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Badge]s in the list and returns the resulting rows.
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
  /// The returned [Badge]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Badge>> upsert(
    _is.DatabaseSession session,
    List<Badge> rows, {
    required _is.ColumnSelections<BadgeTable> conflictColumns,
    _is.ColumnSelections<BadgeTable>? updateColumns,
    _is.WhereExpressionBuilder<BadgeTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Badge>(
      rows,
      conflictColumns: conflictColumns(Badge.t),
      updateColumns: updateColumns?.call(Badge.t),
      updateWhere: updateWhere?.call(Badge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Badge] and returns the resulting row.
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
  /// The returned [Badge] will have its `id` field set.
  Future<Badge?> upsertRow(
    _is.DatabaseSession session,
    Badge row, {
    required _is.ColumnSelections<BadgeTable> conflictColumns,
    _is.ColumnSelections<BadgeTable>? updateColumns,
    _is.WhereExpressionBuilder<BadgeTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Badge>(
      row,
      conflictColumns: conflictColumns(Badge.t),
      updateColumns: updateColumns?.call(Badge.t),
      updateWhere: updateWhere?.call(Badge.t),
      transaction: transaction,
    );
  }

  /// Updates all [Badge]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Badge>> update(
    _is.DatabaseSession session,
    List<Badge> rows, {
    _is.ColumnSelections<BadgeTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Badge>(
      rows,
      columns: columns?.call(Badge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Badge]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Badge> updateRow(
    _is.DatabaseSession session,
    Badge row, {
    _is.ColumnSelections<BadgeTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Badge>(
      row,
      columns: columns?.call(Badge.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Badge] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Badge?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<BadgeUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Badge>(
      id,
      columnValues: columnValues(Badge.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Badge]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Badge>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<BadgeUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<BadgeTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BadgeTable>? orderBy,
    _is.OrderByListBuilder<BadgeTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Badge>(
      columnValues: columnValues(Badge.t.updateTable),
      where: where(Badge.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Badge.t),
      orderByList: orderByList?.call(Badge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Badge]s in the list and returns the deleted rows.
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
  Future<List<Badge>> delete(
    _is.DatabaseSession session,
    List<Badge> rows, {
    _is.OrderByBuilder<BadgeTable>? orderBy,
    _is.OrderByListBuilder<BadgeTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Badge>(
      rows,
      orderBy: orderBy?.call(Badge.t),
      orderByList: orderByList?.call(Badge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Badge].
  Future<Badge> deleteRow(
    _is.DatabaseSession session,
    Badge row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Badge>(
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
  Future<List<Badge>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<BadgeTable> where,
    _is.OrderByBuilder<BadgeTable>? orderBy,
    _is.OrderByListBuilder<BadgeTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Badge>(
      where: where(Badge.t),
      orderBy: orderBy?.call(Badge.t),
      orderByList: orderByList?.call(Badge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BadgeTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Badge>(
      where: where?.call(Badge.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Badge] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<BadgeTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Badge>(
      where: where(Badge.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
