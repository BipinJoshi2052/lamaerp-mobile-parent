import 'app_prefs.dart';

/// Who the person said they are on the first screens. It only changes the wording there: what they
/// can actually see always comes from their account.
enum SignInRole { parent, student }

/// Settings the router and the first screen need. They are loaded once in main() before runApp, because go_router's
/// `redirect` can't wait for storage.
class StartupPrefs {
  StartupPrefs._();

  static bool welcomeSeen = false;

  /// Whether the app was locked when it was last closed. The lock itself lives in appLockProvider.
  static bool appLock = false;

  /// Known before the first screen is drawn, so it doesn't start light and then turn dark.
  static LookPref look = LookPref.sameAsPhone;

  /// Null until someone has chosen on this phone.
  static SignInRole? role;

  static Future<void> load() async {
    welcomeSeen = await AppPrefs.welcomeSeen;
    look = await AppPrefs.look;
    appLock = await AppPrefs.appLock;
    role = switch (await AppPrefs.signInRole) {
      'parent' => SignInRole.parent,
      'student' => SignInRole.student,
      _ => null,
    };
  }

  static Future<void> setWelcomeSeen() {
    welcomeSeen = true;
    return AppPrefs.setWelcomeSeen();
  }

  static Future<void> setRole(SignInRole value) {
    role = value;
    return AppPrefs.setSignInRole(value.name);
  }

  /// After signing out someone else may sign in, so the question is asked again.
  static Future<void> forgetRole() {
    role = null;
    return AppPrefs.clearSignInRole();
  }
}
