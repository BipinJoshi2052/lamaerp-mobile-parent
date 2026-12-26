import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/network/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/loading_button.dart';
import '../../l10n/l10n.dart';
import 'homework_data.dart';

/// A photo waiting to be handed in. [uploadedId] is filled in once the server has it, so trying
/// again after a failure doesn't send the same photo twice.
class _Photo {
  final Uint8List bytes;
  final String name;
  String? uploadedId;
  _Photo(this.bytes, this.name);
}

/// Photos of the work and a note to the teacher. The server takes one hand-in per homework, so it
/// asks before sending.
class HandInForm extends ConsumerStatefulWidget {
  final String homeworkId, studentUserId;
  const HandInForm({super.key, required this.homeworkId, required this.studentUserId});

  @override
  ConsumerState<HandInForm> createState() => _HandInFormState();
}

class _HandInFormState extends ConsumerState<HandInForm> {
  static const _maxPhotos = 10;

  /// The server's limit for handed-in work.
  static const _maxBytes = 5 * 1024 * 1024;

  final _picker = ImagePicker();
  final _noteCtrl = TextEditingController();
  final _photos = <_Photo>[];
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _add({required bool camera}) async {
    final l10n = context.l10n;
    try {
      // Smaller than the phone's own photos, but still easy to read.
      final picked = camera
          ? [await _picker.pickImage(source: ImageSource.camera, maxWidth: 2000, maxHeight: 2000, imageQuality: 80)]
          : await _picker.pickMultiImage(maxWidth: 2000, maxHeight: 2000, imageQuality: 80);
      var tooBig = false;
      final added = <_Photo>[];
      for (final file in picked) {
        if (file == null) continue;
        final bytes = await file.readAsBytes();
        if (bytes.length > _maxBytes) {
          tooBig = true;
        } else {
          added.add(_Photo(bytes, file.name));
        }
      }
      if (!mounted) return;
      final room = _maxPhotos - _photos.length;
      setState(() {
        _photos.addAll(added.take(room));
        _error = tooBig ? l10n.photoTooBig : (added.length > room ? l10n.tooManyPhotos('$_maxPhotos') : null);
      });
    } on PlatformException {
      // Usually the person said no when the phone asked.
      if (mounted) setState(() => _error = l10n.photosNotAllowed);
    }
  }

  Future<void> _send() async {
    final l10n = context.l10n;
    final note = _noteCtrl.text.trim();
    if (_photos.isEmpty && note.isEmpty) {
      setState(() => _error = l10n.handInEmpty);
      return;
    }
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.handInQuestion),
        content: Text(l10n.handInOnce),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l10n.handIn)),
        ],
      ),
    );
    if (sure != true || !mounted) return;

    setState(() {
      _sending = true;
      _error = null;
    });
    final error = await _upload(note);
    if (!mounted) return;
    setState(() {
      _sending = false;
      _error = error;
    });
    if (error == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.handInSent)));
      ref.invalidate(homeworkListProvider(widget.studentUserId));
    }
  }

  /// Null when it worked, or what went wrong.
  Future<String?> _upload(String note) async {
    final api = ref.read(apiClientProvider);
    for (final photo in _photos) {
      if (photo.uploadedId != null) continue;
      final result = await api.upload<String>(
        '/api/files/upload',
        bytes: photo.bytes,
        fileName: photo.name,
        fields: const {'folder': 'homework_submissions', 'thumbnail': 'true'},
        fromData: (d) => (d as Map)['id'] as String,
      );
      if (!result.ok) return result.error;
      photo.uploadedId = result.data;
    }
    final result = await api.post<Object?>('/api/homework/submit', body: {
      'HomeworkId': widget.homeworkId,
      'AttachmentIds': [for (final p in _photos) p.uploadedId],
      'StudentComments': note.isEmpty ? null : note,
    });
    return result.ok ? null : result.error;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = _error;
    final canAdd = !_sending && _photos.length < _maxPhotos;
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: canAdd ? () => _add(camera: true) : null,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(l10n.takePhoto, textAlign: TextAlign.center),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: canAdd ? () => _add(camera: false) : null,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(l10n.choosePhotos, textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
          if (_photos.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final photo in _photos)
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(photo.bytes, width: 84, height: 84, fit: BoxFit.cover, cacheWidth: 252),
                      ),
                      if (!_sending)
                        Positioned(
                          top: 2,
                          right: 2,
                          child: IconButton.filled(
                            onPressed: () => setState(() => _photos.remove(photo)),
                            tooltip: l10n.removePhoto,
                            style: IconButton.styleFrom(backgroundColor: Colors.black54, foregroundColor: Colors.white),
                            constraints: const BoxConstraints.tightFor(width: 34, height: 34),
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.close_rounded, size: 18),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          TextField(
            controller: _noteCtrl,
            enabled: !_sending,
            minLines: 2,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: l10n.noteToTeacher),
          ),
          if (error != null) ...[
            const SizedBox(height: 10),
            Semantics(
              liveRegion: true,
              child: Text(error, style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600)),
            ),
          ],
          const SizedBox(height: 14),
          LoadingButton(label: l10n.handIn, loading: _sending, onPressed: _send),
        ],
      ),
    );
  }
}
