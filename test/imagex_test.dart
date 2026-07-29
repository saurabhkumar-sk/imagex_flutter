import 'package:flutter_test/flutter_test.dart';
import 'package:imagex_flutter/imagex_flutter.dart';

void main() {
  test('ImageX widget can be instantiated', () {
    final widget = ImageX(path: 'assets/test.png');
    expect(widget.path, 'assets/test.png');
  });
}
