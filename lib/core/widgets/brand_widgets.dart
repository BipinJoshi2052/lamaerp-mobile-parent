import 'package:flutter/material.dart';

import '../config/app_kind.dart';
import '../config/brand.dart';
import '../network/api_config.dart';
import '../theme/app_colors.dart';

class BrandLogo extends StatelessWidget {
  final double size;
  const BrandLogo({super.key, this.size = 60});

  @override
  Widget build(BuildContext context) =>
      Image.asset(Brand.logo, width: size, height: size, fit: BoxFit.contain, semanticLabel: Brand.schoolName);
}

/// The mark of the app itself: the school's logo, or a plain one in the app every school uses.
class AppMark extends StatelessWidget {
  final double size;
  const AppMark({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    if (!AppInfo.isStaff) return BrandLogo(size: size);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(gradient: AppColors.brandGradient, borderRadius: BorderRadius.circular(size * 0.32)),
      child: Icon(Icons.groups_2_outlined, size: size * 0.56, color: Colors.white, semanticLabel: AppInfo.name),
    );
  }
}

/// The logo a school uploaded in the portal, for the app that serves every school.
class SchoolLogo extends StatelessWidget {
  final String? url;
  final double size;
  const SchoolLogo({super.key, required this.url, required this.size});

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    final plain = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: AppColors.primaryTint, shape: BoxShape.circle),
      child: Icon(Icons.school_outlined, size: size * 0.55, color: AppColors.primary),
    );
    if (url == null || url.isEmpty) return plain;
    return Image.network(
      ApiConfig.resolveUrl(url),
      width: size,
      height: size,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => plain,
    );
  }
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
                style: TextStyle(fontSize: 14, height: 1.35, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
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
      side: selected ? BorderSide(color: AppColors.primary, width: 2) : BorderSide.none,
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        shadows: [BoxShadow(color: AppColors.shadow, blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: Material(
        color: AppColors.surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}
