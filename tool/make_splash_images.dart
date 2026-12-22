// Makes the native splash images and flutter_native_splash.yaml from
// lib/core/config/brand_config.dart, so every city app gets the same
// splash: BrandConfig.navy with its logo on a white rounded square.
//
// For another city: put its transparent logo in assets/brand/, set
// BrandConfig.splashLogoSource (and navy), then run from the project root:
//
//   fvm dart run tool/make_splash_images.dart
//   fvm dart run flutter_native_splash:create
//
// Also writes android/app/src/main/res/values/colors.xml (the window
// colour behind Flutter, same navy).
//
// Output (paths from BrandConfig):
// * splashLogo: the logo centred on a white rounded square (corner radius
//   22% of its size, small padding), transparent outside it. iOS and
//   Android 11 and below. flutter_native_splash reads it as 4x, so 768 px
//   shows at 192 dp.
// * splashLogoAndroid12: 960 x 960 transparent canvas with the same square
//   centred, small enough that its rounded corners stay inside the 640 px
//   circle Android 12+ keeps (the rest is masked away).
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const _brandConfig = 'lib/core/config/brand_config.dart';

/// Corner radius as a share of the square's side.
const _cornerShare = 0.22;

/// Space between the square's edge and the logo, as a share of the side.
const _paddingShare = 0.10;

/// splashLogo side (4x: 192 dp).
const _legacySide = 768;

/// Android 12+: canvas and the circle it keeps (240 dp / 160 dp at 4x).
const _android12Canvas = 960;
const _android12Circle = 640;

void main() {
  final config = File(_brandConfig).readAsStringSync();
  String constant(String name) {
    final match = RegExp("static const $name\\s*=\\s*'([^']+)'")
        .firstMatch(config);
    if (match == null) _fail('$name not found in $_brandConfig');
    return match.group(1)!;
  }

  final navyMatch =
      RegExp(r'static const navy = Color\(0x[0-9A-Fa-f]{2}([0-9A-Fa-f]{6})\)')
          .firstMatch(config);
  if (navyMatch == null) _fail('navy not found in $_brandConfig');
  final navy = '#${navyMatch.group(1)!.toUpperCase()}';
  final source = constant('splashLogoSource');
  final legacyOut = constant('splashLogo');
  final android12Out = constant('splashLogoAndroid12');

  final decoded = img.decodePng(File(source).readAsBytesSync());
  if (decoded == null) _fail('Not a PNG: $source');
  final logo = _trimTransparent(decoded.convert(numChannels: 4));

  // Largest square whose rounded corners stay inside the circle:
  // the corner arc's far point is (side/2 - r) * sqrt2 + r from the centre.
  final fit = (_android12Circle / 2) /
      ((0.5 - _cornerShare) * math.sqrt2 + _cornerShare);
  final android12Side = (fit - 4).floor(); // 4 px margin for antialiasing

  final legacy = _card(_legacySide, _legacySide, logo);
  final android12 = _card(_android12Canvas, android12Side, logo);

  _write(legacyOut, legacy);
  _write(android12Out, android12);
  _writeSplashYaml(navy: navy, image: legacyOut, android12: android12Out);
  _writeAndroidWindowColour(navy);

  stdout
    ..writeln('$legacyOut: ${_legacySide}x$_legacySide')
    ..writeln('$android12Out: ${_android12Canvas}x$_android12Canvas, '
        'square $android12Side px inside the $_android12Circle px circle')
    ..writeln('flutter_native_splash.yaml and $_androidColours: $navy')
    ..writeln('Next: fvm dart run flutter_native_splash:create');
}

/// A [canvas] x [canvas] transparent image with a white rounded square of
/// [side] in the middle and [logo] centred in it.
img.Image _card(int canvas, int side, img.Image logo) {
  final out = img.Image(width: canvas, height: canvas, numChannels: 4)
    ..clear(img.ColorRgba8(0, 0, 0, 0));
  final left = (canvas - side) / 2;
  final radius = side * _cornerShare;
  final half = side / 2;
  final centre = left + half;

  // White rounded square with antialiased edges (signed distance).
  for (var y = 0; y < canvas; y++) {
    for (var x = 0; x < canvas; x++) {
      final dx = ((x + 0.5) - centre).abs() - (half - radius);
      final dy = ((y + 0.5) - centre).abs() - (half - radius);
      final outside = math.sqrt(math.pow(math.max(dx, 0), 2) +
              math.pow(math.max(dy, 0), 2)) +
          math.min(math.max(dx, dy), 0) -
          radius;
      final alpha = (0.5 - outside).clamp(0.0, 1.0);
      if (alpha > 0) {
        out.setPixelRgba(x, y, 255, 255, 255, (alpha * 255).round());
      }
    }
  }

  // Logo, contained in the square minus padding, never cropped.
  final room = side * (1 - 2 * _paddingShare);
  final scale = math.min(room / logo.width, room / logo.height);
  final w = (logo.width * scale).round();
  final h = (logo.height * scale).round();
  final resized = img.copyResize(logo,
      width: w, height: h, interpolation: img.Interpolation.average);
  img.compositeImage(out, resized,
      dstX: ((canvas - w) / 2).round(), dstY: ((canvas - h) / 2).round());
  return out;
}

/// Crops fully transparent margins, so the padding is the same for any
/// logo file.
img.Image _trimTransparent(img.Image image) {
  var minX = image.width, minY = image.height, maxX = -1, maxY = -1;
  for (final p in image) {
    if (p.a > 8) {
      minX = math.min(minX, p.x);
      maxX = math.max(maxX, p.x);
      minY = math.min(minY, p.y);
      maxY = math.max(maxY, p.y);
    }
  }
  if (maxX < 0) _fail('The logo is fully transparent');
  final corner = image.getPixel(0, 0);
  if (corner.a > 250) {
    stderr.writeln('Note: the logo has no transparent background; its own '
        'background shows on the white square.');
  }
  return img.copyCrop(image,
      x: minX, y: minY, width: maxX - minX + 1, height: maxY - minY + 1);
}

void _write(String path, img.Image image) => File(path)
  ..createSync(recursive: true)
  ..writeAsBytesSync(img.encodePng(image));

void _writeSplashYaml({
  required String navy,
  required String image,
  required String android12,
}) {
  File('flutter_native_splash.yaml').writeAsStringSync('''
# Native splash: the only splash screen. Shown while the app starts and
# removed at Flutter's first frame (no extra delay).
#
# GENERATED by tool/make_splash_images.dart from
# lib/core/config/brand_config.dart: change BrandConfig there, then run
#   fvm dart run tool/make_splash_images.dart
#   fvm dart run flutter_native_splash:create
flutter_native_splash:
  # Navy in light and dark mode, so there is never a white flash.
  color: "$navy"
  color_dark: "$navy"
  image: $image
  image_dark: $image
  android: true
  ios: true
  web: false
  android_12:
    # Android 12+ keeps only a circle of the icon: this image has the
    # rounded square small enough to stay inside it. No icon background,
    # so the navy shows around the square.
    color: "$navy"
    color_dark: "$navy"
    image: $android12
    image_dark: $android12
''');
}

const _androidColours = 'android/app/src/main/res/values/colors.xml';

/// The Android window behind Flutter (NormalTheme in the styles.xml files
/// uses @color/app_window_background): navy too, so nothing white shows
/// between the native splash and the first frame.
void _writeAndroidWindowColour(String navy) {
  File(_androidColours).writeAsStringSync('''
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <!-- GENERATED by tool/make_splash_images.dart (BrandConfig.navy).
         Behind the Flutter view (NormalTheme), until the first frame and
         during resizes, so there is no white flash after the native splash
         in light or dark mode. -->
    <color name="app_window_background">$navy</color>
</resources>
''');
}

Never _fail(String message) {
  stderr.writeln(message);
  exit(1);
}
