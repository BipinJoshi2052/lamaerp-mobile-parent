import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

typedef Place = ({double latitude, double longitude});

extension PlaceOnMap on Place {
  LatLng get point => LatLng(latitude, longitude);
}

/// Metres between two places in a straight line. Roads are always longer.
double metresBetween(Place a, Place b) {
  double rad(double degrees) => degrees * math.pi / 180;
  final dLat = rad(b.latitude - a.latitude), dLng = rad(b.longitude - a.longitude);
  final h = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(a.latitude)) * math.cos(rad(b.latitude)) * math.pow(math.sin(dLng / 2), 2);
  return 2 * 6371000 * math.asin(math.sqrt(h));
}

/// Null without a place on the map. One that was never set comes as 0, 0.
Place? placeFrom(Object? json) {
  if (json is! Map) return null;
  final latitude = double.tryParse('${json['latitude']}'), longitude = double.tryParse('${json['longitude']}');
  if (latitude == null || longitude == null || (latitude == 0 && longitude == 0)) return null;
  return (latitude: latitude, longitude: longitude);
}
