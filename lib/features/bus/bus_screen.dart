import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../core/dates/app_dates.dart';
import '../../core/location/my_location.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/l10n.dart';
import '../home/application/home_providers.dart';
import '../home/data/guardian_student.dart';
import '../home/presentation/children_page.dart';
import '../home/presentation/person_avatar.dart';
import 'bus_data.dart';

/// "Moving, 32 km/h", or why there is no such answer.
String busStatus(AppLocalizations l10n, AppDates dates, StudentBus info, Bus bus, DateTime now) {
  if (!info.trackingConfigured || !bus.hasTracker) return l10n.busNoTracker;
  final minutes = bus.minutesOld(now);
  if (bus.isLive(now)) return bus.isMoving ? l10n.busMoving(dates.digits(bus.speedKmh!.round())) : l10n.busStopped;
  if (bus.place == null || minutes == null) return l10n.busNoLocation;
  if (minutes < 60) return l10n.busSeenMinutes(dates.digits(minutes));
  return minutes < 60 * 24 ? l10n.busSeenHours(dates.digits(minutes ~/ 60)) : l10n.busSeenOn(dates.short(bus.seenAt!));
}

/// "About 2.1 km from Chabahil", while the position is live and the stop is on the map.
String? distanceToStop(AppLocalizations l10n, AppDates dates, StudentBus info, Bus bus, DateTime now) {
  final place = bus.place, stop = info.stop;
  if (place == null || stop == null || !bus.isLive(now)) return null;
  final metres = metresBetween(place, stop);
  final distance = metres < 1000
      ? l10n.metres(dates.digits((metres / 50).round() * 50))
      : l10n.kilometres(dates.digits((metres / 1000).toStringAsFixed(1)));
  return l10n.distanceFrom(distance, info.stopName ?? l10n.busStop);
}

/// Where the school bus is.
class BusScreen extends ConsumerWidget {
  const BusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(isShowingAllProvider);
    return _KeepsAsking(
      child: ChildrenPage(
        title: context.l10n.schoolBus,
        onRefresh: () => ref.invalidate(studentBusProvider),
        builder: (children) => [
          for (final child in children)
            if (all)
              Padding(padding: const EdgeInsets.only(bottom: 14), child: _ChildLine(child: child))
            else
              _ChildBus(child: child),
        ],
      ),
    );
  }
}

/// Asks where the bus is every few seconds, but only while [child] is the page on screen.
class _KeepsAsking extends ConsumerStatefulWidget {
  final Widget child;
  const _KeepsAsking({required this.child});

  @override
  ConsumerState<_KeepsAsking> createState() => _KeepsAskingState();
}

class _KeepsAskingState extends ConsumerState<_KeepsAsking> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) {
      final state = WidgetsBinding.instance.lifecycleState;
      final inFront = state == null || state == AppLifecycleState.resumed;
      if (mounted && inFront && (ModalRoute.of(context)?.isCurrent ?? true)) ref.invalidate(studentBusProvider);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The map on the whole screen, with how the bus is doing underneath.
class _BusMapPage extends ConsumerWidget {
  final String studentUserId;

  /// Where the parent is, when they had already asked for it on the page before.
  final LatLng? me;
  const _BusMapPage({required this.studentUserId, required this.me});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final now = DateTime.now();
    final info = ref.watch(studentBusProvider(studentUserId)).maybeWhen(skipError: true, data: (d) => d, orElse: () => null);
    final onMap = [...?info?.buses.where((b) => b.place != null)];
    return _KeepsAsking(
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: onMap.isEmpty
                        ? Center(child: Text(l10n.busNoLocation))
                        : _BusMap(buses: onMap, stop: info?.stop, me: me),
                  ),
                  Positioned(
                    top: MediaQuery.paddingOf(context).top + 10,
                    left: 10,
                    child: CircleButton(
                      icon: Icons.chevron_left_rounded,
                      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ),
            if (info != null)
              Material(
                color: AppColors.surface,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final bus in onMap) ...[
                          Text(
                            '${bus.name}: ${busStatus(l10n, dates, info, bus, now)}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: bus.isLive(now) ? AppColors.success : AppColors.textSecondary,
                            ),
                          ),
                          if (distanceToStop(l10n, dates, info, bus, now) case final distance?) Text(distance),
                        ],
                        if (info.trackingConfigured && !info.trackingAvailable)
                          Text(l10n.busTrackingDown, style: TextStyle(color: AppColors.warning)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChildLine extends ConsumerWidget {
  final GuardianStudent child;
  const _ChildLine({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final now = DateTime.now();
    Widget line(String text) => Text(text, style: TextStyle(fontSize: 14, color: AppColors.textSecondary));
    return SoftCard(
      onTap: () => selectChild(ref, child),
      child: Row(
        children: [
          ChildAvatar(child: child, radius: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(child.studentName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ref.watch(studentBusProvider(child.studentUserId)).when(
                      skipError: true,
                      data: (info) {
                        if (info == null) return line(l10n.notOnBus);
                        final bus = info.buses.firstOrNull;
                        return line(bus == null ? info.routeName : '${bus.name}: ${busStatus(l10n, dates, info, bus, now)}');
                      },
                      loading: () => const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
                      error: (e, st) => line(l10n.loadBusFailed),
                    ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        ],
      ),
    );
  }
}

class _ChildBus extends ConsumerWidget {
  final GuardianStudent child;
  const _ChildBus({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ref.watch(studentBusProvider(child.studentUserId)).when(
          // One missed answer in between shouldn't take the map away.
          skipError: true,
          data: (info) {
            if (info == null) return EmptyNote(l10n.notOnBusHelp);
            final onMap = info.buses.where((b) => b.place != null).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HeroCard(
                  children: [
                    HeroFigure(label: l10n.busRoute, value: info.routeName),
                    if (info.stopName != null) ...[
                      const SizedBox(height: 12),
                      HeroFigure(label: l10n.busStop, value: info.stopName!),
                    ],
                  ],
                ),
                if (info.trackingConfigured && !info.trackingAvailable) ...[
                  const SizedBox(height: 14),
                  SoftCard(child: Text(l10n.busTrackingDown, style: TextStyle(color: AppColors.warning, height: 1.4))),
                ],
                if (onMap.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  // A new map for each child, so it opens on that child's bus.
                  _BusMap(
                    key: ValueKey(child.studentUserId),
                    buses: onMap,
                    stop: info.stop,
                    onFullScreen: (me) => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => _BusMapPage(studentUserId: child.studentUserId, me: me)),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                if (info.buses.isEmpty) EmptyNote(l10n.noBusOnRoute),
                for (final bus in info.buses)
                  Padding(padding: const EdgeInsets.only(bottom: 12), child: _BusCard(info: info, bus: bus)),
              ],
            );
          },
          loading: () => const LoadingBlock(),
          error: (e, st) => ErrorRetry(
            title: l10n.loadBusFailed,
            error: e,
            onRetry: () => ref.invalidate(studentBusProvider(child.studentUserId)),
          ),
        );
  }
}

class _BusCard extends ConsumerWidget {
  final StudentBus info;
  final Bus bus;
  const _BusCard({required this.info, required this.bus});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final now = DateTime.now();
    final live = bus.isLive(now);
    final distance = distanceToStop(l10n, dates, info, bus, now);
    final driverName = bus.driverName, driverPhone = bus.driverPhone;
    return SoftCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: live ? AppColors.successBg : AppColors.tileGray, borderRadius: BorderRadius.circular(14)),
            child: Icon(Icons.directions_bus_rounded, color: live ? AppColors.success : AppColors.textSecondary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [bus.name, ?bus.numberPlate].join(', '),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                Text(
                  busStatus(l10n, dates, info, bus, now),
                  style: TextStyle(fontWeight: FontWeight.w600, color: live ? AppColors.success : AppColors.textSecondary),
                ),
                if (distance != null) ...[
                  const SizedBox(height: 4),
                  Text(distance),
                  Text(l10n.straightLine, style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                ],
                if (driverName != null || driverPhone != null) ...[
                  const SizedBox(height: 8),
                  Text(l10n.busDriver, style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                  // Can be selected, to copy the number.
                  SelectableText([?driverName, ?driverPhone].join(', ')),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _Focus { bus, me }

class _BusMap extends ConsumerStatefulWidget {
  final List<Bus> buses;
  final Place? stop;
  final LatLng? me;

  /// Opens the same map on the whole screen. Null when it already is.
  final void Function(LatLng? me)? onFullScreen;
  const _BusMap({super.key, required this.buses, required this.stop, this.me, this.onFullScreen});

  @override
  ConsumerState<_BusMap> createState() => _BusMapState();
}

class _BusMapState extends ConsumerState<_BusMap> {
  final _map = MapController();
  late LatLng? _me = widget.me;
  bool _looking = false;

  static LatLng _point(Place p) => LatLng(p.latitude, p.longitude);

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  /// Which button last brought everything into view. Tapping it again goes close to just that one,
  /// which helps when the parent and the bus are far apart.
  _Focus? _shown;

  void _show(_Focus focus) {
    final me = _me;
    final buses = [for (final bus in widget.buses) _point(bus.place!)];
    final close = me != null && _shown == focus;
    _shown = close ? null : focus;
    _fit(switch ((close, focus)) {
      (true, _Focus.me) => [me!],
      (true, _Focus.bus) => buses,
      _ => [...buses, ?me],
    });
  }

  void _fit(List<LatLng> places) {
    final bounds = LatLngBounds.fromPoints(places);
    // Almost the same spot: there is nothing to fit.
    if (const Distance().distance(bounds.southWest, bounds.northEast) < 100) {
      _map.move(places.first, 16);
    } else {
      // More room on the right, so nothing ends up under the buttons.
      _map.fitCamera(CameraFit.coordinates(coordinates: places, padding: const EdgeInsets.fromLTRB(40, 48, 76, 48), maxZoom: 16));
    }
  }

  Future<void> _showMe() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    setState(() => _looking = true);
    final here = await ref.read(findMeProvider)();
    if (!mounted) return;
    final problem = here.problem;
    setState(() {
      _looking = false;
      if (problem == null) _me = LatLng(here.latitude, here.longitude);
    });
    if (problem == null) {
      _show(_Focus.me);
    } else {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(locationProblemMessage(l10n, problem));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stop = widget.stop, me = _me;
    final first = widget.buses.first.place!;
    // Both in view at first, unless they are so close together that there is nothing to fit.
    final fitBoth = stop != null && metresBetween(first, stop) > 100;
    final openFull = widget.onFullScreen;
    final map = Stack(
      children: [
        FlutterMap(
          mapController: _map,
          options: MapOptions(
            initialCenter: _point(first),
            initialZoom: 15,
            initialCameraFit: fitBoth
                ? CameraFit.coordinates(coordinates: [_point(first), _point(stop)], padding: const EdgeInsets.all(56), maxZoom: 16)
                : null,
            maxZoom: 18,
            interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
          ),
          children: [
            if (ref.watch(mapPicturesProvider))
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'np.com.softwaresharktech.lamaerp_mobile_parent',
                maxNativeZoom: 19,
              ),
            MarkerLayer(
              markers: [
                if (stop != null)
                  Marker(
                    point: _point(stop),
                    width: 40,
                    height: 40,
                    alignment: Alignment.topCenter,
                    child: Icon(Icons.location_on, size: 40, color: const Color(0xFFD61F26), semanticLabel: l10n.busStop),
                  ),
                if (me != null)
                  Marker(
                    point: me,
                    width: 24,
                    height: 24,
                    child: Semantics(
                      container: true,
                      label: l10n.youAreHere,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF1A73E8),
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 6)],
                        ),
                      ),
                    ),
                  ),
                for (final bus in widget.buses)
                  Marker(
                    point: _point(bus.place!),
                    width: 46,
                    height: 46,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: bus.isLive(DateTime.now()) ? AppColors.accent : Colors.grey,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: Icon(Icons.directions_bus_rounded, size: 24, color: AppColors.onAccent, semanticLabel: bus.name),
                    ),
                  ),
              ],
            ),
            // OpenStreetMap asks for this wherever its map is shown.
            const SimpleAttributionWidget(source: Text('OpenStreetMap contributors', style: TextStyle(fontSize: 12))),
          ],
        ),
        Positioned(
          top: openFull == null ? MediaQuery.paddingOf(context).top + 10 : 10,
          right: 10,
          child: Column(
            children: [
              if (openFull != null) ...[
                CircleButton(icon: Icons.open_in_full_rounded, tooltip: l10n.fullScreenMap, onPressed: () => openFull(_me)),
                const SizedBox(height: 10),
              ],
              CircleButton(icon: Icons.directions_bus_rounded, tooltip: l10n.showBus, onPressed: () => _show(_Focus.bus)),
              const SizedBox(height: 10),
              if (_looking)
                Container(
                  width: 48,
                  height: 48,
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
                  child: CircularProgressIndicator(strokeWidth: 2.5, semanticsLabel: l10n.showMe),
                )
              else
                CircleButton(icon: Icons.my_location_rounded, tooltip: l10n.showMe, onPressed: _showMe),
            ],
          ),
        ),
      ],
    );
    if (openFull == null) return map;
    return ClipRRect(borderRadius: BorderRadius.circular(20), child: SizedBox(height: 320, child: map));
  }
}
