# Changelog

## Unreleased

- PPTX backgrounds: read `p:bg` on the slide, then its layout, then its
  master (previously only the slide's, as a solid colour, with master /
  layout backgrounds guessed from their first filled shape). Solid,
  gradient and picture fills, and `bgRef` theme background styles.
- PPTX: draw the master's and layout's non-placeholder shapes behind the
  slide's, honouring `showMasterSp="0"`.
- Gradient fills are painted as linear gradients (were one average colour).
- DrawingML colour modifiers: theme colours now keep their child modifiers;
  lumMod / lumOff / satMod / hueMod work in HSL (they turned colours grey);
  tint and shade follow the spec (they were inverted); `phClr` for theme
  style references.

- Supported on macOS, Windows and Linux (pure Dart; no platform setup).
- Lower the SDK floor to Flutter `>=3.41.0` / Dart `>=3.11.0`.

## 0.1.1

- PPTX: normalize CR line breaks, split multilevel paras, measure real text
  height, and avoid inventing bullets when the slide master has no `bodyStyle`
  (fixes overlapping lists from convert/Office Oxide output).
- PPTX: trim trailing empty table columns/rows so sparse grids do not over-zoom.
- XLSX: floor sheet paint range to a compact empty grid so tiny used ranges
  still look like a sheet on phone.

## 0.1.0

- First pub.dev release: pure Dart OOXML engine for DOCX / XLSX / PPTX.
- Sole Office engine after removal of LibreOfficeKit (`office_viewer_engine_lok`).
- Depends on `office_viewer` `^0.0.8`.
- `DartDocumentHandle.displayLists` is a non-null `List<DisplayList>`.
- OPC reader with zip-bomb guards and typed soft-fail errors.
- PPTX: slides, shapes, text, images, basic fills, preset geometry subset.
- XLSX: streaming sparse sheets, styles, number formats, virtualized part size.
- DOCX: styles/numbering, flow pagination, tables, inline/anchor images (basic).
- Bundled OFL fonts (Liberation, Carlito, Caladea) — see `THIRD_PARTY_LICENSES.md`.
- Chart painter for cached-value bar/line/pie (placeholder otherwise).
- ResourceLimits + fuzz unit tests.
