import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

typedef SavedCopy = ({Object? data, DateTime savedAt});

/// Copies of what the server last answered, so pages can open without internet. Each belongs to one
/// user. They hold students' names, so they are encrypted, and removed on sign-out and after [keepFor].
class PhoneCache {
  PhoneCache._();

  static const _storage = FlutterSecureStorage();
  static const _prefix = 'phone_copy_';
  static const keepFor = Duration(days: 7);

  static Future<void> write(String userId, String key, Object? data) => _storage.write(
        key: '$_prefix$userId/$key',
        value: jsonEncode({'at': DateTime.now().millisecondsSinceEpoch, 'data': data}),
      );

  static Future<SavedCopy?> read(String userId, String key) async =>
      _open(await _storage.read(key: '$_prefix$userId/$key'));

  static SavedCopy? _open(String? raw) {
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw) as Map;
      final savedAt = DateTime.fromMillisecondsSinceEpoch(map['at'] as int);
      return DateTime.now().difference(savedAt) > keepFor ? null : (data: map['data'], savedAt: savedAt);
    } catch (_) {
      return null;
    }
  }

  static Future<void> clear() => _removeWhere((_) => true);

  static Future<void> clearOld() => _removeWhere((raw) => _open(raw) == null);

  static Future<void> _removeWhere(bool Function(String? raw) test) async {
    for (final MapEntry(:key, :value) in (await _storage.readAll()).entries.toList()) {
      if (key.startsWith(_prefix) && test(value)) await _storage.delete(key: key);
    }
  }
}
