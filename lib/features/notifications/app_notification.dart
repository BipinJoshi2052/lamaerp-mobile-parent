/// One row of GET /api/notifications (NotificationDto).
class AppNotification {
  final String id; // the notification's own id, which is what /read expects
  final String category, title, body;
  final bool isRead, isNotice;

  /// Sent to this person alone, rather than to a class, a group or the whole school.
  final bool isPersonal;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.isRead,
    required this.isNotice,
    required this.isPersonal,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map json) => AppNotification(
        id: json['notificationId'] as String,
        category: json['category'] as String? ?? 'General',
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        isRead: json['isRead'] as bool? ?? false,
        isNotice: json['isNotice'] as bool? ?? false,
        isPersonal: json['dispatchType'] == 'Personal',
        createdAt: DateTime.parse(json['createdAtUtc'] as String).toLocal(),
      );
}

class NotificationPage {
  final List<AppNotification> items;
  final bool hasMore;
  const NotificationPage({required this.items, required this.hasMore});

  factory NotificationPage.fromJson(Map json) {
    final page = json['page'] as int? ?? 1;
    final pageSize = json['pageSize'] as int? ?? 0;
    return NotificationPage(
      items: (json['items'] as List).map((e) => AppNotification.fromJson(e as Map)).toList(),
      hasMore: page * pageSize < (json['totalCount'] as int? ?? 0),
    );
  }
}
