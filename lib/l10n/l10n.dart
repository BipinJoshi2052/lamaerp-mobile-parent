import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/feature_flags.dart';
import '../core/storage/app_prefs.dart';
import 'generated/app_localizations.dart';

export 'generated/app_localizations.dart';

/// `context.l10n.signIn` in widgets. Outside the widget tree, read [l10nProvider].
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// The language picked on this device, whether or not Nepali is currently switched on.
final savedLanguageProvider = StateNotifierProvider<SavedLanguageNotifier, AppLanguage>((ref) => SavedLanguageNotifier());

class SavedLanguageNotifier extends StateNotifier<AppLanguage> {
  SavedLanguageNotifier() : super(AppLanguage.english) {
    AppPrefs.language.then((v) {
      if (mounted) state = v;
    });
  }

  Future<void> set(AppLanguage language) async {
    state = language;
    await AppPrefs.setLanguage(language);
  }
}

/// The language the app is actually showing.
final appLanguageProvider = Provider<AppLanguage>((ref) {
  final saved = ref.watch(savedLanguageProvider);
  return ref.watch(nepaliLanguageEnabledProvider) ? saved : AppLanguage.english;
});

final appLocaleProvider = Provider<Locale>(
  (ref) => Locale(ref.watch(appLanguageProvider) == AppLanguage.nepali ? 'ne' : 'en'),
);

/// Translations for code with no BuildContext (the API client, controllers).
final l10nProvider = Provider<AppLocalizations>((ref) => lookupAppLocalizations(ref.watch(appLocaleProvider)));
