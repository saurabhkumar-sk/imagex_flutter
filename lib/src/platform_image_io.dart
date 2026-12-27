import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Builds a raster image widget from a local file path on IO platforms.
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
  return Image.file(
    File(path),
    key: key,
    width: width,
    height: height,
    fit: fit,
    alignment: alignment,
    color: color,
    colorBlendMode: colorBlendMode,
    scale: scale,
    cacheWidth: cacheWidth,
    cacheHeight: cacheHeight,
    gaplessPlayback: gaplessPlayback,
    semanticLabel: semanticLabel,
    excludeFromSemantics: excludeFromSemantics,
    errorBuilder: errorBuilder,
  );
}

/// Builds an SVG image widget from a local file path on IO platforms.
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
  return SvgPicture.file(
    File(path),
    key: key,
    width: width,
    height: height,
    fit: fit,
    alignment: alignment,
    colorFilter: colorFilter,
    theme: theme,
    semanticsLabel: semanticLabel,
    excludeFromSemantics: excludeFromSemantics,
    placeholderBuilder: placeholderBuilder,
    errorBuilder: errorBuilder,
  );
}

/// Returns a [FileImage] provider for precaching on IO platforms.
ImageProvider? platformFileImageProvider(String path, double scale) {
  return FileImage(File(path), scale: scale);
}
