import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/page_frame.dart';
import '../../features/account/settings_card.dart';
import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/presentation/sign_out.dart';
import '../../features/home/application/home_providers.dart';
import '../../features/home/presentation/person_avatar.dart';
import '../../l10n/l10n.dart';
import '../data/permissions.dart';
import '../outbox/outbox.dart';
import '../staff_widgets.dart';

class StaffProfileTab extends ConsumerWidget {
  const StaffProfileTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final auth = ref.watch(authControllerProvider);
    final user = auth.user;
    final waiting = ref.watch(outboxProvider).length;
    final count = ref.watch(appDatesProvider).digits(waiting);
    return PageFrame(
      title: l10n.profile,
      onRefresh: () async => ref.invalidate(myPhotoUrlProvider),
      children: [
        SoftCard(
          child: Row(
            children: [
              PersonAvatar(
                name: user?.name ?? '',
                photoUrl: ref.watch(myPhotoUrlProvider).maybeWhen(data: (u) => u, orElse: () => null),
                radius: 28,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user?.name ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    for (final line in [user?.role, user?.email, auth.tenant?.name])
                      if (line != null && line.isNotEmpty)
                        Text(line, style: TextStyle(fontSize: 14, height: 1.4, color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        CardList(
          rows: [
            CardRow(
              leading: IconTile.at(0, Icons.calendar_today_outlined),
              title: l10n.myTimetable,
              onTap: () => context.push('/my-timetable'),
            ),
            if (ref.watch(maySeeFleetProvider))
              CardRow(
                leading: IconTile.at(1, Icons.directions_bus_outlined),
                title: l10n.fleet,
                subtitle: l10n.fleetBody,
                onTap: () => context.push('/fleet'),
              ),
            CardRow(
              leading: IconTile.at(2, Icons.cloud_upload_outlined),
              title: l10n.waitingToSend,
              subtitle: waiting == 0 ? l10n.nothingWaiting : l10n.waitingCount(count),
              onTap: () => context.push('/outbox'),
            ),
            CardRow(
              leading: IconTile.at(3, Icons.phone_android_rounded),
              title: l10n.offlineUse,
              subtitle: l10n.offlineUseBody,
              onTap: () => context.push('/offline-use'),
            ),
          ],
        ),
        SectionTitle(l10n.settings),
        const SettingsCard(),
        const SizedBox(height: 28),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, side: BorderSide(color: AppColors.danger)),
          onPressed: () => confirmSignOut(context, ref, note: waiting == 0 ? null : l10n.signOutWaiting(count)),
          icon: const Icon(Icons.logout),
          label: Text(l10n.signOut),
        ),
        const SizedBox(height: 12),
        const AppVersion(),
      ],
    );
  }
}
