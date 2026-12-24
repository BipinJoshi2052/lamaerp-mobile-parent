import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';

/// Used for anything the design shows but the backend doesn't support yet (Fees self-service,
/// Messages, Notices, Library, Bus live tracking, Forgot password, ...) — never fabricate data for
/// these, just say plainly that the feature isn't live yet.
class ComingSoonBody extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;

  const ComingSoonBody({super.key, required this.title, this.subtitle, this.icon = Icons.hourglass_top});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(20)),
              child: Icon(icon, size: 34, color: AppColors.textMuted),
            ),
            const SizedBox(height: 20),
            Text(context.l10n.comingSoon(title), textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(
              subtitle ?? context.l10n.comingSoonBody,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

class ComingSoonScreen extends StatelessWidget {
  final String title;
  const ComingSoonScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ComingSoonBody(title: title),
    );
  }
}
