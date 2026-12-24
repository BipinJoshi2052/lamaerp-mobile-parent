import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lamaerp_mobile_parent/core/config/feature_flags.dart';
import 'package:lamaerp_mobile_parent/core/storage/app_prefs.dart';
import 'package:lamaerp_mobile_parent/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<ProviderContainer> containerWith({required bool nepaliEnabled}) async {
    SharedPreferences.setMockInitialValues({'language': 'ne'});
    final container = ProviderContainer(
      overrides: [nepaliLanguageEnabledProvider.overrideWithValue(nepaliEnabled)],
    );
    addTearDown(container.dispose);
    await container.read(savedLanguageProvider.notifier).set(AppLanguage.nepali);
    return container;
  }

  TestWidgetsFlutterBinding.ensureInitialized();

  test('flag on: the saved Nepali choice is used', () async {
    final c = await containerWith(nepaliEnabled: true);
    expect(c.read(appLocaleProvider), const Locale('ne'));
    expect(c.read(l10nProvider).attendance, 'हाजिरी');
  });

  test('flag off: English, even if Nepali was picked before', () async {
    final c = await containerWith(nepaliEnabled: false);
    expect(c.read(appLocaleProvider), const Locale('en'));
    expect(c.read(l10nProvider).attendance, 'Attendance');
  });
}
