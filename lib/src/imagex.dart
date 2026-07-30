import 'dart:io';
import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shimmer/shimmer.dart';
import 'image_type.dart';
import 'image_viewer.dart';

/// A universal image widget that supports Asset, Network, File, and SVG images.
class ImageX extends StatelessWidget {
  final String? path;
  final Uint8List? bytes;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;
  final Color? color;
  final ColorFilter? svgColor;
  final double? scale;
  final double? borderRadius;
  final Map<String, String>? httpHeaders;
  final ImageType? type;
  final VoidCallback? onTap;

  /// Whether to open the image viewer on tap.
  final bool useImageViewer;

  /// List of images to show in the viewer. If null, only [path] is shown.
  final List<String>? imageList;

  const ImageX({
    super.key,
    this.path,
    this.bytes,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.placeholder,
    this.errorWidget,
    this.color,
    this.svgColor,
    this.scale,
    this.borderRadius,
    this.httpHeaders,
    this.type,
    this.onTap,
    this.useImageViewer = false,
    this.imageList,
  }) : assert(path != null || bytes != null, 'Either path or bytes must be provided');

  /// Detects the source of the image (Network, File, Asset, or Memory).
  ImageType _detectSource() {
    if (type != null && type != ImageType.svg) return type!;
    if (bytes != null) return ImageType.memory;

    final currentPath = path ?? '';
    if (currentPath.startsWith('http://') || currentPath.startsWith('https://')) {
      return ImageType.network;
    }
    if (currentPath.startsWith('/') || currentPath.startsWith('file://')) {
      return ImageType.file;
    }
    return ImageType.asset;
  }

  /// Determines if the path points to an SVG file.
  bool get _isSvg =>
      (path?.toLowerCase().endsWith('.svg') ?? false) || type == ImageType.svg;

  @override
  Widget build(BuildContext context) {
    final source = _detectSource();
    Widget image;

    if (_isSvg) {
      image = _buildSvgImage(source, context);
    } else {
      image = _buildRasterImage(source, context);
    }

    if (borderRadius != null && borderRadius! > 0) {
      image = ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius!),
        child: image,
      );
    }

    return GestureDetector(
      onTap: () {
        if (onTap != null) onTap!();
        if (useImageViewer) {
          final List<String> images = imageList ?? [path ?? ""];
          final int initialIndex =
              (imageList != null && imageList!.contains(path))
              ? imageList!.indexOf(path ?? "")
              : 0;
          openImageViewer(context, images, initialIndex);
        }
      },
      child: image,
    );
  }

  Widget _buildRasterImage(ImageType source, BuildContext context) {
    switch (source) {
      case ImageType.network:
        return CachedNetworkImage(
          imageUrl: path!,
          width: width,
          height: height,
          fit: fit,
          color: color,
          httpHeaders: httpHeaders,
          placeholder: (_, _) => placeholder ?? _defaultPlaceholder(context),
          errorWidget: (_, _, _) => errorWidget ?? _defaultErrorWidget(),
        );
      case ImageType.file:
        final cleanPath = path!.replaceFirst('file://', '');
        return Image.file(
          File(cleanPath),
          width: width,
          height: height,
          fit: fit,
          color: color,
          scale: scale ?? 1.0,
          errorBuilder: (_, _, _) => errorWidget ?? _defaultErrorWidget(),
        );
      case ImageType.memory:
        return Image.memory(
          bytes!,
          width: width,
          height: height,
          fit: fit,
          color: color,
          scale: scale ?? 1.0,
          errorBuilder: (_, _, _) => errorWidget ?? _defaultErrorWidget(),
        );
      case ImageType.asset:
      default:
        return Image.asset(
          path!,
          width: width,
          height: height,
          fit: fit,
          color: color,
          scale: scale,
          errorBuilder: (_, _, _) => errorWidget ?? _defaultErrorWidget(),
        );
    }
  }

  Widget _buildSvgImage(ImageType source, BuildContext context) {
    switch (source) {
      case ImageType.network:
        return SvgPicture.network(
          path!,
          width: width,
          height: height,
          fit: fit,
          colorFilter: svgColor,
          headers: httpHeaders,
          placeholderBuilder: (_) =>
              placeholder ?? _defaultPlaceholder(context),
        );
      case ImageType.file:
        final cleanPath = path!.replaceFirst('file://', '');
        return SvgPicture.file(
          File(cleanPath),
          width: width,
          height: height,
          fit: fit,
          colorFilter: svgColor,
          placeholderBuilder: (_) =>
              placeholder ?? _defaultPlaceholder(context),
        );
      case ImageType.memory:
        return SvgPicture.memory(
          bytes!,
          width: width,
          height: height,
          fit: fit,
          colorFilter: svgColor,
          placeholderBuilder: (_) =>
              placeholder ?? _defaultPlaceholder(context),
        );
      case ImageType.asset:
      default:
        return SvgPicture.asset(
          path!,
          width: width,
          height: height,
          fit: fit,
          colorFilter: svgColor,
          placeholderBuilder: (_) =>
              placeholder ?? _defaultPlaceholder(context),
        );
    }
  }

  Widget _defaultPlaceholder(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: borderRadius != null
              ? BorderRadius.circular(borderRadius!)
              : BorderRadius.zero,
        ),
      ),
    );
  }

  Widget _defaultErrorWidget() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[200],
      alignment: Alignment.center,
      child: Icon(
        Icons.broken_image_outlined,
        color: Colors.grey,
        size: (width != null && width! < 40) ? width! * 0.5 : 24,
      ),
    );
  }
}
