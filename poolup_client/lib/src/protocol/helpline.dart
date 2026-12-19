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

abstract class Helpline
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Helpline._({
    required this.label,
    required this.number,
  });

  factory Helpline({
    required String label,
    required String number,
  }) = _HelplineImpl;

  factory Helpline.fromJson(Map<String, dynamic> jsonSerialization) {
    return Helpline(
      label: jsonSerialization['label'] as String,
      number: jsonSerialization['number'] as String,
    );
  }

  String label;

  String number;

  /// Returns a shallow copy of this [Helpline]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Helpline copyWith({
    String? label,
    String? number,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Helpline',
      'label': label,
      'number': number,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Helpline',
      'label': label,
      'number': number,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _HelplineImpl extends Helpline {
  _HelplineImpl({
    required String label,
    required String number,
  }) : super._(
         label: label,
         number: number,
       );

  /// Returns a shallow copy of this [Helpline]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Helpline copyWith({
    String? label,
    String? number,
  }) {
    return Helpline(
      label: label ?? this.label,
      number: number ?? this.number,
    );
  }
}
