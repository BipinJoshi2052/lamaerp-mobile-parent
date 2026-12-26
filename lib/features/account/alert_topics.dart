import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';

/// The kinds of alert a family gets.
///
/// The backend can't switch single kinds off yet, so tapping a switch says so and leaves it on:
/// showing one as off while its alerts keep coming would be untrue. See the to-do list in
/// FinalLamaErp's documentation/do-later/parent-student-app.md.
class AlertTopics extends StatefulWidget {
  const AlertTopics({super.key});

  @override
  State<AlertTopics> createState() => _AlertTopicsState();
}

class _AlertTopicsState extends State<AlertTopics> {
  bool _explained = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final topics = [
      (l10n.homework, l10n.alertHomeworkBody),
      (l10n.results, l10n.alertResultsBody),
      (l10n.fees, l10n.alertFeesBody),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, topic) in topics.indexed) ...[
          if (i > 0) const Divider(indent: 16, endIndent: 16),
          SwitchListTile(
            value: true,
            onChanged: (_) => setState(() => _explained = true),
            activeTrackColor: AppColors.primary,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            title: Text(topic.$1, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            subtitle: Text(topic.$2, style: const TextStyle(color: AppColors.textSecondary)),
          ),
        ],
        if (_explained)
          Semantics(
            liveRegion: true,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: AppColors.warningBg,
              child: Text(
                l10n.alertsComingSoon,
                style: const TextStyle(color: AppColors.warning, height: 1.35, fontWeight: FontWeight.w600),
              ),
            ),
          ),
      ],
    );
  }
}
