/// Loaded once in main() before runApp (SharedPreferences has no sync API, but go_router's
/// `redirect` must return synchronously) and flipped the moment onboarding finishes.
class OnboardingFlag {
  OnboardingFlag._();
  static bool seen = false;
}
