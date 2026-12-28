import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/config/app_kind.dart';
import '../../core/config/feature_flags.dart';
import '../../core/dates/app_dates.dart';
import '../../core/security/app_lock.dart';
import '../../core/storage/app_prefs.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/language_picker.dart';
import '../../l10n/l10n.dart';

/// The settings both apps have: language, dates, light or dark, and the app lock.
class SettingsCard extends ConsumerWidget {
  /// Rows only one of the apps has. They come after the dates.
  final List<Widget> extra;
  const SettingsCard({super.key, this.extra = const []});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dateFormat = ref.watch(dateFormatProvider);
    return Card(
      child: Column(
        children: [
          if (ref.watch(nepaliLanguageEnabledProvider)) ...[
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(l10n.language),
              trailing: const LanguagePicker(),
            ),
            const Divider(height: 1),
          ],
          ListTile(
            leading: const Icon(Icons.calendar_today_outlined),
            title: Text(l10n.dateFormat),
            subtitle: Text(dateFormat == DateFormatPref.bikramSambatWithAd ? l10n.dateFormatBs : l10n.dateFormatAd),
            onTap: () {
              final next = dateFormat == DateFormatPref.bikramSambatWithAd ? DateFormatPref.adOnly : DateFormatPref.bikramSambatWithAd;
              ref.read(dateFormatProvider.notifier).set(next);
            },
          ),
          const Divider(height: 1),
          for (final tile in extra) ...[tile, const Divider(height: 1)],
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.dark_mode_outlined),
                    const SizedBox(width: 16),
                    Expanded(child: Text(l10n.look, style: const TextStyle(fontSize: 16))),
                  ],
                ),
                const SizedBox(height: 10),
                const LookPicker(),
              ],
            ),
          ),
          if (ref.watch(canLockProvider).maybeWhen(data: (v) => v, orElse: () => false)) ...[
            const Divider(height: 1),
            const AppLockSwitch(),
          ],
        ],
      ),
    );
  }
}

/// The app's version. Tapping it lists the licences of the fonts and code the app is built with,
/// which those licences ask to be included.
class AppVersion extends ConsumerWidget {
  const AppVersion({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(_versionProvider).maybeWhen(data: (v) => v, orElse: () => null);
    return Center(
      child: TextButton(
        style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary, textStyle: const TextStyle(fontSize: 13)),
        onPressed: () => showLicensePage(context: context, applicationName: AppInfo.name, applicationVersion: version),
        child: Text(version == null ? AppInfo.name : context.l10n.appVersion(version)),
      ),
    );
  }
}

final _versionProvider = FutureProvider<String>((ref) async => (await PackageInfo.fromPlatform()).version);
