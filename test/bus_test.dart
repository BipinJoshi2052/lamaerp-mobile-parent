import 'package:flutter_test/flutter_test.dart';
import 'package:lamaerp_mobile_parent/features/bus/bus_data.dart';

void main() {
  final now = DateTime(2026, 12, 27, 9);
  Bus bus({int? minutesAgo, num speed = 0}) => Bus.fromJson({
        'id': 'b', 'name': 'Bus 1', 'hasTracker': true,
        'position': minutesAgo == null
            ? null
            : {
                'latitude': 27.7, 'longitude': 85.3, 'speedKmh': speed,
                'fixTimeUtc': now.subtract(Duration(minutes: minutesAgo)).toUtc().toIso8601String(),
              },
      });

  test('an old position is never called live', () {
    expect(bus(minutesAgo: 2).isLive(now), isTrue);
    expect(bus(minutesAgo: 5).isLive(now), isFalse);
    expect(bus(minutesAgo: 5).minutesOld(now), 5);
    expect(bus().isLive(now), isFalse);
    expect(bus().minutesOld(now), isNull);
  });

  test('a tracker that drifts while parked is not moving', () {
    expect(bus(minutesAgo: 1, speed: 1.4).isMoving, isFalse);
    expect(bus(minutesAgo: 1, speed: 12).isMoving, isTrue);
  });

  test('a stop saved without a place on the map has none', () {
    final info = StudentBus.fromJson({
      'routeName': 'R', 'stop': {'name': 'Gate', 'latitude': 0, 'longitude': 0}, 'buses': const <Object>[],
    });
    expect(info.stopName, 'Gate');
    expect(info.stop, isNull);
  });

  test('distance in a straight line', () {
    // One degree of latitude is about 111 km.
    final metres = metresBetween((latitude: 27.0, longitude: 85.0), (latitude: 28.0, longitude: 85.0));
    expect(metres, closeTo(111195, 100));
  });
}
