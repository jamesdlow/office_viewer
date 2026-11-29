import 'dart:ui';

import 'theme.dart';

/// OOXML color spec → [Color] (straight alpha).
class ThemeColorResolver {
  ThemeColorResolver(this.scheme);

  final ThemeColorScheme scheme;

  /// [phClr] is the placeholder colour a theme style reference (`bgRef`,
  /// `fillRef`, …) supplies; a `schemeClr val="phClr"` resolves to it.
  Color resolveColorElement(
    Map<String, String> attrs,
    List<XmlColorChild> children, {
    Color? phClr,
  }) {
    // Word theme colors: prefer themeColor (+ themeShade/themeTint) over the
    // cached sRGB `val` so shaded accents match the active theme.
    final themeColor = attrs['themeColor'];
    if (themeColor != null && themeColor.isNotEmpty && themeColor != 'auto') {
      final base = scheme.resolveScheme(_mapThemeColorName(themeColor));
      return _applyThemeAttrs(base, attrs);
    }

    if (attrs.containsKey('val')) {
      final val = attrs['val']!;
      if (val == 'auto') {
        return const Color(0xFF000000);
      }
      if (_isHexRgb(val)) {
        return _applyModifiers(_fromSrgb(val), children);
      }
      if (val == 'phClr' && phClr != null) {
        return _applyModifiers(phClr, children);
      }
      if (_schemeNames.contains(val) || _wordThemeNames.contains(val)) {
        // DrawingML puts modifiers (lumMod, tint, …) as children of the
        // colour element; Word puts themeShade/themeTint in attributes.
        return _applyModifiers(
          _applyThemeAttrs(scheme.resolveScheme(_mapThemeColorName(val)), attrs),
          children,
        );
      }
      if (_prstNames.contains(val)) {
        return _applyModifiers(_prstColor(val), children);
      }
    }
    for (final c in children) {
      if (c.name == 'srgbClr' && c.attrs['val'] != null) {
        return _applyModifiers(_fromSrgb(c.attrs['val']!), c.children);
      }
      if (c.name == 'schemeClr' && c.attrs['val'] != null) {
        final val = c.attrs['val']!;
        return _applyModifiers(
          val == 'phClr' && phClr != null ? phClr : scheme.resolveScheme(val),
          c.children,
        );
      }
      if (c.name == 'sysClr') {
        final last = c.attrs['lastClr'];
        final base = last != null
            ? _fromSrgb(last)
            : scheme.resolveScheme(c.attrs['val'] ?? 'lt1');
        return _applyModifiers(base, c.children);
      }
      if (c.name == 'prstClr' && c.attrs['val'] != null) {
        return _applyModifiers(_prstColor(c.attrs['val']!), c.children);
      }
    }
    return const Color(0xFF000000);
  }

  /// Applies Word `themeShade` / `themeTint` attributes (hex 00–FF).
  Color _applyThemeAttrs(Color base, Map<String, String> attrs) {
    var color = base;
    final shade = attrs['themeShade'];
    if (shade != null) {
      final f = (int.tryParse(shade, radix: 16) ?? 255) / 255.0;
      color = Color.fromARGB(
        (color.a * 255).round(),
        (color.r * 255 * f).round().clamp(0, 255),
        (color.g * 255 * f).round().clamp(0, 255),
        (color.b * 255 * f).round().clamp(0, 255),
      );
    }
    final tint = attrs['themeTint'];
    if (tint != null) {
      final f = (int.tryParse(tint, radix: 16) ?? 255) / 255.0;
      color = Color.fromARGB(
        (color.a * 255).round(),
        (color.r * 255 + (255 - color.r * 255) * (1 - f)).round().clamp(0, 255),
        (color.g * 255 + (255 - color.g * 255) * (1 - f)).round().clamp(0, 255),
        (color.b * 255 + (255 - color.b * 255) * (1 - f)).round().clamp(0, 255),
      );
    }
    return color;
  }

  /// DrawingML colour transforms, in document order (ECMA-376 20.1.2.3):
  /// tint keeps that fraction of the colour and moves the rest to white,
  /// shade keeps that fraction towards black; lum/sat/hue Mod and Off act on
  /// the colour's HSL; alpha* on its opacity.
  Color _applyModifiers(Color base, List<XmlColorChild> mods) {
    var r = base.r;
    var g = base.g;
    var b = base.b;
    var a = base.a;

    for (final m in mods) {
      final f = _parseModifierValue(m.attrs['val']) / 100000;
      switch (m.name) {
        case 'alpha':
          a = f;
        case 'alphaMod':
          a *= f;
        case 'alphaOff':
          a = (a + f).clamp(0.0, 1.0);
        case 'tint':
          r = r * f + (1 - f);
          g = g * f + (1 - f);
          b = b * f + (1 - f);
        case 'shade':
          r *= f;
          g *= f;
          b *= f;
        case 'lumMod' || 'lumOff' || 'satMod' || 'satOff' || 'hueMod' || 'hueOff':
          var (h, s, l) = _toHsl(r, g, b);
          switch (m.name) {
            case 'lumMod':
              l *= f;
            case 'lumOff':
              l += f;
            case 'satMod':
              s *= f;
            case 'satOff':
              s += f;
            case 'hueMod':
              h *= f;
            case 'hueOff':
              // val is in 60000ths of a degree.
              h += _parseModifierValue(m.attrs['val']) / 60000 / 360;
          }
          (r, g, b) = _fromHsl(h % 1.0, s.clamp(0.0, 1.0), l.clamp(0.0, 1.0));
        case 'inv':
          r = 1 - r;
          g = 1 - g;
          b = 1 - b;
        case 'gray':
          r = g = b = _luminance(r, g, b);
      }
      r = r.clamp(0.0, 1.0);
      g = g.clamp(0.0, 1.0);
      b = b.clamp(0.0, 1.0);
    }

    return Color.fromARGB(
      (a * 255).round().clamp(0, 255),
      (r * 255).round().clamp(0, 255),
      (g * 255).round().clamp(0, 255),
      (b * 255).round().clamp(0, 255),
    );
  }

  /// RGB (0–1) → (hue 0–1, saturation, lightness).
  static (double, double, double) _toHsl(double r, double g, double b) {
    final max = [r, g, b].reduce((x, y) => x > y ? x : y);
    final min = [r, g, b].reduce((x, y) => x < y ? x : y);
    final l = (max + min) / 2;
    if (max == min) return (0, 0, l);
    final d = max - min;
    final s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
    double h;
    if (max == r) {
      h = (g - b) / d + (g < b ? 6 : 0);
    } else if (max == g) {
      h = (b - r) / d + 2;
    } else {
      h = (r - g) / d + 4;
    }
    return (h / 6, s, l);
  }

  static (double, double, double) _fromHsl(double h, double s, double l) {
    if (s == 0) return (l, l, l);
    double hue(double p, double q, double t) {
      if (t < 0) t += 1;
      if (t > 1) t -= 1;
      if (t < 1 / 6) return p + (q - p) * 6 * t;
      if (t < 1 / 2) return q;
      if (t < 2 / 3) return p + (q - p) * (2 / 3 - t) * 6;
      return p;
    }
    final q = l < 0.5 ? l * (1 + s) : l + s - l * s;
    final p = 2 * l - q;
    return (hue(p, q, h + 1 / 3), hue(p, q, h), hue(p, q, h - 1 / 3));
  }

  static String _mapThemeColorName(String name) {
    switch (name) {
      case 'text1':
        return 'dk1';
      case 'text2':
        return 'dk2';
      case 'background1':
        return 'lt1';
      case 'background2':
        return 'lt2';
      default:
        return name;
    }
  }

  static double _luminance(double r, double g, double b) => 0.299 * r + 0.587 * g + 0.114 * b;

  static int _parseModifierValue(String? raw) {
    if (raw == null) return 100000;
    return int.tryParse(raw) ?? 100000;
  }

  static bool _isHexRgb(String val) =>
      val.length == 6 && int.tryParse(val, radix: 16) != null;

  static Color _fromSrgb(String hex) {
    final v = int.parse(hex, radix: 16);
    return Color(0xFF000000 | v);
  }

  static const _schemeNames = {
    'dk1', 'lt1', 'dk2', 'lt2',
    'tx1', 'tx2', 'bg1', 'bg2',
    'accent1', 'accent2', 'accent3', 'accent4', 'accent5', 'accent6',
    'hlink', 'folHlink',
  };

  static const _wordThemeNames = {
    'text1',
    'text2',
    'background1',
    'background2',
  };

  static Color _prstColor(String name) {
    switch (name) {
      case 'black':
        return const Color(0xFF000000);
      case 'white':
        return const Color(0xFFFFFFFF);
      case 'red':
        return const Color(0xFFFF0000);
      case 'green':
        return const Color(0xFF00FF00);
      case 'blue':
        return const Color(0xFF0000FF);
      default:
        return const Color(0xFF808080);
    }
  }

  static const _prstNames = {'black', 'white', 'red', 'green', 'blue', 'gray'};
}

class XmlColorChild {
  const XmlColorChild({
    required this.name,
    required this.attrs,
    this.children = const [],
  });

  final String name;
  final Map<String, String> attrs;
  final List<XmlColorChild> children;
}
