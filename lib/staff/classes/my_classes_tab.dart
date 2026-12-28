import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/l10n.dart';
import '../data/class_room.dart';
import '../staff_widgets.dart';

class MyClassesTab extends ConsumerWidget {
  const MyClassesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return PageFrame(
      title: l10n.myClasses,
      onRefresh: () async => ref.invalidate(myRoomsProvider),
      children: [
        const OfflineNote(),
        ...ref.watch(myRoomsProvider).when(
              skipLoadingOnReload: true,
              data: (loaded) => [
                if (loaded.data.isEmpty) SoftCard(child: Text(l10n.noClassesGiven)),
                for (final room in loaded.data)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CardList(
                      rows: [
                        CardRow(
                          leading: RoomBadge(room: room),
                          title: room.name,
                          subtitle: [if (room.isClassTeacher) l10n.youAreClassTeacher, room.subjectNames].where((t) => t.isNotEmpty).join('\n'),
                          onTap: () => context.push('/class/${room.key}'),
                        ),
                      ],
                    ),
                  ),
              ],
              loading: () => const [LoadingBlock()],
              error: (e, _) => [
                ErrorRetry(title: l10n.loadClassesFailed, error: e, onRetry: () => ref.invalidate(myRoomsProvider)),
              ],
            ),
        const SizedBox(height: 6),
        CardList(
          rows: [
            CardRow(
              leading: IconTile(Icons.calendar_today_outlined, background: AppColors.tileAmber, foreground: AppColors.warning),
              title: l10n.myTimetable,
              onTap: () => context.push('/my-timetable'),
            ),
          ],
        ),
      ],
    );
  }
}
