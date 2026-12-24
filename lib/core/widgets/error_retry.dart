import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../network/api_result.dart';
import '../theme/app_colors.dart';

/// Shown when a request failed, so a failure is never mistaken for "there's nothing here".
class ErrorRetry extends StatelessWidget {
  final String title;
  final Object error;
  final VoidCallback onRetry;
  const ErrorRetry({super.key, required this.title, required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final detail = error is ApiException ? (error as ApiException).message : null;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700)),
            if (detail != null) ...[
              const SizedBox(height: 4),
              Text(detail, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            ],
            const SizedBox(height: 8),
            TextButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh, size: 18), label: Text(context.l10n.tryAgain)),
          ],
        ),
      ),
    );
  }
}
