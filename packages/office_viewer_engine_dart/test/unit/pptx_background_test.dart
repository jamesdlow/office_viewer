import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/painting.dart' show HSLColor;
import 'package:flutter_test/flutter_test.dart';
import 'package:office_viewer/office_viewer.dart';
import 'package:office_viewer_engine_dart/office_viewer_engine_dart.dart';
import 'package:office_viewer_engine_dart/src/engine/dart_document_handle.dart';

/// Slide backgrounds and master shapes, on test/fixtures/backgrounds.pptx
/// (made by tool/make_background_fixture.py from the sample deck):
///   master   pale accent1 background (lumMod 20% / lumOff 80%) + blue bar
///   slide 2  own solid FFF4E0          slide 3  vertical gradient
///   slide 4  picture background        slide 5  bgRef 1001 in accent6
///   slide 6  showMasterSp="0"          others   inherit the master
///
/// Set OV_DUMP_DIR to also write each slide as a PNG there.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const accent1 = Color(0xFF4F81BD);
  const accent6 = Color(0xFFF79646);
  const scale = 0.5;

  late DartDocumentHandle handle;
  final tiles = <int, RenderedTile>{};

  setUpAll(() async {
    final bytes = await File('test/fixtures/backgrounds.pptx').readAsBytes();
    handle = await DartOfficeEngine().open(
      DocumentSource.bytes(bytes, fileName: 'backgrounds.pptx'),
    ) as DartDocumentHandle;
    final dump = Platform.environment['OV_DUMP_DIR'];
    for (var i = 0; i < handle.parts.length; i++) {
      final size = handle.parts[i].size;
      tiles[i] = await handle.renderTile(TileRequest(
        partIndex: i,
        region: Offset.zero & size,
        scale: scale,
      ));
      if (dump != null) await _writePng(tiles[i]!, '$dump/slide${i + 1}.png');
    }
  });

  tearDownAll(() => handle.close());

  /// Pixel at a fraction of the slide.
  Color at(int slide, double fx, double fy) {
    final t = tiles[slide]!;
    final x = (fx * (t.width - 1)).round();
    final y = (fy * (t.height - 1)).round();
    final i = (y * t.width + x) * 4;
    return Color.fromARGB(t.rgba[i + 3], t.rgba[i], t.rgba[i + 1], t.rgba[i + 2]);
  }

  // Top-left corner and the band near the bottom are clear of text.
  Color corner(int slide) => at(slide, 0.02, 0.04);
  Color bottom(int slide) => at(slide, 0.5, 0.985);

  Matcher near(Color c, [double tolerance = 12]) => predicate<Color>(
        (p) => _dist(p, c) <= tolerance,
        'within $tolerance of $c',
      );

  final paleAccent1 = _lumModOff(accent1, 0.2, 0.8);

  test('master background (theme colour with lumMod/lumOff) is inherited', () {
    for (final s in [0, 6, 7]) {
      expect(corner(s), near(paleAccent1), reason: 'slide ${s + 1}');
    }
  });

  test('master decorative shape (the bar) is drawn on slides', () {
    for (final s in [0, 1, 2, 4, 6, 7]) {
      expect(bottom(s), near(accent1), reason: 'slide ${s + 1}');
    }
  });

  test('showMasterSp="0" hides the master shapes but keeps the background', () {
    expect(bottom(5), near(paleAccent1));
  });

  test('a slide\'s own solid background', () {
    expect(corner(1), near(const Color(0xFFFFF4E0)));
  });

  test('gradient background runs from tinted accent1 to white', () {
    final top = at(2, 0.5, 0.01);
    final mid = at(2, 0.02, 0.5);
    expect(top, near(_tint(accent1, 0.4), 16));
    expect(_dist(mid, const Color(0xFFFFFFFF)), lessThan(_dist(top, const Color(0xFFFFFFFF))));
    expect(_dist(mid, top), greaterThan(20));
  });

  test('picture background fills the slide', () {
    final ops = handle.displayLists[3].ops;
    final size = handle.parts[3].size;
    final images = ops.whereType<DrawImageOp>().where((o) => o.rect == Offset.zero & size);
    expect(images, isNotEmpty);
    expect(corner(3), isNot(near(paleAccent1)));
  });

  test('bgRef background style uses its colour', () {
    expect(corner(4), near(accent6));
  });
}

double _dist(Color a, Color b) {
  final dr = (a.r - b.r) * 255, dg = (a.g - b.g) * 255, db = (a.b - b.b) * 255;
  return math.sqrt(dr * dr + dg * dg + db * db);
}

/// OOXML tint: towards white, keeping [t] of the colour.
Color _tint(Color c, double t) => Color.from(
      alpha: 1,
      red: c.r * t + (1 - t),
      green: c.g * t + (1 - t),
      blue: c.b * t + (1 - t),
    );

/// OOXML lumMod / lumOff: luminance in HSL.
Color _lumModOff(Color c, double mod, double off) {
  final hsl = HSLColor.fromColor(c);
  return hsl.withLightness((hsl.lightness * mod + off).clamp(0.0, 1.0)).toColor();
}

Future<void> _writePng(RenderedTile t, String path) async {
  final buffer = await ImmutableBuffer.fromUint8List(t.rgba);
  final descriptor = ImageDescriptor.raw(
    buffer,
    width: t.width,
    height: t.height,
    pixelFormat: PixelFormat.rgba8888,
  );
  final codec = await descriptor.instantiateCodec();
  final image = (await codec.getNextFrame()).image;
  final png = await image.toByteData(format: ImageByteFormat.png);
  await File(path).create(recursive: true);
  await File(path).writeAsBytes(png!.buffer.asUint8List());
}
