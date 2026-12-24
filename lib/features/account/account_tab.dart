import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/feature_flags.dart';
import '../../core/dates/app_dates.dart';
import '../../core/storage/app_prefs.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/language_picker.dart';
import '../../l10n/l10n.dart';
import '../auth/application/auth_controller.dart';
import '../home/application/home_providers.dart';
import '../home/presentation/person_avatar.dart';

class AccountTab extends ConsumerWidget {
  const AccountTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateFormat = ref.watch(dateFormatProvider);
    final isStudent = ref.watch(isStudentProvider);
    final l10n = context.l10n;
    final user = ref.watch(authControllerProvider).user;
    final childrenAsync = ref.watch(myChildrenProvider);

    return CustomScrollView(
      slivers: [
        SliverAppBar(title: Text(l10n.account), floating: true, backgroundColor: Colors.white, foregroundColor: AppColors.textPrimary, elevation: 0),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      PersonAvatar(
                        name: user?.name ?? '',
                        photoUrl: ref.watch(myPhotoUrlProvider).maybeWhen(data: (u) => u, orElse: () => null),
                        radius: 26,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user?.name ?? '', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            const SizedBox(height: 2),
                            Text('${user?.role ?? ''} · ${user?.email ?? ''}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(isStudent ? l10n.myClass : l10n.children, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              const SizedBox(height: 10),
              childrenAsync.when(
                data: (children) => children.isEmpty
                    ? Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            isStudent ? l10n.studentRecordMissing : l10n.noChildrenLinked,
                            style: const TextStyle(color: AppColors.textSecondary),
                          ),
                        ),
                      )
                    : Card(
                        child: Column(
                          children: children.asMap().entries.map((entry) {
                            final c = entry.value;
                            return Column(
                              children: [
                                if (entry.key > 0) const Divider(height: 1),
                                ListTile(
                                  leading: PersonAvatar(name: c.studentName, photoUrl: c.photoUrl),
                                  title: Text(c.studentName, style: const TextStyle(fontWeight: FontWeight.w700)),
                                  subtitle: Text(c.classSection.isEmpty ? (c.relation ?? '') : c.classSection),
                                  trailing: children.length > 1 ? const Icon(Icons.chevron_right, size: 20) : null,
                                  onTap: children.length > 1
                                      ? () {
                                          ref.read(selectedChildProvider.notifier).state = c;
                                          ref.read(showAllChildrenProvider.notifier).state = false;
                                        }
                                      : null,
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                loading: () => const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator())),
                error: (e, st) => ErrorRetry(
                  title: isStudent ? l10n.loadClassFailed : l10n.loadChildrenFailed,
                  error: e,
                  onRetry: () => ref.invalidate(myChildrenProvider),
                ),
              ),
              const SizedBox(height: 24),
              Text(l10n.settings, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              const SizedBox(height: 10),
              Card(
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
                  ],
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, side: const BorderSide(color: AppColors.danger)),
                  onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
                  icon: const Icon(Icons.logout),
                  label: Text(l10n.signOut),
                ),
              ),
              const SizedBox(height: 12),
            ]),
          ),
        ),
      ],
    );
  }
}
