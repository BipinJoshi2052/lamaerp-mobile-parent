import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lamaerp_mobile_parent/core/config/brand.dart';
import 'package:lamaerp_mobile_parent/core/storage/app_prefs.dart';
import 'package:lamaerp_mobile_parent/core/storage/startup_prefs.dart';
import 'package:lamaerp_mobile_parent/core/theme/app_colors.dart';
import 'package:lamaerp_mobile_parent/core/theme/look.dart';
import 'package:lamaerp_mobile_parent/core/widgets/brand_widgets.dart';
import 'package:lamaerp_mobile_parent/features/home/application/home_providers.dart';
import 'package:lamaerp_mobile_parent/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  tearDown(() {
    AppColors.isDark = false;
    StartupPrefs.look = LookPref.sameAsPhone;
  });

  testWidgets('changing the look redraws the page that is open, constant widgets too', (tester) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    StartupPrefs.welcomeSeen = false;
    await tester.pumpWidget(const ProviderScope(child: LamaSchoolApp()));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    Color? note() => tester.widget<Text>(find.text(Brand.schoolNote)).style?.color;
    final light = note();

    final context = tester.element(find.byType(BrandHeader));
    final container = ProviderScope.containerOf(context);
    expect(container.read(childColorsProvider('a child')).tint, ChildColors.at(0).tint);
    await container.read(lookProvider.notifier).set(LookPref.dark);
    await tester.pump();
    expect(AppColors.isDark, isTrue);
    expect(note(), AppColors.textSecondary);
    expect(note(), isNot(light));
    expect(container.read(childColorsProvider('a child')).tint, ChildColors.at(0).tint);
    expect(await AppPrefs.look, LookPref.dark);
  });

  test('words can be read on their backgrounds in both looks', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance() + 0.05, y = b.computeLuminance() + 0.05;
      return x > y ? x / y : y / x;
    }

    for (final dark in [false, true]) {
      AppColors.isDark = dark;
      final pairs = {
        'text on page': (AppColors.textPrimary, AppColors.page),
        'text on card': (AppColors.textPrimary, AppColors.surface),
        'quiet text on card': (AppColors.textSecondary, AppColors.surface),
        'quiet text on page top': (AppColors.textSecondary, AppColors.pageTop),
        'button': (AppColors.onPrimary, AppColors.primary),
        'link on card': (AppColors.primary, AppColors.surface),
        'success': (AppColors.success, AppColors.successBg),
        'danger': (AppColors.danger, AppColors.dangerBg),
        'danger, solid': (AppColors.onDanger, AppColors.danger),
        'warning': (AppColors.warning, AppColors.warningBg),
        'info': (AppColors.info, AppColors.infoBg),
        for (var i = 0; i < 5; i++) 'child $i': (ChildColors.at(i).text, ChildColors.at(i).tint),
      };
      for (final MapEntry(key: name, value: (front, back)) in pairs.entries) {
        expect(contrast(front, back), greaterThanOrEqualTo(4.5), reason: '$name, ${dark ? 'dark' : 'light'}');
      }
    }
  });
}
