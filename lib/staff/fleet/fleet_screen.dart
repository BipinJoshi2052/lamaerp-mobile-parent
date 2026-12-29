import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../core/dates/app_dates.dart';
import '../../core/files/attachments.dart';
import '../../core/theme/app_colors.dart';
import '../../core/vehicles/keeps_asking.dart';
import '../../core/vehicles/place.dart';
import '../../core/vehicles/vehicle_map.dart';
import '../../core/vehicles/vehicle_motion.dart';
import '../../core/vehicles/vehicle_sprite.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/l10n.dart';
import '../data/permissions.dart';
import '../staff_widgets.dart';
import 'fleet_data.dart';

String _statusName(AppLocalizations l10n, VehicleStatus status) => switch (status) {
      VehicleStatus.moving => l10n.vehicleMoving,
      VehicleStatus.idle => l10n.vehicleIdle,
      VehicleStatus.offline => l10n.vehicleOffline,
    };

/// All the school's vehicles on one map, for staff who may view vehicles.
class FleetScreen extends ConsumerStatefulWidget {
  const FleetScreen({super.key});

  @override
  ConsumerState<FleetScreen> createState() => _FleetScreenState();
}

class _FleetScreenState extends ConsumerState<FleetScreen> {
  final _map = GlobalKey<VehicleMapState>();
  String? _selected;
  bool _bigMap = false;

  void _ask() {
    if (ref.read(fleetProvider).hasError) ref.invalidate(fleetProvider);
    if (!ref.read(fleetPositionsProvider).isLoading) ref.invalidate(fleetPositionsProvider);
  }

  void _select(String? id) {
    setState(() => _selected = id);
    if (id == null) {
      _map.currentState?.stopFollowing();
    } else {
      _map.currentState?.follow(id);
    }
  }

  /// Goes to a vehicle picked from the list, wherever the map was.
  void _show(String id, VehicleFix? fix) {
    if (fix != null) _map.currentState?.fit([LatLng(fix.latitude, fix.longitude)]);
    _select(id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final allowed = ref.watch(myPermissionsProvider);
    if (!allowed.isLoading && !ref.watch(maySeeFleetProvider)) {
      return PageFrame(
        title: l10n.fleet,
        children: [
          if (allowed.valueOrNull == null)
            ErrorRetry(
              title: l10n.loadFleetFailed,
              error: allowed.error ?? '',
              onRetry: () => ref.invalidate(myPermissionsProvider),
            )
          else
            EmptyNote(l10n.fleetNotAllowed),
        ],
      );
    }
    final fleet = ref.watch(fleetProvider), positions = ref.watch(fleetPositionsProvider);
    // The map opens on where the vehicles are, so both answers are needed first. After that, a missed
    // answer doesn't take the map away.
    final vehicles = fleet.valueOrNull, found = positions.valueOrNull;
    if (vehicles == null || found == null) {
      final failed = vehicles == null && fleet.hasError ? fleet : positions;
      return PageFrame(
        title: l10n.fleet,
        children: [
          if (failed.hasError && !failed.isLoading)
            ErrorRetry(
              title: l10n.loadFleetFailed,
              error: failed.error!,
              onRetry: () {
                ref.invalidate(fleetProvider);
                ref.invalidate(fleetPositionsProvider);
              },
            )
          else
            const LoadingBlock(),
        ],
      );
    }
    if (vehicles.isEmpty) return PageFrame(title: l10n.fleet, children: [EmptyNote(l10n.noVehicles)]);

    final now = DateTime.now();
    final onMap = [
      for (final v in vehicles)
        if (found.fixes[v.id] case final fix?)
          MapVehicle(id: v.id, name: v.name, type: v.type, colour: v.colour, fix: fix, status: fleetStatus(fix, now)),
    ];
    final selected = vehicles.where((v) => v.id == _selected).firstOrNull;
    final school = ref.watch(schoolPlaceProvider).valueOrNull;
    // Kathmandu, for a school that has set nothing yet.
    final start = [for (final v in onMap) LatLng(v.fix.latitude, v.fix.longitude)];
    if (start.isEmpty) start.add(school?.point ?? const LatLng(27.7172, 85.3240));

    return KeepsAsking(
      ask: _ask,
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              flex: 11,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: VehicleMap(
                      key: _map,
                      vehicles: onMap,
                      startWith: start,
                      selected: _selected,
                      groups: true,
                      onTap: _select,
                    ),
                  ),
                  Positioned(
                    top: MediaQuery.paddingOf(context).top + 10,
                    left: 10,
                    right: 10,
                    child: Row(
                      children: [
                        if (Navigator.of(context).canPop())
                          CircleButton(
                            icon: Icons.chevron_left_rounded,
                            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        const Spacer(),
                        CircleButton(
                          icon: _bigMap ? Icons.close_fullscreen_rounded : Icons.open_in_full_rounded,
                          tooltip: _bigMap ? l10n.showList : l10n.hideList,
                          onPressed: () => setState(() => _bigMap = !_bigMap),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (!_bigMap)
              Expanded(
                flex: 9,
                child: Material(
                  color: AppColors.page,
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(16, 14, 16, 16 + MediaQuery.paddingOf(context).bottom),
                    children: [
                      if (!found.configured)
                        NoteBox(l10n.fleetNoTracking)
                      else if (!found.available)
                        NoteBox(l10n.busTrackingDown),
                      if (selected != null)
                        _Details(
                          vehicle: selected,
                          fix: found.fixes[selected.id],
                          now: now,
                          onShow: () => _show(selected.id, found.fixes[selected.id]),
                          onClose: () => _select(null),
                        )
                      else ...[
                        Semantics(
                          header: true,
                          child: Text(l10n.fleet, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(height: 10),
                        CardList(rows: [for (final v in _inOrder(vehicles, found.fixes, now)) _row(l10n, v, found.fixes[v.id], now)]),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Moving ones first, then idle, then offline. By name within each.
  List<FleetVehicle> _inOrder(List<FleetVehicle> vehicles, Map<String, VehicleFix> fixes, DateTime now) => [
        for (final status in VehicleStatus.values) ...vehicles.where((v) => fleetStatus(fixes[v.id], now) == status),
      ];

  Widget _row(AppLocalizations l10n, FleetVehicle v, VehicleFix? fix, DateTime now) {
    final status = fleetStatus(fix, now);
    final seen = fix?.time;
    final dates = ref.watch(appDatesProvider);
    return CardRow(
      leading: _picture(v, status, 44),
      title: v.name,
      subtitle: [
        ?v.numberPlate,
        if (status == VehicleStatus.offline) seen == null ? l10n.busNoLocation : l10n.lastSeenAt(dates.withTime(seen)),
      ].join('\n'),
      trailing: _StatusTag(status),
      onTap: () => _show(v.id, fix),
    );
  }
}

Widget _picture(FleetVehicle v, VehicleStatus status, double size) {
  final driver = v.driverImageId;
  return VehiclePicture(
    type: v.type,
    colour: v.colour,
    size: size,
    faded: status == VehicleStatus.offline,
    badge: driver == null ? null : _DriverPhoto(id: driver, size: size * 0.42),
  );
}

class _StatusTag extends StatelessWidget {
  final VehicleStatus status;
  const _StatusTag(this.status);

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (status) {
      VehicleStatus.moving => (AppColors.successBg, AppColors.success),
      VehicleStatus.idle => (AppColors.warningBg, AppColors.warning),
      VehicleStatus.offline => (AppColors.tileGray, AppColors.textSecondary),
    };
    return Tag(_statusName(context.l10n, status), background: background, foreground: foreground);
  }
}

/// Nothing until it is loaded, or when it can't be.
class _DriverPhoto extends ConsumerWidget {
  final String id;
  final double size;
  const _DriverPhoto({required this.id, required this.size});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final file = ref.watch(attachmentProvider(id)).valueOrNull;
    final bytes = file == null ? null : ref.watch(privateImageProvider(file.thumbUrl ?? file.originalUrl)).valueOrNull;
    if (bytes == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(1.5),
      decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
      child: ClipOval(
        child: Image.memory(
          bytes,
          width: size,
          height: size,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class _Details extends ConsumerWidget {
  final FleetVehicle vehicle;
  final VehicleFix? fix;
  final DateTime now;
  final VoidCallback onShow, onClose;
  const _Details({required this.vehicle, required this.fix, required this.now, required this.onShow, required this.onClose});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = ref.watch(appDatesProvider);
    final fix = this.fix, seen = fix?.time;
    final status = fleetStatus(fix, now);
    final driver = [?vehicle.driverName, ?vehicle.driverPhone].join(', ');
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _picture(vehicle, status, 64),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(vehicle.name, style: const TextStyle(fontSize: 18, height: 1.25, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    _StatusTag(status),
                  ],
                ),
              ),
              IconButton(onPressed: onClose, tooltip: l10n.closeDetails, icon: const Icon(Icons.close_rounded)),
            ],
          ),
          const SizedBox(height: 10),
          if (fix != null && status != VehicleStatus.offline)
            _Fact(l10n.vehicleSpeed, l10n.kmPerHour(dates.digits(fix.speedKmh.round()))),
          _Fact(l10n.lastSeen, seen == null ? l10n.busNoLocation : dates.withTime(seen)),
          if (vehicle.numberPlate != null) _Fact(l10n.vehiclePlate, vehicle.numberPlate!),
          if (driver.isNotEmpty) _Fact(l10n.busDriver, driver),
          if (fix != null) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(onPressed: onShow, icon: const Icon(Icons.my_location_rounded), label: Text(l10n.followVehicle)),
          ],
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  final String label, value;
  const _Fact(this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 2, child: Text(label, style: TextStyle(fontSize: 14, color: AppColors.textSecondary))),
            const SizedBox(width: 10),
            // Can be selected, to copy the driver's number.
            Expanded(flex: 3, child: SelectableText(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
          ],
        ),
      );
}
