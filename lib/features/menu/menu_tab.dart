import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../home/application/home_providers.dart';

class _MenuItem {
  final IconData icon;
  final Color bg;
  final Color fg;
  final String label;
  final String Function(String studentUserId, String studentId) route;
  const _MenuItem(this.icon, this.bg, this.fg, this.label, this.route);
}

final _items = <_MenuItem>[
  _MenuItem(Icons.schedule_outlined, AppColors.tileGray, AppColors.textSecondary, 'Timetable', (u, s) => '/timetable/$u'),
  _MenuItem(Icons.fact_check_outlined, AppColors.tileGreen, AppColors.success, 'Attendance', (u, s) => '/attendance/$u'),
  _MenuItem(Icons.emoji_events_outlined, AppColors.tilePurple, Color(0xFF7C3AED), 'Results', (u, s) => '/results/$s'),
  _MenuItem(Icons.menu_book_outlined, AppColors.tileBlue, AppColors.info, 'Homework', (u, s) => '/homework/$u'),
  _MenuItem(Icons.event_busy_outlined, AppColors.tileGreen, AppColors.success, 'Leave', (u, s) => '/leave/$u'),
];

class MenuTab extends ConsumerWidget {
  const MenuTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomScrollView(
      slivers: [
        const SliverAppBar(title: Text('Menu'), floating: true, backgroundColor: Colors.white, foregroundColor: AppColors.textPrimary, elevation: 0),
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
      appBar: AppBar(title: const Text('Menu')),
      body: const Padding(padding: EdgeInsets.all(20), child: _MenuGrid()),
    );
  }
}

class _MenuGrid extends ConsumerWidget {
  const _MenuGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final student = ref.watch(selectedChildProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.count(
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
                      : () => context.push(item.route(student.studentUserId, student.studentId)),
                )),
            _Tile(
              item: const _MenuItem(Icons.directions_bus_outlined, AppColors.tileAmber, AppColors.accentDark, 'Bus', _noop),
              onTap: () => context.push('/coming-soon/${Uri.encodeComponent('School bus')}'),
            ),
            _Tile(
              item: const _MenuItem(Icons.menu_book, AppColors.tilePurple, Color(0xFF7C3AED), 'Library', _noop),
              onTap: () => context.push('/coming-soon/${Uri.encodeComponent('Library')}'),
            ),
            _Tile(
              item: const _MenuItem(Icons.campaign_outlined, AppColors.tileRed, AppColors.danger, 'Notices', _noop),
              onTap: () => context.push('/coming-soon/${Uri.encodeComponent('Notices')}'),
            ),
            _Tile(
              item: const _MenuItem(Icons.chat_bubble_outline, AppColors.tileBlue, AppColors.info, 'Messages', _noop),
              onTap: () => context.push('/coming-soon/${Uri.encodeComponent('Messages')}'),
            ),
            _Tile(
              item: const _MenuItem(Icons.description_outlined, AppColors.tileGray, AppColors.textSecondary, 'Documents', _noop),
              onTap: () => context.push('/coming-soon/${Uri.encodeComponent('Documents')}'),
            ),
            _Tile(
              item: const _MenuItem(Icons.calendar_month_outlined, AppColors.tileGreen, AppColors.success, 'Calendar', _noop),
              onTap: () => context.push('/coming-soon/${Uri.encodeComponent('Calendar')}'),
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
            Text(item.label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
