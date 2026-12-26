import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/home/application/home_providers.dart';
import '../../l10n/l10n.dart';
import '../network/providers.dart';
import '../theme/app_colors.dart';
import 'pdf_screen.dart';

/// Private pictures are fetched with the user's sign-in rather than through Image.network. Kept in
/// memory until a different user signs in; a failed one is tried again the next time it's shown.
final privateImageProvider = FutureProvider.autoDispose.family<Uint8List?, String>((ref, url) async {
  ref.watch(sessionUserIdProvider);
  final bytes = await ref.watch(apiClientProvider).getBytes(url);
  if (bytes != null) ref.keepAlive();
  return bytes;
});

/// GET /api/files/{id} (FileResponseDto).
class Attachment {
  final String name, mimeType, originalUrl;
  final String? thumbUrl;

  Attachment.fromJson(Map json)
      : name = (json['fileName'] ?? json['name']) as String? ?? '',
        mimeType = json['mimeType'] as String? ?? '',
        originalUrl = json['originalUrl'] as String? ?? '',
        thumbUrl = json['thumbUrl'] as String?;

  bool get isPdf => mimeType == 'application/pdf' || name.toLowerCase().endsWith('.pdf');

  bool get isImage => mimeType.startsWith('image/') || RegExp(r'\.(jpe?g|png|gif|webp)$', caseSensitive: false).hasMatch(name);
}

final attachmentProvider = FutureProvider.autoDispose.family<Attachment, String>((ref, id) async {
  ref.watch(sessionUserIdProvider);
  final result = await ref.watch(apiClientProvider).get('/api/files/$id', fromData: (d) => Attachment.fromJson(d as Map));
  return result.dataOrThrow;
});

/// One attached file. Pictures and PDFs open full screen; other kinds, such as Word files, can't be
/// opened in the app and say so.
class AttachmentTile extends ConsumerWidget {
  final String id;
  const AttachmentTile({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ref.watch(attachmentProvider(id)).when(
          data: (file) {
            final canOpen = file.isImage || file.isPdf;
            final bytes = file.isImage
                ? ref.watch(privateImageProvider(file.thumbUrl ?? file.originalUrl)).maybeWhen(data: (b) => b, orElse: () => null)
                : null;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 48,
                  height: 48,
                  color: AppColors.primaryTint,
                  child: bytes == null
                      ? Icon(file.isImage ? Icons.image_outlined : (file.isPdf ? Icons.picture_as_pdf_outlined : Icons.description_outlined), color: AppColors.primary)
                      : Image.memory(bytes, fit: BoxFit.cover),
                ),
              ),
              title: Text(file.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: canOpen ? null : Text(l10n.openOnWebsite),
              trailing: canOpen ? const Icon(Icons.zoom_in_rounded) : null,
              onTap: canOpen
                  ? () => Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => file.isPdf ? PdfScreen(name: file.name, url: file.originalUrl) : _PictureViewer(file: file),
                      ))
                  : null,
            );
          },
          loading: () => const ListTile(contentPadding: EdgeInsets.zero, title: LinearProgressIndicator()),
          error: (e, st) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.error_outline, color: AppColors.danger),
            title: Text(l10n.loadFileFailed),
            trailing: TextButton(onPressed: () => ref.invalidate(attachmentProvider(id)), child: Text(l10n.tryAgain)),
          ),
        );
  }
}

class _PictureViewer extends ConsumerWidget {
  final Attachment file;
  const _PictureViewer({required this.file});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
      body: Center(
        child: ref.watch(privateImageProvider(file.originalUrl)).when(
              data: (bytes) => bytes == null
                  ? Text(context.l10n.loadFileFailed, style: const TextStyle(color: Colors.white))
                  : InteractiveViewer(maxScale: 5, child: Image.memory(bytes, semanticLabel: file.name)),
              loading: () => const CircularProgressIndicator(color: Colors.white),
              error: (e, st) => Text(context.l10n.loadFileFailed, style: const TextStyle(color: Colors.white)),
            ),
      ),
    );
  }
}
