import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/providers.dart';
import '../../core/theme/app_colors.dart';

class TimetableEntry {
  final String day;
  final String? startTime, endTime, subjectName, teacherName, substituteTeacherName;
  final int order;
  final bool isBreak;

  TimetableEntry({
    required this.day, required this.startTime, required this.endTime, required this.subjectName,
    required this.teacherName, required this.substituteTeacherName, required this.order, required this.isBreak,
  });

  factory TimetableEntry.fromJson(Map json) => TimetableEntry(
        day: json['Day'] as String? ?? '',
        startTime: json['StartTime'] as String?,
        endTime: json['EndTime'] as String?,
        subjectName: json['SubjectName'] as String?,
        teacherName: json['TeacherName'] as String?,
        substituteTeacherName: json['SubstituteTeacherName'] as String?,
        order: json['Order'] as int? ?? 0,
        isBreak: json['IsBreak'] as bool? ?? false,
      );
}

class StudentTimetable {
  final String? className, sectionName;
  final List<TimetableEntry> entries;
  StudentTimetable({required this.className, required this.sectionName, required this.entries});
  factory StudentTimetable.fromJson(Map json) => StudentTimetable(
        className: json['ClassName'] as String?,
        sectionName: json['SectionName'] as String?,
        entries: (json['Entries'] as List).map((e) => TimetableEntry.fromJson(e as Map)).toList(),
      );
}

const _dayOrder = ['sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sun', 'mon', 'tue', 'wed', 'thu', 'fri', 'sat'];

final _timetableProvider = FutureProvider.autoDispose.family<StudentTimetable?, String>((ref, studentUserId) async {
  final api = ref.watch(apiClientProvider);
  final result = await api.get(
    '/api/timetable/student/$studentUserId',
    fromData: (d) => StudentTimetable.fromJson(d as Map),
  );
  return result.data;
});

class TimetableScreen extends ConsumerStatefulWidget {
  final String studentUserId;
  const TimetableScreen({super.key, required this.studentUserId});
  @override
  ConsumerState<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends ConsumerState<TimetableScreen> {
  String? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(_timetableProvider(widget.studentUserId));

    return Scaffold(
      appBar: AppBar(title: const Text('Timetable')),
      body: async.when(
        data: (tt) {
          if (tt == null || tt.entries.isEmpty) {
            return const Center(child: Text('No timetable set yet.', style: TextStyle(color: AppColors.textSecondary)));
          }
          final days = tt.entries.map((e) => e.day).toSet().toList()
            ..sort((a, b) {
              final ia = _dayOrder.indexOf(a.toLowerCase());
              final ib = _dayOrder.indexOf(b.toLowerCase());
              if (ia == -1 || ib == -1) return a.compareTo(b);
              return ia.compareTo(ib);
            });
          _selectedDay ??= days.firstWhere((d) => true, orElse: () => days.first);
          final todays = tt.entries.where((e) => e.day == _selectedDay).toList()..sort((a, b) => a.order.compareTo(b.order));

          return Column(
            children: [
              if (tt.className != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Align(alignment: Alignment.centerLeft, child: Text('${tt.className} ${tt.sectionName ?? ''}', style: const TextStyle(color: AppColors.textSecondary))),
                ),
              SizedBox(
                height: 56,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.all(16),
                  itemCount: days.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final d = days[i];
                    final selected = d == _selectedDay;
                    return ChoiceChip(
                      label: Text(d),
                      selected: selected,
                      onSelected: (_) => setState(() => _selectedDay = d),
                      selectedColor: AppColors.navyBase,
                      labelStyle: TextStyle(color: selected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w700),
                    );
                  },
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => ref.invalidate(_timetableProvider(widget.studentUserId)),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    itemCount: todays.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final e = todays[i];
                      if (e.isBreak) {
                        return Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: AppColors.warningBg, borderRadius: BorderRadius.circular(10)),
                          child: Center(child: Text('Break${e.startTime != null ? ' · ${e.startTime} to ${e.endTime}' : ''}',
                              style: const TextStyle(color: AppColors.warning, fontWeight: FontWeight.w700))),
                        );
                      }
                      final hasSub = e.substituteTeacherName != null;
                      return Card(
                        child: ListTile(
                          leading: SizedBox(
                            width: 56,
                            child: Text(e.startTime ?? '', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                          ),
                          title: Text(e.subjectName ?? '—', style: const TextStyle(fontWeight: FontWeight.w800)),
                          subtitle: Text(hasSub ? '${e.substituteTeacherName} (substitute)' : (e.teacherName ?? '')),
                          subtitleTextStyle: TextStyle(color: hasSub ? AppColors.warning : AppColors.textSecondary, fontSize: 12),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => const Center(child: Text('Could not load the timetable.', style: TextStyle(color: AppColors.danger))),
      ),
    );
  }
}
