import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../application/home_providers.dart';

Future<void> showSwitchChildSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (context) => const _SwitchChildSheet(),
  );
}

class _SwitchChildSheet extends ConsumerWidget {
  const _SwitchChildSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childrenAsync = ref.watch(myChildrenProvider);
    final selected = ref.watch(selectedChildProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
            ),
            const Text('Switch child', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            childrenAsync.when(
              data: (children) => Column(
                children: children.map((c) {
                  final isSelected = c.studentUserId == selected?.studentUserId;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: AppColors.tileAmber,
                      child: Text(_initials(c.studentName), style: const TextStyle(color: AppColors.navyBase, fontWeight: FontWeight.w800)),
                    ),
                    title: Text(c.studentName, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(c.classSection.isEmpty ? (c.relation ?? '') : c.classSection),
                    trailing: isSelected ? const Icon(Icons.check_circle, color: AppColors.navyBase) : null,
                    onTap: () {
                      ref.read(selectedChildProvider.notifier).state = c;
                      Navigator.of(context).pop();
                    },
                  );
                }).toList(),
              ),
              loading: () => const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Center(child: CircularProgressIndicator())),
              error: (e, st) => const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('Could not load your children. Pull to refresh on Home.', style: TextStyle(color: AppColors.danger)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
  }
}
