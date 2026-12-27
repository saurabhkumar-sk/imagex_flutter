import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Web/Wasm fallback when attempting to load a local file raster image.
Widget buildPlatformFileImage({
  required Key? key,
  required String path,
  required double? width,
  required double? height,
  required BoxFit fit,
  required Alignment alignment,
  required Color? color,
  required BlendMode? colorBlendMode,
  required double scale,
  required int? cacheWidth,
  required int? cacheHeight,
  required bool gaplessPlayback,
  required String? semanticLabel,
  required bool excludeFromSemantics,
  required ImageErrorWidgetBuilder errorBuilder,
}) {
  return Builder(
    key: key,
    builder: (context) => errorBuilder(
      context,
      UnsupportedError(
        'Local file images are not supported on this platform: $path',
      ),
      StackTrace.current,
    ),
  );
}

/// Web/Wasm fallback when attempting to load a local file SVG image.
Widget buildPlatformFileSvg({
  required Key? key,
  required String path,
  required double? width,
  required double? height,
  required BoxFit fit,
  required Alignment alignment,
  required ColorFilter? colorFilter,
  required SvgTheme? theme,
  required String? semanticLabel,
  required bool excludeFromSemantics,
  required WidgetBuilder placeholderBuilder,
  required SvgErrorWidgetBuilder errorBuilder,
}) {
  return Builder(
    key: key,
    builder: (context) => errorBuilder(
      context,
      UnsupportedError(
        'Local file SVGs are not supported on this platform: $path',
      ),
      StackTrace.current,
    ),
  );
}

/// Returns `null` on non-IO platforms where local file images are unavailable.
ImageProvider? platformFileImageProvider(String path, double scale) => null;
