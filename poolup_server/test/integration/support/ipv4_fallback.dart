import 'dart:io';

/// Serverpod binds its servers to `::`. Some CI containers have no IPv6
/// at all, so binding fails. When that happens, bind to IPv4 instead.
void useIpv4FallbackIfNeeded() {
  if (_ipv6Works()) return;
  IOOverrides.global = _Ipv4Overrides();
}

bool _ipv6Works() {
  try {
    return File('/proc/net/if_inet6').existsSync() || !Platform.isLinux;
  } catch (_) {
    return true;
  }
}

final class _Ipv4Overrides extends IOOverrides {
  @override
  Future<ServerSocket> serverSocketBind(
    dynamic address,
    int port, {
    int backlog = 0,
    bool v6Only = false,
    bool shared = false,
  }) {
    final a = address == InternetAddress.anyIPv6
        ? InternetAddress.anyIPv4
        : address;
    return super.serverSocketBind(
      a,
      port,
      backlog: backlog,
      v6Only: false,
      shared: shared,
    );
  }
}
