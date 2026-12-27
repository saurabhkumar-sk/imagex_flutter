import 'package:material_ui/material_ui.dart';
import 'package:imagex_flutter/imagex_flutter.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ImageXConfig(
      data: const ImageXConfigData(
        enableRetry: true,
        fadeInDuration: Duration(milliseconds: 300),
      ),
      child: MaterialApp(
        title: 'ImageX Demo',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: const ImageXExample(),
      ),
    );
  }
}

class ImageXExample extends StatelessWidget {
  const ImageXExample({super.key});

  static const _inlineSvgDataUri =
      'data:image/svg+xml;utf8,'
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">'
      '<circle cx="50" cy="50" r="45" fill="%232196F3"/>'
      '<text x="50" y="58" font-size="36" text-anchor="middle" fill="white">X</text>'
      '</svg>';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ImageX Example'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Network Image with Hero & Viewer',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const ImageX.network(
              'https://raw.githubusercontent.com/saurabhkumar-sk/imagex_flutter/main/example/assets/demo_image.png',
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              borderRadius: 12,
              heroTag: 'demo-hero',
              useImageViewer: true,
              semanticLabel: 'ImageX demo banner',
            ),
            const SizedBox(height: 24),
            const Text(
              'Avatars (Initials Fallback & Badge)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ImageX.avatar(
                  name: 'Saurabh Kumar',
                  size: 56,
                  border: Border.all(color: Colors.blue, width: 2),
                  badge: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                ImageX.avatar(
                  path: 'https://picsum.photos/id/237/200/200',
                  name: 'Pet Dog',
                  size: 56,
                  useImageViewer: true,
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'SVG Data URI',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const ImageX.base64(
              _inlineSvgDataUri,
              height: 80,
              width: 80,
              semanticLabel: 'Inline SVG logo',
            ),
            const SizedBox(height: 24),
            const Text(
              'Gallery with Captions & Thumbnails',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const ImageX.network(
              'https://picsum.photos/id/237/400/300',
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              borderRadius: 12,
              useImageViewer: true,
              showViewerThumbnails: true,
              imageList: [
                'https://picsum.photos/id/237/800/600',
                'https://picsum.photos/id/238/800/600',
                'https://picsum.photos/id/239/800/600',
              ],
              viewerCaptions: [
                'Puppy portrait',
                'City skyline',
                'Dandelion close-up',
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Error Handling with Retry',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const ImageX.network(
              'https://invalid-url.com/image.png',
              height: 100,
              width: 100,
              borderRadius: 8,
            ),
            const SizedBox(height: 40),
            const Center(
              child: Text(
                'Note: Asset and File images require setup in pubspec.yaml and local files.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
