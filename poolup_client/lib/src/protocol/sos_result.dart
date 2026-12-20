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
import 'package:poolup_client/src/protocol/protocol.dart' as _ipk7q09a;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'emergency_contact.dart' as _ix4iatm0;
import 'helpline.dart' as _iwv4gkec;
import 'sos_event.dart' as _i7f2funx;

/// Returned by an SOS press. The app never auto-dials.
abstract class SosResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SosResult._({
    required this.event,
    required this.contacts,
    required this.helplines,
    required this.shareToken,
    this.alerted,
  });

  factory SosResult({
    required _i7f2funx.SosEvent event,
    required List<_ix4iatm0.EmergencyContact> contacts,
    required List<_iwv4gkec.Helpline> helplines,
    required String shareToken,
    List<String>? alerted,
  }) = _SosResultImpl;

  factory SosResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return SosResult(
      event: _ipk7q09a.Protocol().deserialize<_i7f2funx.SosEvent>(
        jsonSerialization['event'],
      ),
      contacts: _ipk7q09a.Protocol()
          .deserialize<List<_ix4iatm0.EmergencyContact>>(
            jsonSerialization['contacts'],
          ),
      helplines: _ipk7q09a.Protocol().deserialize<List<_iwv4gkec.Helpline>>(
        jsonSerialization['helplines'],
      ),
      shareToken: jsonSerialization['shareToken'] as String,
      alerted: jsonSerialization['alerted'] == null
          ? null
          : _ipk7q09a.Protocol().deserialize<List<String>>(
              jsonSerialization['alerted'],
            ),
    );
  }

  _i7f2funx.SosEvent event;

  List<_ix4iatm0.EmergencyContact> contacts;

  List<_iwv4gkec.Helpline> helplines;

  String shareToken;

  /// Who was alerted automatically, one line per contact, e.g.
  /// "Asha: SMS, WhatsApp, call". Empty when messaging is not set up.
  List<String>? alerted;

  /// Returns a shallow copy of this [SosResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SosResult copyWith({
    _i7f2funx.SosEvent? event,
    List<_ix4iatm0.EmergencyContact>? contacts,
    List<_iwv4gkec.Helpline>? helplines,
    String? shareToken,
    List<String>? alerted = const _isc.$UndefinedList<String>(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SosResult',
      'event': event.toJson(),
      'contacts': contacts.toJson(valueToJson: (v) => v.toJson()),
      'helplines': helplines.toJson(valueToJson: (v) => v.toJson()),
      'shareToken': shareToken,
      if (alerted != null) 'alerted': alerted?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SosResult',
      'event': event.toJsonForProtocol(),
      'contacts': contacts.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'helplines': helplines.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'shareToken': shareToken,
      if (alerted != null) 'alerted': alerted?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _SosResultImpl extends SosResult {
  _SosResultImpl({
    required _i7f2funx.SosEvent event,
    required List<_ix4iatm0.EmergencyContact> contacts,
    required List<_iwv4gkec.Helpline> helplines,
    required String shareToken,
    List<String>? alerted,
  }) : super._(
         event: event,
         contacts: contacts,
         helplines: helplines,
         shareToken: shareToken,
         alerted: alerted,
       );

  /// Returns a shallow copy of this [SosResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SosResult copyWith({
    _i7f2funx.SosEvent? event,
    List<_ix4iatm0.EmergencyContact>? contacts,
    List<_iwv4gkec.Helpline>? helplines,
    String? shareToken,
    List<String>? alerted = const _isc.$UndefinedList<String>(),
  }) {
    return SosResult(
      event: event ?? this.event.copyWith(),
      contacts: contacts ?? this.contacts.map((e0) => e0.copyWith()).toList(),
      helplines:
          helplines ?? this.helplines.map((e0) => e0.copyWith()).toList(),
      shareToken: shareToken ?? this.shareToken,
      alerted: alerted is _isc.UndefinedSentinel
          ? this.alerted?.map((e0) => e0).toList()
          : alerted,
    );
  }
}
