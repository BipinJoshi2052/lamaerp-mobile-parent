import 'package:flutter_test/flutter_test.dart';
import 'package:lamaerp_mobile_parent/core/push/push_service.dart';
import 'package:lamaerp_mobile_parent/features/home/data/guardian_student.dart';
import 'package:lamaerp_mobile_parent/features/notifications/app_notification.dart';
import 'package:lamaerp_mobile_parent/features/notifications/notification_target.dart';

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

  test('opens the page in the app that the website would open', () {
    final one = [GuardianStudent.fromJson({'studentId': 's1', 'studentUserId': 'u1', 'studentName': 'Aarav', 'classId': 'c1'})];
    final two = [...one, ...one];
    String? page(String? link, {String? type, String category = 'General', List<GuardianStudent>? children}) =>
        NotificationTarget.of(AppNotification.fromJson({
          'notificationId': 'n1',
          'createdAtUtc': '2026-12-24T10:00:00Z',
          'category': category,
          'entityType': type,
          'deepLink': link,
        }))?.route(children ?? one);

    expect(page('/portal/homework/h1', type: 'homework_assigned'), '/homework/u1/h1');
    expect(page('/portal/homework/h1', children: two), '/homework');
    expect(page('/portal/homework/h1', children: []), '/homework');
    expect(page('/portal/exams?report=e1'), '/report-card/u1/e1');
    expect(page('/portal/exams?report=e1', children: two), '/exams');
    expect(page('/portal/exams?schedule=e1'), '/exams');
    expect(page('/portal/exams?admit=e1'), '/exams');
    expect(page('/portal/newsfeed', type: 'student_absent_notification'), '/attendance');
    expect(page(null, category: 'FeeReminder'), '/fees');
    expect(page(null), isNull);
    expect(page('/portal/crm/pipeline'), isNull);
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
