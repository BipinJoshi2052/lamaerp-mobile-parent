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

/// A file from GET /api/files/{id} (FileResponseDto), or one listed inside a notification.
class Attachment {
  final String name, mimeType, originalUrl;
  final String? thumbUrl;

  Attachment.fromJson(Map json)
      : name = (json['fileName'] ?? json['name']) as String? ?? '',
        mimeType = json['mimeType'] as String? ?? '',
        originalUrl = json['originalUrl'] as String? ?? '',
        thumbUrl = json['thumbUrl'] as String?;

  const Attachment({required this.name, required this.mimeType, required this.originalUrl, this.thumbUrl});

  bool get isPdf => mimeType == 'application/pdf' || name.toLowerCase().endsWith('.pdf');

  bool get isImage => mimeType.startsWith('image/') || RegExp(r'\.(jpe?g|png|gif|webp)$', caseSensitive: false).hasMatch(name);
}

final attachmentProvider = FutureProvider.autoDispose.family<Attachment, String>((ref, id) async {
  ref.watch(sessionUserIdProvider);
  final result = await ref.watch(apiClientProvider).get('/api/files/$id', fromData: (d) => Attachment.fromJson(d as Map));
  return result.dataOrThrow;
});

/// Opens a picture or a PDF full screen.
void openAttachment(BuildContext context, Attachment file) => Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => file.isPdf ? PdfScreen(name: file.name, url: file.originalUrl) : _PictureViewer(file: file),
    ));

/// One attached file, known by its id.
class AttachmentTile extends ConsumerWidget {
  final String id;
  const AttachmentTile({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ref.watch(attachmentProvider(id)).when(
          data: (file) => FileTile(file: file),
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

/// A file's small picture or icon, its name, and a tap to open it. Kinds other than pictures and
/// PDFs, such as Word files, can't be opened in the app and say so.
class FileTile extends StatelessWidget {
  final Attachment file;
  const FileTile({super.key, required this.file});

  @override
  Widget build(BuildContext context) {
    final canOpen = file.isImage || file.isPdf;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: FileThumb(file: file, size: 48),
      title: Text(file.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: canOpen ? null : Text(context.l10n.openOnWebsite),
      trailing: canOpen ? const Icon(Icons.zoom_in_rounded) : null,
      onTap: canOpen ? () => openAttachment(context, file) : null,
    );
  }
}

/// A square with the picture itself, or an icon for the kind of file.
class FileThumb extends ConsumerWidget {
  final Attachment file;
  final double size;
  const FileThumb({super.key, required this.file, required this.size});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = file.isImage
        ? ref.watch(privateImageProvider(file.thumbUrl ?? file.originalUrl)).maybeWhen(data: (b) => b, orElse: () => null)
        : null;
    final icon = Icon(
      file.isImage ? Icons.image_outlined : (file.isPdf ? Icons.picture_as_pdf_outlined : Icons.description_outlined),
      color: AppColors.primary,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.25),
      child: Container(
        width: size,
        height: size,
        color: AppColors.primaryTint,
        child: bytes == null ? icon : Image.memory(bytes, fit: BoxFit.cover, errorBuilder: (_, _, _) => icon),
      ),
    );
  }
}

/// A picture across the whole width. Tapping it opens it full screen, where it can be zoomed.
class BigPicture extends ConsumerWidget {
  final Attachment file;
  const BigPicture({super.key, required this.file});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final failed = Center(child: Text(context.l10n.loadFileFailed, style: TextStyle(color: AppColors.textSecondary)));
    return Semantics(
      button: true,
      label: file.name,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: AppColors.primaryTint,
          child: InkWell(
            onTap: () => openAttachment(context, file),
            child: ref.watch(privateImageProvider(file.originalUrl)).when(
                  data: (bytes) => bytes == null
                      ? SizedBox(height: 120, child: failed)
                      : Stack(
                          alignment: Alignment.center,
                          children: [
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxHeight: 320, minHeight: 80),
                              child: Image.memory(bytes, fit: BoxFit.contain, errorBuilder: (_, _, _) => failed),
                            ),
                            const Positioned(
                              right: 10,
                              bottom: 10,
                              child: CircleAvatar(
                                radius: 18,
                                backgroundColor: Colors.black54,
                                child: Icon(Icons.zoom_in_rounded, color: Colors.white, size: 22),
                              ),
                            ),
                          ],
                        ),
                  loading: () => const SizedBox(height: 180, child: Center(child: CircularProgressIndicator())),
                  error: (e, st) => SizedBox(height: 120, child: failed),
                ),
          ),
        ),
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
                  : InteractiveViewer(maxScale: 5, child: Image.memory(
                        bytes,
                        semanticLabel: file.name,
                        errorBuilder: (context, _, _) => Text(context.l10n.loadFileFailed, style: const TextStyle(color: Colors.white)),
                      )),
              loading: () => const CircularProgressIndicator(color: Colors.white),
              error: (e, st) => Text(context.l10n.loadFileFailed, style: const TextStyle(color: Colors.white)),
            ),
      ),
    );
  }
}
