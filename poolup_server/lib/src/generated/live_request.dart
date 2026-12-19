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

/// "I need a ride now": valid for 20 minutes, first driver to accept wins.
/// status: searching | accepted | expired | cancelled | completed
abstract class LiveRequest
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  LiveRequest._({
    this.id,
    required this.riderId,
    required this.fromLabel,
    required this.fromLat,
    required this.fromLng,
    required this.toLabel,
    required this.toLat,
    required this.toLng,
    required this.status,
    required this.createdAt,
    required this.expiresAt,
    this.driverId,
    this.driverPlanId,
    this.acceptedAt,
    this.etaMinutes,
    double? estShare,
    this.shareToken,
  }) : estShare = estShare ?? 0.0;

  factory LiveRequest({
    int? id,
    required int riderId,
    required String fromLabel,
    required double fromLat,
    required double fromLng,
    required String toLabel,
    required double toLat,
    required double toLng,
    required String status,
    required DateTime createdAt,
    required DateTime expiresAt,
    int? driverId,
    int? driverPlanId,
    DateTime? acceptedAt,
    int? etaMinutes,
    double? estShare,
    String? shareToken,
  }) = _LiveRequestImpl;

  factory LiveRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return LiveRequest(
      id: jsonSerialization['id'] as int?,
      riderId: jsonSerialization['riderId'] as int,
      fromLabel: jsonSerialization['fromLabel'] as String,
      fromLat: (jsonSerialization['fromLat'] as num).toDouble(),
      fromLng: (jsonSerialization['fromLng'] as num).toDouble(),
      toLabel: jsonSerialization['toLabel'] as String,
      toLat: (jsonSerialization['toLat'] as num).toDouble(),
      toLng: (jsonSerialization['toLng'] as num).toDouble(),
      status: jsonSerialization['status'] as String,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      expiresAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
      driverId: jsonSerialization['driverId'] as int?,
      driverPlanId: jsonSerialization['driverPlanId'] as int?,
      acceptedAt: jsonSerialization['acceptedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['acceptedAt']),
      etaMinutes: jsonSerialization['etaMinutes'] as int?,
      estShare: (jsonSerialization['estShare'] as num?)?.toDouble(),
      shareToken: jsonSerialization['shareToken'] as String?,
    );
  }

  static final t = LiveRequestTable();

  static const db = LiveRequestRepository._();

  @override
  int? id;

  int riderId;

  String fromLabel;

  double fromLat;

  double fromLng;

  String toLabel;

  double toLat;

  double toLng;

  String status;

  DateTime createdAt;

  DateTime expiresAt;

  int? driverId;

  int? driverPlanId;

  DateTime? acceptedAt;

  int? etaMinutes;

  double estShare;

  String? shareToken;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [LiveRequest]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  LiveRequest copyWith({
    int? id,
    int? riderId,
    String? fromLabel,
    double? fromLat,
    double? fromLng,
    String? toLabel,
    double? toLat,
    double? toLng,
    String? status,
    DateTime? createdAt,
    DateTime? expiresAt,
    int? driverId,
    int? driverPlanId,
    DateTime? acceptedAt = const _is.$UndefinedDateTime(),
    int? etaMinutes,
    double? estShare,
    String? shareToken,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LiveRequest',
      if (id != null) 'id': id,
      'riderId': riderId,
      'fromLabel': fromLabel,
      'fromLat': fromLat,
      'fromLng': fromLng,
      'toLabel': toLabel,
      'toLat': toLat,
      'toLng': toLng,
      'status': status,
      'createdAt': createdAt.toJson(),
      'expiresAt': expiresAt.toJson(),
      if (driverId != null) 'driverId': driverId,
      if (driverPlanId != null) 'driverPlanId': driverPlanId,
      if (acceptedAt != null) 'acceptedAt': acceptedAt?.toJson(),
      if (etaMinutes != null) 'etaMinutes': etaMinutes,
      'estShare': estShare,
      if (shareToken != null) 'shareToken': shareToken,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LiveRequest',
      if (id != null) 'id': id,
      'riderId': riderId,
      'fromLabel': fromLabel,
      'fromLat': fromLat,
      'fromLng': fromLng,
      'toLabel': toLabel,
      'toLat': toLat,
      'toLng': toLng,
      'status': status,
      'createdAt': createdAt.toJson(),
      'expiresAt': expiresAt.toJson(),
      if (driverId != null) 'driverId': driverId,
      if (driverPlanId != null) 'driverPlanId': driverPlanId,
      if (acceptedAt != null) 'acceptedAt': acceptedAt?.toJson(),
      if (etaMinutes != null) 'etaMinutes': etaMinutes,
      'estShare': estShare,
      if (shareToken != null) 'shareToken': shareToken,
    };
  }

  static LiveRequestInclude include() {
    return LiveRequestInclude._();
  }

  static LiveRequestIncludeList includeList({
    _is.WhereExpressionBuilder<LiveRequestTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LiveRequestTable>? orderBy,
    _is.OrderByListBuilder<LiveRequestTable>? orderByList,
    LiveRequestInclude? include,
  }) {
    return LiveRequestIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LiveRequest.t),
      orderByList: orderByList?.call(LiveRequest.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LiveRequestImpl extends LiveRequest {
  _LiveRequestImpl({
    int? id,
    required int riderId,
    required String fromLabel,
    required double fromLat,
    required double fromLng,
    required String toLabel,
    required double toLat,
    required double toLng,
    required String status,
    required DateTime createdAt,
    required DateTime expiresAt,
    int? driverId,
    int? driverPlanId,
    DateTime? acceptedAt,
    int? etaMinutes,
    double? estShare,
    String? shareToken,
  }) : super._(
         id: id,
         riderId: riderId,
         fromLabel: fromLabel,
         fromLat: fromLat,
         fromLng: fromLng,
         toLabel: toLabel,
         toLat: toLat,
         toLng: toLng,
         status: status,
         createdAt: createdAt,
         expiresAt: expiresAt,
         driverId: driverId,
         driverPlanId: driverPlanId,
         acceptedAt: acceptedAt,
         etaMinutes: etaMinutes,
         estShare: estShare,
         shareToken: shareToken,
       );

  /// Returns a shallow copy of this [LiveRequest]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  LiveRequest copyWith({
    Object? id = _Undefined,
    int? riderId,
    String? fromLabel,
    double? fromLat,
    double? fromLng,
    String? toLabel,
    double? toLat,
    double? toLng,
    String? status,
    DateTime? createdAt,
    DateTime? expiresAt,
    Object? driverId = _Undefined,
    Object? driverPlanId = _Undefined,
    DateTime? acceptedAt = const _is.$UndefinedDateTime(),
    Object? etaMinutes = _Undefined,
    double? estShare,
    Object? shareToken = _Undefined,
  }) {
    return LiveRequest(
      id: id is int? ? id : this.id,
      riderId: riderId ?? this.riderId,
      fromLabel: fromLabel ?? this.fromLabel,
      fromLat: fromLat ?? this.fromLat,
      fromLng: fromLng ?? this.fromLng,
      toLabel: toLabel ?? this.toLabel,
      toLat: toLat ?? this.toLat,
      toLng: toLng ?? this.toLng,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      driverId: driverId is int? ? driverId : this.driverId,
      driverPlanId: driverPlanId is int? ? driverPlanId : this.driverPlanId,
      acceptedAt: acceptedAt is _is.UndefinedSentinel
          ? this.acceptedAt
          : acceptedAt,
      etaMinutes: etaMinutes is int? ? etaMinutes : this.etaMinutes,
      estShare: estShare ?? this.estShare,
      shareToken: shareToken is String? ? shareToken : this.shareToken,
    );
  }
}

class LiveRequestUpdateTable extends _is.UpdateTable<LiveRequestTable> {
  LiveRequestUpdateTable(super.table);

  _is.ColumnValue<int, int> riderId(int value) => _is.ColumnValue(
    table.riderId,
    value,
  );

  _is.ColumnValue<String, String> fromLabel(String value) => _is.ColumnValue(
    table.fromLabel,
    value,
  );

  _is.ColumnValue<double, double> fromLat(double value) => _is.ColumnValue(
    table.fromLat,
    value,
  );

  _is.ColumnValue<double, double> fromLng(double value) => _is.ColumnValue(
    table.fromLng,
    value,
  );

  _is.ColumnValue<String, String> toLabel(String value) => _is.ColumnValue(
    table.toLabel,
    value,
  );

  _is.ColumnValue<double, double> toLat(double value) => _is.ColumnValue(
    table.toLat,
    value,
  );

  _is.ColumnValue<double, double> toLng(double value) => _is.ColumnValue(
    table.toLng,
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

  _is.ColumnValue<DateTime, DateTime> expiresAt(DateTime value) =>
      _is.ColumnValue(
        table.expiresAt,
        value,
      );

  _is.ColumnValue<int, int> driverId(int? value) => _is.ColumnValue(
    table.driverId,
    value,
  );

  _is.ColumnValue<int, int> driverPlanId(int? value) => _is.ColumnValue(
    table.driverPlanId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> acceptedAt(DateTime? value) =>
      _is.ColumnValue(
        table.acceptedAt,
        value,
      );

  _is.ColumnValue<int, int> etaMinutes(int? value) => _is.ColumnValue(
    table.etaMinutes,
    value,
  );

  _is.ColumnValue<double, double> estShare(double value) => _is.ColumnValue(
    table.estShare,
    value,
  );

  _is.ColumnValue<String, String> shareToken(String? value) => _is.ColumnValue(
    table.shareToken,
    value,
  );
}

class LiveRequestTable extends _is.Table<int?> {
  LiveRequestTable({super.tableRelation}) : super(tableName: 'live_request') {
    updateTable = LiveRequestUpdateTable(this);
    riderId = _is.ColumnInt(
      'riderId',
      this,
    );
    fromLabel = _is.ColumnString(
      'fromLabel',
      this,
    );
    fromLat = _is.ColumnDouble(
      'fromLat',
      this,
    );
    fromLng = _is.ColumnDouble(
      'fromLng',
      this,
    );
    toLabel = _is.ColumnString(
      'toLabel',
      this,
    );
    toLat = _is.ColumnDouble(
      'toLat',
      this,
    );
    toLng = _is.ColumnDouble(
      'toLng',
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
    expiresAt = _is.ColumnDateTime(
      'expiresAt',
      this,
    );
    driverId = _is.ColumnInt(
      'driverId',
      this,
    );
    driverPlanId = _is.ColumnInt(
      'driverPlanId',
      this,
    );
    acceptedAt = _is.ColumnDateTime(
      'acceptedAt',
      this,
    );
    etaMinutes = _is.ColumnInt(
      'etaMinutes',
      this,
    );
    estShare = _is.ColumnDouble(
      'estShare',
      this,
      hasDefault: true,
    );
    shareToken = _is.ColumnString(
      'shareToken',
      this,
    );
  }

  late final LiveRequestUpdateTable updateTable;

  late final _is.ColumnInt riderId;

  late final _is.ColumnString fromLabel;

  late final _is.ColumnDouble fromLat;

  late final _is.ColumnDouble fromLng;

  late final _is.ColumnString toLabel;

  late final _is.ColumnDouble toLat;

  late final _is.ColumnDouble toLng;

  late final _is.ColumnString status;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime expiresAt;

  late final _is.ColumnInt driverId;

  late final _is.ColumnInt driverPlanId;

  late final _is.ColumnDateTime acceptedAt;

  late final _is.ColumnInt etaMinutes;

  late final _is.ColumnDouble estShare;

  late final _is.ColumnString shareToken;

  @override
  List<_is.Column> get columns => [
    id,
    riderId,
    fromLabel,
    fromLat,
    fromLng,
    toLabel,
    toLat,
    toLng,
    status,
    createdAt,
    expiresAt,
    driverId,
    driverPlanId,
    acceptedAt,
    etaMinutes,
    estShare,
    shareToken,
  ];
}

class LiveRequestInclude extends _is.IncludeObject {
  LiveRequestInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => LiveRequest.t;
}

class LiveRequestIncludeList extends _is.IncludeList {
  LiveRequestIncludeList._({
    _is.WhereExpressionBuilder<LiveRequestTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(LiveRequest.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => LiveRequest.t;
}

class LiveRequestRepository {
  const LiveRequestRepository._();

  /// Returns a list of [LiveRequest]s matching the given query parameters.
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
  Future<List<LiveRequest>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LiveRequestTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LiveRequestTable>? orderBy,
    _is.OrderByListBuilder<LiveRequestTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<LiveRequest>(
      where: where?.call(LiveRequest.t),
      orderBy: orderBy?.call(LiveRequest.t),
      orderByList: orderByList?.call(LiveRequest.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [LiveRequest]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `LiveRequest.t`.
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
  _ida.Stream<List<LiveRequest>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LiveRequestTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LiveRequestTable>? orderBy,
    _is.OrderByListBuilder<LiveRequestTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<LiveRequest>(
      where: where?.call(LiveRequest.t),
      orderBy: orderBy?.call(LiveRequest.t),
      orderByList: orderByList?.call(LiveRequest.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [LiveRequest] matching the given query parameters.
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
  Future<LiveRequest?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LiveRequestTable>? where,
    int? offset,
    _is.OrderByBuilder<LiveRequestTable>? orderBy,
    _is.OrderByListBuilder<LiveRequestTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<LiveRequest>(
      where: where?.call(LiveRequest.t),
      orderBy: orderBy?.call(LiveRequest.t),
      orderByList: orderByList?.call(LiveRequest.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [LiveRequest] by its [id] or null if no such row exists.
  Future<LiveRequest?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<LiveRequest>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [LiveRequest]s in the list and returns the inserted rows.
  ///
  /// The returned [LiveRequest]s will have their `id` fields set.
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
  Future<List<LiveRequest>> insert(
    _is.DatabaseSession session,
    List<LiveRequest> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<LiveRequest>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [LiveRequest] and returns the inserted row.
  ///
  /// The returned [LiveRequest] will have its `id` field set.
  Future<LiveRequest> insertRow(
    _is.DatabaseSession session,
    LiveRequest row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<LiveRequest>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [LiveRequest]s in the list and returns the resulting rows.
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
  /// The returned [LiveRequest]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LiveRequest>> upsert(
    _is.DatabaseSession session,
    List<LiveRequest> rows, {
    required _is.ColumnSelections<LiveRequestTable> conflictColumns,
    _is.ColumnSelections<LiveRequestTable>? updateColumns,
    _is.WhereExpressionBuilder<LiveRequestTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<LiveRequest>(
      rows,
      conflictColumns: conflictColumns(LiveRequest.t),
      updateColumns: updateColumns?.call(LiveRequest.t),
      updateWhere: updateWhere?.call(LiveRequest.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [LiveRequest] and returns the resulting row.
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
  /// The returned [LiveRequest] will have its `id` field set.
  Future<LiveRequest?> upsertRow(
    _is.DatabaseSession session,
    LiveRequest row, {
    required _is.ColumnSelections<LiveRequestTable> conflictColumns,
    _is.ColumnSelections<LiveRequestTable>? updateColumns,
    _is.WhereExpressionBuilder<LiveRequestTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<LiveRequest>(
      row,
      conflictColumns: conflictColumns(LiveRequest.t),
      updateColumns: updateColumns?.call(LiveRequest.t),
      updateWhere: updateWhere?.call(LiveRequest.t),
      transaction: transaction,
    );
  }

  /// Updates all [LiveRequest]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LiveRequest>> update(
    _is.DatabaseSession session,
    List<LiveRequest> rows, {
    _is.ColumnSelections<LiveRequestTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<LiveRequest>(
      rows,
      columns: columns?.call(LiveRequest.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [LiveRequest]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<LiveRequest> updateRow(
    _is.DatabaseSession session,
    LiveRequest row, {
    _is.ColumnSelections<LiveRequestTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<LiveRequest>(
      row,
      columns: columns?.call(LiveRequest.t),
      transaction: transaction,
    );
  }

  /// Updates a single [LiveRequest] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<LiveRequest?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<LiveRequestUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<LiveRequest>(
      id,
      columnValues: columnValues(LiveRequest.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [LiveRequest]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LiveRequest>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<LiveRequestUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<LiveRequestTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LiveRequestTable>? orderBy,
    _is.OrderByListBuilder<LiveRequestTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<LiveRequest>(
      columnValues: columnValues(LiveRequest.t.updateTable),
      where: where(LiveRequest.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LiveRequest.t),
      orderByList: orderByList?.call(LiveRequest.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [LiveRequest]s in the list and returns the deleted rows.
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
  Future<List<LiveRequest>> delete(
    _is.DatabaseSession session,
    List<LiveRequest> rows, {
    _is.OrderByBuilder<LiveRequestTable>? orderBy,
    _is.OrderByListBuilder<LiveRequestTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<LiveRequest>(
      rows,
      orderBy: orderBy?.call(LiveRequest.t),
      orderByList: orderByList?.call(LiveRequest.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [LiveRequest].
  Future<LiveRequest> deleteRow(
    _is.DatabaseSession session,
    LiveRequest row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<LiveRequest>(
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
  Future<List<LiveRequest>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<LiveRequestTable> where,
    _is.OrderByBuilder<LiveRequestTable>? orderBy,
    _is.OrderByListBuilder<LiveRequestTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<LiveRequest>(
      where: where(LiveRequest.t),
      orderBy: orderBy?.call(LiveRequest.t),
      orderByList: orderByList?.call(LiveRequest.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LiveRequestTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<LiveRequest>(
      where: where?.call(LiveRequest.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [LiveRequest] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<LiveRequestTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<LiveRequest>(
      where: where(LiveRequest.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
