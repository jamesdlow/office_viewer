import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:office_viewer_engine_dart/src/theme/color.dart';
import 'package:office_viewer_engine_dart/src/theme/theme.dart';

void main() {
  test('srgbClr resolves', () {
    final resolver = ThemeColorResolver(ThemeColorScheme.defaults);
    final c = resolver.resolveColorElement(const {}, [
      const XmlColorChild(name: 'srgbClr', attrs: {'val': 'FF0000'}),
    ]);
    expect(c, const Color(0xFFFF0000));
  });

  test('schemeClr accent1 resolves', () {
    final resolver = ThemeColorResolver(ThemeColorScheme.defaults);
    final c = resolver.resolveColorElement(const {}, [
      const XmlColorChild(name: 'schemeClr', attrs: {'val': 'accent1'}),
    ]);
    expect(c, ThemeColorScheme.defaults.accent1);
  });

  test('tint modifier lightens', () {
    final resolver = ThemeColorResolver(ThemeColorScheme.defaults);
    final c = resolver.resolveColorElement(const {}, [
      const XmlColorChild(
        name: 'srgbClr',
        attrs: {'val': '808080'},
        children: [
          XmlColorChild(name: 'tint', attrs: {'val': '50000'}),
        ],
      ),
    ]);
    expect((c.r * 255).round(), greaterThan(0x80));
  });

  test('themeColor + themeShade darkens accent', () {
    final scheme = ThemeColorScheme.defaults;
    final resolver = ThemeColorResolver(scheme);
    final c = resolver.resolveColorElement({
      'val': '4F81BD',
      'themeColor': 'accent1',
      'themeShade': 'BF',
    }, const []);
    // Shaded accent should be darker than base accent1.
    expect((c.r * 255).round(), lessThan((scheme.accent1.r * 255).round()));
  });

  Color resolve(List<XmlColorChild> children, {Color? phClr}) =>
      ThemeColorResolver(ThemeColorScheme.defaults)
          .resolveColorElement(const {}, children, phClr: phClr);

  int r(Color c) => (c.r * 255).round();
  int g(Color c) => (c.g * 255).round();
  int b(Color c) => (c.b * 255).round();

  test('lumMod/lumOff lighten in HSL and keep the hue', () {
    // accent1 4F81BD at 20% luminance + 80%: PowerPoint's pale blue DCE6F2.
    final c = resolve([
      const XmlColorChild(name: 'srgbClr', attrs: {'val': '4F81BD'}, children: [
        XmlColorChild(name: 'lumMod', attrs: {'val': '20000'}),
        XmlColorChild(name: 'lumOff', attrs: {'val': '80000'}),
      ]),
    ]);
    expect(r(c), closeTo(0xDC, 2));
    expect(g(c), closeTo(0xE6, 2));
    expect(b(c), closeTo(0xF2, 2));
  });

  test('shade keeps that fraction of the colour', () {
    final c = resolve([
      const XmlColorChild(name: 'srgbClr', attrs: {'val': '808080'}, children: [
        XmlColorChild(name: 'shade', attrs: {'val': '25000'}),
      ]),
    ]);
    expect(r(c), closeTo(0x20, 1));
  });

  test('tint keeps that fraction of the colour, the rest towards white', () {
    final c = resolve([
      const XmlColorChild(name: 'srgbClr', attrs: {'val': '000000'}, children: [
        XmlColorChild(name: 'tint', attrs: {'val': '25000'}),
      ]),
    ]);
    expect(r(c), closeTo(0xBF, 1));
  });

  test('a theme colour as the element itself keeps its modifiers', () {
    final c = ThemeColorResolver(ThemeColorScheme.defaults).resolveColorElement(
      const {'val': 'accent1'},
      const [XmlColorChild(name: 'lumMod', attrs: {'val': '50000'})],
    );
    final base = ThemeColorScheme.defaults.accent1;
    expect(r(c) + g(c) + b(c), lessThan(r(base) + g(base) + b(base)));
    expect(b(c), greaterThan(r(c)));
  });

  test('phClr resolves to the colour a style reference supplies', () {
    final c = resolve(
      [const XmlColorChild(name: 'schemeClr', attrs: {'val': 'phClr'})],
      phClr: const Color(0xFFF79646),
    );
    expect(c, const Color(0xFFF79646));
  });
}
