import 'package:flutter/foundation.dart';

void reportNonFatalError(
  Object error, {
  StackTrace? stackTrace,
  required String operation,
}) {
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: error,
      stack: stackTrace,
      library: 'TransitSync',
      context: ErrorDescription(operation),
    ),
  );
}
