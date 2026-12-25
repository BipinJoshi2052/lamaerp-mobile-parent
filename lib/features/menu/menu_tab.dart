import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';
import '../home/application/home_providers.dart';

class _MenuItem {
  final IconData icon;
  final Color bg;
  final Color fg;
  final String Function(AppLocalizations) label;
  final String Function(String studentUserId, String studentId) route;
  const _MenuItem(this.icon, this.bg, this.fg, this.label, this.route);
}

final _items = <_MenuItem>[
  _MenuItem(Icons.schedule_outlined, AppColors.tileGray, AppColors.textSecondary, (l) => l.timetable, (u, s) => '/timetable/$u'),
  _MenuItem(Icons.fact_check_outlined, AppColors.tileGreen, AppColors.success, (l) => l.attendance, (u, s) => '/attendance/$u'),
  _MenuItem(Icons.edit_note_outlined, AppColors.tileAmber, AppColors.accentDark, (l) => l.exams, (u, s) => '/exams/$u'),
  _MenuItem(Icons.emoji_events_outlined, AppColors.tilePurple, const Color(0xFF7C3AED), (l) => l.results, (u, s) => '/results/$s'),
  _MenuItem(Icons.menu_book_outlined, AppColors.tileBlue, AppColors.info, (l) => l.homework, (u, s) => '/homework/$u'),
  _MenuItem(Icons.event_busy_outlined, AppColors.tileGreen, AppColors.success, (l) => l.leave, (u, s) => '/leave/$u'),
];

class MenuTab extends ConsumerWidget {
  const MenuTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(title: Text(context.l10n.menu), floating: true, backgroundColor: Colors.white, foregroundColor: AppColors.textPrimary, elevation: 0),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverToBoxAdapter(child: _MenuGrid()),
        ),
      ],
    );
  }
}

/// The route version (pushed from elsewhere, e.g. Home's "More" tile) — same grid, with its own
/// AppBar since it isn't living inside HomeShell's bottom-nav Scaffold here.
class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.menu)),
      body: const Padding(padding: EdgeInsets.all(20), child: _MenuGrid()),
    );
  }
}

class _MenuGrid extends ConsumerWidget {
  const _MenuGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final student = ref.watch(currentChildProvider);
    final childCount = ref.watch(myChildrenProvider).maybeWhen(data: (c) => c.length, orElse: () => 0);
    final showAll = ref.watch(showAllChildrenProvider) && childCount > 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.count(
          // A grid without its own padding adds the status bar's height above itself.
          padding: EdgeInsets.zero,
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 18,
          crossAxisSpacing: 12,
          childAspectRatio: 0.85,
          children: [
            ..._items.map((item) => _Tile(
                  item: item,
                  onTap: student == null
                      ? null
                      : () => context.push(showAll
                          ? item.route(allChildrenRouteSegment, allChildrenRouteSegment)
                          : item.route(student.studentUserId, student.studentId)),
                )),
            _Tile(
              item: _MenuItem(Icons.directions_bus_outlined, AppColors.tileAmber, AppColors.accentDark, (l) => l.bus, _noop),
              onTap: () => context.push('/coming-soon/${Uri.encodeComponent(context.l10n.schoolBus)}'),
            ),
            _Tile(
              item: _MenuItem(Icons.menu_book, AppColors.tilePurple, const Color(0xFF7C3AED), (l) => l.libraryLabel, _noop),
              onTap: () => context.push('/coming-soon/${Uri.encodeComponent(context.l10n.libraryLabel)}'),
            ),
            _Tile(
              item: _MenuItem(Icons.campaign_outlined, AppColors.tileRed, AppColors.danger, (l) => l.notices, _noop),
              onTap: () => context.push('/notices'),
            ),
            _Tile(
              item: _MenuItem(Icons.chat_bubble_outline, AppColors.tileBlue, AppColors.info, (l) => l.messages, _noop),
              onTap: () => context.push('/coming-soon/${Uri.encodeComponent(context.l10n.messages)}'),
            ),
            _Tile(
              item: _MenuItem(Icons.description_outlined, AppColors.tileGray, AppColors.textSecondary, (l) => l.documents, _noop),
              onTap: () => context.push('/coming-soon/${Uri.encodeComponent(context.l10n.documents)}'),
            ),
            _Tile(
              item: _MenuItem(Icons.calendar_month_outlined, AppColors.tileGreen, AppColors.success, (l) => l.calendar, _noop),
              onTap: () => context.push('/calendar'),
            ),
          ],
        ),
      ],
    );
  }

  static String _noop(String u, String s) => '';
}

class _Tile extends StatelessWidget {
  final _MenuItem item;
  final VoidCallback? onTap;
  const _Tile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(color: item.bg, borderRadius: BorderRadius.circular(14)),
              child: Icon(item.icon, color: item.fg, size: 24),
            ),
            const SizedBox(height: 10),
            Text(item.label(context.l10n), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
