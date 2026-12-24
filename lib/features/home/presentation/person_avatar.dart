import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../application/home_providers.dart';

/// Photos are private files, so they're fetched with the user's sign-in rather than through
/// Image.network. Kept in memory until a different user signs in; a failed one is tried again the
/// next time it's shown.
final _photoProvider = FutureProvider.autoDispose.family<Uint8List?, String>((ref, url) async {
  ref.watch(sessionUserIdProvider);
  final bytes = await ref.watch(apiClientProvider).getBytes(url);
  if (bytes != null) ref.keepAlive();
  return bytes;
});

/// Someone's photo, or their initials when there is none or it can't be loaded.
class PersonAvatar extends ConsumerWidget {
  final String name;
  final String? photoUrl;
  final double radius;
  final Color backgroundColor;
  final Color textColor;

  const PersonAvatar({
    super.key,
    required this.name,
    required this.photoUrl,
    this.radius = 20,
    this.backgroundColor = AppColors.tileAmber,
    this.textColor = AppColors.navyBase,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = photoUrl ?? '';
    final bytes = url.isEmpty
        ? null
        : ref.watch(_photoProvider(url)).maybeWhen(data: (b) => b, orElse: () => null);
    final initials = Center(
      child: Text(
        _initials(name),
        style: TextStyle(color: textColor, fontWeight: FontWeight.w800, fontSize: radius * 0.7),
      ),
    );
    final size = radius * 2;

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
              ? initials
              : Image.memory(
                  bytes,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => initials,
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
