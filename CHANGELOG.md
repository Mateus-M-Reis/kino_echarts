# Changelog

## 0.5.0 - 2026-11-30

- Add explicit `:light` and `:dark` theme presets.
- Add a Tema selector to the gallery and theme-neutral chart fixtures.

## 0.4.1 - 2026-11-29

- Render the gallery one chart per Livebook cell, with a `ChartGallery.kino/1`
  helper and an index table.

## 0.4.0 - 2026-11-29

- Add optional `:gl` support with a vendored `echarts-gl` 2.1.0 bundle.
- Add a 3D bar chart to the gallery (26 chart families total).
- Load the GL bundle only for charts that request it.

## 0.3.0 - 2026-11-29

- Add `:functions` for JavaScript callbacks referenced by
  `%{"$function" => "name"}` markers, enabling `custom` series.
- Add a custom-series chart to the gallery (25 charts total).
- Add callback validation and tests.

## 0.2.0 - 2026-11-29

- Add `:maps` for registering GeoJSON maps before rendering, enabling `map`
  series.
- Allow theme maps in addition to named themes.
- Add a 24-chart gallery covering every declarative ECharts series type:
  cartesian, financial, circular, hierarchy/flow, geo and matrix.
- Add chart gallery regression tests.

## 0.1.0 - 2026-11-29

- Initial release.
- Render raw ECharts options in Livebook with a vendored ECharts 6 bundle.
- Configurable height, theme and canvas/SVG renderer.
- Responsive charts via `ResizeObserver`.
- `KinoECharts.new/2` and `KinoECharts.render/2`.
