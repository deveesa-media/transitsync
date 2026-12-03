import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lib/ai contains no external network imports or APIs', () {
    final root = Directory('lib/ai');
    final files = root
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));
    for (final file in files) {
      final source = file.readAsStringSync().toLowerCase();
      expect(source.contains('package:http'), isFalse, reason: file.path);
      expect(source.contains('package:dio'), isFalse, reason: file.path);
      expect(source.contains('socket'), isFalse, reason: file.path);
      expect(source.contains('gemini'), isFalse, reason: file.path);
      expect(source.contains('groq'), isFalse, reason: file.path);
      expect(source.contains('openrouter'), isFalse, reason: file.path);
    }
  });
}
