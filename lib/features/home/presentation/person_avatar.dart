import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/brand.dart';
import '../../../core/files/attachments.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/cartoon_face.dart';
import '../application/home_providers.dart';
import '../data/guardian_student.dart';

/// Someone's photo. With none, or one that can't be loaded: a cartoon when [face] is given, else
/// their initials.
class PersonAvatar extends ConsumerWidget {
  final String name;
  final String? photoUrl;
  final double radius;
  final Color? backgroundColor;
  final Color? textColor;
  final CartoonFace? face;

  /// The cartoon's clothes.
  final Color clothes;

  const PersonAvatar({
    super.key,
    required this.name,
    required this.photoUrl,
    this.radius = 20,
    this.backgroundColor,
    this.textColor,
    this.face,
    this.clothes = Brand.primary,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backgroundColor = this.backgroundColor ?? AppColors.tileAmber;
    final textColor = this.textColor ?? AppColors.warning;
    final url = photoUrl ?? '';
    final bytes = url.isEmpty
        ? null
        : ref.watch(privateImageProvider(url)).maybeWhen(data: (b) => b, orElse: () => null);
    final size = radius * 2;
    final face = this.face;
    final Widget fallback = face != null
        ? CartoonFaceView(face: face, clothes: clothes, background: backgroundColor, size: size)
        : Center(
            child: Text(
              _initials(name),
              style: TextStyle(color: textColor, fontWeight: FontWeight.w700, fontSize: radius * 0.7),
            ),
          );

    return Semantics(
      image: true,
      label: name,
      excludeSemantics: true,
      child: ClipOval(
        child: Container(
          width: size,
          height: size,
          color: backgroundColor,
          child: bytes == null
              ? fallback
              : Image.memory(
                  bytes,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => fallback,
                ),
        ),
      ),
    );
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p.characters.first).join().toUpperCase();
  }
}

/// A child's picture in that child's own colour.
class ChildAvatar extends ConsumerWidget {
  final GuardianStudent child;
  final double radius;
  const ChildAvatar({super.key, required this.child, this.radius = 20});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(childColorsProvider(child.studentUserId));
    return PersonAvatar(
      name: child.studentName,
      photoUrl: child.photoUrl,
      radius: radius,
      backgroundColor: colors.tint,
      textColor: colors.text,
      face: CartoonFace.forGender(child.gender),
      clothes: colors.main,
    );
  }
}

/// Stands for "All children".
class AllChildrenAvatar extends StatelessWidget {
  const AllChildrenAvatar({super.key});

  @override
  Widget build(BuildContext context) => CircleAvatar(
        backgroundColor: AppColors.primaryTint,
        child: Icon(Icons.groups_rounded, color: AppColors.primary),
      );
}
