// Generates the Cantlet app icon — every slot Apple's catalog declares — from
// one drawing, then verifies each file (pixel size, no alpha).
//
// The mark: the record's groove cut open into a "C" for Cantlet. Two inks, no
// text, no note, no play triangle — it reads at 40 pt as a ring with a gap.
//
//   dart run tool/assets/app_icon.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _grid = 1024;

const int _plateR = 0xE1, _plateG = 0x1D, _plateB = 0x3F; // brand red
const int _creamR = 0xFF, _creamG = 0xFC, _creamB = 0xF5;

const String _dir = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';

img.Color _rgb(int r, int g, int b) => img.ColorRgb8(r, g, b);

void main() {
  final slots = _readSlots();
  if (slots.isEmpty) {
    stderr.writeln('no image slots in $_dir/Contents.json');
    exit(1);
  }
  final master = _draw();
  var failures = 0;
  final rows = <String>[];
  for (final slot in slots) {
    final out = slot.pixels == _grid
        ? master
        : img.copyResize(
            master,
            width: slot.pixels,
            height: slot.pixels,
            interpolation: img.Interpolation.cubic,
          );
    final opaque = img.Image(width: slot.pixels, height: slot.pixels)
      ..clear(_rgb(_plateR, _plateG, _plateB));
    img.compositeImage(opaque, out);
    File('$_dir/${slot.filename}')
        .writeAsBytesSync(img.encodePng(opaque, level: 9));

    final check = img.decodePng(
      File('$_dir/${slot.filename}').readAsBytesSync(),
    );
    final sizeOk =
        check != null && check.width == slot.pixels && check.height == slot.pixels;
    final opaqueOk = check != null && check.numChannels == 3;
    if (!sizeOk || !opaqueOk) failures++;
    rows.add(
      '${slot.idiom.padRight(12)} ${slot.size.padRight(9)} '
      '@${slot.scale.padRight(3)} → ${slot.filename.padRight(30)} '
      '${sizeOk ? '${check.width}×${check.height} ok' : 'SIZE MISMATCH'}  '
      '${opaqueOk ? 'RGB ok' : 'ALPHA PRESENT'}',
    );
  }
  rows.forEach(stdout.writeln);
  stdout.writeln(
    '\n${slots.length} slots · ${slots.length - failures} verified · '
    '$failures failed',
  );
  if (failures > 0) exit(1);
}

class _Slot {
  const _Slot({
    required this.idiom,
    required this.size,
    required this.scale,
    required this.filename,
    required this.pixels,
  });

  final String idiom;
  final String size;
  final String scale;
  final String filename;
  final int pixels;
}

List<_Slot> _readSlots() {
  final json =
      jsonDecode(File('$_dir/Contents.json').readAsStringSync())
          as Map<String, dynamic>;
  final images = (json['images'] as List<dynamic>).cast<Map<String, dynamic>>();
  final slots = <_Slot>[];
  for (final image in images) {
    final filename = image['filename'] as String?;
    final size = image['size'] as String?;
    final scale = image['scale'] as String? ?? '1x';
    if (filename == null || size == null) continue;
    final points = double.parse(size.split('x').first);
    final factor = int.parse(scale.replaceAll('x', ''));
    slots.add(
      _Slot(
        idiom: image['idiom'] as String? ?? 'universal',
        size: size,
        scale: scale,
        filename: filename,
        pixels: (points * factor).round(),
      ),
    );
  }
  return slots;
}

img.Image _draw() {
  final image = img.Image(width: _grid, height: _grid)
    ..clear(_rgb(_plateR, _plateG, _plateB));
  final cream = _rgb(_creamR, _creamG, _creamB);

  const cx = 512, cy = 512;
  const radius = 292.0;
  const stroke = 96.0;

  // The groove, cut open at the trailing edge: a "C" that is also a record.
  const start = 34.0;
  const end = 326.0;
  for (var a = start; a <= end; a += 0.7) {
    final radians = a * math.pi / 180;
    final x = cx + radius * math.cos(radians);
    final y = cy + radius * math.sin(radians);
    img.fillCircle(
      image,
      x: x.round(),
      y: y.round(),
      radius: (stroke / 2).round(),
      color: cream,
      antialias: true,
    );
  }

  // The spindle.
  img.fillCircle(
    image,
    x: cx,
    y: cy,
    radius: 60,
    color: cream,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: cx,
    y: cy,
    radius: 24,
    color: _rgb(_plateR, _plateG, _plateB),
    antialias: true,
  );

  return image;
}
