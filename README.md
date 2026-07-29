# ImageX

A reusable Flutter image widget that simplifies handling different image sources (Asset, Network, SVG, and File) with built-in support for caching, placeholders, error widgets, and border radius.

## Features

- **Multi-source Support**: Seamlessly switch between Asset, Network, File, and SVG.
- **Auto-detection**: Automatically detects image type based on the path (URL, file path, or asset path).
- **SVG Support**: Built-in SVG rendering for all sources.
- **Caching**: Uses `cached_network_image` for efficient network image loading and caching.
- **Easy Styling**: Apply `borderRadius`, `fit`, `width`, `height`, and `colorFilter` (for SVGs) easily.
- **Customizable**: Provide custom `placeholder` and `errorWidget`.

## Getting started

Add `imagex` to your `pubspec.yaml`:

```yaml
dependencies:
  imagex:
    path: ../imagex # If using locally, or use the version if published
```

Then run:
```bash
flutter pub get
```

## Usage

### Simple Usage (Auto-detection)

```dart
import 'package:imagex/imagex.dart';

// Network Image
ImageX(path: 'https://example.com/image.png')

// Asset Image
ImageX(path: 'assets/images/logo.png')

// SVG Image (Asset)
ImageX(path: 'assets/images/icon.svg')
```

### Advanced Usage

```dart
ImageX(
  path: 'https://example.com/image.png',
  width: 100,
  height: 100,
  borderRadius: 12.0,
  fit: BoxFit.cover,
  placeholder: CircularProgressIndicator(),
  errorWidget: Icon(Icons.error),
)
```

### SVG with Color Filter

```dart
ImageX(
  path: 'assets/icons/home.svg',
  svgColor: ColorFilter.mode(Colors.blue, BlendMode.srcIn),
)
```

### Full-screen Image Viewer

`ImageX` has a built-in image viewer. You can enable it by setting `useImageViewer: true`.

```dart
// Single image viewer
ImageX(
  path: 'https://example.com/image.png',
  useImageViewer: true,
)

// Gallery (multiple images)
ImageX(
  path: 'https://example.com/image1.png',
  useImageViewer: true,
  imageList: [
    'https://example.com/image1.png',
    'https://example.com/image2.png',
    'https://example.com/image3.png',
  ],
)
```

## Additional information

For issues or contributions, please visit the repository.
