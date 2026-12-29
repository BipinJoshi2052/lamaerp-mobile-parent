import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../l10n/l10n.dart';
import '../config/app_kind.dart';
import '../network/providers.dart';
import 'place.dart';
import 'vehicle_motion.dart';
import 'vehicle_spots.dart';
import 'vehicle_sprite.dart';

/// Off in tests, where there is no internet to fetch the map from.
final mapPicturesProvider = Provider<bool>((ref) => true);

/// The school's own place on the map (Settings, Organization). Null when it isn't set.
final schoolPlaceProvider = FutureProvider<Place?>((ref) async {
  final result = await ref.watch(apiClientProvider).get<Place?>('/api/configuration/organization', fromData: placeFrom);
  return result.data;
});

enum VehicleStatus {
  moving(Color(0xFF15803D)),
  idle(Color(0xFFB45309)),
  offline(Color(0xFF6B7280));

  /// Of the name under the vehicle.
  final Color colour;
  const VehicleStatus(this.colour);
}

/// One vehicle with a known position.
class MapVehicle {
  final String id, name;
  final String? type, colour;
  final VehicleFix fix;
  final VehicleStatus status;
  const MapVehicle({
    required this.id,
    required this.name,
    required this.type,
    required this.colour,
    required this.fix,
    required this.status,
  });
}

/// A map with vehicles that drive from one position to the next. Used by the parents' bus page and by
/// the staff app's fleet page. Give it a GlobalKey to call [VehicleMapState.follow] and [VehicleMapState.fit].
class VehicleMap extends ConsumerStatefulWidget {
  final List<MapVehicle> vehicles;

  /// What has to be in view at first.
  final List<LatLng> startWith;

  /// The vehicle to keep in view at first. See [VehicleMapState.follow].
  final String? followFirst;

  /// Always drawn on top, and never hidden behind another one on the same spot.
  final String? selected;

  /// Other things on the map, drawn under the vehicles.
  final List<Marker> markers;

  /// Draws vehicles on the same spot as one, with a number.
  final bool groups;
  final ValueChanged<String>? onTap;
  const VehicleMap({
    super.key,
    required this.vehicles,
    required this.startWith,
    this.followFirst,
    this.selected,
    this.markers = const [],
    this.groups = false,
    this.onTap,
  });

  @override
  ConsumerState<VehicleMap> createState() => VehicleMapState();
}

/// A vehicle and where it is drawn right now. Tells only its own marker when it moves.
class _Driving extends ChangeNotifier {
  final VehicleMotion motion;
  _Driving(VehicleFix fix) : motion = VehicleMotion(fix);

  LatLng get point => LatLng(motion.latitude, motion.longitude);
  void moved() => notifyListeners();
}

class VehicleMapState extends ConsumerState<VehicleMap> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const _maxZoom = 18.0;

  final _map = MapController();
  final _driving = <String, _Driving>{};

  /// Goes up when vehicles may have driven into or out of each other's spot.
  final _regroup = ValueNotifier(0);
  late final Ticker _ticker;

  /// Milliseconds that the ticker has run. It stands still while nothing moves.
  double _clock = 0;
  Duration _lastTick = Duration.zero;
  double _groupedAt = 0, _followedAt = 0;
  bool _ready = false, _inBackground = false;

  /// The app was away: what comes next is shown at once instead of being driven to.
  bool _jump = false;

  String? _following;

  /// How far from the middle the followed vehicle may get, as a part of the map's size.
  double _followWithin = 0.2;
  ({LatLng from, LatLng to, double startedAt})? _pan;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker(_tick);
    _following = widget.followFirst;
    // Something else is in view too, so the vehicle doesn't need to be in the middle.
    _followWithin = widget.startWith.length > 1 ? 0.42 : 0.2;
    for (final v in widget.vehicles) {
      _driving[v.id] = _Driving(v.fix);
    }
  }

  @override
  void didUpdateWidget(VehicleMap old) {
    super.didUpdateWidget(old);
    final instant = _jump || _inBackground || MediaQuery.disableAnimationsOf(context);
    final before = {for (final v in old.vehicles) v.id: v.fix};
    if (widget.vehicles.any((v) => v.fix != before[v.id])) _jump = false;
    final ids = {for (final v in widget.vehicles) v.id};
    for (final id in _driving.keys.where((id) => !ids.contains(id)).toList()) {
      // Its marker still listens until this frame is built.
      final gone = _driving.remove(id)!;
      WidgetsBinding.instance.addPostFrameCallback((_) => gone.dispose());
    }
    for (final v in widget.vehicles) {
      final driving = _driving[v.id];
      if (driving == null) {
        _driving[v.id] = _Driving(v.fix);
      } else {
        driving.motion.push(v.fix, _clock, instant: instant);
      }
    }
    _start();
    // Not while the page is being built: following can move the map.
    if (instant) WidgetsBinding.instance.addPostFrameCallback((_) => _keepInView());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _inBackground = false;
    } else if (state == AppLifecycleState.hidden || state == AppLifecycleState.paused) {
      _inBackground = _jump = true;
      _ticker.stop();
      for (final d in _driving.values) {
        d.motion.finish();
        d.moved();
      }
      _pan = null;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    for (final d in _driving.values) {
      d.dispose();
    }
    _regroup.dispose();
    _map.dispose();
    super.dispose();
  }

  void _start() {
    if (_ticker.isActive || _inBackground) return;
    if (_pan == null && !_driving.values.any((d) => d.motion.isActive)) return;
    _lastTick = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    _clock += (elapsed - _lastTick).inMicroseconds / 1000;
    _lastTick = elapsed;
    var busy = false;
    for (final d in _driving.values) {
      if (!d.motion.isActive) continue;
      d.motion.step(_clock);
      d.moved();
      busy = true;
    }
    if (_clock - _followedAt > 1000) _keepInView();
    if (_pan case final pan?) {
      final t = ((_clock - pan.startedAt) / 800).clamp(0.0, 1.0);
      final eased = Curves.easeOut.transform(t);
      _pan = t < 1 ? pan : null;
      _map.move(
        LatLng(
          pan.from.latitude + (pan.to.latitude - pan.from.latitude) * eased,
          pan.from.longitude + (pan.to.longitude - pan.from.longitude) * eased,
        ),
        _map.camera.zoom,
      );
      busy = true;
    }
    if (_clock - _groupedAt > 500 || !busy) {
      _groupedAt = _clock;
      _regroup.value++;
    }
    if (!busy) _ticker.stop();
  }

  /// Keeps [id] in view until the map is dragged. [within] is how far from the middle it may get.
  void follow(String id, {double within = 0.2}) {
    _following = id;
    _followWithin = within;
    _keepInView();
  }

  void stopFollowing() => _following = null;

  void _keepInView() {
    _followedAt = _clock;
    final d = _driving[_following];
    if (d == null || !mounted || !_ready || _pan != null) return;
    final camera = _map.camera;
    final size = camera.nonRotatedSize;
    final off = camera.latLngToScreenOffset(d.point) - size.center(Offset.zero);
    if (off.dx.abs() <= size.width * _followWithin && off.dy.abs() <= size.height * _followWithin) return;
    if (_inBackground || MediaQuery.disableAnimationsOf(context)) {
      _map.move(d.point, camera.zoom);
    } else {
      _pan = (from: camera.center, to: d.point, startedAt: _clock);
      _start();
    }
  }

  /// Brings all of [places] into view.
  void fit(List<LatLng> places) {
    _pan = null;
    if (places.isEmpty || !_ready) return;
    final close = _areClose(places);
    // Almost the same spot: there is nothing to fit.
    if (close) {
      _map.move(places.first, 16);
    } else {
      _map.fitCamera(_cameraFor(places));
    }
  }

  static bool _areClose(List<LatLng> places) {
    final bounds = LatLngBounds.fromPoints(places);
    return const Distance().distance(bounds.southWest, bounds.northEast) < 100;
  }

  /// More room on the right, so nothing ends up under the buttons.
  static CameraFit _cameraFor(List<LatLng> places) =>
      CameraFit.coordinates(coordinates: places, padding: const EdgeInsets.fromLTRB(48, 56, 76, 56), maxZoom: 16);

  void _tapped(List<String> members) {
    final onTap = widget.onTap;
    if (onTap == null) return;
    if (members.length < 2) {
      onTap(members.first);
      return;
    }
    if (_map.camera.zoom < _maxZoom - 0.01) {
      // Zoom in until they come apart.
      _following = null;
      _pan = null;
      final points = [for (final id in members) ?_driving[id]?.point];
      final bounds = LatLngBounds.fromPoints(points);
      if (const Distance().distance(bounds.southWest, bounds.northEast) < 5) {
        _map.move(points.first, _maxZoom);
      } else {
        _map.fitCamera(CameraFit.coordinates(coordinates: points, padding: const EdgeInsets.all(80), maxZoom: _maxZoom));
      }
      return;
    }
    // Really on the same spot: every tap opens the next one. In the order of the list, which stays the
    // same whoever is on top, so that each of them gets its turn.
    final inOrder = [for (final v in widget.vehicles) if (members.contains(v.id)) v.id];
    onTap(inOrder[(inOrder.indexOf(widget.selected ?? '') + 1) % inOrder.length]);
  }

  void _onMapEvent(MapEvent event) {
    switch (event.source) {
      case MapEventSource.dragStart || MapEventSource.onDrag:
        _following = null;
        _pan = null;
      case MapEventSource.multiFingerGestureStart || MapEventSource.onMultiFinger || MapEventSource.doubleTap:
        _pan = null;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final school = ref.watch(schoolPlaceProvider).maybeWhen(data: (p) => p, orElse: () => null);
    final start = widget.startWith;
    return FlutterMap(
      mapController: _map,
      options: MapOptions(
        initialCenter: start.first,
        initialZoom: 15,
        initialCameraFit: _areClose(start) ? null : _cameraFor(start),
        maxZoom: _maxZoom,
        interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
        onMapReady: () => _ready = true,
        onMapEvent: _onMapEvent,
      ),
      children: [
        if (ref.watch(mapPicturesProvider))
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName:
                AppInfo.isStaff ? 'np.com.softwaresharktech.lamaerp_staff' : 'np.com.softwaresharktech.lamaerp_mobile_parent',
            maxNativeZoom: 19,
          ),
        MarkerLayer(
          markers: [
            if (school != null)
              Marker(
                point: school.point,
                width: 40,
                height: 40,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF076B38),
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: Icon(Icons.school_rounded, size: 20, color: Colors.white, semanticLabel: l10n.schoolOnMap),
                ),
              ),
            ...widget.markers,
          ],
        ),
        _VehicleLayer(
          vehicles: widget.vehicles,
          driving: _driving,
          regroup: _regroup,
          selected: widget.selected,
          school: school,
          groups: widget.groups,
          onTap: widget.onTap == null ? null : _tapped,
        ),
        // OpenStreetMap asks for this wherever its map is shown.
        const SimpleAttributionWidget(source: Text('OpenStreetMap contributors', style: TextStyle(fontSize: 12))),
      ],
    );
  }
}

/// Works out who is drawn where. That happens when the map moves or [regroup] says so; in between, each
/// marker moves by itself.
class _VehicleLayer extends StatelessWidget {
  final List<MapVehicle> vehicles;
  final Map<String, _Driving> driving;
  final Listenable regroup;
  final String? selected;
  final Place? school;
  final bool groups;
  final ValueChanged<List<String>>? onTap;
  const _VehicleLayer({
    required this.vehicles,
    required this.driving,
    required this.regroup,
    required this.selected,
    required this.school,
    required this.groups,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    final size = vehicleSizeForZoom(camera.zoom);
    final school = this.school;
    final schoolAt = school == null ? null : camera.latLngToScreenOffset(school.point);
    // The selected one first: it is the one shown on its spot.
    final ordered = [...vehicles.where((v) => v.id == selected), ...vehicles.where((v) => v.id != selected)];
    return ListenableBuilder(
      listenable: regroup,
      builder: (context, _) {
        final spots = {for (final v in ordered) v.id: camera.latLngToScreenOffset(driving[v.id]!.point)};
        final shown = groups ? groupVehicles(spots) : {for (final id in spots.keys) id: [id]};
        final inView = (Offset.zero & camera.nonRotatedSize).inflate(size);
        return Stack(
          children: [
            // Last is on top.
            for (final v in ordered.reversed)
              if (shown[v.id] case final members? when inView.contains(spots[v.id]!))
                Positioned(
                  key: ValueKey(v.id),
                  left: 0,
                  top: 0,
                  child: _VehicleMarker(
                    vehicle: v,
                    driving: driving[v.id]!,
                    camera: camera,
                    size: size,
                    nudge: nudgeOffSchool(spots[v.id]!, schoolAt, size),
                    count: members.length,
                    onTap: onTap == null ? null : () => onTap!(members),
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _VehicleMarker extends ConsumerWidget {
  final MapVehicle vehicle;
  final _Driving driving;
  final MapCamera camera;
  final double size;

  /// How far it is drawn from its real place, to stay clear of the school's icon.
  final Offset nudge;

  /// How many vehicles are on this spot, this one included.
  final int count;
  final VoidCallback? onTap;
  const _VehicleMarker({
    required this.vehicle,
    required this.driving,
    required this.camera,
    required this.size,
    required this.nudge,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colour = bodyColour(vehicle.colour);
    final pictures = vehiclePictures(ref, vehicleKind(vehicle.type), painted: colour != null);
    final faded = vehicle.status == VehicleStatus.offline;
    // Room for the longest name on both sides. The middle is the vehicle's place.
    // More when it is drawn aside, as it can only be tapped inside this box.
    final aside = nudge == Offset.zero ? 0.0 : 180.0;
    final box = Size(math.max(160, size) + aside, size * 2 + aside);
    final middle = box.center(Offset.zero);
    const shadow = [BoxShadow(color: Color(0x40000000), blurRadius: 6, offset: Offset(0, 2))];

    final picture = ListenableBuilder(
      listenable: driving,
      builder: (context, _) => pictures == null
          ? Icon(Icons.directions_bus_rounded, size: size * 0.5, color: vehicle.status.colour)
          : CustomPaint(
              size: Size.square(size),
              painter: VehiclePainter(pictures: pictures, heading: driving.motion.heading, colour: colour, faded: faded),
            ),
    );
    final body = Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fromRect(
          rect: Rect.fromCenter(center: middle, width: size, height: size),
          child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: picture),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: middle.dy + size * 0.4,
          child: Center(
            child: GestureDetector(
              onTap: onTap,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 150),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(color: vehicle.status.colour, borderRadius: BorderRadius.circular(99), boxShadow: shadow),
                child: Text(
                  vehicle.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(color: Colors.white, fontSize: 11, height: 1.3, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ),
        if (count > 1)
          Positioned(
            left: middle.dx + size * 0.22,
            top: middle.dy - size * 0.42,
            child: IgnorePointer(
              child: Container(
                height: 24,
                constraints: const BoxConstraints(minWidth: 24),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _dark,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: shadow,
                ),
                child: Text(
                  '$count',
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(color: Colors.white, fontSize: 12, height: 1, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
      ],
    );
    final marker = TweenAnimationBuilder<Offset>(
      tween: Tween(end: nudge),
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      child: body,
      builder: (context, nudge, body) => Stack(
        clipBehavior: Clip.none,
        children: [
          if (nudge.distance > 0.5) Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _TetherPainter(nudge)))),
          Transform.translate(offset: nudge, child: body),
        ],
      ),
    );
    return ListenableBuilder(
      listenable: driving,
      child: Semantics(
        container: true,
        button: onTap != null,
        label: count > 1 ? '${vehicle.name}, ${context.l10n.vehiclesHere('$count')}' : vehicle.name,
        excludeSemantics: true,
        onTap: onTap,
        child: RepaintBoundary(child: SizedBox.fromSize(size: box, child: marker)),
      ),
      builder: (context, child) =>
          Transform.translate(offset: camera.latLngToScreenOffset(driving.point) - middle, child: child),
    );
  }
}

const _dark = Color(0xFF0F172A);

/// A dot where the vehicle really is, and a dashed line towards where it is drawn.
class _TetherPainter extends CustomPainter {
  final Offset nudge;
  const _TetherPainter(this.nudge);

  @override
  bool shouldRepaint(_TetherPainter old) => old.nudge != nudge;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    final line = Paint()
      ..color = _dark.withValues(alpha: 0.55)
      ..strokeWidth = 2;
    final direction = nudge / nudge.distance, length = nudge.distance * 0.7;
    for (var at = 0.0; at < length; at += 6) {
      canvas.drawLine(direction * at, direction * math.min(at + 3, length), line);
    }
    canvas.drawCircle(Offset.zero, 6, Paint()..color = Colors.white);
    canvas.drawCircle(Offset.zero, 5, Paint()..color = _dark);
  }
}

