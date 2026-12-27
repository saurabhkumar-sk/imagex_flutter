# ImageX Flutter

A reusable Flutter image widget supporting Asset, Network, File, Memory, Base64 / data URI, and SVG images with caching, shimmer placeholders, retry, theming, accessibility, avatar helpers, Web/Wasm compatibility, and a full-screen image viewer.

## imagex_flutter

[![pub package](https://img.shields.io/pub/v/imagex_flutter.svg)](https://pub.dev/packages/imagex_flutter)
[![Pub Likes](https://img.shields.io/pub/likes/imagex_flutter)](https://pub.dev/packages/imagex_flutter)
[![Pub Points](https://img.shields.io/pub/points/imagex_flutter)](https://pub.dev/packages/imagex_flutter)

### Resources

- **Pub.dev:** https://pub.dev/packages/imagex_flutter
- **Documentation:** https://saurabhkumar-sk.github.io/portfolio/projects/imagex-flutter

## Features

- **Multi-source support**: Asset, Network, File (IO platforms with Web/Wasm-safe fallback), Memory (`Uint8List`), Base64 / `data:` URIs, and SVG.
- **Smart auto-detection**: Detects URLs, Unix & Windows file paths, `file://` URIs, `data:` URIs, and `.svg` URLs even with query parameters or fragments.
- **Caching & performance**: Disk/memory caching for network raster images (`cached_network_image` `4.x`) and network SVGs (`flutter_cache_manager`), `memCacheWidth`/`memCacheHeight`, `maxWidthDiskCache`/`maxHeightDiskCache`, `cacheKey`, `cacheManager`, `minFrameDuration`, `ImageX.precache`, and `ImageX.evictCache`.
- **Placeholders, progress & retry**: Dark-mode-aware shimmer placeholder, custom `progressBuilder`, built-in `enableRetry` action, and once-per-failure `onError` callback.
- **SVG support**: `errorBuilder` fallback on all SVG sources, `svgColor`, `svgTheme`, `package`, and disk caching for network SVGs.
- **Styling & avatars**: `borderRadius` / `customBorderRadius`, `shape`, `border`, `backgroundColor`, `boxShadow`, `padding`, `alignment`, `colorBlendMode`, `aspectRatio`, `thumbnailUrl`, and `ImageX.avatar` (initials fallback + status badge).
- **Accessibility**: `semanticLabel`, `excludeFromSemantics`, and no unnecessary `GestureDetector` wrapper when non-interactive.
- **App-wide config**: `ImageXConfig` (`InheritedWidget`) for default placeholders, error widgets, shimmer colors, headers, cache manager, durations, retry, and SVG theme.
- **Full-screen viewer**: Zoom-aware `PageView` physics, double-tap zoom, swipe-down to dismiss, `Hero` animations, captions, thumbnail strip, custom `overlayBuilder`, and `openImageViewerItems` for rich/in-memory items.

## Requirements

- Dart `^3.12.0`
- Flutter `>=3.44.0`

## Getting started

Add `imagex_flutter` to your `pubspec.yaml`:

```yaml
dependencies:
  imagex_flutter: ^0.1.0
```

Then run:

```bash
flutter pub get
```

## Usage

### Simple & Named Constructors

```dart
import 'package:imagex_flutter/imagex_flutter.dart';

// Auto-detection
ImageX(path: 'https://example.com/image.png');
ImageX(path: 'assets/images/logo.png');
ImageX(path: 'https://cdn.example.com/icon.svg?v=2');
ImageX(bytes: myUint8List);

// Explicit named constructors
ImageX.network(
  'https://example.com/photo.jpg',
  thumbnailUrl: 'https://example.com/photo_thumb.jpg',
  width: 240,
  aspectRatio: 16 / 9,
  fit: BoxFit.cover,
  borderRadius: 12,
  memCacheWidth: 480,
  enableRetry: true,
  progressBuilder: (context, progress) =>
      Center(child: CircularProgressIndicator(value: progress)),
);

ImageX.asset('icons/logo.png', package: 'my_design_system');
ImageX.file('/path/to/local/image.png');
ImageX.memory(myUint8List);
ImageX.base64('data:image/png;base64,iVBORw0KGgo...');
ImageX.svg(
  path: 'assets/icons/home.svg',
  svgColor: const ColorFilter.mode(Colors.blue, BlendMode.srcIn),
  svgTheme: const SvgTheme(currentColor: Colors.blue),
);
```

### Avatar with Initials Fallback & Badge

```dart
ImageX.avatar(
  path: user.avatarUrl, // nullable - falls back to initials when null/failed
  name: 'Saurabh Kumar',
  size: 56,
  border: Border.all(color: Colors.white, width: 2),
  badge: Container(
    width: 14,
    height: 14,
    decoration: BoxDecoration(
      color: Colors.green,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 2),
    ),
  ),
);
```

### Global Configuration

```dart
ImageXConfig(
  data: ImageXConfigData(
    enableRetry: true,
    cacheNetworkSvg: true,
    httpHeaders: const {'Authorization': 'Bearer <token>'},
    fadeInDuration: const Duration(milliseconds: 300),
    shimmerBaseColor: Colors.grey.shade300,
    shimmerHighlightColor: Colors.grey.shade100,
  ),
  child: const MyApp(),
);
```

### Full-Screen Image Viewer

```dart
ImageX.network(
  'https://example.com/image1.png',
  heroTag: 'gallery-1',
  useImageViewer: true,
  showViewerThumbnails: true,
  imageList: const [
    'https://example.com/image1.png',
    'https://example.com/image2.png',
  ],
  viewerCaptions: const ['First photo', 'Second photo'],
);

// Or open programmatically with rich items (including memory bytes):
openImageViewerItems(
  context,
  [
    ImageViewerItem(path: 'https://example.com/a.png', caption: 'Remote'),
    ImageViewerItem(bytes: myBytes, caption: 'In-memory'),
  ],
  0,
  showThumbnailStrip: true,
);
```

### Precaching & Cache Eviction

```dart
await ImageX.precache(context, path: 'https://example.com/hero.jpg');
await ImageX.evictCache('https://example.com/hero.jpg');
```

## Additional information

For issues or contributions, please visit the [GitHub repository](https://github.com/saurabhkumar-sk/imagex_flutter).
