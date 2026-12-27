# Changelog

## 0.1.1
 └─ Added `documentation` metadata URL in `pubspec.yaml` pointing to the documentation site.

## 0.1.0
 ├─ **Breaking (SDK):** Raised minimum Dart SDK to `^3.12.0` and Flutter to `>=3.44.0` to support upgraded dependencies (`cached_network_image ^4.1.2`, `flutter_svg ^2.6.0`, `shimmer ^4.0.0`).
 ├─ Added `flutter_cache_manager ^3.6.0` as a direct dependency and disk caching for network SVGs on IO platforms (`CachedSvgNetworkLoader`).
 ├─ Added Web/Wasm-safe conditional file loading (isolated `dart:io`).
 ├─ Added named constructors: `ImageX.network`, `ImageX.asset`, `ImageX.file`, `ImageX.memory`, `ImageX.svg`, `ImageX.base64`, and `ImageX.avatar` (initials fallback, border, badge).
 ├─ Added `ImageXConfig` / `ImageXConfigData` for app-wide defaults, dark-mode-aware shimmer, `progressBuilder`, `thumbnailUrl`, `enableRetry`, `onError`, `svgTheme`, `memCacheWidth`/`memCacheHeight`, `maxWidthDiskCache`/`maxHeightDiskCache`, `cacheKey`, `cacheManager`, `minFrameDuration`, `semanticLabel`, `excludeFromSemantics`, `ImageX.precache`, and `ImageX.evictCache`.
 ├─ Upgraded source detection for query-string/fragment `.svg` URLs, Windows/UNC paths, `file://` URIs, and `data:` URIs / base64 strings; added `errorBuilder` on all SVG sources and conditional `GestureDetector` wrapping.
 ├─ Upgraded full-screen viewer with `ImageViewerItem`, `openImageViewerItems`, zoom-aware `PageView` scroll locking, double-tap zoom, swipe-down to dismiss, `Hero` tags, captions, thumbnail strip, and `overlayBuilder`.
 └─ Updated example app, README, and expanded unit & widget test suite (22 tests).

## 0.0.4
 └─ Enhanced documentation.

## 0.0.3
 ├─ Added shimmer effect as default placeholder.
 ├─ Added support for Memory images (Uint8List).
 └─ Added GitHub Actions CI workflow.
 
## 0.0.2
 ├─ Added GitHub Actions CI workflow.
 ├─ Improved package documentation.
 └─ Added image viewer improvements.

## 0.0.1
 ├─ Initial release.
 ├─ Added ImageX widget.
 └─ Added support for Asset, Network, SVG, and File images.
