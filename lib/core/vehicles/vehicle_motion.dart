import 'dart:math' as math;

/// One GPS position. [course] is in degrees clockwise from north, and not every tracker sends it.
typedef VehicleFix = ({double latitude, double longitude, double speedKmh, double? course, DateTime? time});

const _metresPerDegree = 111320.0;
const _minSeconds = 1.5;
const _maxSeconds = 20.0;

/// Further than this is a lost signal, not a drive: show the new place straight away.
const _jumpMetres = 3000.0;
const _jumpAfterSeconds = 120.0;

/// GPS drift of a parked vehicle must not turn it round.
const _driftMetres = 5.0;
const _standingDriftMetres = 25.0;

/// How quickly it swings round to a new direction, in milliseconds.
const _turnMs = 300.0;

double _rad(double degrees) => degrees * math.pi / 180;
double _normalise(double degrees) => degrees % 360;
double _bearing(double x, double y) => _normalise(math.atan2(x, y) * 180 / math.pi);
double _length(double x, double y) => math.sqrt(x * x + y * y);

/// Shortest signed turn from a to b, -180 to 180.
double turnBetween(double a, double b) => (b - a + 540) % 360 - 180;

/// Metres east and north.
({double x, double y}) _offset(double fromLat, double fromLon, double toLat, double toLon) => (
      x: (toLon - fromLon) * _metresPerDegree * math.cos(_rad(fromLat)),
      y: (toLat - fromLat) * _metresPerDegree,
    );

/// Moves one vehicle on the map smoothly between GPS positions. The same as the web portal's
/// vehicleMotion.ts: keep the two alike.
///
/// Each new position becomes a curve from where the vehicle is drawn now, travelled in the time that
/// really passed. The curve leaves in the current direction and arrives in the one the tracker
/// reported, so the vehicle goes round a corner instead of sliding across it.
class VehicleMotion {
  VehicleMotion(VehicleFix fix)
      : _fix = fix,
        latitude = fix.latitude,
        longitude = fix.longitude,
        heading = _normalise(fix.course ?? 90),
        _targetHeading = _normalise(fix.course ?? 90),
        _facing = fix.course != null;

  double latitude, longitude, heading;
  VehicleFix _fix;
  double _targetHeading;
  _Segment? _segment;
  double? _lastFrame;

  /// False until something says which way it faces.
  bool _facing;

  bool get isActive => _segment != null || turnBetween(heading, _targetHeading).abs() > 0.5;

  /// Gives it the newest position. [now] is in milliseconds, on the same clock as [step]. [instant]
  /// skips the drive.
  void push(VehicleFix fix, double now, {bool instant = false}) {
    final before = _fix.time, after = fix.time;
    final seconds = before == null || after == null ? 0.0 : after.difference(before).inMilliseconds / 1000;
    if (seconds < 0) return; // An older position that arrived late.
    final same = fix.latitude == _fix.latitude && fix.longitude == _fix.longitude;
    _fix = fix;
    if (same) {
      if (instant) finish();
      return;
    }

    final (:x, :y) = _offset(latitude, longitude, fix.latitude, fix.longitude);
    final distance = _length(x, y);
    final bearing = _bearing(x, y);
    final knots = fix.speedKmh / 1.852;
    final drifted = distance < (knots > 0.5 ? _driftMetres : _standingDriftMetres);
    // The reported course only means something while moving, and must roughly agree with the drive.
    final reported = fix.course;
    final course =
        reported != null && knots > 1 && turnBetween(bearing, reported).abs() < 100 ? _normalise(reported) : bearing;

    if (!_facing && !drifted) {
      _facing = true;
      heading = _targetHeading = bearing;
    }

    if (instant || distance > _jumpMetres || (seconds > _jumpAfterSeconds && distance > 300)) {
      _segment = null;
      latitude = fix.latitude;
      longitude = fix.longitude;
      if (!drifted) heading = _targetHeading = course;
      return;
    }

    final start = turnBetween(heading, bearing).abs() < 100 && !drifted ? heading : bearing;
    final end = drifted ? bearing : course;
    _segment = _Segment(
      fromLat: latitude,
      fromLon: longitude,
      to: fix,
      x: x,
      y: y,
      startX: math.sin(_rad(start)) * distance,
      startY: math.cos(_rad(start)) * distance,
      endX: math.sin(_rad(end)) * distance,
      endY: math.cos(_rad(end)) * distance,
      startedAt: now,
      // One extra second covers the wait until the next answer shows the next position.
      duration: (seconds + 1).clamp(_minSeconds, _maxSeconds) * 1000,
      endHeading: drifted ? null : course,
    );
  }

  /// Moves on to [now].
  void step(double now) {
    final last = _lastFrame;
    final frame = last == null ? 16.0 : math.min(100.0, now - last);
    _lastFrame = now;
    final s = _segment;
    if (s != null) {
      final t = ((now - s.startedAt) / s.duration).clamp(0.0, 1.0);
      if (t >= 1) {
        _arrive(s);
      } else {
        // A cubic Hermite curve and its direction.
        final t2 = t * t, t3 = t2 * t;
        final a = t3 - 2 * t2 + t, b = -2 * t3 + 3 * t2, c = t3 - t2;
        final x = a * s.startX + b * s.x + c * s.endX;
        final y = a * s.startY + b * s.y + c * s.endY;
        latitude = s.fromLat + y / _metresPerDegree;
        longitude = s.fromLon + x / (_metresPerDegree * math.cos(_rad(s.fromLat)));
        if (s.endHeading != null) {
          final da = 3 * t2 - 4 * t + 1, db = -6 * t2 + 6 * t, dc = 3 * t2 - 2 * t;
          final dx = da * s.startX + db * s.x + dc * s.endX;
          final dy = da * s.startY + db * s.y + dc * s.endY;
          if (_length(dx, dy) > 0.5) _targetHeading = _bearing(dx, dy);
        }
      }
    }
    final turn = turnBetween(heading, _targetHeading);
    heading = turn.abs() <= 0.5 ? _targetHeading : _normalise(heading + turn * (1 - math.exp(-frame / _turnMs)));
    if (!isActive) _lastFrame = null;
  }

  /// Straight to the newest position, for coming back to the app.
  void finish() {
    final s = _segment;
    if (s != null) _arrive(s);
    heading = _targetHeading;
    _lastFrame = null;
  }

  void _arrive(_Segment s) {
    latitude = s.to.latitude;
    longitude = s.to.longitude;
    _targetHeading = s.endHeading ?? _targetHeading;
    _segment = null;
  }
}

class _Segment {
  final double fromLat, fromLon;
  final VehicleFix to;

  /// Metres east and north of the start.
  final double x, y;
  final double startX, startY, endX, endY, startedAt, duration;
  final double? endHeading;
  const _Segment({
    required this.fromLat,
    required this.fromLon,
    required this.to,
    required this.x,
    required this.y,
    required this.startX,
    required this.startY,
    required this.endX,
    required this.endY,
    required this.startedAt,
    required this.duration,
    required this.endHeading,
  });
}
