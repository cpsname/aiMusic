// Contact sheet of icon *directions* for review: three ways to draw "a song
// for someone", all in the same two inks (vermilion plate + cream). The winner
// is then wired into tool/assets/app_icon.dart.
//
//   dart run tool/assets/icon_variants.dart
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 512;
const int _plateR = 0xC9, _plateG = 0x3C, _plateB = 0x17;
const int _creamR = 0xFF, _creamG = 0xF6, _creamB = 0xEC;

img.Color get _plate => img.ColorRgb8(_plateR, _plateG, _plateB);
img.Color get _cream => img.ColorRgb8(_creamR, _creamG, _creamB);

void main() {
  _save('a', _sleeveAndRecord);
  _save('f', _recordAndWave);
  _save('g', _twoRecords);
  _save('h', _windowSleeve);
  stdout.writeln('wrote icon-variant-a/f/g/h.png');
}

void _save(String id, void Function(img.Image) draw) {
  final image = img.Image(width: _size, height: _size)..clear(_plate);
  draw(image);
  File('icon-variant-$id.png').writeAsBytesSync(img.encodePng(image));
}

/// A — the current direction: cream sleeve spine, the record sliding out of it,
/// a sound line on the spine.
void _sleeveAndRecord(img.Image image) {
  final w = _size.toDouble();
  img.fillRect(
    image,
    x1: 0,
    y1: 0,
    x2: (w * 0.186).round(),
    y2: _size - 1,
    color: _cream,
  );
  final cx = (w * 0.516).round(), cy = (w * 0.5).round();
  img.fillCircle(
    image,
    x: cx,
    y: cy,
    radius: (w * 0.315).round(),
    color: _cream,
    antialias: true,
  );
  img.drawCircle(
    image,
    x: cx,
    y: cy,
    radius: (w * 0.246).round(),
    color: img.ColorRgb8(0xE8, 0x9C, 0x7C),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: cx,
    y: cy,
    radius: (w * 0.104).round(),
    color: _plate,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: cx,
    y: cy,
    radius: (w * 0.0205).round(),
    color: _cream,
    antialias: true,
  );
  _wave(image, w * 0.025, w * 0.164, w * 0.5, w * 0.072, w * 0.0147);
}

/// F — the record with its groove *cut as a waveform*: one disc, bars struck
/// out of it.
void _recordAndWave(img.Image image) {
  final w = _size.toDouble();
  final cx = (w * 0.5).round(), cy = (w * 0.5).round();
  img.fillCircle(
    image,
    x: cx,
    y: cy,
    radius: (w * 0.36).round(),
    color: _cream,
    antialias: true,
  );
  const heights = [0.10, 0.17, 0.26, 0.33, 0.26, 0.17, 0.10];
  final barWidth = w * 0.042;
  final gap = w * 0.022;
  final total = heights.length * barWidth + (heights.length - 1) * gap;
  var x = w * 0.5 - total / 2;
  for (final h in heights) {
    final barHeight = w * h;
    img.fillRect(
      image,
      x1: x.round(),
      y1: (w * 0.5 - barHeight / 2).round(),
      x2: (x + barWidth).round(),
      y2: (w * 0.5 + barHeight / 2).round(),
      color: _plate,
    );
    x += barWidth + gap;
  }
}

/// G — two records, one behind the other: a duet. "A song for someone" reads as
/// two objects where every music app shows one.
void _twoRecords(img.Image image) {
  final w = _size.toDouble();
  // Back disc, upper leading side.
  final bx = (w * 0.44).round(), by = (w * 0.40).round();
  img.fillCircle(
    image,
    x: bx,
    y: by,
    radius: (w * 0.285).round(),
    color: _cream,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: bx,
    y: by,
    radius: (w * 0.092).round(),
    color: _plate,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: bx,
    y: by,
    radius: (w * 0.018).round(),
    color: _cream,
    antialias: true,
  );

  // Front disc, lower trailing side, ringed so the overlap reads.
  final fx = (w * 0.60).round(), fy = (w * 0.62).round();
  final fr = (w * 0.255).round();
  img.fillCircle(
    image,
    x: fx,
    y: fy,
    radius: fr + (w * 0.012).round(),
    color: _plate,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: fx,
    y: fy,
    radius: fr,
    color: _cream,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: fx,
    y: fy,
    radius: (w * 0.082).round(),
    color: _plate,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: fx,
    y: fy,
    radius: (w * 0.016).round(),
    color: _cream,
    antialias: true,
  );
}

/// H — the sleeve with a die-cut window: a cream card, a spine, and the record
/// showing through the hole. A paper-object silhouette no music app uses.
void _windowSleeve(img.Image image) {
  final w = _size.toDouble();
  final plate = _plate;
  // The sleeve card: bleeds top and bottom, sits in from the edge.
  const left = 0.055, right = 0.80;
  img.fillRect(
    image,
    x1: (w * left).round(),
    y1: 0,
    x2: (w * right).round(),
    y2: _size - 1,
    color: _cream,
  );

  // The spine: a printed rule down the card, with the sound line on it.
  final spine = w * 0.185;
  img.fillRect(
    image,
    x1: (spine - w * 0.004).round(),
    y1: 0,
    x2: (spine + w * 0.004).round(),
    y2: _size - 1,
    color: plate,
  );
  _wave(image, w * 0.06, w * 0.155, w * 0.5, w * 0.07, w * 0.0135);

  // The die-cut: the record seen through the card.
  final cx = (w * 0.53).round(), cy = (w * 0.5).round();
  final hole = (w * 0.185).round();
  img.fillCircle(image, x: cx, y: cy, radius: hole, color: plate, antialias: true);
  img.drawCircle(
    image,
    x: cx,
    y: cy,
    radius: (hole * 0.72).round(),
    color: img.ColorRgb8(0xE8, 0x9C, 0x7C),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: cx,
    y: cy,
    radius: (hole * 0.3).round(),
    color: plate,
    antialias: true,
  );
}

void _wave(  img.Image image,
  double left,
  double right,
  double mid,
  double height,
  double stroke,
) {
  for (var x = left; x <= right; x += 1) {
    final phase = (x - left) / (right - left) * 2 * math.pi * 1.15;
    final y = mid + height * math.sin(phase);
    img.fillCircle(
      image,
      x: x.round(),
      y: y.round(),
      radius: stroke.round(),
      color: _plate,
      antialias: true,
    );
  }
}
