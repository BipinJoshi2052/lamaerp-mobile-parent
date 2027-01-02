import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_kind.dart';
import '../../l10n/l10n.dart';
import '../exams/exam_providers.dart';
import '../home/data/guardian_student.dart';
import '../homework/homework_data.dart';
import 'app_notification.dart';

enum NotificationPlace { homework, reportCard, exams, attendance, fees, calendar }

/// The page a notification is about. The server sends the address of that page on the school's
/// website; this finds the same page in the app.
class NotificationTarget {
  final NotificationPlace place;

  /// The homework or exam it is about. Null when it is about the whole page.
  final String? itemId;
  const NotificationTarget(this.place, [this.itemId]);

  /// Null when the app has no page for it.
  static NotificationTarget? of(AppNotification n) {
    // The staff app doesn't have the pages that staff notifications are about yet (leave requests).
    if (AppInfo.isStaff) return null;
    // The website opens its news feed for these, because it shows attendance there.
    if (n.type.contains('attendance') || n.type.contains('absent')) return const NotificationTarget(NotificationPlace.attendance);

    final link = Uri.tryParse(n.link ?? '');
    final parts = link?.pathSegments.where((s) => s.isNotEmpty).toList() ?? const <String>[];
    if (link != null && parts.length >= 2 && parts.first == 'portal') {
      switch (parts[1]) {
        case 'homework':
          return NotificationTarget(NotificationPlace.homework, parts.length > 2 ? parts[2] : null);
        case 'exams':
          final report = link.queryParameters['report'];
          return report == null || report.isEmpty
              ? const NotificationTarget(NotificationPlace.exams)
              : NotificationTarget(NotificationPlace.reportCard, report);
        case 'fees':
          return const NotificationTarget(NotificationPlace.fees);
        case 'calendar':
          return const NotificationTarget(NotificationPlace.calendar);
      }
      return null;
    }
    // Ones the school writes by hand carry no address, only a kind.
    return switch (n.category) {
      'FeeReminder' => const NotificationTarget(NotificationPlace.fees),
      'CalendarEvent' => const NotificationTarget(NotificationPlace.calendar),
      _ => null,
    };
  }

  String name(AppLocalizations l10n) => switch (place) {
        NotificationPlace.homework => l10n.homework,
        NotificationPlace.reportCard => l10n.reportCard,
        NotificationPlace.exams => l10n.exams,
        NotificationPlace.attendance => l10n.attendance,
        NotificationPlace.fees => l10n.fees,
        NotificationPlace.calendar => l10n.calendar,
      };

  /// Where it is in the app. A notification doesn't say which child it is about, so with several
  /// children a homework or a report card opens the page that lists them all.
  String route(List<GuardianStudent> children) {
    final id = itemId;
    final child = children.length == 1 ? children.single.studentUserId : null;
    return switch (place) {
      NotificationPlace.homework => child == null || id == null ? '/homework' : '/homework/$child/$id',
      NotificationPlace.reportCard => child == null || id == null ? '/exams' : '/report-card/$child/$id',
      NotificationPlace.exams => '/exams',
      NotificationPlace.attendance => '/attendance',
      NotificationPlace.fees => '/fees',
      NotificationPlace.calendar => '/calendar',
    };
  }

  /// What was loaded before the notification came doesn't have the new homework or result in it.
  void refresh(ProviderContainer container) {
    switch (place) {
      case NotificationPlace.homework:
        container.invalidate(homeworkListProvider);
      case NotificationPlace.exams || NotificationPlace.reportCard:
        container.invalidate(studentExamsProvider);
      default:
    }
  }
}
