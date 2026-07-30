import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:imagex_flutter/imagex_flutter.dart';

void main() {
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
}
