import 'package:flutter/widgets.dart';

import '../core/utils/context_extensions.dart';
import 'admin_data_service.dart';

String adminDataErrorMessage(BuildContext context, Object error) {
  if (error is AdminDataException &&
      error.message == 'admin_backend_token_required') {
    return context.l10n.adminBackendTokenRequired;
  }
  return context.l10n.adminOperationFailed;
}
