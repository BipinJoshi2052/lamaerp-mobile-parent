import 'dart:ui';

/// Vehicles closer together than this on the screen are drawn as one.
const _groupWithin = 40.0;

/// Which vehicles are drawn, each with everyone it stands for (itself first). [spots] is in order of
/// importance: the first one on a spot is the one shown.
Map<String, List<String>> groupVehicles(Map<String, Offset> spots) {
  final groups = <String, List<String>>{};
  final taken = <String>{};
  for (final MapEntry(key: id, value: at) in spots.entries) {
    if (!taken.add(id)) continue;
    groups[id] = [
      id,
      for (final MapEntry(key: other, value: there) in spots.entries)
        if (!taken.contains(other) && (at - there).distance <= _groupWithin && taken.add(other)) other,
    ];
  }
  return groups;
}

/// How far to move a vehicle that is on or touching the school's icon, so neither hides the other.
/// Zero when it is clear of it.
Offset nudgeOffSchool(Offset vehicle, Offset? school, double size) {
  if (school == null) return Offset.zero;
  final clear = size * 0.5 + 26; // Half the vehicle, half the icon and a gap.
  final away = vehicle - school;
  final distance = away.distance;
  if (distance >= clear) return Offset.zero;
  // Straight away from the icon, or to the right when it is right on top.
  final direction = distance < 3 ? const Offset(0.94, -0.34) : away / distance;
  return direction * (clear - distance);
}
