# Test fixture provenance

| File | Source | License |
|------|--------|---------|
| `large_sheet.xlsx` | Copy of `example_app/assets/large_sheet.xlsx` (see `example_app/assets/SAMPLES.md`) | As listed there |
| `sample_chart.docx` | Copy of `example_app/assets/sample_chart.docx` | As listed there |
| `sample_deck.pptx` | Copy of `example_app/assets/sample_deck.pptx` | As listed there |
| `converted_sample.pptx` | [Apache POI](https://github.com/apache/poi) `test-data/slideshow/pictures.ppt` converted to PPTX by Office Oxide 0.1.2 | Apache License 2.0 |

`converted_sample.pptx` pins the Office Oxide output that
`pptx_convert_list_layout_test.dart` regresses against. To regenerate:

```bash
cd tool/legacy_convert_spike
dart pub get
dart run bin/convert_spike.dart
cp out/sample.pptx ../../packages/office_viewer_engine_dart/test/fixtures/converted_sample.pptx
```

## backgrounds.pptx

Made by `tool/make_background_fixture.py` from `sample_deck.pptx`: master
background (theme colour with lumMod/lumOff) and a master bar shape; slide
backgrounds as a solid colour, a gradient, a picture and a `bgRef` theme
style; one slide with `showMasterSp="0"`. Used by
`test/unit/pptx_background_test.dart`.
