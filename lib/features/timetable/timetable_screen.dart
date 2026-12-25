import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/network/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';
import '../../core/widgets/error_retry.dart';
import '../home/application/home_providers.dart';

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
        day: json['day'] as String? ?? '',
        startTime: json['startTime'] as String?,
        endTime: json['endTime'] as String?,
        subjectName: json['subjectName'] as String?,
        teacherName: json['teacherName'] as String?,
        substituteTeacherName: json['substituteTeacherName'] as String?,
        order: json['order'] as int? ?? 0,
        isBreak: json['isBreak'] as bool? ?? false,
      );
}

class StudentTimetable {
  final String? className, sectionName;
  final List<TimetableEntry> entries;
  StudentTimetable({required this.className, required this.sectionName, required this.entries});
  factory StudentTimetable.fromJson(Map json) => StudentTimetable(
        className: json['className'] as String?,
        sectionName: json['sectionName'] as String?,
        entries: (json['entries'] as List).map((e) => TimetableEntry.fromJson(e as Map)).toList(),
      );
}

const _dayOrder = ['sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sun', 'mon', 'tue', 'wed', 'thu', 'fri', 'sat'];
const _weekdayNames = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];

String get _todayName => _weekdayNames[DateTime.now().weekday % 7];

/// True for the same weekday whether it's written "Sunday", "sunday" or "Sun".
bool _sameDay(String a, String b) {
  String key(String d) => d.length < 3 ? d.toLowerCase() : d.substring(0, 3).toLowerCase();
  return key(a) == key(b);
}

/// The API sends English day names; show them in the app's language.
String _dayLabel(AppLocalizations l10n, String day) {
  final i = _weekdayNames.indexWhere((d) => _sameDay(d, day));
  return switch (i) {
    0 => l10n.sunday,
    1 => l10n.monday,
    2 => l10n.tuesday,
    3 => l10n.wednesday,
    4 => l10n.thursday,
    5 => l10n.friday,
    6 => l10n.saturday,
    _ => day,
  };
}

final _timetableProvider = FutureProvider.autoDispose.family<StudentTimetable, String>((ref, studentUserId) async {
  final api = ref.watch(apiClientProvider);
  final result = await api.get(
    ref.watch(isStudentProvider) ? '/api/timetable/me' : '/api/timetable/student/$studentUserId',
    fromData: (d) => StudentTimetable.fromJson(d as Map),
  );
  return result.dataOrThrow;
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
    if (widget.studentUserId == allChildrenRouteSegment) {
      // Each child may be in a different class with a different schedule — a shared Mon–Sat
      // day selector up top, each child's own entries for that day filtered underneath.
      final childrenAsync = ref.watch(myChildrenProvider);
      _selectedDay ??= _todayName;

      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.timetable)),
        body: Column(
          children: [
            SizedBox(
              height: 56,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: _weekdayNames.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final d = _weekdayNames[i];
                  final selected = d == _selectedDay;
                  return ChoiceChip(
                    label: Text(_dayLabel(context.l10n, d)),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedDay = d),
                    selectedColor: AppColors.navyBase,
                    labelStyle: TextStyle(color: selected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w700),
                  );
                },
              ),
            ),
            Expanded(
              child: childrenAsync.when(
                data: (children) {
                  if (children.isEmpty) {
                    return Center(child: Text(context.l10n.noChildrenLinked, style: const TextStyle(color: AppColors.textSecondary)));
                  }
                  return RefreshIndicator(
                    onRefresh: () async {
                      for (final c in children) {
                        ref.invalidate(_timetableProvider(c.studentUserId));
                      }
                    },
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      children: [
                        for (final c in children) ...[
                          Text(c.studentName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          const SizedBox(height: 8),
                          _ChildTimetableBody(studentUserId: c.studentUserId, selectedDay: _selectedDay!),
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

    final async = ref.watch(_timetableProvider(widget.studentUserId));

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.timetable)),
      body: async.when(
        data: (tt) {
          if (tt.entries.isEmpty) {
            return Center(child: Text(context.l10n.noTimetable, style: const TextStyle(color: AppColors.textSecondary)));
          }
          final days = tt.entries.map((e) => e.day).toSet().toList()
            ..sort((a, b) {
              final ia = _dayOrder.indexOf(a.toLowerCase());
              final ib = _dayOrder.indexOf(b.toLowerCase());
              if (ia == -1 || ib == -1) return a.compareTo(b);
              return ia.compareTo(ib);
            });
          // Today, or the first school day of the week when there are no classes today.
          _selectedDay ??= days.firstWhere((d) => _sameDay(d, _todayName), orElse: () => days.first);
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
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: days.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final d = days[i];
                    final selected = d == _selectedDay;
                    return ChoiceChip(
                      label: Text(_dayLabel(context.l10n, d)),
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
                  child: _TimetableEntryList(entries: todays, padding: const EdgeInsets.fromLTRB(20, 0, 20, 20)),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => ErrorRetry(
          title: context.l10n.loadTimetableFailed,
          error: e,
          onRetry: () => ref.invalidate(_timetableProvider(widget.studentUserId)),
        ),
      ),
    );
  }
}

/// One child's timetable entries for the shared day selected in "All children" mode.
class _ChildTimetableBody extends ConsumerWidget {
  final String studentUserId;
  final String selectedDay;
  const _ChildTimetableBody({required this.studentUserId, required this.selectedDay});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_timetableProvider(studentUserId));
    return async.when(
      data: (tt) {
        if (tt.entries.isEmpty) {
          return Text(context.l10n.noTimetable, style: const TextStyle(color: AppColors.textSecondary));
        }
        final todays = tt.entries.where((e) => _sameDay(e.day, selectedDay)).toList()
          ..sort((a, b) => a.order.compareTo(b.order));
        if (todays.isEmpty) {
          return Text(context.l10n.noClassesOn(_dayLabel(context.l10n, selectedDay)), style: const TextStyle(color: AppColors.textSecondary));
        }
        return Column(
          children: [
            if (tt.className != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text('${tt.className} ${tt.sectionName ?? ''}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                ),
              ),
            _TimetableEntryList(entries: todays, shrinkWrap: true),
          ],
        );
      },
      loading: () => const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Center(child: CircularProgressIndicator())),
      error: (e, st) => ErrorRetry(
        title: context.l10n.loadTimetableFailed,
        error: e,
        onRetry: () => ref.invalidate(_timetableProvider(studentUserId)),
      ),
    );
  }
}

class _TimetableEntryList extends ConsumerWidget {
  final List<TimetableEntry> entries;
  final bool shrinkWrap;
  final EdgeInsets padding;
  const _TimetableEntryList({required this.entries, this.shrinkWrap = false, this.padding = EdgeInsets.zero});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    return ListView.separated(
      padding: padding,
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      itemCount: entries.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final e = entries[i];
        if (e.isBreak) {
          return Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.warningBg, borderRadius: BorderRadius.circular(10)),
            child: Center(child: Text(
                e.startTime != null ? l10n.breakTime(dates.digits(e.startTime!), dates.digits(e.endTime ?? '')) : l10n.breakLabel,
                style: const TextStyle(color: AppColors.warning, fontWeight: FontWeight.w700))),
          );
        }
        final hasSub = e.substituteTeacherName != null;
        return Card(
          child: ListTile(
            leading: SizedBox(
              width: 56,
              child: Text(dates.digits(e.startTime ?? ''), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
            ),
            title: Text(e.subjectName ?? '—', style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text(hasSub ? l10n.substitute(e.substituteTeacherName!) : (e.teacherName ?? '')),
            subtitleTextStyle: TextStyle(color: hasSub ? AppColors.warning : AppColors.textSecondary, fontSize: 12),
          ),
        );
      },
    );
  }
}
