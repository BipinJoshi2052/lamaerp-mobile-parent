import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';
import 'homework_models.dart';

class HomeworkDetailScreen extends ConsumerWidget {
  final String studentUserId;
  final String homeworkId;
  final HomeworkItem? preloaded;

  const HomeworkDetailScreen({super.key, required this.studentUserId, required this.homeworkId, this.preloaded});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dates = ref.watch(appDatesProvider);
    final l10n = context.l10n;
    final item = preloaded;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.homework)),
      body: item == null
          ? Center(child: Text(l10n.openFromHomeworkList, style: const TextStyle(color: AppColors.textSecondary)))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: item.isDue ? AppColors.warningBg : (item.isChecked ? AppColors.successBg : AppColors.infoBg),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.isDue ? l10n.dueOn(dates.short(item.dueDate)) : (item.isChecked ? l10n.filterChecked : l10n.filterSubmitted),
                        style: TextStyle(
                          color: item.isDue ? AppColors.warning : (item.isChecked ? AppColors.success : AppColors.info),
                          fontWeight: FontWeight.w700, fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text('${item.subjectName} · ${item.homeworkTitle}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(l10n.dueOn(dates.full(item.dueDate)), style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                if (item.description != null && item.description!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(item.description!, style: const TextStyle(height: 1.5)))),
                ],
                if (item.isChecked) ...[
                  const SizedBox(height: 20),
                  Text(l10n.teacherFeedback, style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (item.grade != null) Text(l10n.grade(item.grade!), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.success)),
                          if (item.remarks != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(item.remarks!)),
                        ],
                      ),
                    ),
                  ),
                ],
                if (item.studentComments != null && item.studentComments!.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(l10n.noteToTeacher, style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(item.studentComments!))),
                ],
              ],
            ),
    );
  }
}
