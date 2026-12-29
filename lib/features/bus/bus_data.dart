import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/providers.dart';
import '../../core/vehicles/place.dart';
import '../../core/vehicles/vehicle_map.dart';
import '../../core/vehicles/vehicle_motion.dart';
import '../home/application/home_providers.dart';

export '../../core/vehicles/place.dart' show Place, metresBetween;
export '../../core/vehicles/vehicle_map.dart' show mapPicturesProvider;

class Bus {
  final String id, name;
  final String? type, numberPlate, driverName, driverPhone;

  /// The body's own colour, "#rrggbb". Null for the picture's own.
  final String? colour;
  final bool hasTracker;
  final Place? place;
  final double? speedKmh;

  /// Degrees clockwise from north.
  final double? course;
  final DateTime? seenAt;

  Bus.fromJson(Map json)
      : id = json['id'] as String,
        name = json['name'] as String? ?? '',
        type = _text(json['vehicleType']),
        colour = _text(json['color']),
        numberPlate = _text(json['numberPlate']),
        driverName = _text(json['driverName']),
        driverPhone = _text(json['driverPhone']),
        hasTracker = json['hasTracker'] as bool? ?? false,
        place = placeFrom(json['position']),
        speedKmh = ((json['position'] as Map?)?['speedKmh'] as num?)?.toDouble(),
        course = ((json['position'] as Map?)?['course'] as num?)?.toDouble(),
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

  VehicleStatus status(DateTime now) =>
      !isLive(now) ? VehicleStatus.offline : (isMoving ? VehicleStatus.moving : VehicleStatus.idle);

  /// Null while it isn't known where the bus is.
  MapVehicle? onMap(DateTime now) {
    final at = place;
    if (at == null) return null;
    final VehicleFix fix =
        (latitude: at.latitude, longitude: at.longitude, speedKmh: speedKmh ?? 0, course: course, time: seenAt);
    return MapVehicle(id: id, name: name, type: type, colour: colour, fix: fix, status: status(now));
  }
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
        stop = placeFrom(json['stop']),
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
