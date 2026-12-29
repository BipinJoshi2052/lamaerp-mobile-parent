import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_colors.dart';

/// The 3D pictures, the same ones as on the web portal. Each sheet in assets/vehicles shows one vehicle
/// from 72 directions, 5 degrees apart clockwise and the first facing north, 9 across and 8 down.
enum VehicleKind { bus, micro, van, car, ambulance, truck }

const _directions = 72;
const _across = 9;
const _degrees = 360 / _directions;
const _framePixels = 144.0;

/// The type is free text for vehicles brought in from GeoTrack. "Micro-Bus" has to be tried before "bus".
VehicleKind vehicleKind(String? type) {
  final t = (type ?? '').toLowerCase();
  bool has(List<String> words) => words.any(t.contains);
  if (has(['ambulance'])) return VehicleKind.ambulance;
  if (has(['micro', 'mini', 'hiace'])) return VehicleKind.micro;
  if (has(['bus'])) return VehicleKind.bus;
  if (has(['van'])) return VehicleKind.van;
  if (has(['truck', 'lorry', 'tipper', 'pickup'])) return VehicleKind.truck;
  if (has(['car', 'jeep', 'suv', 'taxi'])) return VehicleKind.car;
  return VehicleKind.bus;
}

/// The picture for a heading, and the few degrees between it and the next one, so a slow turn doesn't tick.
({int frame, double turn}) vehicleFrame(double heading) {
  final nearest = (heading / _degrees).round();
  return (frame: nearest % _directions, turn: heading - nearest * _degrees);
}

/// Bigger when zoomed in.
double vehicleSizeForZoom(double zoom) => zoom >= 17 ? 108 : zoom >= 15 ? 92 : zoom >= 12 ? 72 : 56;

/// A vehicle's own body colour, "#rrggbb". Null for the picture's own colour.
Color? bodyColour(String? text) {
  final hex = RegExp(r'^#([0-9a-fA-F]{6})$').firstMatch(text?.trim() ?? '')?[1];
  return hex == null ? null : Color(0xFF000000 | int.parse(hex, radix: 16));
}

/// Decoded once and then kept: a sheet is used again on every frame.
final _sheetProvider = FutureProvider.family<ui.Image, String>((ref, name) async {
  final bytes = await rootBundle.load('assets/vehicles/$name.webp');
  final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes));
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  ref.onDispose(image.dispose);
  return image;
});

/// A vehicle's pictures. [paint] is the painted body alone, lit in white, frame for frame like [sheet].
typedef VehiclePictures = ({ui.Image sheet, ui.Image? paint});

/// Null while they load.
VehiclePictures? vehiclePictures(WidgetRef ref, VehicleKind kind, {required bool painted}) {
  ui.Image? image(String name) => ref.watch(_sheetProvider(name)).maybeWhen(data: (i) => i, orElse: () => null);
  final sheet = image(kind.name);
  final paint = painted ? image('${kind.name}-paint') : null;
  return sheet == null ? null : (sheet: sheet, paint: paint);
}

/// Mostly grey and a little see-through, as on the web.
final _fadedFilter = () {
  const keep = 0.15;
  const r = 0.2126 * (1 - keep), g = 0.7152 * (1 - keep), b = 0.0722 * (1 - keep);
  return const ColorFilter.matrix([
    r + keep, g, b, 0, 0, //
    r, g + keep, b, 0, 0, //
    r, g, b + keep, 0, 0, //
    0, 0, 0, 0.75, 0,
  ]);
}();

class VehiclePainter extends CustomPainter {
  final VehiclePictures pictures;
  final double heading;
  final Color? colour;
  final bool faded;
  const VehiclePainter({required this.pictures, required this.heading, this.colour, this.faded = false});

  @override
  bool shouldRepaint(VehiclePainter old) =>
      old.heading != heading || old.pictures != pictures || old.colour != colour || old.faded != faded;

  @override
  void paint(Canvas canvas, Size size) {
    final (:frame, :turn) = vehicleFrame(heading);
    final from = Rect.fromLTWH(frame % _across * _framePixels, frame ~/ _across * _framePixels, _framePixels, _framePixels);
    final to = Rect.fromCenter(center: Offset.zero, width: size.width, height: size.height);
    final paint = Paint()..filterQuality = FilterQuality.medium;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(turn * math.pi / 180);
    if (faded) canvas.saveLayer(to, Paint()..colorFilter = _fadedFilter);
    canvas.drawImageRect(pictures.sheet, from, to, paint);
    final body = pictures.paint, colour = this.colour;
    if (body != null && colour != null) {
      canvas.drawImageRect(body, from, to, paint..colorFilter = ColorFilter.mode(colour, BlendMode.modulate));
    }
    if (faded) canvas.restore();
    canvas.restore();
  }
}

/// A vehicle standing still, for lists and details. [badge] sits on its corner, such as the driver's photo.
class VehiclePicture extends ConsumerWidget {
  final String? type, colour;
  final double size;
  final bool faded;
  final Widget? badge;
  const VehiclePicture({super.key, required this.type, required this.colour, this.size = 44, this.faded = false, this.badge});

  /// Seen from the front and the side.
  static const _heading = 125.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final body = bodyColour(colour);
    final pictures = vehiclePictures(ref, vehicleKind(type), painted: body != null);
    final badge = this.badge;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: pictures == null
                ? Icon(Icons.directions_bus_rounded, size: size * 0.6, color: AppColors.textMuted)
                : CustomPaint(painter: VehiclePainter(pictures: pictures, heading: _heading, colour: body, faded: faded)),
          ),
          if (badge != null) Positioned(right: -4, bottom: -4, child: badge),
        ],
      ),
    );
  }
}
