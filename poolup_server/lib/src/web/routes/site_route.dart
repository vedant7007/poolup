import 'dart:async';
import 'dart:io';

import 'package:serverpod/serverpod.dart';

/// Serves the PoolUp product website from `web/site` under [mountPath].
///
/// - `/site` and `/site/` redirect to `/site/index.html`, so relative links
///   in the pages resolve correctly.
/// - `/site/features` serves `features.html` (pretty URLs).
/// - Everything else is served as a static file with a short cache, so new
///   deploys show up within a few minutes.
class SiteRoute extends Route {
  SiteRoute(this.root, {this.mountPath = '/site'})
    : _files = StaticHandler.directory(
        root,
        cacheControl: (_, _) =>
            CacheControlHeader(publicCache: true, maxAge: 300),
      ),
      super(methods: {Method.get, Method.head}, path: '/**');

  final Directory root;
  final String mountPath;
  final StaticHandler _files;

  @override
  FutureOr<Result> handleCall(Session session, Request request) {
    final segments = request.remainingPath.segments;
    if (segments.isEmpty) {
      return Response.found(Uri.parse('$mountPath/index.html'));
    }
    final last = segments.last;
    if (!last.contains('.')) {
      final page = File.fromUri(
        root.uri.resolveUri(
          Uri(
            pathSegments: [...segments.take(segments.length - 1), '$last.html'],
          ),
        ),
      );
      if (page.existsSync()) {
        return Response.found(
          Uri.parse(
            '$mountPath/${[...segments.take(segments.length - 1), '$last.html'].join('/')}',
          ),
        );
      }
    }
    return _files.call(request);
  }
}
