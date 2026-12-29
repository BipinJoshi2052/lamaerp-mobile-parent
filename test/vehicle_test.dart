import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lamaerp_mobile_parent/core/dates/app_dates.dart';
import 'package:lamaerp_mobile_parent/core/storage/app_prefs.dart';
import 'package:lamaerp_mobile_parent/core/vehicles/vehicle_map.dart';
import 'package:lamaerp_mobile_parent/core/vehicles/vehicle_motion.dart';
import 'package:lamaerp_mobile_parent/core/vehicles/vehicle_spots.dart';
import 'package:lamaerp_mobile_parent/core/vehicles/vehicle_sprite.dart';
import 'package:lamaerp_mobile_parent/staff/fleet/fleet_data.dart';

void main() {
  group('pictures', () {
    test('which one for which type', () {
      expect(
        [for (final t in ['Bus', 'School BUS', 'Micro-Bus', 'minibus', 'Hiace', 'van', 'Ambulance van']) vehicleKind(t)],
        [
          VehicleKind.bus, VehicleKind.bus, VehicleKind.micro, VehicleKind.micro, VehicleKind.micro, VehicleKind.van,
          VehicleKind.ambulance,
        ],
      );
      expect([for (final t in ['tipper', 'Pickup', 'lorry']) vehicleKind(t)], everyElement(VehicleKind.truck));
      expect([for (final t in ['Jeep', 'SUV', 'taxi', 'Car']) vehicleKind(t)], everyElement(VehicleKind.car));
      expect([for (final t in ['train', '', null]) vehicleKind(t)], everyElement(VehicleKind.bus));
    });

    test('which frame for which heading', () {
      expect(vehicleFrame(0), (frame: 0, turn: 0.0));
      expect(vehicleFrame(90), (frame: 18, turn: 0.0));
      // Nearly north again, so the first picture, turned one degree back.
      expect(vehicleFrame(359), (frame: 0, turn: -1.0));
      expect(vehicleFrame(92), (frame: 18, turn: 2.0));
      expect(vehicleFrame(93), (frame: 19, turn: -2.0));
    });

    test('size and colour', () {
      expect([for (final z in [10.0, 12.0, 14.9, 15.0, 17.0]) vehicleSizeForZoom(z)], [56, 72, 72, 92, 108]);
      expect(bodyColour('#2563eb'), const Color(0xFF2563EB));
      expect(bodyColour('blue'), isNull);
      expect(bodyColour(null), isNull);
    });
  });

  group('driving', () {
    final start = DateTime.utc(2026, 12, 29, 1);
    VehicleFix fix(double lat, double lon, int second, {double kmh = 30, double? course}) =>
        (latitude: lat, longitude: lon, speedKmh: kmh, course: course, time: start.add(Duration(seconds: second)));

    void drive(VehicleMotion m, int until, {int from = 0, void Function(int ms)? each}) {
      for (var t = from + 16; t <= until; t += 16) {
        m.step(t.toDouble());
        each?.call(t);
      }
    }

    test('goes round a corner exactly like the web portal', () {
      final m = VehicleMotion(fix(27.7, 85.3, 0, course: 0))..push(fix(27.7005, 85.3005, 8, course: 90), 0);
      // Worked out by running the portal's own vehicleMotion.ts.
      const web = {
        1600: (27.700122051460625, 85.30002218831783, 17.129928865551847),
        4800: (27.70035252875105, 85.30017484182771, 42.81977321781153),
        8000: (27.700490181812796, 85.30041663554155, 75.30149906365278),
      };
      drive(m, 10000, each: (t) {
        if (web[t] case (final lat, final lon, final heading)) {
          expect(m.latitude, closeTo(lat, 1e-9));
          expect(m.longitude, closeTo(lon, 1e-9));
          expect(m.heading, closeTo(heading, 1e-6));
        }
      });
      expect(m.isActive, isFalse);
      expect((m.latitude, m.longitude, m.heading), (27.7005, 85.3005, 90.0));
    });

    test('crosses north the short way', () {
      final m = VehicleMotion(fix(27.7, 85.3, 0, course: 350))..push(fix(27.701, 85.3001, 8, course: 10), 0);
      drive(m, 11000, each: (_) => expect(m.heading > 349 || m.heading < 12, isTrue, reason: '${m.heading}'));
      expect(m.heading, 10);
    });

    test('a parked vehicle does not turn when its position drifts', () {
      final m = VehicleMotion(fix(27.7, 85.3, 0, kmh: 0, course: 200))..push(fix(27.7001, 85.3001, 8, kmh: 0, course: 40), 0);
      drive(m, 11000, each: (_) => expect(m.heading, 200));
      expect(m.latitude, 27.7001);
    });

    test('a gap of more than 3 km jumps', () {
      final m = VehicleMotion(fix(27.7, 85.3, 0, course: 0))..push(fix(27.74, 85.3, 8, course: 0), 0);
      expect(m.latitude, 27.74);
      expect(m.isActive, isFalse);
    });

    test('an old position that arrives late is ignored', () {
      final m = VehicleMotion(fix(27.7, 85.3, 20, course: 0))..push(fix(27.701, 85.3, 8, course: 0), 0);
      expect(m.isActive, isFalse);
      expect(m.latitude, 27.7);
    });

    test('without animations, or after being away, it is there at once', () {
      final m = VehicleMotion(fix(27.7, 85.3, 0, course: 0))..push(fix(27.701, 85.3, 8, course: 0), 0, instant: true);
      expect(m.latitude, 27.701);
      m.push(fix(27.702, 85.3, 16, course: 0), 0);
      drive(m, 1000);
      expect(m.latitude, lessThan(27.702));
      m.finish();
      expect((m.latitude, m.isActive), (27.702, false));
    });

    test('without a course it faces the way it drives', () {
      final m = VehicleMotion(fix(27.7, 85.3, 0))..push(fix(27.7, 85.299, 8), 0);
      expect(m.heading, closeTo(270, 0.01));
    });
  });

  group('vehicles on the same spot', () {
    test('two close together are one, two far apart are two', () {
      final groups = groupVehicles(const {'a': Offset(10, 10), 'b': Offset(40, 20), 'c': Offset(200, 10)});
      expect(groups, {'a': ['a', 'b'], 'c': ['c']});
    });

    test('the selected one is shown, as it comes first', () {
      expect(groupVehicles(const {'b': Offset(40, 20), 'a': Offset(10, 10)}), {'b': ['b', 'a']});
    });
  });

  group('beside the school', () {
    const school = Offset(100, 100);
    // Half of 72, and 26.
    const clear = 62.0;

    test('right on top: to the right', () {
      final nudge = nudgeOffSchool(school, school, 72);
      expect(nudge.dx, closeTo(clear * 0.94, 0.01));
      expect(nudge.dy, lessThan(0));
    });

    test('touching: straight away from it, just enough', () {
      expect(nudgeOffSchool(const Offset(100, 140), school, 72), const Offset(0, clear - 40));
    });

    test('clear of it, or no school on the map: stays', () {
      expect(nudgeOffSchool(const Offset(100, 163), school, 72), Offset.zero);
      expect(nudgeOffSchool(school, null, 72), Offset.zero);
    });
  });

  test('status of a vehicle', () {
    final now = DateTime(2026, 12, 29, 12);
    VehicleFix seen(int minutes, double kmh) =>
        (latitude: 27.7, longitude: 85.3, speedKmh: kmh, course: null, time: now.subtract(Duration(minutes: minutes)));
    expect(fleetStatus(seen(5, 20), now), VehicleStatus.moving);
    expect(fleetStatus(seen(1, 0.5), now), VehicleStatus.idle);
    expect(fleetStatus(seen(6, 20), now), VehicleStatus.offline);
    expect(fleetStatus(null, now), VehicleStatus.offline);
  });

  test('when it was last seen, in the calendar the person chose', () {
    final at = DateTime(2026, 12, 28, 19, 7);
    expect(const AppDates(DateFormatPref.bikramSambatWithAd).withTime(at), '13 Poush 2083, 7:07 PM');
    expect(const AppDates(DateFormatPref.bikramSambatWithAd, AppLanguage.nepali).withTime(at), contains('७:०७'));
  });
}
