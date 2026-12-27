import 'package:flutter/widgets.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// App-wide default configuration used by [ImageX] widgets beneath an
/// [ImageXConfig].
@immutable
class ImageXConfigData {
  /// Default placeholder widget builder when `ImageX.placeholder` is null.
  final WidgetBuilder? placeholderBuilder;

  /// Default error widget builder when `ImageX.errorWidget` is null.
  final WidgetBuilder? errorWidgetBuilder;

  /// Default shimmer base color. When null, adapts to light/dark theme.
  final Color? shimmerBaseColor;

  /// Default shimmer highlight color. When null, adapts to light/dark theme.
  final Color? shimmerHighlightColor;

  /// Whether to animate the default placeholder with a shimmer effect.
  final bool enableShimmer;

  /// Whether failed images display a retry action by default.
  final bool enableRetry;

  /// Whether network SVGs are disk-cached via [flutter_cache_manager] on IO
  /// platforms.
  final bool cacheNetworkSvg;

  /// Default HTTP headers merged into network requests (widget headers override
  /// matching keys).
  final Map<String, String>? httpHeaders;

  /// Default cache manager for network images and cached network SVGs.
  final BaseCacheManager? cacheManager;

  /// Default fade-in duration for network raster images.
  final Duration fadeInDuration;

  /// Default fade-out duration for placeholders on network raster images.
  final Duration fadeOutDuration;

  /// Default minimum frame duration for animated GIF/WebP/APNG images.
  final Duration? minFrameDuration;

  /// Default SVG theme applied when `ImageX.svgTheme` is null.
  final SvgTheme? svgTheme;

  /// Creates an [ImageXConfigData].
  const ImageXConfigData({
    this.placeholderBuilder,
    this.errorWidgetBuilder,
    this.shimmerBaseColor,
    this.shimmerHighlightColor,
    this.enableShimmer = true,
    this.enableRetry = false,
    this.cacheNetworkSvg = true,
    this.httpHeaders,
    this.cacheManager,
    this.fadeInDuration = const Duration(milliseconds: 500),
    this.fadeOutDuration = const Duration(milliseconds: 1000),
    this.minFrameDuration,
    this.svgTheme,
  });

  /// Returns a copy with the specified fields overridden.
  ImageXConfigData copyWith({
    WidgetBuilder? placeholderBuilder,
    WidgetBuilder? errorWidgetBuilder,
    Color? shimmerBaseColor,
    Color? shimmerHighlightColor,
    bool? enableShimmer,
    bool? enableRetry,
    bool? cacheNetworkSvg,
    Map<String, String>? httpHeaders,
    BaseCacheManager? cacheManager,
    Duration? fadeInDuration,
    Duration? fadeOutDuration,
    Duration? minFrameDuration,
    SvgTheme? svgTheme,
  }) {
    return ImageXConfigData(
      placeholderBuilder: placeholderBuilder ?? this.placeholderBuilder,
      errorWidgetBuilder: errorWidgetBuilder ?? this.errorWidgetBuilder,
      shimmerBaseColor: shimmerBaseColor ?? this.shimmerBaseColor,
      shimmerHighlightColor:
          shimmerHighlightColor ?? this.shimmerHighlightColor,
      enableShimmer: enableShimmer ?? this.enableShimmer,
      enableRetry: enableRetry ?? this.enableRetry,
      cacheNetworkSvg: cacheNetworkSvg ?? this.cacheNetworkSvg,
      httpHeaders: httpHeaders ?? this.httpHeaders,
      cacheManager: cacheManager ?? this.cacheManager,
      fadeInDuration: fadeInDuration ?? this.fadeInDuration,
      fadeOutDuration: fadeOutDuration ?? this.fadeOutDuration,
      minFrameDuration: minFrameDuration ?? this.minFrameDuration,
      svgTheme: svgTheme ?? this.svgTheme,
    );
  }
}

/// Provides default [ImageXConfigData] to all descendant [ImageX] widgets.
class ImageXConfig extends InheritedWidget {
  /// The default configuration exposed to descendants.
  final ImageXConfigData data;

  /// Creates an [ImageXConfig] wrapping [child].
  const ImageXConfig({super.key, required this.data, required super.child});

  /// Returns the closest [ImageXConfigData], or defaults if none is found.
  static ImageXConfigData of(BuildContext context) {
    final config = context.dependOnInheritedWidgetOfExactType<ImageXConfig>();
    return config?.data ?? const ImageXConfigData();
  }

  @override
  bool updateShouldNotify(ImageXConfig oldWidget) => data != oldWidget.data;
}
