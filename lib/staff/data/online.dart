import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_result.dart';
import '../../core/network/providers.dart';
import '../../core/storage/phone_cache.dart';
import '../../features/home/application/home_providers.dart';

/// Whether the server answered the last time something was asked. The phone can be on Wi-Fi with no
/// internet behind it, so the phone's own opinion isn't used.
final onlineProvider = StateProvider<bool>((ref) => true);

/// An answer from the server, or the copy of it that was saved on the phone.
class Loaded<T> {
  final T data;
  final DateTime savedAt;
  final bool fromPhone;
  const Loaded(this.data, {required this.savedAt, required this.fromPhone});
}

/// Asks the server, and keeps a copy on the phone. When the server can't be reached the copy is used,
/// and only without one is it an error.
Future<Loaded<T>> loadOrSaved<T>(
  Ref ref, {
  required String key,
  required String path,
  Map<String, dynamic>? query,
  required T Function(Object? data) parse,
}) async {
  final userId = ref.watch(sessionUserIdProvider) ?? '';
  final api = ref.watch(apiClientProvider);
  final online = ref.watch(onlineProvider.notifier);
  final result = await api.get<T>(path, query: query, fromData: (d) {
    final parsed = parse(d);
    // Not waited for: a page never has to wait for its own copy.
    PhoneCache.write(userId, key, d);
    return parsed;
  });
  noteAnswer(online, result);
  if (!result.isUnreachable) {
    return Loaded(result.dataOrThrow, savedAt: DateTime.now(), fromPhone: false);
  }
  final copy = await PhoneCache.read(userId, key);
  if (copy == null) return Loaded(result.dataOrThrow, savedAt: DateTime.now(), fromPhone: false);
  return Loaded(parse(copy.data), savedAt: copy.savedAt, fromPhone: true);
}

void noteAnswer(StateController<bool> online, ApiResult<Object?> result) {
  if (online.mounted && online.state == result.isOffline) online.state = !result.isOffline;
}
