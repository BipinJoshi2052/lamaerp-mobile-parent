import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/l10n.dart';
import '../home/application/home_providers.dart';
import '../home/data/guardian_student.dart';
import '../home/presentation/children_page.dart';
import '../home/presentation/person_avatar.dart';
import 'homework_data.dart';
import 'homework_models.dart';

/// "Due tomorrow", "Due today", "Late, was due 9 Poush", "Due 13 Poush".
String dueLabel(AppLocalizations l10n, AppDates dates, HomeworkItem item) => switch (item.daysLeft(DateTime.now())) {
      0 => l10n.dueToday,
      1 => l10n.dueTomorrow,
      < 0 => l10n.wasDue(dates.short(item.dueDate)),
      _ => l10n.dueOn(dates.short(item.dueDate)),
    };

/// Homework for the child being viewed, or everyone's in one list.
class HomeworkListScreen extends ConsumerStatefulWidget {
  const HomeworkListScreen({super.key});

  @override
  ConsumerState<HomeworkListScreen> createState() => _HomeworkListScreenState();
}

class _HomeworkListScreenState extends ConsumerState<HomeworkListScreen> {
  bool _toDo = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ChildrenPage(
      title: l10n.homework,
      onRefresh: () => ref.invalidate(homeworkListProvider),
      top: ChoiceBar<bool>(
        options: [(true, l10n.toDo), (false, l10n.handedIn)],
        value: _toDo,
        onChanged: (v) => setState(() => _toDo = v),
      ),
      builder: (children) {
        final lists = [for (final c in children) (c, ref.watch(homeworkListProvider(c.studentUserId)))];
        final items = [
          for (final (child, list) in lists)
            for (final item in list.maybeWhen(data: (d) => d, orElse: () => const <HomeworkItem>[]))
              if (item.isToDo == _toDo) (child, item),
        ];
        // Soonest first for work to do; newest first for work already done.
        items.sort((a, b) => _toDo ? a.$2.dueDate.compareTo(b.$2.dueDate) : b.$2.dueDate.compareTo(a.$2.dueDate));
        final loading = lists.any((l) => l.$2.isLoading && !l.$2.hasValue);
        final failed = lists.where((l) => l.$2.hasError).toList();
        return [
          for (final (child, list) in failed)
            ErrorRetry(
              title: children.length > 1 ? '${child.firstName}: ${l10n.loadHomeworkFailed}' : l10n.loadHomeworkFailed,
              error: list.error!,
              onRetry: () => ref.invalidate(homeworkListProvider(child.studentUserId)),
            ),
          for (final (child, item) in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _HomeworkCard(child: child, item: item, showChild: children.length > 1),
            ),
          if (loading) const LoadingBlock(),
          if (!loading && items.isEmpty && failed.isEmpty) EmptyNote(_toDo ? l10n.noHomeworkToDo : l10n.noHomeworkHandedIn),
        ];
      },
    );
  }
}

class _HomeworkCard extends ConsumerWidget {
  final GuardianStudent child;
  final HomeworkItem item;
  final bool showChild;
  const _HomeworkCard({required this.child, required this.item, required this.showChild});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final colors = ref.watch(childColorsProvider(child.studentUserId));
    final isLate = item.isToDo && item.daysLeft(DateTime.now()) < 0;
    return SoftCard(
      onTap: () => context.push('/homework/${child.studentUserId}/${item.homeworkId}'),
      child: Row(
        children: [
          if (showChild)
            ChildAvatar(child: child, radius: 23)
          else
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(color: colors.tint, borderRadius: BorderRadius.circular(14)),
              child: Icon(Icons.edit_outlined, color: colors.text),
            ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  showChild ? '${child.firstName}, ${item.subjectName}' : item.subjectName,
                  style: TextStyle(fontSize: 14, color: colors.text, fontWeight: FontWeight.w600),
                ),
                Text(item.title, style: const TextStyle(fontSize: 16, height: 1.3, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  item.isToDo
                      ? dueLabel(l10n, dates, item)
                      : item.isChecked
                          ? [l10n.filterChecked, if (item.grade != null) l10n.grade(item.grade!)].join(', ')
                          : l10n.waitingToBeChecked,
                  style: TextStyle(
                    fontSize: 14,
                    color: isLate ? AppColors.danger : (item.isChecked ? AppColors.success : AppColors.textSecondary),
                    fontWeight: isLate ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        ],
      ),
    );
  }
}
