import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/network/providers.dart';
import '../../core/theme/app_colors.dart';
import 'homework_models.dart';

final _homeworkListProvider = FutureProvider.autoDispose.family<List<HomeworkItem>, String>((ref, studentUserId) async {
  final api = ref.watch(apiClientProvider);
  final result = await api.get(
    '/api/homework/student/$studentUserId',
    fromData: (d) => (d as List).map((e) => HomeworkItem.fromJson(e as Map)).toList(),
  );
  return result.data ?? [];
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
    final async = ref.watch(_homeworkListProvider(widget.studentUserId));

    return Scaffold(
      appBar: AppBar(title: const Text('Homework')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SegmentedButton<_Filter>(
              segments: const [
                ButtonSegment(value: _Filter.due, label: Text('Due')),
                ButtonSegment(value: _Filter.submitted, label: Text('Submitted')),
                ButtonSegment(value: _Filter.checked, label: Text('Checked')),
                ButtonSegment(value: _Filter.all, label: Text('All')),
              ],
              selected: {_filter},
              onSelectionChanged: (s) => setState(() => _filter = s.first),
            ),
          ),
          Expanded(
            child: async.when(
              data: (items) {
                final filtered = switch (_filter) {
                  _Filter.due => items.where((i) => i.isDue).toList(),
                  _Filter.submitted => items.where((i) => !i.isDue && !i.isChecked).toList(),
                  _Filter.checked => items.where((i) => i.isChecked).toList(),
                  _Filter.all => items,
                };
                if (filtered.isEmpty) {
                  return const Center(child: Text('Nothing here.', style: TextStyle(color: AppColors.textSecondary)));
                }
                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(_homeworkListProvider(widget.studentUserId)),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final item = filtered[i];
                      final (label, color) = item.isChecked
                          ? (item.grade ?? 'Checked', AppColors.success)
                          : item.isDue
                              ? ('Due ${DateFormat.MMMd().format(item.dueDate)}', AppColors.warning)
                              : ('Submitted', AppColors.info);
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
                            '/homework/${widget.studentUserId}/${item.homeworkId}',
                            extra: item,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => const Center(child: Text('Could not load homework.', style: TextStyle(color: AppColors.danger))),
            ),
          ),
        ],
      ),
    );
  }
}
