import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Static switches for now. The plan is for the backend to supply these per school.
class FeatureFlags {
  FeatureFlags._();

  /// false hides the language option everywhere and keeps the app in English, even for someone who
  /// had already picked Nepali.
  static const bool nepaliLanguage = true;
}

/// The app reads the flag only through here, so moving it to the backend means changing this one
/// provider.
final nepaliLanguageEnabledProvider = Provider<bool>((ref) => FeatureFlags.nepaliLanguage);
