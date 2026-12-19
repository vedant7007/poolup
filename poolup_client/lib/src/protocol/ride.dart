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
import 'ride_status.dart' as _i68drtv8;

abstract class Ride
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Ride._({
    this.id,
    required this.crewId,
    required this.date,
    required this.status,
    required this.pin,
    required this.distanceKm,
    double? tollCost,
    double? detourKm,
    double? petrolPrice,
    double? totalCost,
    double? perHead,
    this.completedAt,
  }) : tollCost = tollCost ?? 0.0,
       detourKm = detourKm ?? 0.0,
       petrolPrice = petrolPrice ?? 115.69,
       totalCost = totalCost ?? 0.0,
       perHead = perHead ?? 0.0;

  factory Ride({
    int? id,
    required int crewId,
    required DateTime date,
    required _i68drtv8.RideStatus status,
    required String pin,
    required double distanceKm,
    double? tollCost,
    double? detourKm,
    double? petrolPrice,
    double? totalCost,
    double? perHead,
    DateTime? completedAt,
  }) = _RideImpl;

  factory Ride.fromJson(Map<String, dynamic> jsonSerialization) {
    return Ride(
      id: jsonSerialization['id'] as int?,
      crewId: jsonSerialization['crewId'] as int,
      date: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['date']),
      status: _i68drtv8.RideStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      pin: jsonSerialization['pin'] as String,
      distanceKm: (jsonSerialization['distanceKm'] as num).toDouble(),
      tollCost: (jsonSerialization['tollCost'] as num?)?.toDouble(),
      detourKm: (jsonSerialization['detourKm'] as num?)?.toDouble(),
      petrolPrice: (jsonSerialization['petrolPrice'] as num?)?.toDouble(),
      totalCost: (jsonSerialization['totalCost'] as num?)?.toDouble(),
      perHead: (jsonSerialization['perHead'] as num?)?.toDouble(),
      completedAt: jsonSerialization['completedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['completedAt'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int crewId;

  DateTime date;

  _i68drtv8.RideStatus status;

  String pin;

  double distanceKm;

  double tollCost;

  double detourKm;

  double petrolPrice;

  double totalCost;

  double perHead;

  DateTime? completedAt;

  /// Returns a shallow copy of this [Ride]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Ride copyWith({
    int? id,
    int? crewId,
    DateTime? date,
    _i68drtv8.RideStatus? status,
    String? pin,
    double? distanceKm,
    double? tollCost,
    double? detourKm,
    double? petrolPrice,
    double? totalCost,
    double? perHead,
    DateTime? completedAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Ride',
      if (id != null) 'id': id,
      'crewId': crewId,
      'date': date.toJson(),
      'status': status.toJson(),
      'pin': pin,
      'distanceKm': distanceKm,
      'tollCost': tollCost,
      'detourKm': detourKm,
      'petrolPrice': petrolPrice,
      'totalCost': totalCost,
      'perHead': perHead,
      if (completedAt != null) 'completedAt': completedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Ride',
      if (id != null) 'id': id,
      'crewId': crewId,
      'date': date.toJson(),
      'status': status.toJson(),
      'pin': pin,
      'distanceKm': distanceKm,
      'tollCost': tollCost,
      'detourKm': detourKm,
      'petrolPrice': petrolPrice,
      'totalCost': totalCost,
      'perHead': perHead,
      if (completedAt != null) 'completedAt': completedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RideImpl extends Ride {
  _RideImpl({
    int? id,
    required int crewId,
    required DateTime date,
    required _i68drtv8.RideStatus status,
    required String pin,
    required double distanceKm,
    double? tollCost,
    double? detourKm,
    double? petrolPrice,
    double? totalCost,
    double? perHead,
    DateTime? completedAt,
  }) : super._(
         id: id,
         crewId: crewId,
         date: date,
         status: status,
         pin: pin,
         distanceKm: distanceKm,
         tollCost: tollCost,
         detourKm: detourKm,
         petrolPrice: petrolPrice,
         totalCost: totalCost,
         perHead: perHead,
         completedAt: completedAt,
       );

  /// Returns a shallow copy of this [Ride]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Ride copyWith({
    Object? id = _Undefined,
    int? crewId,
    DateTime? date,
    _i68drtv8.RideStatus? status,
    String? pin,
    double? distanceKm,
    double? tollCost,
    double? detourKm,
    double? petrolPrice,
    double? totalCost,
    double? perHead,
    DateTime? completedAt = const _isc.$UndefinedDateTime(),
  }) {
    return Ride(
      id: id is int? ? id : this.id,
      crewId: crewId ?? this.crewId,
      date: date ?? this.date,
      status: status ?? this.status,
      pin: pin ?? this.pin,
      distanceKm: distanceKm ?? this.distanceKm,
      tollCost: tollCost ?? this.tollCost,
      detourKm: detourKm ?? this.detourKm,
      petrolPrice: petrolPrice ?? this.petrolPrice,
      totalCost: totalCost ?? this.totalCost,
      perHead: perHead ?? this.perHead,
      completedAt: completedAt is _isc.UndefinedSentinel
          ? this.completedAt
          : completedAt,
    );
  }
}
