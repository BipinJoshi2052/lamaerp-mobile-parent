import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/files/attachments.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/l10n.dart';
import '../home/application/home_providers.dart';
import 'hand_in_form.dart';
import 'homework_data.dart';
import 'homework_list_screen.dart';
import 'homework_models.dart';

class HomeworkDetailScreen extends ConsumerWidget {
  final String studentUserId, homeworkId;
  const HomeworkDetailScreen({super.key, required this.studentUserId, required this.homeworkId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(homeworkListProvider(studentUserId));
    final item = async.maybeWhen(
      data: (items) => items.where((i) => i.homeworkId == homeworkId).firstOrNull,
      orElse: () => null,
    );
    return PageFrame(
      title: item?.subjectName ?? l10n.homework,
      onRefresh: () async => ref.invalidate(homeworkListProvider(studentUserId)),
      children: async.when(
        data: (_) => item != null
            ? _content(context, ref, item)
            // Opened from a notification, the list may still be the one from before this homework.
            : [if (async.isLoading) const LoadingBlock() else EmptyNote(l10n.homeworkGone)],
        loading: () => const [LoadingBlock()],
        error: (e, st) => [
          ErrorRetry(
            title: l10n.loadHomeworkFailed,
            error: e,
            onRetry: () => ref.invalidate(homeworkListProvider(studentUserId)),
          ),
        ],
      ),
    );
  }

  List<Widget> _content(BuildContext context, WidgetRef ref, HomeworkItem item) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final isStudent = ref.watch(isStudentProvider);
    final isLate = item.isToDo && item.daysLeft(DateTime.now()) < 0;
    final handedInAt = item.handedInAt;
    return [
      SoftCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(item.title, style: const TextStyle(fontSize: 20, height: 1.3, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(
              item.isToDo ? dueLabel(l10n, dates, item) : l10n.dueOn(dates.full(item.dueDate)),
              style: TextStyle(color: isLate ? AppColors.danger : AppColors.textSecondary, fontWeight: isLate ? FontWeight.w600 : null),
            ),
            const SizedBox(height: 18),
            _Steps(done: item.isToDo ? 0 : (item.isChecked ? 2 : 1)),
            if (handedInAt != null) ...[
              const SizedBox(height: 10),
              Text(
                l10n.handedInOn(dates.short(handedInAt)),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
            ],
          ],
        ),
      ),
      if (item.description != null || item.teacherFiles.isNotEmpty) ...[
        SectionTitle(l10n.fromTheTeacher),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (item.description != null) SelectableText(item.description!, style: const TextStyle(fontSize: 16, height: 1.5)),
              for (final id in item.teacherFiles) AttachmentTile(id: id),
            ],
          ),
        ),
      ],
      if (item.isChecked) ...[
        SectionTitle(l10n.teacherFeedback),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.grade != null)
                Text(l10n.grade(item.grade!), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.success)),
              for (final (i, remark) in item.remarks.indexed) ...[
                if (i > 0 || item.grade != null) const SizedBox(height: 10),
                Text(remark.text, style: const TextStyle(height: 1.45)),
                if (remark.teacherName != null || remark.date != null)
                  Text(
                    [?remark.teacherName, if (remark.date case final date?) dates.short(date)].join(', '),
                    style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                  ),
              ],
            ],
          ),
        ),
      ],
      if (item.handedInFiles.isNotEmpty || item.studentComments != null) ...[
        SectionTitle(l10n.handedInWork),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (item.studentComments != null) Text(item.studentComments!, style: const TextStyle(height: 1.45)),
              for (final id in item.handedInFiles) AttachmentTile(id: id),
            ],
          ),
        ),
      ],
      if (item.isToDo) ...[
        SectionTitle(l10n.handIn),
        // The server only takes work from the student's own account.
        if (isStudent)
          HandInForm(homeworkId: item.homeworkId, studentUserId: studentUserId)
        else
          SoftCard(child: Text(l10n.handInFromStudentAccount, style: TextStyle(color: AppColors.textSecondary, height: 1.4))),
      ],
    ];
  }
}

/// To do, handed in, checked.
class _Steps extends StatelessWidget {
  final int done;
  const _Steps({required this.done});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = [l10n.toDo, l10n.handedIn, l10n.filterChecked];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: Container(height: 4, color: i == 0 ? Colors.transparent : _color(i <= done))),
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: i == done ? AppColors.accent : _color(i < done)),
                      child: Icon(
                        i < done || (i == done && done > 0) ? Icons.check_rounded : Icons.circle,
                        size: i < done || (i == done && done > 0) ? 16 : 8,
                        color: i == done ? AppColors.onAccent : AppColors.onPrimary,
                      ),
                    ),
                    Expanded(child: Container(height: 4, color: i == labels.length - 1 ? Colors.transparent : _color(i < done))),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  labels[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, fontWeight: i == done ? FontWeight.w600 : FontWeight.w500),
                ),
              ],
            ),
          ),
      ],
    );
  }

  static Color _color(bool done) => done ? AppColors.primary : AppColors.border;
}
