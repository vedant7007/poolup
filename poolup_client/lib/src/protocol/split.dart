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
import 'split_status.dart' as _iq9ucdy6;

abstract class Split
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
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
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['paidAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int rideId;

  int payerId;

  int payeeId;

  double amount;

  _iq9ucdy6.SplitStatus status;

  String upiLink;

  DateTime? paidAt;

  /// Returns a shallow copy of this [Split]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Split copyWith({
    int? id,
    int? rideId,
    int? payerId,
    int? payeeId,
    double? amount,
    _iq9ucdy6.SplitStatus? status,
    String? upiLink,
    DateTime? paidAt = const _isc.$UndefinedDateTime(),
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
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
  @_isc.useResult
  @override
  Split copyWith({
    Object? id = _Undefined,
    int? rideId,
    int? payerId,
    int? payeeId,
    double? amount,
    _iq9ucdy6.SplitStatus? status,
    String? upiLink,
    DateTime? paidAt = const _isc.$UndefinedDateTime(),
  }) {
    return Split(
      id: id is int? ? id : this.id,
      rideId: rideId ?? this.rideId,
      payerId: payerId ?? this.payerId,
      payeeId: payeeId ?? this.payeeId,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      upiLink: upiLink ?? this.upiLink,
      paidAt: paidAt is _isc.UndefinedSentinel ? this.paidAt : paidAt,
    );
  }
}
