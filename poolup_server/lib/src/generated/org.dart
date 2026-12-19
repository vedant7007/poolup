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

abstract class Org implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Org._({
    this.id,
    required this.name,
    required this.type,
    required this.emailDomain,
    required this.area,
  });

  factory Org({
    int? id,
    required String name,
    required String type,
    required String emailDomain,
    required String area,
  }) = _OrgImpl;

  factory Org.fromJson(Map<String, dynamic> jsonSerialization) {
    return Org(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      type: jsonSerialization['type'] as String,
      emailDomain: jsonSerialization['emailDomain'] as String,
      area: jsonSerialization['area'] as String,
    );
  }

  static final t = OrgTable();

  static const db = OrgRepository._();

  @override
  int? id;

  String name;

  String type;

  String emailDomain;

  String area;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Org]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Org copyWith({
    int? id,
    String? name,
    String? type,
    String? emailDomain,
    String? area,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Org',
      if (id != null) 'id': id,
      'name': name,
      'type': type,
      'emailDomain': emailDomain,
      'area': area,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Org',
      if (id != null) 'id': id,
      'name': name,
      'type': type,
      'emailDomain': emailDomain,
      'area': area,
    };
  }

  static OrgInclude include() {
    return OrgInclude._();
  }

  static OrgIncludeList includeList({
    _is.WhereExpressionBuilder<OrgTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OrgTable>? orderBy,
    _is.OrderByListBuilder<OrgTable>? orderByList,
    OrgInclude? include,
  }) {
    return OrgIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Org.t),
      orderByList: orderByList?.call(Org.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _OrgImpl extends Org {
  _OrgImpl({
    int? id,
    required String name,
    required String type,
    required String emailDomain,
    required String area,
  }) : super._(
         id: id,
         name: name,
         type: type,
         emailDomain: emailDomain,
         area: area,
       );

  /// Returns a shallow copy of this [Org]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Org copyWith({
    Object? id = _Undefined,
    String? name,
    String? type,
    String? emailDomain,
    String? area,
  }) {
    return Org(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      emailDomain: emailDomain ?? this.emailDomain,
      area: area ?? this.area,
    );
  }
}

class OrgUpdateTable extends _is.UpdateTable<OrgTable> {
  OrgUpdateTable(super.table);

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<String, String> type(String value) => _is.ColumnValue(
    table.type,
    value,
  );

  _is.ColumnValue<String, String> emailDomain(String value) => _is.ColumnValue(
    table.emailDomain,
    value,
  );

  _is.ColumnValue<String, String> area(String value) => _is.ColumnValue(
    table.area,
    value,
  );
}

class OrgTable extends _is.Table<int?> {
  OrgTable({super.tableRelation}) : super(tableName: 'org') {
    updateTable = OrgUpdateTable(this);
    name = _is.ColumnString(
      'name',
      this,
    );
    type = _is.ColumnString(
      'type',
      this,
    );
    emailDomain = _is.ColumnString(
      'emailDomain',
      this,
    );
    area = _is.ColumnString(
      'area',
      this,
    );
  }

  late final OrgUpdateTable updateTable;

  late final _is.ColumnString name;

  late final _is.ColumnString type;

  late final _is.ColumnString emailDomain;

  late final _is.ColumnString area;

  @override
  List<_is.Column> get columns => [
    id,
    name,
    type,
    emailDomain,
    area,
  ];
}

class OrgInclude extends _is.IncludeObject {
  OrgInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Org.t;
}

class OrgIncludeList extends _is.IncludeList {
  OrgIncludeList._({
    _is.WhereExpressionBuilder<OrgTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Org.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Org.t;
}

class OrgRepository {
  const OrgRepository._();

  /// Returns a list of [Org]s matching the given query parameters.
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
  Future<List<Org>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OrgTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OrgTable>? orderBy,
    _is.OrderByListBuilder<OrgTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Org>(
      where: where?.call(Org.t),
      orderBy: orderBy?.call(Org.t),
      orderByList: orderByList?.call(Org.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Org]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Org.t`.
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
  _ida.Stream<List<Org>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OrgTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OrgTable>? orderBy,
    _is.OrderByListBuilder<OrgTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Org>(
      where: where?.call(Org.t),
      orderBy: orderBy?.call(Org.t),
      orderByList: orderByList?.call(Org.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Org] matching the given query parameters.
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
  Future<Org?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OrgTable>? where,
    int? offset,
    _is.OrderByBuilder<OrgTable>? orderBy,
    _is.OrderByListBuilder<OrgTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Org>(
      where: where?.call(Org.t),
      orderBy: orderBy?.call(Org.t),
      orderByList: orderByList?.call(Org.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Org] by its [id] or null if no such row exists.
  Future<Org?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Org>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Org]s in the list and returns the inserted rows.
  ///
  /// The returned [Org]s will have their `id` fields set.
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
  Future<List<Org>> insert(
    _is.DatabaseSession session,
    List<Org> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Org>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Org] and returns the inserted row.
  ///
  /// The returned [Org] will have its `id` field set.
  Future<Org> insertRow(
    _is.DatabaseSession session,
    Org row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Org>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Org]s in the list and returns the resulting rows.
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
  /// The returned [Org]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Org>> upsert(
    _is.DatabaseSession session,
    List<Org> rows, {
    required _is.ColumnSelections<OrgTable> conflictColumns,
    _is.ColumnSelections<OrgTable>? updateColumns,
    _is.WhereExpressionBuilder<OrgTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Org>(
      rows,
      conflictColumns: conflictColumns(Org.t),
      updateColumns: updateColumns?.call(Org.t),
      updateWhere: updateWhere?.call(Org.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Org] and returns the resulting row.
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
  /// The returned [Org] will have its `id` field set.
  Future<Org?> upsertRow(
    _is.DatabaseSession session,
    Org row, {
    required _is.ColumnSelections<OrgTable> conflictColumns,
    _is.ColumnSelections<OrgTable>? updateColumns,
    _is.WhereExpressionBuilder<OrgTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Org>(
      row,
      conflictColumns: conflictColumns(Org.t),
      updateColumns: updateColumns?.call(Org.t),
      updateWhere: updateWhere?.call(Org.t),
      transaction: transaction,
    );
  }

  /// Updates all [Org]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Org>> update(
    _is.DatabaseSession session,
    List<Org> rows, {
    _is.ColumnSelections<OrgTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Org>(
      rows,
      columns: columns?.call(Org.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Org]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Org> updateRow(
    _is.DatabaseSession session,
    Org row, {
    _is.ColumnSelections<OrgTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Org>(
      row,
      columns: columns?.call(Org.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Org] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Org?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<OrgUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Org>(
      id,
      columnValues: columnValues(Org.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Org]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Org>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<OrgUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<OrgTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OrgTable>? orderBy,
    _is.OrderByListBuilder<OrgTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Org>(
      columnValues: columnValues(Org.t.updateTable),
      where: where(Org.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Org.t),
      orderByList: orderByList?.call(Org.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Org]s in the list and returns the deleted rows.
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
  Future<List<Org>> delete(
    _is.DatabaseSession session,
    List<Org> rows, {
    _is.OrderByBuilder<OrgTable>? orderBy,
    _is.OrderByListBuilder<OrgTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Org>(
      rows,
      orderBy: orderBy?.call(Org.t),
      orderByList: orderByList?.call(Org.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Org].
  Future<Org> deleteRow(
    _is.DatabaseSession session,
    Org row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Org>(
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
  Future<List<Org>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<OrgTable> where,
    _is.OrderByBuilder<OrgTable>? orderBy,
    _is.OrderByListBuilder<OrgTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Org>(
      where: where(Org.t),
      orderBy: orderBy?.call(Org.t),
      orderByList: orderByList?.call(Org.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OrgTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Org>(
      where: where?.call(Org.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Org] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<OrgTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Org>(
      where: where(Org.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
