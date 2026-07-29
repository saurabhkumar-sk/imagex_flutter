import 'package:flutter/material.dart';
import 'app_image.dart';

/// Opens an image viewer for the given list of images using standard Navigator.
void openImageViewer(
  BuildContext context,
  List<String> images,
  int initialIndex,
) {
  // Remove empty image paths
  final validImages = images.where((image) => image.trim().isNotEmpty).toList();

  // No image available
  if (validImages.isEmpty) {
    return;
  }

  // Make sure initialIndex is valid
  final safeInitialIndex = initialIndex.clamp(
    0,
    validImages.length - 1,
  );

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => _ImageViewer(
        images: validImages,
        initialIndex: safeInitialIndex,
      ),
      fullscreenDialog: true,
    ),
  );
}

class _ImageViewer extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const _ImageViewer({
    required this.images,
    required this.initialIndex,
  });

  @override
  State<_ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends State<_ImageViewer> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();

    _currentIndex = widget.initialIndex;

    _pageController = PageController(
      initialPage: widget.initialIndex,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.close,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        // Show image counter only when multiple images exist
        title: widget.images.length > 1
            ? Text(
                '${_currentIndex + 1} / ${widget.images.length}',
                style: const TextStyle(
                  color: Colors.white,
                ),
              )
            : null,
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.images.length,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        itemBuilder: (context, index) {
          return InteractiveViewer(
            minScale: 1.0,
            maxScale: 10.0,
            child: Center(
              child: ImageX(
                path: widget.images[index],
                fit: BoxFit.contain,
              ),
            ),
          );
        },
      ),
    );
  }
}
