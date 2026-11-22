import 'admin/admin_app.dart';
import 'core/app/bootstrap.dart';

/// Admin dashboard entry point (web).
/// Run: flutter run -t lib/main_admin.dart -d chrome
Future<void> main() => bootstrap(const AdminApp());
