import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_kind.dart';
import '../../core/network/providers.dart';
import '../../core/storage/phone_cache.dart';
import '../home/application/home_providers.dart';
import 'app_notification.dart';

/// The signed-in user's inbox, newest first, one page at a time.
final notificationsPageProvider = FutureProvider.autoDispose.family<NotificationPage, int>((ref, page) async {
  final userId = ref.watch(sessionUserIdProvider) ?? '';
  final api = ref.watch(apiClientProvider);
  // The staff app keeps the newest page on the phone, to read without internet.
  final keeps = AppInfo.isStaff && page == 1;
  final result = await api.get(
    '/api/notifications',
    query: {'page': page, 'pageSize': 50},
    fromData: (d) {
      final parsed = NotificationPage.fromJson(d as Map);
      if (keeps) PhoneCache.write(userId, 'notifications', d);
      return parsed;
    },
  );
  if (keeps && result.isUnreachable) {
    final copy = await PhoneCache.read(userId, 'notifications');
    if (copy != null) return NotificationPage.fromJson(copy.data as Map);
  }
  return result.dataOrThrow;
});

/// For the bell's badge. Zero when it can't be loaded, since a missing badge isn't worth an error.
final unreadCountProvider = FutureProvider.autoDispose<int>((ref) async {
  if (ref.watch(sessionUserIdProvider) == null) return 0;
  final api = ref.watch(apiClientProvider);
  final result = await api.get<int>(
    '/api/notifications/unread-count',
    fromData: (d) => (d as Map)['unreadCount'] as int? ?? 0,
  );
  return result.data ?? 0;
});

/// Marks one notification read and refreshes everything that shows it.
Future<bool> markNotificationRead(WidgetRef ref, String id) => _post(ref, '/api/notifications/$id/read');

Future<bool> markAllNotificationsRead(WidgetRef ref) => _post(ref, '/api/notifications/read-all');

Future<bool> _post(WidgetRef ref, String path) async {
  // Read up front: the widget may be gone by the time the request finishes.
  final container = ProviderScope.containerOf(ref.context, listen: false);
  final result = await container.read(apiClientProvider).post<Object?>(path);
  if (result.ok) {
    container.invalidate(unreadCountProvider);
    container.invalidate(notificationsPageProvider);
  }
  return result.ok;
}
