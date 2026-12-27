import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'image_type.dart';
import 'imagex.dart';

/// Signature for building a custom overlay on top of the full-screen viewer.
typedef ImageViewerOverlayBuilder =
    Widget Function(
      BuildContext context,
      int currentIndex,
      int totalCount,
      VoidCallback close,
    );

/// Describes a single item displayed inside the full-screen image viewer.
@immutable
class ImageViewerItem {
  /// Image path (URL, asset path, file path, or data URI).
  final String? path;

  /// Raw image bytes for in-memory raster or SVG images.
  final Uint8List? bytes;

  /// Optional caption displayed below the image.
  final String? caption;

  /// Optional Hero tag matching the thumbnail widget.
  final Object? heroTag;

  /// Optional HTTP headers for network items.
  final Map<String, String>? httpHeaders;

  /// Explicit image type override.
  final ImageType? type;

  /// Optional SVG color filter.
  final ColorFilter? svgColor;

  /// Optional SVG theme.
  final SvgTheme? svgTheme;

  /// Optional asset package name.
  final String? package;

  /// Creates an [ImageViewerItem].
  const ImageViewerItem({
    this.path,
    this.bytes,
    this.caption,
    this.heroTag,
    this.httpHeaders,
    this.type,
    this.svgColor,
    this.svgTheme,
    this.package,
  });

  /// Returns `true` when the item has a non-empty [path] or non-null [bytes].
  bool get isValid =>
      bytes != null || (path != null && path!.trim().isNotEmpty);
}

/// Opens a full-screen image viewer for a list of string image paths.
void openImageViewer(
  BuildContext context,
  List<String> images,
  int initialIndex, {
  List<String>? captions,
  Object? heroTag,
  Map<String, String>? httpHeaders,
  Widget? placeholder,
  Widget? errorWidget,
  BaseCacheManager? cacheManager,
  Duration? minFrameDuration,
  SvgTheme? svgTheme,
  bool? enableRetry,
  bool showThumbnailStrip = false,
  Color backgroundColor = Colors.black,
  ImageViewerOverlayBuilder? overlayBuilder,
}) {
  final items = <ImageViewerItem>[];
  final safeInitial = images.isEmpty
      ? 0
      : initialIndex.clamp(0, images.length - 1);

  for (var i = 0; i < images.length; i++) {
    final image = images[i];
    if (image.trim().isEmpty) continue;
    items.add(
      ImageViewerItem(
        path: image,
        caption: (captions != null && i < captions.length) ? captions[i] : null,
        heroTag: (heroTag != null && i == safeInitial) ? heroTag : null,
        httpHeaders: httpHeaders,
        svgTheme: svgTheme,
      ),
    );
  }

  final adjustedInitial = _resolveAdjustedIndex(images, items, initialIndex);
  openImageViewerItems(
    context,
    items,
    adjustedInitial,
    placeholder: placeholder,
    errorWidget: errorWidget,
    cacheManager: cacheManager,
    minFrameDuration: minFrameDuration,
    svgTheme: svgTheme,
    enableRetry: enableRetry,
    showThumbnailStrip: showThumbnailStrip,
    backgroundColor: backgroundColor,
    overlayBuilder: overlayBuilder,
  );
}

int _resolveAdjustedIndex(
  List<String> rawImages,
  List<ImageViewerItem> filteredItems,
  int rawInitialIndex,
) {
  if (filteredItems.isEmpty) return 0;
  var validBefore = 0;
  final clamped = rawInitialIndex.clamp(0, rawImages.length - 1);
  for (var i = 0; i < clamped; i++) {
    if (rawImages[i].trim().isNotEmpty) {
      validBefore++;
    }
  }
  return validBefore.clamp(0, filteredItems.length - 1);
}

/// Opens a full-screen image viewer for rich [ImageViewerItem] entries,
/// supporting memory bytes, captions, Hero animations, and per-item headers.
void openImageViewerItems(
  BuildContext context,
  List<ImageViewerItem> items,
  int initialIndex, {
  Widget? placeholder,
  Widget? errorWidget,
  BaseCacheManager? cacheManager,
  Duration? minFrameDuration,
  SvgTheme? svgTheme,
  bool? enableRetry,
  bool showThumbnailStrip = false,
  Color backgroundColor = Colors.black,
  ImageViewerOverlayBuilder? overlayBuilder,
}) {
  final validItems = items.where((item) => item.isValid).toList();
  if (validItems.isEmpty) return;

  final safeInitialIndex = initialIndex.clamp(0, validItems.length - 1);

  Navigator.push(
    context,
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.transparent,
      pageBuilder: (context, animation, secondaryAnimation) => _ImageViewer(
        items: validItems,
        initialIndex: safeInitialIndex,
        placeholder: placeholder,
        errorWidget: errorWidget,
        cacheManager: cacheManager,
        minFrameDuration: minFrameDuration,
        svgTheme: svgTheme,
        enableRetry: enableRetry,
        showThumbnailStrip: showThumbnailStrip,
        backgroundColor: backgroundColor,
        overlayBuilder: overlayBuilder,
      ),
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

class _ImageViewer extends StatefulWidget {
  final List<ImageViewerItem> items;
  final int initialIndex;
  final Widget? placeholder;
  final Widget? errorWidget;
  final BaseCacheManager? cacheManager;
  final Duration? minFrameDuration;
  final SvgTheme? svgTheme;
  final bool? enableRetry;
  final bool showThumbnailStrip;
  final Color backgroundColor;
  final ImageViewerOverlayBuilder? overlayBuilder;

  const _ImageViewer({
    required this.items,
    required this.initialIndex,
    required this.placeholder,
    required this.errorWidget,
    required this.cacheManager,
    required this.minFrameDuration,
    required this.svgTheme,
    required this.enableRetry,
    required this.showThumbnailStrip,
    required this.backgroundColor,
    required this.overlayBuilder,
  });

  @override
  State<_ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends State<_ImageViewer>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _dismissResetController;
  Animation<double>? _dismissResetAnimation;
  late int _currentIndex;
  bool _isZoomed = false;
  double _dragOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
    _dismissResetController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 180),
        )..addListener(() {
          if (_dismissResetAnimation != null) {
            setState(() {
              _dragOffset = _dismissResetAnimation!.value;
            });
          }
        });
  }

  @override
  void dispose() {
    _dismissResetController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).pop();

  void _handleVerticalDragUpdate(DragUpdateDetails details) {
    if (_isZoomed) return;
    _dismissResetController.stop();
    setState(() {
      _dragOffset += details.delta.dy;
    });
  }

  void _handleVerticalDragEnd(DragEndDetails details) {
    if (_isZoomed) return;
    final velocity = details.primaryVelocity ?? 0.0;
    if (_dragOffset.abs() > 110 || velocity.abs() > 700) {
      _close();
      return;
    }
    _dismissResetAnimation = Tween<double>(begin: _dragOffset, end: 0.0)
        .animate(
          CurvedAnimation(
            parent: _dismissResetController,
            curve: Curves.easeOut,
          ),
        );
    _dismissResetController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final opacityFactor = (1.0 - (_dragOffset.abs() / 320.0)).clamp(0.2, 1.0);
    final currentCaption = widget.items[_currentIndex].caption;
    final hasCaption =
        currentCaption != null && currentCaption.trim().isNotEmpty;
    final showThumbs = widget.showThumbnailStrip && widget.items.length > 1;

    return Scaffold(
      backgroundColor: widget.backgroundColor.withValues(
        alpha: widget.backgroundColor.a * opacityFactor,
      ),
      body: Stack(
        children: [
          GestureDetector(
            onVerticalDragUpdate: _isZoomed ? null : _handleVerticalDragUpdate,
            onVerticalDragEnd: _isZoomed ? null : _handleVerticalDragEnd,
            child: Transform.translate(
              offset: Offset(0, _dragOffset),
              child: PageView.builder(
                controller: _pageController,
                physics: _isZoomed
                    ? const NeverScrollableScrollPhysics()
                    : const PageScrollPhysics(),
                itemCount: widget.items.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                    _isZoomed = false;
                  });
                },
                itemBuilder: (context, index) {
                  final item = widget.items[index];
                  return _ZoomableViewerPage(
                    item: item,
                    placeholder: widget.placeholder,
                    errorWidget: widget.errorWidget,
                    cacheManager: widget.cacheManager,
                    minFrameDuration: widget.minFrameDuration,
                    svgTheme: item.svgTheme ?? widget.svgTheme,
                    enableRetry: widget.enableRetry,
                    onZoomChanged: (zoomed) {
                      if (index == _currentIndex && zoomed != _isZoomed) {
                        setState(() => _isZoomed = zoomed);
                      }
                    },
                  );
                },
              ),
            ),
          ),
          if (widget.overlayBuilder != null)
            widget.overlayBuilder!(
              context,
              _currentIndex,
              widget.items.length,
              _close,
            )
          else ...[
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        tooltip: 'Close',
                        onPressed: _close,
                      ),
                      if (widget.items.length > 1)
                        Text(
                          '${_currentIndex + 1} / ${widget.items.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (hasCaption || showThumbs)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    color: Colors.black54,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (hasCaption)
                          Padding(
                            padding: EdgeInsets.only(
                              bottom: showThumbs ? 10 : 0,
                            ),
                            child: Text(
                              currentCaption,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        if (showThumbs)
                          SizedBox(
                            height: 52,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              shrinkWrap: true,
                              itemCount: widget.items.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (context, index) {
                                final selected = index == _currentIndex;
                                final thumb = widget.items[index];
                                return GestureDetector(
                                  onTap: () => _pageController.animateToPage(
                                    index,
                                    duration: const Duration(milliseconds: 250),
                                    curve: Curves.easeOut,
                                  ),
                                  child: Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: selected
                                            ? Colors.white
                                            : Colors.white24,
                                        width: selected ? 2 : 1,
                                      ),
                                    ),
                                    child: ImageX(
                                      path: thumb.path,
                                      bytes: thumb.bytes,
                                      type: thumb.type,
                                      httpHeaders: thumb.httpHeaders,
                                      package: thumb.package,
                                      fit: BoxFit.cover,
                                      borderRadius: 5,
                                      enableShimmer: false,
                                      enableRetry: false,
                                      cacheManager: widget.cacheManager,
                                      svgTheme:
                                          thumb.svgTheme ?? widget.svgTheme,
                                      svgColor: thumb.svgColor,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _ZoomableViewerPage extends StatefulWidget {
  final ImageViewerItem item;
  final Widget? placeholder;
  final Widget? errorWidget;
  final BaseCacheManager? cacheManager;
  final Duration? minFrameDuration;
  final SvgTheme? svgTheme;
  final bool? enableRetry;
  final ValueChanged<bool> onZoomChanged;

  const _ZoomableViewerPage({
    required this.item,
    required this.placeholder,
    required this.errorWidget,
    required this.cacheManager,
    required this.minFrameDuration,
    required this.svgTheme,
    required this.enableRetry,
    required this.onZoomChanged,
  });

  @override
  State<_ZoomableViewerPage> createState() => _ZoomableViewerPageState();
}

class _ZoomableViewerPageState extends State<_ZoomableViewerPage>
    with SingleTickerProviderStateMixin {
  final TransformationController _transformationController =
      TransformationController();
  late final AnimationController _zoomController;
  Animation<Matrix4>? _zoomAnimation;
  TapDownDetails? _doubleTapDetails;
  bool _isZoomed = false;

  static const double _doubleTapScale = 2.5;
  static const double _zoomThreshold = 1.01;

  @override
  void initState() {
    super.initState();
    _transformationController.addListener(_handleTransformChanged);
    _zoomController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 220),
        )..addListener(() {
          if (_zoomAnimation != null) {
            _transformationController.value = _zoomAnimation!.value;
          }
        });
  }

  @override
  void dispose() {
    _zoomController.dispose();
    _transformationController.removeListener(_handleTransformChanged);
    _transformationController.dispose();
    super.dispose();
  }

  void _handleTransformChanged() {
    final scale = _transformationController.value.getMaxScaleOnAxis();
    final zoomed = scale > _zoomThreshold;
    if (zoomed != _isZoomed) {
      _isZoomed = zoomed;
      widget.onZoomChanged(zoomed);
      setState(() {});
    }
  }

  void _handleDoubleTap() {
    final currentMatrix = _transformationController.value;
    final currentScale = currentMatrix.getMaxScaleOnAxis();

    final Matrix4 target;
    if (currentScale > _zoomThreshold) {
      target = Matrix4.identity();
    } else {
      final position = _doubleTapDetails?.localPosition ?? Offset.zero;
      final dx = -position.dx * (_doubleTapScale - 1);
      final dy = -position.dy * (_doubleTapScale - 1);
      target = Matrix4.identity()
        ..translateByDouble(dx, dy, 0.0, 1.0)
        ..scaleByDouble(_doubleTapScale, _doubleTapScale, 1.0, 1.0);
    }

    _zoomAnimation = Matrix4Tween(
      begin: currentMatrix,
      end: target,
    ).animate(CurvedAnimation(parent: _zoomController, curve: Curves.easeOut));
    _zoomController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final image = ImageX(
      path: widget.item.path,
      bytes: widget.item.bytes,
      type: widget.item.type,
      fit: BoxFit.contain,
      httpHeaders: widget.item.httpHeaders,
      placeholder: widget.placeholder,
      errorWidget: widget.errorWidget,
      cacheManager: widget.cacheManager,
      minFrameDuration: widget.minFrameDuration,
      svgColor: widget.item.svgColor,
      svgTheme: widget.svgTheme,
      package: widget.item.package,
      enableRetry: widget.enableRetry,
    );

    final heroWrapped = widget.item.heroTag != null
        ? Hero(tag: widget.item.heroTag!, child: image)
        : image;

    return GestureDetector(
      onDoubleTapDown: (details) => _doubleTapDetails = details,
      onDoubleTap: _handleDoubleTap,
      child: InteractiveViewer(
        transformationController: _transformationController,
        panEnabled: _isZoomed,
        minScale: 1.0,
        maxScale: 10.0,
        child: Center(child: heroWrapped),
      ),
    );
  }
}
