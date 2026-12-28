import 'core/config/app_kind.dart';
import 'core/router/app_router.dart';
import 'main.dart';
import 'staff/staff_router.dart';

/// LamaERP Staff, the app for teachers. One app for every school: the school code is asked for once.
///
///   flutter run --flavor staff -t lib/main_staff.dart
Future<void> main() {
  AppInfo.kind = AppKind.staff;
  return startApp(overrides: [goRouterProvider.overrideWith(staffRouter)]);
}
