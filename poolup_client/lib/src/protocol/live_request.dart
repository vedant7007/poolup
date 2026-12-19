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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// "I need a ride now": valid for 20 minutes, first driver to accept wins.
/// status: searching | accepted | expired | cancelled | completed
abstract class LiveRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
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
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      expiresAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
      driverId: jsonSerialization['driverId'] as int?,
      driverPlanId: jsonSerialization['driverPlanId'] as int?,
      acceptedAt: jsonSerialization['acceptedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['acceptedAt'],
            ),
      etaMinutes: jsonSerialization['etaMinutes'] as int?,
      estShare: (jsonSerialization['estShare'] as num?)?.toDouble(),
      shareToken: jsonSerialization['shareToken'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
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

  /// Returns a shallow copy of this [LiveRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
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
    DateTime? acceptedAt = const _isc.$UndefinedDateTime(),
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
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
  @_isc.useResult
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
    DateTime? acceptedAt = const _isc.$UndefinedDateTime(),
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
      acceptedAt: acceptedAt is _isc.UndefinedSentinel
          ? this.acceptedAt
          : acceptedAt,
      etaMinutes: etaMinutes is int? ? etaMinutes : this.etaMinutes,
      estShare: estShare ?? this.estShare,
      shareToken: shareToken is String? ? shareToken : this.shareToken,
    );
  }
}
