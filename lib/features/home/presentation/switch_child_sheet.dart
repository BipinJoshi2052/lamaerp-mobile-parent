import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/dates/app_dates.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../application/home_providers.dart';
import 'person_avatar.dart';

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
    final selected = ref.watch(currentChildProvider);
    final showAll = ref.watch(showAllChildrenProvider);
    final l10n = context.l10n;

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
            Text(l10n.switchChild, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            childrenAsync.when(
              data: (children) => Column(
                children: [
                  if (children.length > 1)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        backgroundColor: AppColors.navyBase,
                        child: Icon(Icons.groups, color: Colors.white),
                      ),
                      title: Text(l10n.allChildren, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(l10n.childrenCount(ref.watch(appDatesProvider).digits(children.length))),
                      trailing: showAll ? const Icon(Icons.check_circle, color: AppColors.navyBase) : null,
                      onTap: () {
                        ref.read(showAllChildrenProvider.notifier).state = true;
                        Navigator.of(context).pop();
                      },
                    ),
                  ...children.map((c) {
                  final isSelected = !showAll && c.studentUserId == selected?.studentUserId;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: PersonAvatar(name: c.studentName, photoUrl: c.photoUrl),
                    title: Text(c.studentName, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(c.classSection.isEmpty ? (c.relation ?? '') : c.classSection),
                    trailing: isSelected ? const Icon(Icons.check_circle, color: AppColors.navyBase) : null,
                    onTap: () {
                      ref.read(selectedChildProvider.notifier).state = c;
                      ref.read(showAllChildrenProvider.notifier).state = false;
                      Navigator.of(context).pop();
                    },
                  );
                }),
                ],
              ),
              loading: () => const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Center(child: CircularProgressIndicator())),
              error: (e, st) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(l10n.loadChildrenFailed, style: const TextStyle(color: AppColors.danger)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
