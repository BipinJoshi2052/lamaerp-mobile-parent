import 'package:flutter/material.dart';

import '../config/brand.dart';
import '../theme/app_colors.dart';

class BrandLogo extends StatelessWidget {
  final double size;
  const BrandLogo({super.key, this.size = 60});

  @override
  Widget build(BuildContext context) =>
      Image.asset(Brand.logo, width: size, height: size, fit: BoxFit.contain, semanticLabel: Brand.schoolName);
}

/// Logo with the school's name beside it.
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const BrandLogo(),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(Brand.schoolName, style: const TextStyle(fontSize: 19, height: 1.2, fontWeight: FontWeight.w700)),
              Text(
                Brand.schoolNote,
                style: const TextStyle(fontSize: 14, height: 1.35, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A white rounded box with a soft shadow, the building block of most pages.
class SoftCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  /// Draws the brand-coloured outline used for the chosen option in a list.
  final bool selected;
  const SoftCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap, this.selected = false});

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: selected ? const BorderSide(color: AppColors.primary, width: 2) : BorderSide.none,
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        shadows: [BoxShadow(color: AppColors.shadow, blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: Material(
        color: Colors.white,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}
