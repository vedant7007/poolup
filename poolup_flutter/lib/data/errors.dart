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

void showError(Object e, [String? fallback]) {
  scaffoldMessengerKey.currentState?.showSnackBar(
    SnackBar(content: Text(errorText(e, fallback ?? 'Something went wrong'))),
  );
}
