import 'package:flutter_test/flutter_test.dart';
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

  test('knows when there are older pages', () {
    expect(NotificationPage.fromJson(page(1, 51)).hasMore, isTrue);
    expect(NotificationPage.fromJson(page(1, 50)).hasMore, isFalse);
    expect(NotificationPage.fromJson(page(2, 51)).hasMore, isFalse);
  });
}
