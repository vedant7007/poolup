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
import 'package:poolup_server/src/generated/protocol.dart' as _iju8kcvb;
import 'package:serverpod/serverpod.dart' as _is;
import 'quest.dart' as _ik9j81j5;

abstract class QuestProgress
    implements _is.SerializableModel, _is.ProtocolSerialization {
  QuestProgress._({
    required this.quest,
    required this.progress,
    required this.completed,
  });

  factory QuestProgress({
    required _ik9j81j5.Quest quest,
    required int progress,
    required bool completed,
  }) = _QuestProgressImpl;

  factory QuestProgress.fromJson(Map<String, dynamic> jsonSerialization) {
    return QuestProgress(
      quest: _iju8kcvb.Protocol().deserialize<_ik9j81j5.Quest>(
        jsonSerialization['quest'],
      ),
      progress: jsonSerialization['progress'] as int,
      completed: _is.BoolJsonExtension.fromJson(jsonSerialization['completed']),
    );
  }

  _ik9j81j5.Quest quest;

  int progress;

  bool completed;

  /// Returns a shallow copy of this [QuestProgress]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  QuestProgress copyWith({
    _ik9j81j5.Quest? quest,
    int? progress,
    bool? completed,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'QuestProgress',
      'quest': quest.toJson(),
      'progress': progress,
      'completed': completed,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'QuestProgress',
      'quest': quest.toJsonForProtocol(),
      'progress': progress,
      'completed': completed,
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _QuestProgressImpl extends QuestProgress {
  _QuestProgressImpl({
    required _ik9j81j5.Quest quest,
    required int progress,
    required bool completed,
  }) : super._(
         quest: quest,
         progress: progress,
         completed: completed,
       );

  /// Returns a shallow copy of this [QuestProgress]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  QuestProgress copyWith({
    _ik9j81j5.Quest? quest,
    int? progress,
    bool? completed,
  }) {
    return QuestProgress(
      quest: quest ?? this.quest.copyWith(),
      progress: progress ?? this.progress,
      completed: completed ?? this.completed,
    );
  }
}
