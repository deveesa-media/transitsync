import 'package:app/core/config/firebase_options.dart';
import 'package:app/core/config/firebase_setup.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'missing Firebase defines skip initialization without throwing',
    () async {
      if (FirebaseRuntimeOptions.isConfigured) return;

      expect(await initializeTransitFirebase(), isFalse);
    },
  );
}
