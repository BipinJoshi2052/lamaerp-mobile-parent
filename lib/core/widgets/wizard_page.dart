import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../theme/app_colors.dart';

/// The layout of the first screens: content that scrolls when the phone is small, with the buttons
/// always in reach at the bottom.
class WizardPage extends StatelessWidget {
  /// 1-based. Null hides the back button and progress line, as on the first screen.
  final int? step;
  final int totalSteps;

  /// Also what the phone's own back button does. Null leaves that to the system.
  final VoidCallback? onBack;
  final List<Widget> children;
  final List<Widget> actions;

  /// Stretches the content to the height of the phone, so an [Expanded] child takes up what the
  /// rest leaves over. It still scrolls when even that isn't enough.
  final bool fillHeight;

  const WizardPage({super.key, this.step, this.totalSteps = 0, this.onBack, required this.children, required this.actions, this.fillHeight = false});

  @override
  Widget build(BuildContext context) {
    final step = this.step;
    final content = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
    return PopScope(
      canPop: onBack == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack?.call();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppColors.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: Scaffold(
          body: DecoratedBox(
            decoration: BoxDecoration(gradient: AppColors.pageGradient),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (step != null) ...[
                      _Progress(step: step, total: totalSteps, onBack: onBack),
                      const SizedBox(height: 18),
                    ],
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, space) => SingleChildScrollView(
                          // Room for the cards' shadows, which would otherwise be cut off.
                          clipBehavior: Clip.none,
                          child: fillHeight
                              ? ConstrainedBox(
                                  constraints: BoxConstraints(minHeight: space.maxHeight),
                                  child: IntrinsicHeight(child: content),
                                )
                              : content,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...actions,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The big title and the line under it.
class WizardTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  const WizardTitle({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: const TextStyle(fontSize: 28, height: 1.25, fontWeight: FontWeight.w600, letterSpacing: -0.4)),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(subtitle, style: TextStyle(fontSize: 16, height: 1.4, color: AppColors.textSecondary)),
        ],
        const SizedBox(height: 22),
      ],
    );
  }
}

class _Progress extends StatelessWidget {
  final int step, total;
  final VoidCallback? onBack;
  const _Progress({required this.step, required this.total, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (onBack != null) ...[
          Material(
            color: AppColors.surface,
            shape: const CircleBorder(),
            child: IconButton(
              onPressed: onBack,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              constraints: const BoxConstraints.tightFor(width: 46, height: 46),
              icon: const Icon(Icons.chevron_left_rounded, size: 28),
            ),
          ),
          const SizedBox(width: 14),
        ],
        Expanded(
          child: Semantics(
            label: context.l10n.stepOf('$step', '$total'),
            child: SizedBox(
              height: 46,
              child: Row(
                children: [
                  for (var i = 1; i <= total; i++) ...[
                    if (i > 1)
                      Expanded(child: Container(height: 5, color: i <= step ? AppColors.primary : AppColors.segmentOn)),
                    _dot(i),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _dot(int i) {
    final done = i < step, current = i == step;
    final size = current ? 26.0 : 18.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? AppColors.primary : (current ? AppColors.accent : AppColors.segmentOn),
      ),
      child: done ? Icon(Icons.check_rounded, size: 13, color: AppColors.onPrimary) : null,
    );
  }
}
