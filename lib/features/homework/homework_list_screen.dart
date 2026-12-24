import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates/app_dates.dart';
import '../../core/network/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';
import '../../core/widgets/error_retry.dart';
import '../home/application/home_providers.dart';
import 'homework_models.dart';

final _homeworkListProvider = FutureProvider.autoDispose.family<List<HomeworkItem>, String>((ref, studentUserId) async {
  final api = ref.watch(apiClientProvider);
  final result = await api.get(
    ref.watch(isStudentProvider) ? '/api/homework/me' : '/api/homework/student/$studentUserId',
    fromData: (d) => (d as List).map((e) => HomeworkItem.fromJson(e as Map)).toList(),
  );
  return result.dataOrThrow;
});

enum _Filter { due, submitted, checked, all }

class HomeworkListScreen extends ConsumerStatefulWidget {
  final String studentUserId;
  const HomeworkListScreen({super.key, required this.studentUserId});

  @override
  ConsumerState<HomeworkListScreen> createState() => _HomeworkListScreenState();
}

class _HomeworkListScreenState extends ConsumerState<HomeworkListScreen> {
  _Filter _filter = _Filter.due;

  @override
  Widget build(BuildContext context) {
    final filterBar = Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: SegmentedButton<_Filter>(
        segments: [
          ButtonSegment(value: _Filter.due, label: Text(context.l10n.filterDue)),
          ButtonSegment(value: _Filter.submitted, label: Text(context.l10n.filterSubmitted)),
          ButtonSegment(value: _Filter.checked, label: Text(context.l10n.filterChecked)),
          ButtonSegment(value: _Filter.all, label: Text(context.l10n.filterAll)),
        ],
        selected: {_filter},
        onSelectionChanged: (s) => setState(() => _filter = s.first),
      ),
    );

    if (widget.studentUserId == allChildrenRouteSegment) {
      final childrenAsync = ref.watch(myChildrenProvider);
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.homework)),
        body: Column(
          children: [
            filterBar,
            Expanded(
              child: childrenAsync.when(
                data: (children) {
                  if (children.isEmpty) {
                    return Center(child: Text(context.l10n.noChildrenLinked, style: const TextStyle(color: AppColors.textSecondary)));
                  }
                  return RefreshIndicator(
                    onRefresh: () async {
                      for (final c in children) {
                        ref.invalidate(_homeworkListProvider(c.studentUserId));
                      }
                    },
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        for (final c in children) ...[
                          Text(c.studentName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          const SizedBox(height: 8),
                          _ChildHomeworkBody(studentUserId: c.studentUserId, filter: _filter),
                          const SizedBox(height: 20),
                        ],
                      ],
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, st) => ErrorRetry(title: context.l10n.loadChildrenFailed, error: e, onRetry: () => ref.invalidate(myChildrenProvider)),
              ),
            ),
          ],
        ),
      );
    }

    final async = ref.watch(_homeworkListProvider(widget.studentUserId));

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.homework)),
      body: Column(
        children: [
          filterBar,
          Expanded(
            child: async.when(
              data: (items) {
                final filtered = _applyFilter(items, _filter);
                if (filtered.isEmpty) {
                  return Center(child: Text(context.l10n.nothingHere, style: const TextStyle(color: AppColors.textSecondary)));
                }
                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(_homeworkListProvider(widget.studentUserId)),
                  child: _HomeworkList(items: filtered, studentUserId: widget.studentUserId, padding: const EdgeInsets.all(16)),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => ErrorRetry(
                title: context.l10n.loadHomeworkFailed,
                error: e,
                onRetry: () => ref.invalidate(_homeworkListProvider(widget.studentUserId)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

List<HomeworkItem> _applyFilter(List<HomeworkItem> items, _Filter filter) => switch (filter) {
      _Filter.due => items.where((i) => i.isDue).toList(),
      _Filter.submitted => items.where((i) => !i.isDue && !i.isChecked).toList(),
      _Filter.checked => items.where((i) => i.isChecked).toList(),
      _Filter.all => items,
    };

/// One child's homework for the shared filter selected in "All children" mode.
class _ChildHomeworkBody extends ConsumerWidget {
  final String studentUserId;
  final _Filter filter;
  const _ChildHomeworkBody({required this.studentUserId, required this.filter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_homeworkListProvider(studentUserId));
    return async.when(
      data: (items) {
        final filtered = _applyFilter(items, filter);
        if (filtered.isEmpty) {
          return Text(context.l10n.nothingHere, style: const TextStyle(color: AppColors.textSecondary));
        }
        return _HomeworkList(items: filtered, studentUserId: studentUserId, shrinkWrap: true);
      },
      loading: () => const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Center(child: CircularProgressIndicator())),
      error: (e, st) => ErrorRetry(
        title: context.l10n.loadHomeworkFailed,
        error: e,
        onRetry: () => ref.invalidate(_homeworkListProvider(studentUserId)),
      ),
    );
  }
}

class _HomeworkList extends ConsumerWidget {
  final List<HomeworkItem> items;
  final String studentUserId;
  final bool shrinkWrap;
  final EdgeInsets padding;
  const _HomeworkList({required this.items, required this.studentUserId, this.shrinkWrap = false, this.padding = EdgeInsets.zero});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dates = ref.watch(appDatesProvider);
    return ListView.separated(
      padding: padding,
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final item = items[i];
        final (label, color) = item.isChecked
            ? (item.grade ?? context.l10n.filterChecked, AppColors.success)
            : item.isDue
                ? (context.l10n.dueOn(dates.short(item.dueDate)), AppColors.warning)
                : (context.l10n.filterSubmitted, AppColors.info);
        return Card(
          child: ListTile(
            leading: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(color: AppColors.tileBlue, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.menu_book, color: AppColors.info, size: 20),
            ),
            title: Text('${item.subjectName} · ${item.homeworkTitle}', style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: item.className != null ? Text('${item.className} ${item.sectionName ?? ''}') : null,
            trailing: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
            onTap: () => context.push(
              '/homework/$studentUserId/${item.homeworkId}',
              extra: item,
            ),
          ),
        );
      },
    );
  }
}
