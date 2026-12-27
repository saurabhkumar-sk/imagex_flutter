import 'dart:convert' show utf8;
import 'package:flutter/foundation.dart' show kIsWeb, mapEquals;
import 'package:flutter/services.dart' show Uint8List;
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// An [SvgLoader] that downloads and caches network SVGs via
/// [BaseCacheManager] (disk cache on mobile/desktop).
class CachedSvgNetworkLoader extends SvgLoader<Uint8List> {
  /// Creates a cached network SVG loader for [url].
  const CachedSvgNetworkLoader(
    this.url, {
    this.headers,
    this.cacheKeyOverride,
    this.cacheManager,
    super.theme,
    super.colorMapper,
  });

  /// Remote SVG URL.
  final String url;

  /// Optional HTTP request headers.
  final Map<String, String>? headers;

  /// Optional custom cache key. Defaults to [url].
  final String? cacheKeyOverride;

  /// Optional custom cache manager. Defaults to [DefaultCacheManager].
  final BaseCacheManager? cacheManager;

  @override
  Future<Uint8List?> prepareMessage(BuildContext? context) async {
    final manager = cacheManager ?? DefaultCacheManager();
    final file = await manager.getSingleFile(
      url,
      key: cacheKeyOverride ?? url,
      headers: headers ?? const <String, String>{},
    );
    return file.readAsBytes();
  }

  @override
  bool get provideSvgInIsolate => false;

  @override
  String provideSvg(Uint8List? message) =>
      utf8.decode(message!, allowMalformed: true);

  @override
  SvgCacheKey cacheKey(BuildContext? context) {
    return SvgCacheKey(
      keyData: _CachedSvgKey(
        url: url,
        cacheKeyOverride: cacheKeyOverride,
        headers: headers,
        cacheManager: cacheManager,
      ),
      theme: getTheme(context),
      colorMapper: colorMapper,
    );
  }

  @override
  int get hashCode => Object.hash(
    url,
    cacheKeyOverride,
    cacheManager,
    _headersHashCode(headers),
    theme,
    colorMapper,
  );

  @override
  bool operator ==(Object other) {
    return other is CachedSvgNetworkLoader &&
        other.url == url &&
        other.cacheKeyOverride == cacheKeyOverride &&
        other.cacheManager == cacheManager &&
        mapEquals(other.headers, headers) &&
        other.theme == theme &&
        other.colorMapper == colorMapper;
  }

  @override
  String toString() => 'CachedSvgNetworkLoader($url)';
}

class _CachedSvgKey {
  _CachedSvgKey({
    required this.url,
    required this.cacheKeyOverride,
    required Map<String, String>? headers,
    required this.cacheManager,
  }) : headers = headers == null
           ? null
           : Map<String, String>.unmodifiable(headers);

  final String url;
  final String? cacheKeyOverride;
  final Map<String, String>? headers;
  final BaseCacheManager? cacheManager;

  late final int _hashCode = Object.hash(
    url,
    cacheKeyOverride,
    cacheManager,
    _headersHashCode(headers),
  );

  @override
  int get hashCode => _hashCode;

  @override
  bool operator ==(Object other) {
    return other is _CachedSvgKey &&
        other.url == url &&
        other.cacheKeyOverride == cacheKeyOverride &&
        other.cacheManager == cacheManager &&
        mapEquals(other.headers, headers);
  }
}

int _headersHashCode(Map<String, String>? headers) {
  if (headers == null) return 0;
  return Object.hashAllUnordered(
    headers.entries.map((entry) => Object.hash(entry.key, entry.value)),
  );
}

/// Removes a cached network SVG from disk cache and in-memory `svg.cache`.
Future<void> evictSvgFromCache(
  String url, {
  String? cacheKey,
  Map<String, String>? headers,
  BaseCacheManager? cacheManager,
  SvgTheme? theme,
  BuildContext? context,
}) async {
  final cachedLoader = CachedSvgNetworkLoader(
    url,
    headers: headers,
    cacheKeyOverride: cacheKey,
    cacheManager: cacheManager,
    theme: theme,
  );
  final networkLoader = SvgNetworkLoader(url, headers: headers, theme: theme);
  final cachedKey = cachedLoader.cacheKey(context);
  final networkKey = networkLoader.cacheKey(context);
  if (!kIsWeb) {
    try {
      final manager = cacheManager ?? DefaultCacheManager();
      await manager.removeFile(cacheKey ?? url);
    } catch (_) {
      // Ignore cache eviction errors in environments without cache storage.
    }
  }
  svg.cache.evict(cachedKey);
  svg.cache.evict(networkKey);
}
