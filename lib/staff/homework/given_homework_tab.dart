import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/l10n.dart';
import '../data/class_list.dart';
import '../data/class_room.dart';
import '../data/given_homework.dart';
import '../staff_widgets.dart';

/// The homework given in the teacher's classes, newest first.
class GivenHomeworkTab extends ConsumerStatefulWidget {
  const GivenHomeworkTab({super.key});

  @override
  ConsumerState<GivenHomeworkTab> createState() => _GivenHomeworkTabState();
}

class _GivenHomeworkTabState extends ConsumerState<GivenHomeworkTab> {
  int _pages = 1;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pages = [for (var p = 1; p <= _pages; p++) ref.watch(givenHomeworkProvider(p))];
    final items = [
      for (final p in pages)
        ...p.maybeWhen(skipLoadingOnReload: true, data: (d) => d.data.items, orElse: () => const <GivenHomework>[]),
    ];
    final canGive = ref.watch(roomsProvider).any((r) => r.subjects.isNotEmpty);
    return PageFrame(
      title: l10n.homework,
      onRefresh: () async {
        setState(() => _pages = 1);
        ref.invalidate(givenHomeworkProvider);
      },
      children: [
        const OfflineNote(),
        const WaitingCard(),
        if (canGive) ...[
          ElevatedButton.icon(
            onPressed: () => context.push('/give-homework'),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.giveHomework),
          ),
          const SizedBox(height: 16),
        ],
        for (final h in items) Padding(padding: const EdgeInsets.only(bottom: 12), child: _HomeworkCard(item: h)),
        ...pages.last.when(
          skipLoadingOnReload: true,
          data: (d) => [
            if (items.isEmpty) EmptyNote(l10n.noHomeworkGiven),
            if (d.data.hasMore) TextButton(onPressed: () => setState(() => _pages++), child: Text(l10n.loadOlder)),
          ],
          loading: () => const [LoadingBlock()],
          error: (e, _) => [
            ErrorRetry(title: l10n.loadHomeworkFailed, error: e, onRetry: () => ref.invalidate(givenHomeworkProvider(_pages))),
          ],
        ),
      ],
    );
  }
}

class _HomeworkCard extends ConsumerWidget {
  final GivenHomework item;
  const _HomeworkCard({required this.item});

  String _due(AppLocalizations l10n, AppDates dates) => switch (item.dueDate.difference(today()).inDays) {
        0 => l10n.dueToday,
        1 => l10n.dueTomorrow,
        _ => l10n.dueOn(dates.short(item.dueDate)),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final colors = roomColors(ref, item.room);
    return SoftCard(
      onTap: () => _open(context, l10n, dates),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 4,
            children: [
              Tag(item.roomName, background: colors.tint, foreground: colors.text),
              Text(_due(l10n, dates), style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 8),
          Text(item.title, style: const TextStyle(fontSize: 17, height: 1.3, fontWeight: FontWeight.w600)),
          Text(
            [item.subjectName, l10n.handedInCount(dates.digits(item.handedIn))].where((t) => t.isNotEmpty).join(', '),
            style: TextStyle(fontSize: 14, height: 1.4, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context, AppLocalizations l10n, AppDates dates) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(item.title, style: const TextStyle(fontSize: 20, height: 1.25, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(
                    [item.roomName, item.subjectName, l10n.dueOn(dates.full(item.dueDate))].where((t) => t.isNotEmpty).join(', '),
                    style: TextStyle(height: 1.4, color: AppColors.textSecondary),
                  ),
                  if (item.description.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    SelectableText(item.description, style: const TextStyle(height: 1.5)),
                  ],
                  const SizedBox(height: 16),
                  Text(l10n.checkOnWebsite, style: TextStyle(fontSize: 14, height: 1.4, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ),
        ),
      );
}
