import 'brand.dart';

/// The project makes two apps from one set of code: the school's own app for parents and students
/// (lib/main.dart), and LamaERP Staff for teachers at every school (lib/main_staff.dart).
enum AppKind { family, staff }

class AppInfo {
  AppInfo._();

  /// Set once, before the app starts.
  static AppKind kind = AppKind.family;

  static bool get isStaff => kind == AppKind.staff;

  static String get name => isStaff ? 'LamaERP Staff' : Brand.appName;

  /// The school the app always signs in to. Null means the person is asked which one.
  static String? get schoolCode => isStaff ? null : Brand.schoolCode;
}
