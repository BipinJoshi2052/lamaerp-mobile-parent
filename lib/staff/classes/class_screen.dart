import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/cartoon_face.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/page_frame.dart';
import '../../features/home/presentation/person_avatar.dart';
import '../../l10n/l10n.dart';
import '../data/class_list.dart';
import '../data/class_room.dart';
import '../outbox/outbox.dart';
import '../staff_widgets.dart';

/// One class: what can be done for it, and its students.
class ClassScreen extends ConsumerWidget {
  final String room;
  const ClassScreen({super.key, required this.room});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final info = ref.watch(roomProvider(room));
    final day = (room: room, day: dayKey(today()));
    final list = ref.watch(classListProvider(day));
    final waiting = ref.watch(waitingAttendanceProvider(day)) != null;
    final known = list.maybeWhen(data: (d) => d.knowsDay, orElse: () => false);
    final taken = list.maybeWhen(data: (d) => d.isTaken, orElse: () => false);
    return PageFrame(
      title: info?.name ?? '',
      subtitle: info?.subjectNames,
      onRefresh: () async => ref.invalidate(classListProvider(day)),
      children: [
        const OfflineNote(),
        CardList(
          rows: [
            CardRow(
              leading: IconTile.at(0, Icons.check_rounded),
              title: l10n.attendance,
              subtitle: waiting ? l10n.savedNotSent : (taken ? l10n.takenToday : (known ? l10n.notTakenToday : null)),
              onTap: () => context.push('/take-attendance/$room'),
            ),
            if (info != null && info.subjects.isNotEmpty)
              CardRow(
                leading: IconTile.at(1, Icons.edit_outlined),
                title: l10n.giveHomework,
                onTap: () => context.push('/give-homework?room=$room'),
              ),
          ],
        ),
        ...list.when(
          skipLoadingOnReload: true,
          data: (d) => [
            SectionTitle(l10n.studentCount(dates.digits(d.students.length))),
            if (d.students.isEmpty)
              EmptyNote(l10n.noStudentsInClass)
            else
              CardList(
                rows: [
                  for (final s in d.students)
                    CardRow(
                      leading: StudentPicture(student: s),
                      title: s.name,
                      subtitle: s.roll == null ? null : l10n.rollNumber(dates.digits(s.roll!)),
                      trailing: s.onLeave
                          ? Tag(l10n.leaveToday, background: AppColors.warningBg, foreground: AppColors.warning)
                          : null,
                    ),
                ],
              ),
          ],
          loading: () => const [LoadingBlock()],
          error: (e, _) => [
            ErrorRetry(title: l10n.loadStudentsFailed, error: e, onRetry: () => ref.invalidate(classListProvider(day))),
          ],
        ),
      ],
    );
  }
}

class StudentPicture extends StatelessWidget {
  final ClassStudent student;
  const StudentPicture({super.key, required this.student});

  @override
  Widget build(BuildContext context) => PersonAvatar(
        name: student.name,
        photoUrl: student.photoUrl,
        radius: 20,
        face: CartoonFace.neutral,
        backgroundColor: AppColors.primaryTint,
      );
}
