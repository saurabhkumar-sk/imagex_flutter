import 'dart:convert';
import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:imagex_flutter/imagex_flutter.dart';
import 'package:imagex_flutter/src/source_utils.dart';
import 'package:shimmer/shimmer.dart';

const String _transparentPngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

final Uint8List _transparentPng = base64Decode(_transparentPngBase64);

final Uint8List _simpleSvgBytes = Uint8List.fromList(
  utf8.encode(
    '<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10">'
    '<rect width="10" height="10" fill="#000000"/>'
    '</svg>',
  ),
);

void main() {
  group('Source detection helpers', () {
    test('detects SVG URLs with query strings and fragments', () {
      expect(isSvgPath('https://cdn.example.com/logo.svg?token=abc'), isTrue);
      expect(isSvgPath('https://cdn.example.com/logo.SVG#top'), isTrue);
      expect(isSvgPath('data:image/svg+xml;base64,PHN2Zz4='), isTrue);
      expect(isSvgPath('https://cdn.example.com/photo.png?type=.svg'), isFalse);
      expect(isSvgPath('data:image/png;base64,abc'), isFalse);
    });

    test('detects Windows paths and file URIs', () {
      expect(detectImageSource(path: r'C:\Users\demo\pic.png'), ImageType.file);
      expect(detectImageSource(path: 'D:/photos/avatar.jpg'), ImageType.file);
      expect(
        detectImageSource(path: r'\\server\share\image.png'),
        ImageType.file,
      );
      expect(
        detectImageSource(path: 'file:///C:/Users/demo/pic.png'),
        ImageType.file,
      );
      expect(
        normalizeFilePath('file:///C:/Users/demo/pic.png'),
        contains('pic.png'),
      );
    });

    test('decodes base64 and data URIs', () {
      final png = decodeBase64Image(
        'data:image/png;base64,$_transparentPngBase64',
      );
      expect(png, isNotNull);
      expect(png!.isSvg, isFalse);
      expect(png.bytes, _transparentPng);

      final rawPng = decodeBase64Image(_transparentPngBase64);
      expect(rawPng, isNotNull);
      expect(rawPng!.isSvg, isFalse);

      final svgUri = decodeDataUri(
        'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg"></svg>',
      );
      expect(svgUri, isNotNull);
      expect(svgUri!.isSvg, isTrue);

      expect(decodeBase64Image('not-valid-base64!!!'), isNull);
    });

    test('extracts avatar initials', () {
      expect(extractInitials('Saurabh Kumar'), 'SK');
      expect(extractInitials('Alice'), 'AL');
      expect(extractInitials('  '), '');
      expect(extractInitials('Mary Jane Watson'), 'MW');
    });
  });

  group('ImageX instantiation', () {
    test('ImageX widget can be instantiated with path', () {
      final widget = ImageX(path: 'assets/test.png');
      expect(widget.path, 'assets/test.png');
      expect(widget.bytes, isNull);
    });

    test('ImageX widget can be instantiated with bytes', () {
      final bytes = Uint8List.fromList([0, 1, 2, 3]);
      final widget = ImageX(bytes: bytes);
      expect(widget.bytes, bytes);
      expect(widget.path, isNull);
    });

    test('ImageX throws error if both path and bytes are null', () {
      expect(() => ImageX(), throwsAssertionError);
    });

    test('ImageX allows empty source when allowEmpty is true', () {
      const widget = ImageX(allowEmpty: true);
      expect(widget.path, isNull);
      expect(widget.bytes, isNull);
    });
  });

  group('ImageX widget rendering', () {
    testWidgets('renders memory raster image', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImageX.memory(
              _transparentPng,
              width: 24,
              height: 24,
              semanticLabel: 'Pixel',
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(Image), findsOneWidget);
      expect(find.bySemanticsLabel('Pixel'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders memory SVG image via flutter_svg', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImageX.svg(
              bytes: _simpleSvgBytes,
              width: 24,
              height: 24,
              svgTheme: const SvgTheme(currentColor: Colors.blue),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(SvgPicture), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders base64 PNG and SVG data URI', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                ImageX.base64(
                  'data:image/png;base64,$_transparentPngBase64',
                  width: 16,
                  height: 16,
                ),
                ImageX.base64(
                  'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10"><rect width="10" height="10"/></svg>',
                  width: 16,
                  height: 16,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(Image), findsOneWidget);
      expect(find.byType(SvgPicture), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('malformed base64 renders error widget and notifies onError', (
      tester,
    ) async {
      Object? capturedError;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImageX.base64(
              '!!!invalid!!!',
              width: 60,
              height: 60,
              onError: (err) => capturedError = err,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
      expect(capturedError, isA<FormatException>());
    });

    testWidgets('renders network image with dark-mode shimmer placeholder', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: const Scaffold(
            body: ImageX.network(
              'https://example.com/image.png',
              width: 100,
              height: 100,
              borderRadius: 8,
              memCacheWidth: 200,
              memCacheHeight: 200,
              cacheKey: 'custom-key',
              minFrameDuration: Duration(milliseconds: 100),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(CachedNetworkImage), findsOneWidget);
      expect(find.byType(Shimmer), findsOneWidget);
      expect(find.byType(ClipRRect), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('does not wrap non-interactive image in GestureDetector', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImageX.memory(_transparentPng, width: 24, height: 24),
          ),
        ),
      );
      await tester.pump();

      expect(
        find.ancestor(
          of: find.byType(Image),
          matching: find.byType(GestureDetector),
        ),
        findsNothing,
      );
    });

    testWidgets('supports ImageX.network progressBuilder and thumbnailUrl', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImageX.network(
              'https://example.com/full.png',
              thumbnailUrl: 'https://example.com/thumb.png',
              width: 100,
              height: 100,
              progressBuilder: (_, progress) =>
                  Text(progress == null ? 'loading' : '$progress'),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(CachedNetworkImage), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('ImageXConfig supplies defaults and disables shimmer', (
      tester,
    ) async {
      await tester.pumpWidget(
        const ImageXConfig(
          data: ImageXConfigData(enableShimmer: false, enableRetry: true),
          child: MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  ImageX.network(
                    'https://example.com/no-shimmer.png',
                    width: 60,
                    height: 60,
                  ),
                  ImageX.asset('assets/missing.png', width: 100, height: 100),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(Shimmer), findsNothing);
      expect(find.byIcon(Icons.refresh), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('missing SVG asset falls back to error widget', (tester) async {
      Object? capturedError;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImageX.svg(
              path: 'assets/missing.svg',
              width: 48,
              height: 48,
              onError: (err) => capturedError = err,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
      expect(capturedError, isNotNull);
    });

    testWidgets('retry button triggers rebuild on failed asset', (
      tester,
    ) async {
      var errorCount = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImageX.asset(
              'assets/does_not_exist.png',
              width: 100,
              height: 100,
              enableRetry: true,
              onError: (_) => errorCount++,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byIcon(Icons.refresh), findsOneWidget);
      expect(errorCount, 1);

      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.refresh), findsOneWidget);
      expect(errorCount, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows default error widget for missing asset', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ImageX(
              path: 'assets/does_not_exist.png',
              width: 40,
              height: 40,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders ImageX.avatar with initials fallback and badge', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImageX.avatar(
              name: 'Saurabh Kumar',
              size: 56,
              badge: const SizedBox(
                key: Key('online-badge'),
                width: 12,
                height: 12,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('SK'), findsOneWidget);
      expect(find.byKey(const Key('online-badge')), findsOneWidget);
      expect(find.byType(ClipOval), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('opens viewer with captions, thumbnails, and double-tap zoom', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ImageX(
              path: 'assets/one.png',
              width: 40,
              height: 40,
              heroTag: 'hero-1',
              useImageViewer: true,
              showViewerThumbnails: true,
              imageList: ['assets/one.png', 'assets/two.png'],
              viewerCaptions: ['First caption', 'Second caption'],
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byType(ImageX));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(PageView), findsOneWidget);
      expect(find.text('1 / 2'), findsOneWidget);
      expect(find.text('First caption'), findsOneWidget);

      // Double-tap to zoom in; PageView should lock scrolling.
      final viewerFinder = find.byType(InteractiveViewer);
      await tester.tap(viewerFinder);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(viewerFinder);
      await tester.pumpAndSettle();

      final zoomedPageView = tester.widget<PageView>(find.byType(PageView));
      expect(zoomedPageView.physics, isA<NeverScrollableScrollPhysics>());

      // Double-tap again to zoom out; PageView should unlock scrolling.
      await tester.tap(viewerFinder);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(viewerFinder);
      await tester.pumpAndSettle();

      final unzoomedPageView = tester.widget<PageView>(find.byType(PageView));
      expect(unzoomedPageView.physics, isA<PageScrollPhysics>());

      // Close viewer cleanly.
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.byType(PageView), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'openImageViewerItems renders memory bytes and custom overlay',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => openImageViewerItems(
                    context,
                    [
                      ImageViewerItem(
                        bytes: _transparentPng,
                        caption: 'Memory',
                      ),
                    ],
                    0,
                    overlayBuilder: (_, index, total, close) => Positioned(
                      top: 10,
                      right: 10,
                      child: TextButton(
                        onPressed: close,
                        child: Text('Custom ${index + 1}/$total'),
                      ),
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.text('Custom 1/1'), findsOneWidget);
        await tester.tap(find.text('Custom 1/1'));
        await tester.pumpAndSettle();
        expect(find.text('Custom 1/1'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
