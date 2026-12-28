import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/loading_button.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/l10n.dart';
import '../data/class_list.dart';
import '../data/online.dart';
import '../staff_widgets.dart';

/// What is on the phone, ready for a day without internet.
class OfflineUseScreen extends ConsumerStatefulWidget {
  const OfflineUseScreen({super.key});

  @override
  ConsumerState<OfflineUseScreen> createState() => _OfflineUseScreenState();
}

class _OfflineUseScreenState extends ConsumerState<OfflineUseScreen> {
  bool _updating = false;

  Future<void> _update() async {
    setState(() => _updating = true);
    final ok = await updatePhoneCopies(ref);
    if (!mounted) return;
    setState(() => _updating = false);
    say(context, ok ? context.l10n.upToDate : context.l10n.updateFailed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final online = ref.watch(onlineProvider);
    final copies = ref.watch(phoneCopiesProvider);
    return PageFrame(
      title: l10n.offlineUse,
      bottom: LoadingButton(
        label: online ? l10n.updateNow : l10n.updateNeedsInternet,
        loading: _updating,
        onPressed: online ? _update : null,
      ),
      children: [
        Text(l10n.offlineUseHelp, style: TextStyle(height: 1.4, color: AppColors.textSecondary)),
        SectionTitle(l10n.savedOnPhoneTitle),
        copies.when(
          skipLoadingOnReload: true,
          data: (list) => list.isEmpty
              ? EmptyNote(l10n.noClassesGiven)
              : CardList(
                  rows: [
                    for (final (:room, :students) in list)
                      CardRow(
                        leading: RoomBadge(room: room),
                        title: room.name,
                        subtitle: students == null ? l10n.notOnPhone : l10n.studentCount(dates.digits(students)),
                        trailing: students == null
                            ? Icon(Icons.remove_circle_outline_rounded, color: AppColors.textMuted)
                            : Icon(Icons.check_rounded, color: AppColors.success),
                      ),
                  ],
                ),
          loading: () => const LoadingBlock(),
          error: (_, _) => EmptyNote(l10n.updateFailed),
        ),
        const SizedBox(height: 14),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.keepDetailsSafe, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(l10n.keepDetailsSafeBody, style: TextStyle(height: 1.4, color: AppColors.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }
}
