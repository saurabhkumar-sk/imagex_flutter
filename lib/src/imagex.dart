import 'dart:math' as math;
import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shimmer/shimmer.dart';
import 'cached_svg_loader.dart';
import 'image_type.dart';
import 'image_viewer.dart';
import 'imagex_config.dart';
import 'platform_image.dart';
import 'source_utils.dart';

/// Builder for download progress indicators on network raster images.
///
/// [progress] ranges from `0.0` to `1.0`, or is `null` when total size is
/// unknown.
typedef ImageXProgressBuilder =
    Widget Function(BuildContext context, double? progress);

/// A universal image widget supporting Asset, Network, File, Memory, Base64 /
/// data URI, and SVG images with caching, shimmer placeholders, retry,
/// theming, accessibility, avatar helpers, and an optional full-screen viewer.
class ImageX extends StatefulWidget {
  /// Path, URL, or `data:` URI of the image.
  final String? path;

  /// Raw image bytes for in-memory raster or SVG images.
  final Uint8List? bytes;

  /// Raw or `data:` URI base64 string (set by [ImageX.base64]).
  final String? _base64Data;

  /// Optional low-resolution thumbnail URL displayed underneath while a network
  /// image loads.
  final String? thumbnailUrl;

  /// Width constraint passed to the image/container.
  final double? width;

  /// Height constraint passed to the image/container.
  final double? height;

  /// Optional aspect ratio wrapper applied around the image.
  final double? aspectRatio;

  /// How the image is inscribed into its allocated space.
  final BoxFit fit;

  /// How the image is aligned within its bounds.
  final AlignmentGeometry alignment;

  /// Optional widget shown while the image loads.
  final Widget? placeholder;

  /// Optional download progress builder for network raster images.
  final ImageXProgressBuilder? progressBuilder;

  /// Optional widget shown when loading fails.
  final Widget? errorWidget;

  /// Optional color blended with raster images.
  final Color? color;

  /// Blend mode used with [color] for raster images.
  final BlendMode? colorBlendMode;

  /// Optional color filter applied to SVG images.
  final ColorFilter? svgColor;

  /// Optional SVG theme used when parsing SVG elements.
  final SvgTheme? svgTheme;

  /// Scale passed to raster images.
  final double? scale;

  /// Uniform corner radius. Ignored when [customBorderRadius] is provided or
  /// [shape] is [BoxShape.circle].
  final double? borderRadius;

  /// Custom (asymmetric or directional) corner radius.
  final BorderRadiusGeometry? customBorderRadius;

  /// Container clip shape (`rectangle` or `circle`).
  final BoxShape shape;

  /// Optional border drawn above the clipped image.
  final BoxBorder? border;

  /// Optional background color behind the image / fallback.
  final Color? backgroundColor;

  /// Optional drop shadow applied to the outer container.
  final List<BoxShadow>? boxShadow;

  /// Optional inner padding around the image.
  final EdgeInsetsGeometry? padding;

  /// Optional HTTP headers merged over [ImageXConfigData.httpHeaders].
  final Map<String, String>? httpHeaders;

  /// Explicit source or SVG type override.
  final ImageType? type;

  /// Asset package name when loading bundled assets from another package.
  final String? package;

  /// Optional tap callback. When both [onTap] and [useImageViewer] are null /
  /// false, no [GestureDetector] wrapper is added.
  final VoidCallback? onTap;

  /// Callback invoked once per failure when loading fails.
  final ValueChanged<Object>? onError;

  /// Whether to open the full-screen image viewer on tap.
  final bool useImageViewer;

  /// List of images to show in the viewer. If null, only [path] (or [bytes])
  /// is shown.
  final List<String>? imageList;

  /// Optional captions matching [imageList] (or the single image).
  final List<String>? viewerCaptions;

  /// Optional custom viewer background color.
  final Color viewerBackgroundColor;

  /// Whether to show a thumbnail strip in the gallery viewer.
  final bool showViewerThumbnails;

  /// Optional custom overlay builder for the full-screen viewer.
  final ImageViewerOverlayBuilder? viewerOverlayBuilder;

  /// Optional Hero tag shared with the full-screen viewer or another route.
  final Object? heroTag;

  /// Optional memory resize width (`memCacheWidth` / `cacheWidth`).
  final int? memCacheWidth;

  /// Optional memory resize height (`memCacheHeight` / `cacheHeight`).
  final int? memCacheHeight;

  /// Optional maximum disk cache width for network raster images.
  final int? maxWidthDiskCache;

  /// Optional maximum disk cache height for network raster images.
  final int? maxHeightDiskCache;

  /// Optional custom cache key for cached network raster/SVG images.
  final String? cacheKey;

  /// Optional custom cache manager overriding [ImageXConfigData.cacheManager].
  final BaseCacheManager? cacheManager;

  /// Minimum frame duration for short frames in animated GIF/WebP/APNG images.
  final Duration? minFrameDuration;

  /// Whether network SVGs should be disk-cached on IO platforms.
  final bool? cacheNetworkSvg;

  /// Fade-in duration for network raster images.
  final Duration? fadeInDuration;

  /// Placeholder fade-out duration for network raster images.
  final Duration? fadeOutDuration;

  /// Whether to keep displaying the old image when the source changes.
  final bool gaplessPlayback;

  /// Whether to animate the default placeholder with a shimmer effect.
  final bool? enableShimmer;

  /// Custom shimmer base color overriding theme/config defaults.
  final Color? shimmerBaseColor;

  /// Custom shimmer highlight color overriding theme/config defaults.
  final Color? shimmerHighlightColor;

  /// Whether the default error UI offers a retry action.
  final bool? enableRetry;

  /// Semantic description for screen readers.
  final String? semanticLabel;

  /// Whether to exclude this image from semantics.
  final bool excludeFromSemantics;

  /// When `true`, allows both [path] and [bytes] to be null/empty and renders
  /// the fallback/error widget instead of throwing an assertion error.
  final bool allowEmpty;

  /// Optional fallback initials rendered on empty/failed images (used by
  /// [ImageX.avatar]).
  final String? fallbackInitials;

  /// Optional badge widget positioned at the bottom-end corner (used by
  /// [ImageX.avatar]).
  final Widget? badge;

  /// Creates an [ImageX] widget that auto-detects the image source.
  const ImageX({
    super.key,
    this.path,
    this.bytes,
    this.thumbnailUrl,
    this.width,
    this.height,
    this.aspectRatio,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.placeholder,
    this.progressBuilder,
    this.errorWidget,
    this.color,
    this.colorBlendMode,
    this.svgColor,
    this.svgTheme,
    this.scale,
    this.borderRadius,
    this.customBorderRadius,
    this.shape = BoxShape.rectangle,
    this.border,
    this.backgroundColor,
    this.boxShadow,
    this.padding,
    this.httpHeaders,
    this.type,
    this.package,
    this.onTap,
    this.onError,
    this.useImageViewer = false,
    this.imageList,
    this.viewerCaptions,
    this.viewerBackgroundColor = Colors.black,
    this.showViewerThumbnails = false,
    this.viewerOverlayBuilder,
    this.heroTag,
    this.memCacheWidth,
    this.memCacheHeight,
    this.maxWidthDiskCache,
    this.maxHeightDiskCache,
    this.cacheKey,
    this.cacheManager,
    this.minFrameDuration,
    this.cacheNetworkSvg,
    this.fadeInDuration,
    this.fadeOutDuration,
    this.gaplessPlayback = false,
    this.enableShimmer,
    this.shimmerBaseColor,
    this.shimmerHighlightColor,
    this.enableRetry,
    this.semanticLabel,
    this.excludeFromSemantics = false,
    this.allowEmpty = false,
    this.fallbackInitials,
    this.badge,
  }) : _base64Data = null,
       assert(
         allowEmpty || path != null || bytes != null,
         'Either path or bytes must be provided',
       );

  /// Creates a network image widget backed by [CachedNetworkImage] (or cached
  /// SVG loader for `.svg` URLs).
  const ImageX.network(
    String url, {
    super.key,
    this.thumbnailUrl,
    this.width,
    this.height,
    this.aspectRatio,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.placeholder,
    this.progressBuilder,
    this.errorWidget,
    this.color,
    this.colorBlendMode,
    this.svgColor,
    this.svgTheme,
    this.scale,
    this.borderRadius,
    this.customBorderRadius,
    this.shape = BoxShape.rectangle,
    this.border,
    this.backgroundColor,
    this.boxShadow,
    this.padding,
    this.httpHeaders,
    this.onTap,
    this.onError,
    this.useImageViewer = false,
    this.imageList,
    this.viewerCaptions,
    this.viewerBackgroundColor = Colors.black,
    this.showViewerThumbnails = false,
    this.viewerOverlayBuilder,
    this.heroTag,
    this.memCacheWidth,
    this.memCacheHeight,
    this.maxWidthDiskCache,
    this.maxHeightDiskCache,
    this.cacheKey,
    this.cacheManager,
    this.minFrameDuration,
    this.cacheNetworkSvg,
    this.fadeInDuration,
    this.fadeOutDuration,
    this.gaplessPlayback = false,
    this.enableShimmer,
    this.shimmerBaseColor,
    this.shimmerHighlightColor,
    this.enableRetry,
    this.semanticLabel,
    this.excludeFromSemantics = false,
    this.allowEmpty = false,
  }) : path = url,
       bytes = null,
       _base64Data = null,
       type = ImageType.network,
       package = null,
       fallbackInitials = null,
       badge = null;

  /// Creates an asset image widget (raster or `.svg`).
  const ImageX.asset(
    String assetPath, {
    super.key,
    this.package,
    this.width,
    this.height,
    this.aspectRatio,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.placeholder,
    this.errorWidget,
    this.color,
    this.colorBlendMode,
    this.svgColor,
    this.svgTheme,
    this.scale,
    this.borderRadius,
    this.customBorderRadius,
    this.shape = BoxShape.rectangle,
    this.border,
    this.backgroundColor,
    this.boxShadow,
    this.padding,
    this.onTap,
    this.onError,
    this.useImageViewer = false,
    this.imageList,
    this.viewerCaptions,
    this.viewerBackgroundColor = Colors.black,
    this.showViewerThumbnails = false,
    this.viewerOverlayBuilder,
    this.heroTag,
    this.memCacheWidth,
    this.memCacheHeight,
    this.gaplessPlayback = false,
    this.enableShimmer,
    this.shimmerBaseColor,
    this.shimmerHighlightColor,
    this.enableRetry,
    this.semanticLabel,
    this.excludeFromSemantics = false,
  }) : path = assetPath,
       bytes = null,
       _base64Data = null,
       thumbnailUrl = null,
       progressBuilder = null,
       httpHeaders = null,
       type = ImageType.asset,
       maxWidthDiskCache = null,
       maxHeightDiskCache = null,
       cacheKey = null,
       cacheManager = null,
       minFrameDuration = null,
       cacheNetworkSvg = null,
       fadeInDuration = null,
       fadeOutDuration = null,
       allowEmpty = false,
       fallbackInitials = null,
       badge = null;

  /// Creates a local file image widget on IO platforms (gracefully renders
  /// error fallback on Web/Wasm).
  const ImageX.file(
    String filePath, {
    super.key,
    this.width,
    this.height,
    this.aspectRatio,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.placeholder,
    this.errorWidget,
    this.color,
    this.colorBlendMode,
    this.svgColor,
    this.svgTheme,
    this.scale,
    this.borderRadius,
    this.customBorderRadius,
    this.shape = BoxShape.rectangle,
    this.border,
    this.backgroundColor,
    this.boxShadow,
    this.padding,
    this.onTap,
    this.onError,
    this.useImageViewer = false,
    this.imageList,
    this.viewerCaptions,
    this.viewerBackgroundColor = Colors.black,
    this.showViewerThumbnails = false,
    this.viewerOverlayBuilder,
    this.heroTag,
    this.memCacheWidth,
    this.memCacheHeight,
    this.gaplessPlayback = false,
    this.enableShimmer,
    this.shimmerBaseColor,
    this.shimmerHighlightColor,
    this.enableRetry,
    this.semanticLabel,
    this.excludeFromSemantics = false,
  }) : path = filePath,
       bytes = null,
       _base64Data = null,
       thumbnailUrl = null,
       progressBuilder = null,
       httpHeaders = null,
       type = ImageType.file,
       package = null,
       maxWidthDiskCache = null,
       maxHeightDiskCache = null,
       cacheKey = null,
       cacheManager = null,
       minFrameDuration = null,
       cacheNetworkSvg = null,
       fadeInDuration = null,
       fadeOutDuration = null,
       allowEmpty = false,
       fallbackInitials = null,
       badge = null;

  /// Creates an in-memory image widget from raw [Uint8List] bytes.
  const ImageX.memory(
    Uint8List imageBytes, {
    super.key,
    this.width,
    this.height,
    this.aspectRatio,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.placeholder,
    this.errorWidget,
    this.color,
    this.colorBlendMode,
    this.svgColor,
    this.svgTheme,
    this.scale,
    this.borderRadius,
    this.customBorderRadius,
    this.shape = BoxShape.rectangle,
    this.border,
    this.backgroundColor,
    this.boxShadow,
    this.padding,
    this.onTap,
    this.onError,
    this.useImageViewer = false,
    this.viewerCaptions,
    this.viewerBackgroundColor = Colors.black,
    this.viewerOverlayBuilder,
    this.heroTag,
    this.memCacheWidth,
    this.memCacheHeight,
    this.gaplessPlayback = false,
    this.enableShimmer,
    this.shimmerBaseColor,
    this.shimmerHighlightColor,
    this.enableRetry,
    this.semanticLabel,
    this.excludeFromSemantics = false,
  }) : path = null,
       bytes = imageBytes,
       _base64Data = null,
       thumbnailUrl = null,
       progressBuilder = null,
       httpHeaders = null,
       type = ImageType.memory,
       package = null,
       imageList = null,
       showViewerThumbnails = false,
       maxWidthDiskCache = null,
       maxHeightDiskCache = null,
       cacheKey = null,
       cacheManager = null,
       minFrameDuration = null,
       cacheNetworkSvg = null,
       fadeInDuration = null,
       fadeOutDuration = null,
       allowEmpty = false,
       fallbackInitials = null,
       badge = null;

  /// Creates an SVG image widget from either [path] (URL, asset, file, or data
  /// URI) or raw UTF-8 [bytes].
  const ImageX.svg({
    super.key,
    this.path,
    this.bytes,
    this.package,
    this.width,
    this.height,
    this.aspectRatio,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.placeholder,
    this.errorWidget,
    this.svgColor,
    this.svgTheme,
    this.borderRadius,
    this.customBorderRadius,
    this.shape = BoxShape.rectangle,
    this.border,
    this.backgroundColor,
    this.boxShadow,
    this.padding,
    this.httpHeaders,
    this.onTap,
    this.onError,
    this.useImageViewer = false,
    this.imageList,
    this.viewerCaptions,
    this.viewerBackgroundColor = Colors.black,
    this.showViewerThumbnails = false,
    this.viewerOverlayBuilder,
    this.heroTag,
    this.cacheKey,
    this.cacheManager,
    this.cacheNetworkSvg,
    this.enableShimmer,
    this.shimmerBaseColor,
    this.shimmerHighlightColor,
    this.enableRetry,
    this.semanticLabel,
    this.excludeFromSemantics = false,
  }) : _base64Data = null,
       thumbnailUrl = null,
       progressBuilder = null,
       color = null,
       colorBlendMode = null,
       scale = null,
       type = ImageType.svg,
       memCacheWidth = null,
       memCacheHeight = null,
       maxWidthDiskCache = null,
       maxHeightDiskCache = null,
       minFrameDuration = null,
       fadeInDuration = null,
       fadeOutDuration = null,
       gaplessPlayback = false,
       allowEmpty = false,
       fallbackInitials = null,
       badge = null,
       assert(
         path != null || bytes != null,
         'Either path or bytes must be provided for ImageX.svg',
       );

  /// Creates an image widget from a raw base64 string or `data:` URI.
  ///
  /// Malformed inputs render [errorWidget] (or the default error UI) instead
  /// of throwing.
  const ImageX.base64(
    String data, {
    super.key,
    this.width,
    this.height,
    this.aspectRatio,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.placeholder,
    this.errorWidget,
    this.color,
    this.colorBlendMode,
    this.svgColor,
    this.svgTheme,
    this.scale,
    this.borderRadius,
    this.customBorderRadius,
    this.shape = BoxShape.rectangle,
    this.border,
    this.backgroundColor,
    this.boxShadow,
    this.padding,
    this.onTap,
    this.onError,
    this.useImageViewer = false,
    this.viewerCaptions,
    this.viewerBackgroundColor = Colors.black,
    this.viewerOverlayBuilder,
    this.heroTag,
    this.memCacheWidth,
    this.memCacheHeight,
    this.gaplessPlayback = false,
    this.enableShimmer,
    this.shimmerBaseColor,
    this.shimmerHighlightColor,
    this.enableRetry,
    this.semanticLabel,
    this.excludeFromSemantics = false,
  }) : path = null,
       bytes = null,
       _base64Data = data,
       thumbnailUrl = null,
       progressBuilder = null,
       httpHeaders = null,
       type = null,
       package = null,
       imageList = null,
       showViewerThumbnails = false,
       maxWidthDiskCache = null,
       maxHeightDiskCache = null,
       cacheKey = null,
       cacheManager = null,
       minFrameDuration = null,
       cacheNetworkSvg = null,
       fadeInDuration = null,
       fadeOutDuration = null,
       allowEmpty = true,
       fallbackInitials = null,
       badge = null;

  /// Creates a circular avatar image with initials fallback, optional border
  /// ring, and optional status [badge].
  ImageX.avatar({
    super.key,
    this.path,
    this.bytes,
    String? name,
    String? initials,
    double size = 48,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.placeholder,
    this.errorWidget,
    this.border,
    this.backgroundColor,
    this.boxShadow,
    this.badge,
    this.httpHeaders,
    this.package,
    this.onTap,
    this.onError,
    this.useImageViewer = false,
    this.heroTag,
    this.cacheKey,
    this.cacheManager,
    this.minFrameDuration,
    this.enableShimmer,
    this.shimmerBaseColor,
    this.shimmerHighlightColor,
    this.semanticLabel,
    this.excludeFromSemantics = false,
  }) : width = size,
       height = size,
       aspectRatio = null,
       _base64Data = null,
       thumbnailUrl = null,
       progressBuilder = null,
       color = null,
       colorBlendMode = null,
       svgColor = null,
       svgTheme = null,
       scale = null,
       borderRadius = null,
       customBorderRadius = null,
       shape = BoxShape.circle,
       padding = null,
       type = null,
       imageList = null,
       viewerCaptions = null,
       viewerBackgroundColor = Colors.black,
       showViewerThumbnails = false,
       viewerOverlayBuilder = null,
       memCacheWidth = null,
       memCacheHeight = null,
       maxWidthDiskCache = null,
       maxHeightDiskCache = null,
       cacheNetworkSvg = null,
       fadeInDuration = null,
       fadeOutDuration = null,
       gaplessPlayback = false,
       enableRetry = false,
       allowEmpty = true,
       fallbackInitials = (initials != null && initials.trim().isNotEmpty)
           ? initials.trim().toUpperCase()
           : (name != null ? extractInitials(name) : null);

  /// Evicts a cached network raster or SVG image from disk and memory caches.
  static Future<bool> evictCache(
    String url, {
    String? cacheKey,
    BaseCacheManager? cacheManager,
    double scale = 1.0,
    Duration? minFrameDuration,
    Map<String, String>? headers,
    SvgTheme? svgTheme,
    BuildContext? context,
  }) async {
    if (isSvgPath(url)) {
      await evictSvgFromCache(
        url,
        cacheKey: cacheKey,
        headers: headers,
        cacheManager: cacheManager,
        theme: svgTheme,
        context: context,
      );
      return true;
    }
    try {
      return await CachedNetworkImage.evictFromCache(
        url,
        cacheKey: cacheKey,
        cacheManager: cacheManager,
        scale: scale,
        minFrameDuration: minFrameDuration,
      );
    } catch (_) {
      return false;
    }
  }

  /// Precaches a raster or SVG image so it displays immediately when rendered.
  static Future<void> precache(
    BuildContext context, {
    String? path,
    Uint8List? bytes,
    ImageType? type,
    Map<String, String>? httpHeaders,
    String? cacheKey,
    BaseCacheManager? cacheManager,
    double scale = 1.0,
    int? maxWidthDiskCache,
    int? maxHeightDiskCache,
    Duration? minFrameDuration,
    String? package,
    SvgTheme? svgTheme,
    bool cacheNetworkSvg = true,
  }) async {
    if ((path == null || path.trim().isEmpty) && bytes == null) return;
    final config = ImageXConfig.of(context);
    final mergedHeaders = _mergeHeaders(config.httpHeaders, httpHeaders);
    final effectiveManager = cacheManager ?? config.cacheManager;
    final effectiveTheme = svgTheme ?? config.svgTheme;
    final source = detectImageSource(path: path, bytes: bytes, type: type);
    final svg = isSvgPath(path) || type == ImageType.svg;

    if (svg) {
      final SvgLoader<dynamic> loader;
      if (source == ImageType.network && path != null) {
        loader = (cacheNetworkSvg && !kIsWeb)
            ? CachedSvgNetworkLoader(
                path,
                headers: mergedHeaders,
                cacheKeyOverride: cacheKey,
                cacheManager: effectiveManager,
                theme: effectiveTheme,
              )
            : SvgNetworkLoader(
                path,
                headers: mergedHeaders,
                theme: effectiveTheme,
              );
      } else if (source == ImageType.memory && bytes != null) {
        loader = SvgBytesLoader(bytes, theme: effectiveTheme);
      } else if (source == ImageType.memory &&
          path != null &&
          isDataUri(path)) {
        final decoded = decodeDataUri(path);
        if (decoded == null) return;
        loader = SvgBytesLoader(decoded.bytes, theme: effectiveTheme);
      } else if (source == ImageType.asset && path != null) {
        loader = SvgAssetLoader(
          path,
          packageName: package,
          theme: effectiveTheme,
        );
      } else {
        return;
      }
      await loader.loadBytes(context);
      return;
    }

    ImageProvider? provider;
    switch (source) {
      case ImageType.network:
        if (path == null) return;
        provider = CachedNetworkImageProvider(
          path,
          headers: mergedHeaders,
          cacheKey: cacheKey,
          cacheManager: effectiveManager,
          scale: scale,
          maxWidth: maxWidthDiskCache,
          maxHeight: maxHeightDiskCache,
          minFrameDuration: minFrameDuration ?? config.minFrameDuration,
        );
      case ImageType.file:
        if (path == null) return;
        provider = platformFileImageProvider(normalizeFilePath(path), scale);
      case ImageType.memory:
        final resolvedBytes =
            bytes ?? (path != null ? decodeDataUri(path)?.bytes : null);
        if (resolvedBytes == null) return;
        provider = MemoryImage(resolvedBytes, scale: scale);
      case ImageType.asset:
      case ImageType.svg:
        if (path == null) return;
        provider = AssetImage(path, package: package);
    }

    if (provider != null && context.mounted) {
      await precacheImage(provider, context);
    }
  }

  static Map<String, String>? _mergeHeaders(
    Map<String, String>? defaults,
    Map<String, String>? overrides,
  ) {
    if (defaults == null && overrides == null) return null;
    if (defaults == null) return overrides;
    if (overrides == null) return defaults;
    return {...defaults, ...overrides};
  }

  @override
  State<ImageX> createState() => _ImageXState();
}

class _ImageXState extends State<ImageX> {
  int _retryAttempt = 0;
  int _lastReportedAttempt = -1;

  @override
  void didUpdateWidget(ImageX oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path ||
        oldWidget.bytes != widget.bytes ||
        oldWidget._base64Data != widget._base64Data ||
        oldWidget.type != widget.type) {
      _retryAttempt = 0;
      _lastReportedAttempt = -1;
    }
  }

  void _notifyErrorOnce(Object error, {bool defer = true}) {
    final callback = widget.onError;
    if (callback == null || _lastReportedAttempt == _retryAttempt) return;
    _lastReportedAttempt = _retryAttempt;
    if (defer) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) callback(error);
      });
    } else {
      callback(error);
    }
  }

  Future<void> _retry(ImageXConfigData config, ImageType source) async {
    final currentPath = widget.path;
    if (source == ImageType.network && currentPath != null) {
      try {
        await ImageX.evictCache(
          currentPath,
          cacheKey: widget.cacheKey,
          cacheManager: widget.cacheManager ?? config.cacheManager,
          scale: widget.scale ?? 1.0,
          minFrameDuration: widget.minFrameDuration ?? config.minFrameDuration,
          headers: ImageX._mergeHeaders(config.httpHeaders, widget.httpHeaders),
          svgTheme: widget.svgTheme ?? config.svgTheme,
          context: context,
        );
      } catch (_) {
        // Proceed with retry even if cache eviction is unavailable.
      }
    }
    if (!mounted) return;
    setState(() {
      _retryAttempt++;
      _lastReportedAttempt = -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final config = ImageXConfig.of(context);
    final mergedHeaders = ImageX._mergeHeaders(
      config.httpHeaders,
      widget.httpHeaders,
    );
    final effectiveRadius =
        widget.customBorderRadius ??
        (widget.borderRadius != null && widget.borderRadius! > 0
            ? BorderRadius.circular(widget.borderRadius!)
            : null);

    final decodedInline = _resolveInlineData();
    final hasEmptySource =
        decodedInline == null &&
        widget.bytes == null &&
        (widget.path == null || widget.path!.trim().isEmpty);

    final source = detectImageSource(
      path: widget.path,
      bytes: widget.bytes ?? decodedInline?.bytes,
      type: widget.type,
    );
    final isSvg =
        (decodedInline?.isSvg ?? false) ||
        isSvgPath(widget.path) ||
        widget.type == ImageType.svg;

    Widget content;
    if (hasEmptySource) {
      if (widget._base64Data != null) {
        _notifyErrorOnce(const FormatException('Invalid base64 image data'));
      }
      content = _buildErrorWidget(context, config, source, allowRetry: false);
    } else if (widget._base64Data != null && decodedInline == null) {
      _notifyErrorOnce(const FormatException('Invalid base64 image data'));
      content = _buildErrorWidget(context, config, source, allowRetry: false);
    } else {
      final mainImage = isSvg
          ? _buildSvgImage(
              context,
              config,
              source,
              mergedHeaders,
              decodedInline?.bytes,
            )
          : _buildRasterImage(
              context,
              config,
              source,
              mergedHeaders,
              decodedInline?.bytes,
            );

      if (widget.thumbnailUrl != null &&
          widget.thumbnailUrl!.trim().isNotEmpty &&
          source == ImageType.network &&
          !isSvg) {
        content = Stack(
          fit: StackFit.passthrough,
          children: [
            ImageX.network(
              widget.thumbnailUrl!,
              width: widget.width,
              height: widget.height,
              fit: widget.fit,
              alignment: widget.alignment,
              httpHeaders: mergedHeaders,
              cacheManager: widget.cacheManager ?? config.cacheManager,
              enableShimmer: widget.enableShimmer ?? config.enableShimmer,
              shimmerBaseColor: widget.shimmerBaseColor,
              shimmerHighlightColor: widget.shimmerHighlightColor,
              enableRetry: false,
              excludeFromSemantics: true,
            ),
            mainImage,
          ],
        );
      } else {
        content = mainImage;
      }
    }

    if (widget.heroTag != null) {
      content = Hero(tag: widget.heroTag!, child: content);
    }

    if (widget.shape == BoxShape.circle) {
      content = ClipOval(child: content);
    } else if (effectiveRadius != null) {
      content = ClipRRect(borderRadius: effectiveRadius, child: content);
    }

    final hasDecoration =
        widget.padding != null ||
        widget.backgroundColor != null ||
        widget.border != null ||
        widget.boxShadow != null;
    if (hasDecoration) {
      content = Container(
        width: widget.width,
        height: widget.height,
        padding: widget.padding,
        decoration: BoxDecoration(
          color: widget.backgroundColor,
          shape: widget.shape,
          borderRadius: widget.shape == BoxShape.circle
              ? null
              : effectiveRadius,
          boxShadow: widget.boxShadow,
        ),
        foregroundDecoration: widget.border != null
            ? BoxDecoration(
                shape: widget.shape,
                borderRadius: widget.shape == BoxShape.circle
                    ? null
                    : effectiveRadius,
                border: widget.border,
              )
            : null,
        child: content,
      );
    }

    if (widget.aspectRatio != null) {
      content = AspectRatio(aspectRatio: widget.aspectRatio!, child: content);
    }

    if (widget.badge != null) {
      content = Stack(
        clipBehavior: Clip.none,
        children: [
          content,
          PositionedDirectional(bottom: 0, end: 0, child: widget.badge!),
        ],
      );
    }

    final isInteractive = widget.onTap != null || widget.useImageViewer;
    if (isInteractive) {
      content = GestureDetector(
        onTap: () {
          widget.onTap?.call();
          if (widget.useImageViewer) {
            _openViewer(context, config, mergedHeaders);
          }
        },
        child: content,
      );
    }

    return content;
  }

  DecodedDataUri? _resolveInlineData() {
    final base64Data = widget._base64Data;
    if (base64Data != null) {
      return decodeBase64Image(base64Data);
    }
    if (widget.bytes == null && isDataUri(widget.path)) {
      return decodeDataUri(widget.path!);
    }
    return null;
  }

  void _openViewer(
    BuildContext context,
    ImageXConfigData config,
    Map<String, String>? mergedHeaders,
  ) {
    final effectiveManager = widget.cacheManager ?? config.cacheManager;
    final effectiveMinFrame =
        widget.minFrameDuration ?? config.minFrameDuration;
    final effectiveSvgTheme = widget.svgTheme ?? config.svgTheme;

    if (widget.imageList != null && widget.imageList!.isNotEmpty) {
      final initialIndex =
          widget.path != null && widget.imageList!.contains(widget.path)
          ? widget.imageList!.indexOf(widget.path!)
          : 0;
      openImageViewer(
        context,
        widget.imageList!,
        initialIndex,
        captions: widget.viewerCaptions,
        heroTag: widget.heroTag,
        httpHeaders: mergedHeaders,
        placeholder: widget.placeholder,
        errorWidget: widget.errorWidget,
        cacheManager: effectiveManager,
        minFrameDuration: effectiveMinFrame,
        svgTheme: effectiveSvgTheme,
        enableRetry: widget.enableRetry,
        showThumbnailStrip: widget.showViewerThumbnails,
        backgroundColor: widget.viewerBackgroundColor,
        overlayBuilder: widget.viewerOverlayBuilder,
      );
      return;
    }

    final inline = _resolveInlineData();
    openImageViewerItems(
      context,
      [
        ImageViewerItem(
          path: widget.bytes == null && inline == null ? widget.path : null,
          bytes: widget.bytes ?? inline?.bytes,
          caption:
              (widget.viewerCaptions != null &&
                  widget.viewerCaptions!.isNotEmpty)
              ? widget.viewerCaptions!.first
              : null,
          heroTag: widget.heroTag,
          httpHeaders: mergedHeaders,
          type: (inline?.isSvg ?? false) ? ImageType.svg : widget.type,
          svgColor: widget.svgColor,
          svgTheme: effectiveSvgTheme,
          package: widget.package,
        ),
      ],
      0,
      placeholder: widget.placeholder,
      errorWidget: widget.errorWidget,
      cacheManager: effectiveManager,
      minFrameDuration: effectiveMinFrame,
      svgTheme: effectiveSvgTheme,
      enableRetry: widget.enableRetry,
      showThumbnailStrip: widget.showViewerThumbnails,
      backgroundColor: widget.viewerBackgroundColor,
      overlayBuilder: widget.viewerOverlayBuilder,
    );
  }

  Widget _buildRasterImage(
    BuildContext context,
    ImageXConfigData config,
    ImageType source,
    Map<String, String>? mergedHeaders,
    Uint8List? inlineBytes,
  ) {
    final retryKey = ValueKey<String>('imagex_raster_$_retryAttempt');
    final resolvedAlignment = widget.alignment.resolve(
      Directionality.maybeOf(context) ?? TextDirection.ltr,
    );

    switch (source) {
      case ImageType.network:
        final netWidget = CachedNetworkImage(
          key: retryKey,
          imageUrl: widget.path!,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
          alignment: resolvedAlignment,
          color: widget.color,
          colorBlendMode: widget.colorBlendMode,
          httpHeaders: mergedHeaders,
          memCacheWidth: widget.memCacheWidth,
          memCacheHeight: widget.memCacheHeight,
          maxWidthDiskCache: widget.maxWidthDiskCache,
          maxHeightDiskCache: widget.maxHeightDiskCache,
          cacheKey: widget.cacheKey,
          cacheManager: widget.cacheManager ?? config.cacheManager,
          minFrameDuration: widget.minFrameDuration ?? config.minFrameDuration,
          fadeInDuration: widget.fadeInDuration ?? config.fadeInDuration,
          fadeOutDuration: widget.fadeOutDuration ?? config.fadeOutDuration,
          useOldImageOnUrlChange: widget.gaplessPlayback,
          errorListener: (error) => _notifyErrorOnce(error, defer: false),
          placeholder: widget.progressBuilder != null
              ? null
              : (ctx, _) => _buildPlaceholder(ctx, config),
          progressIndicatorBuilder: widget.progressBuilder != null
              ? (ctx, _, progress) =>
                    widget.progressBuilder!(ctx, progress.progress)
              : null,
          errorWidget: (ctx, _, _) => _buildErrorWidget(ctx, config, source),
        );
        if (widget.excludeFromSemantics) {
          return ExcludeSemantics(child: netWidget);
        }
        if (widget.semanticLabel != null) {
          return Semantics(
            label: widget.semanticLabel,
            image: true,
            child: netWidget,
          );
        }
        return netWidget;

      case ImageType.file:
        final cleanPath = normalizeFilePath(widget.path!);
        return buildPlatformFileImage(
          key: retryKey,
          path: cleanPath,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
          alignment: resolvedAlignment,
          color: widget.color,
          colorBlendMode: widget.colorBlendMode,
          scale: widget.scale ?? 1.0,
          cacheWidth: widget.memCacheWidth,
          cacheHeight: widget.memCacheHeight,
          gaplessPlayback: widget.gaplessPlayback,
          semanticLabel: widget.semanticLabel,
          excludeFromSemantics: widget.excludeFromSemantics,
          errorBuilder: (ctx, error, _) {
            _notifyErrorOnce(error);
            return _buildErrorWidget(ctx, config, source);
          },
        );

      case ImageType.memory:
        final bytes = widget.bytes ?? inlineBytes;
        if (bytes == null) {
          _notifyErrorOnce(const FormatException('Invalid image data URI'));
          return _buildErrorWidget(context, config, source, allowRetry: false);
        }
        return Image.memory(
          bytes,
          key: retryKey,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
          alignment: resolvedAlignment,
          color: widget.color,
          colorBlendMode: widget.colorBlendMode,
          scale: widget.scale ?? 1.0,
          cacheWidth: widget.memCacheWidth,
          cacheHeight: widget.memCacheHeight,
          gaplessPlayback: widget.gaplessPlayback,
          semanticLabel: widget.semanticLabel,
          excludeFromSemantics: widget.excludeFromSemantics,
          errorBuilder: (ctx, error, _) {
            _notifyErrorOnce(error);
            return _buildErrorWidget(ctx, config, source, allowRetry: false);
          },
        );

      case ImageType.asset:
      case ImageType.svg:
        return Image.asset(
          widget.path!,
          key: retryKey,
          package: widget.package,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
          alignment: resolvedAlignment,
          color: widget.color,
          colorBlendMode: widget.colorBlendMode,
          scale: widget.scale,
          cacheWidth: widget.memCacheWidth,
          cacheHeight: widget.memCacheHeight,
          gaplessPlayback: widget.gaplessPlayback,
          semanticLabel: widget.semanticLabel,
          excludeFromSemantics: widget.excludeFromSemantics,
          errorBuilder: (ctx, error, _) {
            _notifyErrorOnce(error);
            return _buildErrorWidget(ctx, config, source);
          },
        );
    }
  }

  Widget _buildSvgImage(
    BuildContext context,
    ImageXConfigData config,
    ImageType source,
    Map<String, String>? mergedHeaders,
    Uint8List? inlineBytes,
  ) {
    final retryKey = ValueKey<String>('imagex_svg_$_retryAttempt');
    final resolvedAlignment = widget.alignment.resolve(
      Directionality.maybeOf(context) ?? TextDirection.ltr,
    );
    final effectiveTheme = widget.svgTheme ?? config.svgTheme;
    final shouldCache = widget.cacheNetworkSvg ?? config.cacheNetworkSvg;

    Widget placeholderBuilder(BuildContext ctx) =>
        _buildPlaceholder(ctx, config);
    Widget errorBuilder(BuildContext ctx, Object error, StackTrace _) {
      _notifyErrorOnce(error);
      return _buildErrorWidget(ctx, config, source);
    }

    switch (source) {
      case ImageType.network:
        if (shouldCache && !kIsWeb) {
          return SvgPicture(
            CachedSvgNetworkLoader(
              widget.path!,
              headers: mergedHeaders,
              cacheKeyOverride: widget.cacheKey,
              cacheManager: widget.cacheManager ?? config.cacheManager,
              theme: effectiveTheme,
            ),
            key: retryKey,
            width: widget.width,
            height: widget.height,
            fit: widget.fit,
            alignment: resolvedAlignment,
            colorFilter: widget.svgColor,
            semanticsLabel: widget.semanticLabel,
            excludeFromSemantics: widget.excludeFromSemantics,
            placeholderBuilder: placeholderBuilder,
            errorBuilder: errorBuilder,
          );
        }
        return SvgPicture.network(
          widget.path!,
          key: retryKey,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
          alignment: resolvedAlignment,
          colorFilter: widget.svgColor,
          theme: effectiveTheme,
          headers: mergedHeaders,
          semanticsLabel: widget.semanticLabel,
          excludeFromSemantics: widget.excludeFromSemantics,
          placeholderBuilder: placeholderBuilder,
          errorBuilder: errorBuilder,
        );

      case ImageType.file:
        final cleanPath = normalizeFilePath(widget.path!);
        return buildPlatformFileSvg(
          key: retryKey,
          path: cleanPath,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
          alignment: resolvedAlignment,
          colorFilter: widget.svgColor,
          theme: effectiveTheme,
          semanticLabel: widget.semanticLabel,
          excludeFromSemantics: widget.excludeFromSemantics,
          placeholderBuilder: placeholderBuilder,
          errorBuilder: errorBuilder,
        );

      case ImageType.memory:
        final bytes = widget.bytes ?? inlineBytes;
        if (bytes == null) {
          _notifyErrorOnce(const FormatException('Invalid SVG data URI'));
          return _buildErrorWidget(context, config, source, allowRetry: false);
        }
        return SvgPicture.memory(
          bytes,
          key: retryKey,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
          alignment: resolvedAlignment,
          colorFilter: widget.svgColor,
          theme: effectiveTheme,
          semanticsLabel: widget.semanticLabel,
          excludeFromSemantics: widget.excludeFromSemantics,
          placeholderBuilder: placeholderBuilder,
          errorBuilder: (ctx, error, _) {
            _notifyErrorOnce(error);
            return _buildErrorWidget(ctx, config, source, allowRetry: false);
          },
        );

      case ImageType.asset:
      case ImageType.svg:
        return SvgPicture.asset(
          widget.path!,
          key: retryKey,
          package: widget.package,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
          alignment: resolvedAlignment,
          colorFilter: widget.svgColor,
          theme: effectiveTheme,
          semanticsLabel: widget.semanticLabel,
          excludeFromSemantics: widget.excludeFromSemantics,
          placeholderBuilder: placeholderBuilder,
          errorBuilder: errorBuilder,
        );
    }
  }

  Widget _buildPlaceholder(BuildContext context, ImageXConfigData config) {
    if (widget.placeholder != null) return widget.placeholder!;
    if (config.placeholderBuilder != null) {
      return config.placeholderBuilder!(context);
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor =
        widget.shimmerBaseColor ??
        config.shimmerBaseColor ??
        (isDark ? Colors.grey[800]! : Colors.grey[300]!);
    final highlightColor =
        widget.shimmerHighlightColor ??
        config.shimmerHighlightColor ??
        (isDark ? Colors.grey[600]! : Colors.grey[100]!);
    final useShimmer = widget.enableShimmer ?? config.enableShimmer;
    final radius =
        widget.customBorderRadius ??
        (widget.borderRadius != null
            ? BorderRadius.circular(widget.borderRadius!)
            : BorderRadius.zero);

    final box = Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: useShimmer ? Colors.white : baseColor,
        shape: widget.shape,
        borderRadius: widget.shape == BoxShape.circle ? null : radius,
      ),
    );

    if (!useShimmer) return box;

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: box,
    );
  }

  Widget _buildErrorWidget(
    BuildContext context,
    ImageXConfigData config,
    ImageType source, {
    bool allowRetry = true,
  }) {
    if (widget.errorWidget != null) return widget.errorWidget!;

    final initials = widget.fallbackInitials;
    if (initials != null && initials.isNotEmpty) {
      final colorScheme = Theme.of(context).colorScheme;
      final size = (widget.width != null && widget.height != null)
          ? math.min(widget.width!, widget.height!)
          : (widget.width ?? widget.height ?? 48);
      return Container(
        width: widget.width,
        height: widget.height,
        color: widget.backgroundColor ?? colorScheme.primaryContainer,
        alignment: Alignment.center,
        child: Text(
          initials,
          style: TextStyle(
            color: colorScheme.onPrimaryContainer,
            fontSize: (size * 0.38).clamp(10.0, 48.0),
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    if (config.errorWidgetBuilder != null) {
      return config.errorWidgetBuilder!(context);
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? Colors.grey[850] : Colors.grey[200];
    final iconColor = isDark ? Colors.grey[400] : Colors.grey;
    final iconSize = (widget.width != null && widget.width! < 40)
        ? widget.width! * 0.5
        : 24.0;
    final showRetry = allowRetry && (widget.enableRetry ?? config.enableRetry);

    if (!showRetry) {
      return Container(
        width: widget.width,
        height: widget.height,
        color: bgColor,
        alignment: Alignment.center,
        child: Icon(
          Icons.broken_image_outlined,
          color: iconColor,
          size: iconSize,
        ),
      );
    }

    return Material(
      color: bgColor,
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: Center(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isCompact =
                  constraints.maxHeight < 72 || constraints.maxWidth < 72;
              if (isCompact) {
                return IconButton(
                  icon: Icon(Icons.refresh, color: iconColor, size: iconSize),
                  tooltip: 'Retry',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => _retry(config, source),
                );
              }
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.broken_image_outlined,
                    color: iconColor,
                    size: iconSize,
                  ),
                  const SizedBox(height: 4),
                  IconButton(
                    icon: Icon(Icons.refresh, color: iconColor, size: 20),
                    tooltip: 'Retry',
                    onPressed: () => _retry(config, source),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
