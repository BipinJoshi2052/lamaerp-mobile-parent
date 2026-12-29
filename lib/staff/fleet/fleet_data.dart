import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/providers.dart';
import '../../core/vehicles/place.dart';
import '../../core/vehicles/vehicle_map.dart';
import '../../core/vehicles/vehicle_motion.dart';
import '../../features/home/application/home_providers.dart';

class FleetVehicle {
  final String id, name;
  final String? type, colour, numberPlate, driverName, driverPhone, driverImageId;
  final bool isActive;

  FleetVehicle.fromJson(Map json)
      : id = json['id'] as String,
        name = json['name'] as String? ?? '',
        type = _text(json['vehicleType']),
        colour = _text(json['color']),
        numberPlate = _text(json['numberPlate']),
        driverName = _text(json['driverName']),
        driverPhone = _text(json['driverPhone']),
        driverImageId = _text(json['driverImageId']),
        isActive = json['isActive'] as bool? ?? true;

  static String? _text(Object? v) {
    final s = (v as String?)?.trim() ?? '';
    return s.isEmpty ? null : s;
  }
}

/// Every active vehicle, by name.
final fleetProvider = FutureProvider.autoDispose<List<FleetVehicle>>((ref) async {
  ref.watch(sessionUserIdProvider);
  final result = await ref.watch(apiClientProvider).get(
        '/api/transportation/vehicles/visible',
        fromData: (d) => [
          for (final v in d as List)
            if (FleetVehicle.fromJson(v as Map) case final vehicle when vehicle.isActive) vehicle,
        ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
      );
  return result.dataOrThrow;
});

/// [configured] is false when the school hasn't connected its trackers, [available] when they couldn't be
/// reached just now. [fixes] is by vehicle.
typedef FleetPositions = ({bool configured, bool available, Map<String, VehicleFix> fixes});

final fleetPositionsProvider = FutureProvider.autoDispose<FleetPositions>((ref) async {
  ref.watch(sessionUserIdProvider);
  final result = await ref.watch(apiClientProvider).get<FleetPositions>(
        '/api/transportation/vehicles/visible/positions',
        fromData: (d) => positionsFrom(d as Map),
      );
  return result.dataOrThrow;
});

FleetPositions positionsFrom(Map json) => (
      configured: json['configured'] as bool? ?? false,
      available: json['available'] as bool? ?? false,
      fixes: {
        for (final p in (json['positions'] as List?) ?? const [])
          if (placeFrom(p) case final at?)
            (p as Map)['vehicleId'] as String: (
              latitude: at.latitude,
              longitude: at.longitude,
              speedKmh: (p['speedKmh'] as num?)?.toDouble() ?? 0,
              course: (p['course'] as num?)?.toDouble(),
              time: DateTime.tryParse(p['fixTimeUtc'] as String? ?? '')?.toLocal(),
            ),
      },
    );

/// As on the web, except that "Parked" needs to know whether the tracker itself is online, which the
/// server doesn't say.
VehicleStatus fleetStatus(VehicleFix? fix, DateTime now) {
  final time = fix?.time;
  if (fix == null || time == null || now.difference(time) > const Duration(minutes: 5)) return VehicleStatus.offline;
  return fix.speedKmh / 1.852 > 0.5 ? VehicleStatus.moving : VehicleStatus.idle;
}
