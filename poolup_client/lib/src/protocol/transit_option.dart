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

/// Public transport fallback when no pool is found (approximate).
abstract class TransitOption
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TransitOption._({
    required this.mode,
    required this.title,
    required this.detail,
    required this.approxFare,
    required this.approxMinutes,
    required this.walkKm,
  });

  factory TransitOption({
    required String mode,
    required String title,
    required String detail,
    required double approxFare,
    required int approxMinutes,
    required double walkKm,
  }) = _TransitOptionImpl;

  factory TransitOption.fromJson(Map<String, dynamic> jsonSerialization) {
    return TransitOption(
      mode: jsonSerialization['mode'] as String,
      title: jsonSerialization['title'] as String,
      detail: jsonSerialization['detail'] as String,
      approxFare: (jsonSerialization['approxFare'] as num).toDouble(),
      approxMinutes: jsonSerialization['approxMinutes'] as int,
      walkKm: (jsonSerialization['walkKm'] as num).toDouble(),
    );
  }

  String mode;

  String title;

  String detail;

  double approxFare;

  int approxMinutes;

  double walkKm;

  /// Returns a shallow copy of this [TransitOption]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TransitOption copyWith({
    String? mode,
    String? title,
    String? detail,
    double? approxFare,
    int? approxMinutes,
    double? walkKm,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TransitOption',
      'mode': mode,
      'title': title,
      'detail': detail,
      'approxFare': approxFare,
      'approxMinutes': approxMinutes,
      'walkKm': walkKm,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TransitOption',
      'mode': mode,
      'title': title,
      'detail': detail,
      'approxFare': approxFare,
      'approxMinutes': approxMinutes,
      'walkKm': walkKm,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _TransitOptionImpl extends TransitOption {
  _TransitOptionImpl({
    required String mode,
    required String title,
    required String detail,
    required double approxFare,
    required int approxMinutes,
    required double walkKm,
  }) : super._(
         mode: mode,
         title: title,
         detail: detail,
         approxFare: approxFare,
         approxMinutes: approxMinutes,
         walkKm: walkKm,
       );

  /// Returns a shallow copy of this [TransitOption]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TransitOption copyWith({
    String? mode,
    String? title,
    String? detail,
    double? approxFare,
    int? approxMinutes,
    double? walkKm,
  }) {
    return TransitOption(
      mode: mode ?? this.mode,
      title: title ?? this.title,
      detail: detail ?? this.detail,
      approxFare: approxFare ?? this.approxFare,
      approxMinutes: approxMinutes ?? this.approxMinutes,
      walkKm: walkKm ?? this.walkKm,
    );
  }
}
