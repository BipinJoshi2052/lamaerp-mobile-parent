import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/providers.dart';
import '../home/application/home_providers.dart';

typedef Place = ({double latitude, double longitude});

/// Metres between two places in a straight line. Roads are always longer.
double metresBetween(Place a, Place b) {
  double rad(double degrees) => degrees * math.pi / 180;
  final dLat = rad(b.latitude - a.latitude), dLng = rad(b.longitude - a.longitude);
  final h = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(a.latitude)) * math.cos(rad(b.latitude)) * math.pow(math.sin(dLng / 2), 2);
  return 2 * 6371000 * math.asin(math.sqrt(h));
}

Place? _place(Object? json) {
  if (json is! Map) return null;
  final latitude = (json['latitude'] as num?)?.toDouble(), longitude = (json['longitude'] as num?)?.toDouble();
  // A stop saved without a place on the map comes as 0, 0.
  if (latitude == null || longitude == null || (latitude == 0 && longitude == 0)) return null;
  return (latitude: latitude, longitude: longitude);
}

class Bus {
  final String id, name;
  final String? numberPlate, driverName, driverPhone;
  final bool hasTracker;
  final Place? place;
  final double? speedKmh;
  final DateTime? seenAt;

  Bus.fromJson(Map json)
      : id = json['id'] as String,
        name = json['name'] as String? ?? '',
        numberPlate = _text(json['numberPlate']),
        driverName = _text(json['driverName']),
        driverPhone = _text(json['driverPhone']),
        hasTracker = json['hasTracker'] as bool? ?? false,
        place = _place(json['position']),
        speedKmh = ((json['position'] as Map?)?['speedKmh'] as num?)?.toDouble(),
        seenAt = DateTime.tryParse((json['position'] as Map?)?['fixTimeUtc'] as String? ?? '')?.toLocal();

  static String? _text(Object? v) {
    final s = (v as String?)?.trim() ?? '';
    return s.isEmpty ? null : s;
  }

  /// Whole minutes since the tracker last reported. Null when it never has.
  int? minutesOld(DateTime now) {
    final seen = seenAt;
    return seen == null ? null : math.max(0, now.difference(seen).inMinutes);
  }

  /// An old position is shown as old, never as where the bus is now.
  bool isLive(DateTime now) => place != null && (minutesOld(now) ?? 999) < 5;

  bool get isMoving => (speedKmh ?? 0) >= 3;
}

/// GET /api/transportation/bus/{studentUserId} (StudentBusDto).
class StudentBus {
  final String routeName;
  final String? stopName;
  final Place? stop;
  final List<Bus> buses;
  final bool trackingConfigured, trackingAvailable;

  StudentBus.fromJson(Map json)
      : routeName = json['routeName'] as String? ?? '',
        stopName = Bus._text((json['stop'] as Map?)?['name']),
        stop = _place(json['stop']),
        buses = ((json['buses'] as List?) ?? const []).map((e) => Bus.fromJson(e as Map)).toList(),
        trackingConfigured = json['trackingConfigured'] as bool? ?? false,
        trackingAvailable = json['trackingAvailable'] as bool? ?? false;
}

/// Null when the student isn't on a bus route.
final studentBusProvider = FutureProvider.autoDispose.family<StudentBus?, String>((ref, studentUserId) async {
  ref.watch(sessionUserIdProvider);
  final result = await ref.watch(apiClientProvider).get(
        '/api/transportation/bus/$studentUserId',
        fromData: (d) => StudentBus.fromJson(d as Map),
      );
  if (result.statusCode == 404) return null;
  return result.dataOrThrow;
});

/// Off in tests, where there is no internet to fetch the map from.
final mapPicturesProvider = Provider<bool>((ref) => true);
