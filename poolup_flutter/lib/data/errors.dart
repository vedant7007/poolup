import 'package:flutter/material.dart';
import 'package:poolup_client/poolup_client.dart' show PoolUpException;

/// Global messenger so unhandled action errors still reach the user.
final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// The user-facing text for an error: the server's own message for a
/// PoolUpException, else [fallback].
String errorText(Object e, [String fallback = 'Something went wrong']) {
  if (e is PoolUpException) return e.message;
  return fallback;
}

/// True when the server no longer knows the saved rider (e.g. after a re-seed).
bool isRiderGone(Object e) =>
    e is PoolUpException &&
    e.code == 'not_found' &&
    RegExp(r'^Rider (\d+ )?not found$').hasMatch(e.message);

void showError(Object e, [String? fallback]) {
  scaffoldMessengerKey.currentState?.showSnackBar(
    SnackBar(content: Text(errorText(e, fallback ?? 'Something went wrong'))),
  );
}
