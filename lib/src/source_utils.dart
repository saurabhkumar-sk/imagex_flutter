import 'dart:convert';
import 'dart:typed_data';
import 'image_type.dart';

/// Decoded payload from a `data:` URI.
class DecodedDataUri {
  /// The decoded raw image bytes.
  final Uint8List bytes;

  /// Whether the MIME type indicates an SVG image (`image/svg+xml`).
  final bool isSvg;

  const DecodedDataUri({required this.bytes, required this.isSvg});
}

final RegExp _windowsDrivePath = RegExp(r'^[a-zA-Z]:[\\/]');
final RegExp _windowsUncPath = RegExp(r'^\\\\[^\\]+\\[^\\]+');
final RegExp _whitespace = RegExp(r'\s+');

/// Returns `true` if [path] starts with a `data:` URI scheme.
bool isDataUri(String? path) {
  if (path == null) return false;
  return path.trimLeft().toLowerCase().startsWith('data:');
}

/// Returns `true` if [path] looks like a local Windows absolute or UNC path.
bool isWindowsFilePath(String path) {
  return _windowsDrivePath.hasMatch(path) || _windowsUncPath.hasMatch(path);
}

/// Returns `true` if [path] refers to an SVG resource.
///
/// Strips query strings and fragments before checking the `.svg` extension so
/// URLs like `https://example.com/icon.svg?token=abc` are detected properly.
/// Also recognizes `data:image/svg+xml` data URIs.
bool isSvgPath(String? path) {
  if (path == null || path.isEmpty) return false;
  final trimmed = path.trim();
  final lower = trimmed.toLowerCase();
  if (lower.startsWith('data:image/svg+xml')) {
    return true;
  }
  if (lower.startsWith('data:')) {
    return false;
  }
  final parsed = Uri.tryParse(trimmed);
  if (parsed != null && parsed.path.isNotEmpty) {
    return parsed.path.toLowerCase().endsWith('.svg');
  }
  final withoutQuery = lower.split('?').first.split('#').first;
  return withoutQuery.endsWith('.svg');
}

/// Decodes a `data:` URI into bytes and detects whether it is an SVG.
///
/// Returns `null` if [dataUri] is malformed or cannot be decoded.
DecodedDataUri? decodeDataUri(String dataUri) {
  final trimmed = dataUri.trim();
  if (!isDataUri(trimmed)) return null;

  final commaIndex = trimmed.indexOf(',');
  if (commaIndex == -1) return null;

  final metadata = trimmed.substring(5, commaIndex).toLowerCase();
  final payload = trimmed.substring(commaIndex + 1);
  final isSvg = metadata.contains('image/svg+xml');
  final isBase64 = metadata.split(';').any((part) => part.trim() == 'base64');

  try {
    if (isBase64) {
      final cleaned = payload.replaceAll(_whitespace, '');
      return DecodedDataUri(bytes: base64Decode(cleaned), isSvg: isSvg);
    }
    if (isSvg) {
      final decodedText = Uri.decodeFull(payload);
      return DecodedDataUri(
        bytes: Uint8List.fromList(utf8.encode(decodedText)),
        isSvg: true,
      );
    }
  } catch (_) {
    return null;
  }
  return null;
}

/// Decodes a base64 image string (either raw base64 or a `data:` URI).
///
/// Returns `null` if [value] cannot be decoded.
DecodedDataUri? decodeBase64Image(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  if (isDataUri(trimmed)) {
    return decodeDataUri(trimmed);
  }
  try {
    final cleaned = trimmed.replaceAll(_whitespace, '');
    final bytes = base64Decode(cleaned);
    // Heuristic: check if decoded text starts with an SVG tag.
    final preview = utf8
        .decode(
          bytes.length > 128 ? bytes.sublist(0, 128) : bytes,
          allowMalformed: true,
        )
        .trimLeft()
        .toLowerCase();
    final isSvg = preview.startsWith('<svg') || preview.startsWith('<?xml');
    return DecodedDataUri(bytes: bytes, isSvg: isSvg);
  } catch (_) {
    return null;
  }
}

/// Detects the effective [ImageType] for the given [path], [bytes], and
/// explicit [type] override.
ImageType detectImageSource({String? path, Uint8List? bytes, ImageType? type}) {
  if (type != null && type != ImageType.svg) return type;
  if (bytes != null) return ImageType.memory;

  final currentPath = (path ?? '').trim();
  if (isDataUri(currentPath)) {
    return ImageType.memory;
  }
  final lower = currentPath.toLowerCase();
  if (lower.startsWith('http://') || lower.startsWith('https://')) {
    return ImageType.network;
  }
  if (currentPath.startsWith('/') ||
      lower.startsWith('file://') ||
      isWindowsFilePath(currentPath)) {
    return ImageType.file;
  }
  return ImageType.asset;
}

/// Strips a leading `file://` scheme if present, preserving Windows drive paths
/// like `file:///C:/foo.png` -> `C:/foo.png`.
String normalizeFilePath(String path) {
  final trimmed = path.trim();
  if (!trimmed.toLowerCase().startsWith('file://')) {
    return trimmed;
  }
  final uri = Uri.tryParse(trimmed);
  if (uri != null && uri.scheme == 'file') {
    try {
      return uri.toFilePath();
    } catch (_) {
      // Fallback below for non-standard file URIs.
    }
  }
  var stripped = trimmed.substring('file://'.length);
  if (stripped.length >= 3 &&
      stripped.startsWith('/') &&
      _windowsDrivePath.hasMatch(stripped.substring(1))) {
    stripped = stripped.substring(1);
  }
  return stripped;
}

/// Extracts up to two uppercase initials from a display [name].
String extractInitials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '';
  if (parts.length == 1) {
    final first = parts.first;
    final runes = first.runes.take(2);
    return String.fromCharCodes(runes).toUpperCase();
  }
  final firstRune = parts.first.runes.first;
  final lastRune = parts.last.runes.first;
  return '${String.fromCharCode(firstRune)}${String.fromCharCode(lastRune)}'
      .toUpperCase();
}
