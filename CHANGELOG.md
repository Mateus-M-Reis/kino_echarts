# Changelog

## 0.8.0 - 2026-12-01

- Move the renderer, the vendored bundles and the Kino integration to the new
  [`echarts`](https://hex.pm/packages/echarts) package.
- `KinoECharts` is now a compatibility wrapper over `ECharts.Kino`.
- Charts are live kinos: `KinoECharts.push/2` updates a chart in place and
  `KinoECharts.subscribe/3,4` delivers browser events.
- The gallery, the SmartCell, the Phoenix integration and the visual tests
  moved to the `echarts` repository.

## 0.7.1 - 2026-11-30

- Reject `gl: true` with the SVG renderer; WebGL requires canvas.
- Default the example gallery to Livebook's light theme.
- Add the gallery overview screenshot and light/dark setup docs.
- Add a Playwright visual smoke workflow for all 39 charts.

## 0.7.0 - 2026-11-30

- Add optional `wordCloud` and `liquidFill` extensions, loaded on demand with
  `plugins: ["wordcloud"]` / `plugins: ["liquidfill"]`.
- Add the `linesGL` WebGL example and document the external-SDK-only
  `mapbox3D`/`maptalks3D` types.
- Expand the gallery to 39 charts and move examples to Livebook setup cells.

## 0.6.0 - 2026-11-30

- Add every remaining echarts-gl chart type: scatter3D, line3D, surface,
  globe, map3D, lines3D, polygons3D, scatterGL, graphGL and flowGL.
- Expand the gallery to 36 charts, including all 2D series and WebGL 3D
  families, with theme-aware fixtures.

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
