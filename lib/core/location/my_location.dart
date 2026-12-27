import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../l10n/l10n.dart';

enum LocationProblem { switchedOff, refused, blocked, notFound }

/// Where this phone is, or why that isn't known.
class MyLocation {
  final double latitude, longitude;
  final LocationProblem? problem;
  const MyLocation.at(this.latitude, this.longitude) : problem = null;
  const MyLocation.unknown(LocationProblem this.problem)
      : latitude = 0,
        longitude = 0;
}

/// Looks once, asking for permission the first time. The place is only drawn on the map: it isn't
/// saved or sent to the school. Tests replace this, as they have no phone to ask.
final findMeProvider = Provider<Future<MyLocation> Function()>((ref) => _findMe);

Future<MyLocation> _findMe() async {
  try {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.deniedForever) return const MyLocation.unknown(LocationProblem.blocked);
    if (permission != LocationPermission.whileInUse && permission != LocationPermission.always) {
      return const MyLocation.unknown(LocationProblem.refused);
    }
    if (!await Geolocator.isLocationServiceEnabled()) return const MyLocation.unknown(LocationProblem.switchedOff);
    final here = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 20)),
    );
    return MyLocation.at(here.latitude, here.longitude);
  } on LocationServiceDisabledException {
    return const MyLocation.unknown(LocationProblem.switchedOff);
  } catch (_) {
    // Usually no signal in time, such as deep inside a building.
    return const MyLocation.unknown(LocationProblem.notFound);
  }
}

/// Says what went wrong, with a way to the phone's settings when the fix is there.
SnackBar locationProblemMessage(AppLocalizations l10n, LocationProblem problem) => SnackBar(
      showCloseIcon: true,
      content: Text(switch (problem) {
        LocationProblem.switchedOff => l10n.locationOff,
        LocationProblem.refused => l10n.locationRefused,
        LocationProblem.blocked => l10n.locationBlocked,
        LocationProblem.notFound => l10n.locationNotFound,
      }),
      action: switch (problem) {
        LocationProblem.switchedOff => SnackBarAction(label: l10n.settings, onPressed: Geolocator.openLocationSettings),
        LocationProblem.blocked => SnackBarAction(label: l10n.settings, onPressed: Geolocator.openAppSettings),
        _ => null,
      },
    );
