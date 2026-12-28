import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

/// The layout of every page after sign-in: a soft brand-coloured top, a header, and a list that
/// can be pulled down to refresh. The back button appears only when there is a page to go back to,
/// so the same page works as a tab and on its own.
class PageFrame extends StatelessWidget {
  final String title;

  /// A smaller line under the title.
  final String? subtitle;

  /// Sits at the end of the header, e.g. the child switcher.
  final Widget? trailing;

  /// Stays in place under the header while the list scrolls.
  final Widget? top;

  /// The page's main button, always in reach under the list.
  final Widget? bottom;
  final Future<void> Function()? onRefresh;
  final List<Widget> children;

  const PageFrame({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.top,
    this.bottom,
    this.onRefresh,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final canGoBack = ModalRoute.of(context)?.canPop ?? false;
    final trailing = this.trailing, top = this.top, bottom = this.bottom, onRefresh = this.onRefresh;
    final subtitle = this.subtitle;
    final list = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: children,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppColors.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(gradient: AppColors.pageGradient),
          child: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
                  child: Row(
                    children: [
                      if (canGoBack) ...[
                        CircleButton(
                          icon: Icons.chevron_left_rounded,
                          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                        const SizedBox(width: 14),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: canGoBack ? 21 : 26, height: 1.2, fontWeight: FontWeight.w600),
                              ),
                            ),
                            if (subtitle != null)
                              Text(
                                subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 14, height: 1.3, color: AppColors.textSecondary),
                              ),
                          ],
                        ),
                      ),
                      if (trailing != null) ...[const SizedBox(width: 10), trailing],
                    ],
                  ),
                ),
                if (top != null) Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 8), child: top),
                Expanded(child: onRefresh == null ? list : RefreshIndicator(onRefresh: onRefresh, child: list)),
                if (bottom != null)
                  Material(
                    color: AppColors.surface,
                    child: SafeArea(
                      top: false,
                      child: Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 14), child: bottom),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A white round button for page headers.
class CircleButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  const CircleButton({super.key, required this.icon, required this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.surface,
        shape: const CircleBorder(),
        child: IconButton(
          onPressed: onPressed,
          tooltip: tooltip,
          constraints: const BoxConstraints.tightFor(width: 46, height: 46),
          icon: Icon(icon, size: 26, color: AppColors.textPrimary),
        ),
      );
}

/// A heading inside a page, with an optional link at the end.
class SectionTitle extends StatelessWidget {
  final String text;
  final String? action;
  final VoidCallback? onAction;
  const SectionTitle(this.text, {super.key, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    final action = this.action;
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 36),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(text, style: const TextStyle(fontSize: 19, height: 1.25, fontWeight: FontWeight.w600)),
              ),
            ),
            if (action != null) TextButton(onPressed: onAction, child: Text(action)),
          ],
        ),
      ),
    );
  }
}

/// A rounded bar filled up to [value] (0 to 1).
class StatBar extends StatelessWidget {
  final double value;
  final Color color;
  final double height;
  const StatBar({super.key, required this.value, required this.color, this.height = 10});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: LinearProgressIndicator(
          value: value.clamp(0.0, 1.0),
          minHeight: height,
          color: color,
          backgroundColor: AppColors.border,
        ),
      );
}

/// A small coloured label.
class Tag extends StatelessWidget {
  final String text;
  final Color background, foreground;
  const Tag(this.text, {super.key, required this.background, required this.foreground});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(10)),
        child: Text(text, style: TextStyle(color: foreground, fontSize: 13, fontWeight: FontWeight.w600)),
      );
}

/// Plain words for "there is nothing here".
class EmptyNote extends StatelessWidget {
  final String text;
  const EmptyNote(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary, height: 1.4),
        ),
      );
}

class LoadingBlock extends StatelessWidget {
  const LoadingBlock({super.key});

  @override
  Widget build(BuildContext context) =>
      const Padding(padding: EdgeInsets.all(28), child: Center(child: CircularProgressIndicator()));
}

/// Two or three choices side by side, one of them on.
class ChoiceBar<T> extends StatelessWidget {
  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;
  const ChoiceBar({super.key, required this.options, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.segment, borderRadius: BorderRadius.circular(24)),
      child: Row(
        children: [
          for (final (option, label) in options)
            Expanded(
              child: Semantics(
                button: true,
                selected: option == value,
                child: Material(
                  color: option == value ? AppColors.segmentOn : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => onChanged(option),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 42),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The brand-coloured box for a page's most important figure.
class HeroCard extends StatelessWidget {
  final List<Widget> children;
  const HeroCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(gradient: AppColors.brandGradient, borderRadius: BorderRadius.circular(24)),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: Colors.white),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
        ),
      );
}

/// A smaller figure inside a [HeroCard].
class HeroFigure extends StatelessWidget {
  final String label, value;
  const HeroFigure({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: AppColors.onHeroLabel)),
          Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        ],
      );
}
