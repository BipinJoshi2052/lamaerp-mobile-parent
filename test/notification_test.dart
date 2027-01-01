import 'package:flutter_test/flutter_test.dart';
import 'package:lamaerp_mobile_parent/core/push/push_service.dart';
import 'package:lamaerp_mobile_parent/features/notifications/app_notification.dart';

void main() {
  Map<String, Object?> page(int page, int total) => {
        'items': [
          {'notificationId': 'n1', 'deliveryId': 'd1', 'title': 'Holiday', 'createdAtUtc': '2026-12-24T10:00:00Z', 'isNotice': true},
        ],
        'page': page,
        'pageSize': 50,
        'totalCount': total,
      };

  test('uses the notification id, which is what /read expects', () {
    final item = NotificationPage.fromJson(page(1, 1)).items.single;
    expect(item.id, 'n1');
    expect(item.isNotice, isTrue);
    expect(item.isRead, isFalse);
  });

  test("doesn't show a notification that is for someone else", () {
    expect(PushService.isFor({'userId': 'AB-1'}, 'ab-1'), isTrue);
    expect(PushService.isFor({'userId': 'ab-2'}, 'ab-1'), isFalse);
    expect(PushService.isFor({'userId': 'ab-1'}, null), isFalse);
    expect(PushService.isFor({}, 'ab-1'), isTrue);
  });

  test('reads the files attached to a notice', () {
    final files = AppNotification.filesIn(
      '{"attachments":[{"id":"a","name":"Notice.webp","url":"/api/files/blob/a","thumbUrl":null,"mimeType":"image/webp","size":10}]}',
    );
    expect(files.single.isImage, isTrue);
    expect(files.single.originalUrl, '/api/files/blob/a');
    for (final nothing in [null, '', '{}', 'not json', '{"attachments":[{"id":"a"}]}']) {
      expect(AppNotification.filesIn(nothing), isEmpty);
    }
  });

  test('knows when there are older pages', () {
    expect(NotificationPage.fromJson(page(1, 51)).hasMore, isTrue);
    expect(NotificationPage.fromJson(page(1, 50)).hasMore, isFalse);
    expect(NotificationPage.fromJson(page(2, 51)).hasMore, isFalse);
  });
}
