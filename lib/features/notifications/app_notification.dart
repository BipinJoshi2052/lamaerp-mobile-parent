import 'dart:convert';

import '../../core/files/attachments.dart';

/// One row of GET /api/notifications (NotificationDto).
class AppNotification {
  final String id; // the notification's own id, which is what /read expects
  final String category, title, body;

  /// What raised it, such as "homework_assigned". Empty for one the school wrote by hand.
  final String type;

  /// The page it is about, as an address on the school's website: "/portal/homework/{id}".
  final String? link;
  final bool isRead, isNotice;

  /// Sent to this person alone, rather than to a class, a group or the whole school.
  final bool isPersonal;
  final DateTime createdAt;
  final List<Attachment> files;

  AppNotification({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    this.type = '',
    this.link,
    required this.isRead,
    required this.isNotice,
    required this.isPersonal,
    required this.createdAt,
    this.files = const [],
  });

  factory AppNotification.fromJson(Map json) => AppNotification(
        id: json['notificationId'] as String,
        category: json['category'] as String? ?? 'General',
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        type: json['entityType'] as String? ?? '',
        link: json['deepLink'] as String?,
        isRead: json['isRead'] as bool? ?? false,
        isNotice: json['isNotice'] as bool? ?? false,
        isPersonal: json['dispatchType'] == 'Personal',
        createdAt: DateTime.parse(json['createdAtUtc'] as String).toLocal(),
        files: filesIn(json['metadata']),
      );

  /// The portal keeps attached files as JSON text inside `metadata`, under `attachments` (see
  /// utils/attachments.ts there). Anything unreadable counts as no files, so the text still shows.
  static List<Attachment> filesIn(Object? metadata) {
    try {
      final parsed = metadata is String ? jsonDecode(metadata) : metadata;
      final list = parsed is Map ? parsed['attachments'] : null;
      if (list is! List) return const [];
      return [
        for (final f in list)
          if (f is Map && f['url'] is String)
            Attachment(
              name: f['name'] as String? ?? '',
              mimeType: f['mimeType'] as String? ?? '',
              originalUrl: f['url'] as String,
              thumbUrl: f['thumbUrl'] as String?,
            ),
      ];
    } catch (_) {
      return const [];
    }
  }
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
