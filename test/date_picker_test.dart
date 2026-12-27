import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lamaerp_mobile_parent/core/config/feature_flags.dart';
import 'package:lamaerp_mobile_parent/core/dates/date_picker.dart';
import 'package:lamaerp_mobile_parent/core/theme/app_theme.dart';
import 'package:lamaerp_mobile_parent/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  DateTime? picked;

  Future<void> open(WidgetTester tester, {bool nepali = true, String language = 'en'}) async {
    SharedPreferences.setMockInitialValues({});
    picked = null;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [nepaliLanguageEnabledProvider.overrideWithValue(nepali)],
      child: MaterialApp(
        theme: AppTheme.current(),
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () async => picked = await pickDate(
                context,
                ref,
                initial: DateTime(2026, 12, 27),
                first: DateTime(2026, 12, 20),
                last: DateTime(2027, 12, 27),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> tapOk(WidgetTester tester) async {
    await tester.ensureVisible(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  Finder day(String label) => find.byWidgetPredicate((w) => w is Semantics && w.properties.label == label);

  testWidgets('a day picked in Bikram Sambat comes back as the AD day', (tester) async {
    await open(tester);
    expect(find.text('Poush 2083'), findsOneWidget);
    // Before the first day allowed.
    await tester.tap(day('4 Poush 2083 (Dec 19, 2026)'));
    await tester.tap(day('15 Poush 2083 (Dec 30, 2026)'));
    await tester.pumpAndSettle();
    await tapOk(tester);
    expect(picked, DateTime(2026, 12, 30));
  });

  testWidgets('switches to AD, and to the next month', (tester) async {
    await open(tester);
    await tester.tap(find.text(l10n.calendarAd));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    await tester.tap(find.byTooltip(l10n.nextMonth));
    await tester.pumpAndSettle();
    await tester.ensureVisible(day('Jan 14, 2027'));
    await tester.pumpAndSettle();
    await tester.tap(day('Jan 14, 2027'));
    await tester.pumpAndSettle();
    await tapOk(tester);
    expect(picked, DateTime(2027, 1, 14));
  });

  testWidgets('fits a small phone in Nepali', (tester) async {
    await open(tester, language: 'ne');
    expect(find.byType(Dialog), findsOneWidget);
  });

  testWidgets('an app without Nepali gets the usual AD calendar', (tester) async {
    await open(tester, nepali: false);
    expect(find.byType(DatePickerDialog), findsOneWidget);
  });
}
