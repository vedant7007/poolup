import '../generated/protocol.dart';

/// Errors the app can show to the user as-is (`e.message`).
/// `code` lets the app branch: invalid_input, not_allowed, not_found.
PoolUpException invalid(String message) =>
    PoolUpException(code: 'invalid_input', message: message);

PoolUpException notAllowed(String message) =>
    PoolUpException(code: 'not_allowed', message: message);

PoolUpException notFound(String message) =>
    PoolUpException(code: 'not_found', message: message);
