import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class DockItem {
  final IconData icon;
  final String label;

  /// Shown on the icon when not null.
  final String? badge;
  const DockItem({required this.icon, required this.label, this.badge});
}

/// The bottom bar: a floating white bar with the open page's icon lifted in the accent colour.
class AppDock extends StatelessWidget {
  final List<DockItem> items;
  final int index;
  final ValueChanged<int> onTap;
  const AppDock({super.key, required this.items, required this.index, required this.onTap});

  static const _barHeight = 68.0;
  static const _lift = 18.0;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: SizedBox(
          height: _barHeight + _lift,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: _barHeight,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [BoxShadow(color: AppColors.dockShadow, blurRadius: 24, offset: const Offset(0, 8))],
                  ),
                ),
              ),
              Positioned.fill(
                child: Row(
                  children: [for (var i = 0; i < items.length; i++) Expanded(child: _item(items[i], i))],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(DockItem item, int i) {
    final selected = i == index;
    final icon = Icon(item.icon, size: 25, color: selected ? AppColors.onAccent : AppColors.textSecondary);
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(i),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              width: selected ? 52 : 34,
              height: selected ? 52 : 34,
              decoration: BoxDecoration(shape: BoxShape.circle, color: selected ? AppColors.accent : AppColors.accent.withValues(alpha: 0)),
              alignment: Alignment.center,
              child: item.badge == null ? icon : Badge(label: Text(item.badge!), child: icon),
            ),
            const SizedBox(height: 3),
            SizedBox(
              height: 18,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                // Long words, large text: shrink rather than spill into the next item.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.label,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? AppColors.primary : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 9),
          ],
        ),
      ),
    );
  }
}
