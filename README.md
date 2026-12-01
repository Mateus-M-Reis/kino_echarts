# KinoECharts

[![Hex.pm](https://img.shields.io/hexpm/v/kino_echarts.svg)](https://hex.pm/packages/kino_echarts)
[![HexDocs](https://img.shields.io/badge/hex-docs-lightgreen.svg)](https://hexdocs.pm/kino_echarts)
[![CI](https://github.com/Mateus-M-Reis/kino_echarts/actions/workflows/ci.yml/badge.svg)](https://github.com/Mateus-M-Reis/kino_echarts/actions/workflows/ci.yml)
[![License](https://img.shields.io/hexpm/l/kino_echarts.svg)](https://hex.pm/packages/kino_echarts)

Apache [ECharts](https://echarts.apache.org) charts for
[Livebook](https://livebook.dev), with no Vega-Lite layer in between.

> **0.8 is a compatibility wrapper.**
> The renderer, the vendored assets and the Kino integration live in the
> [`echarts`](https://hex.pm/packages/echarts) package. `KinoECharts` keeps
> `new/2` and `render/2` working for existing notebooks; new code should call
> `ECharts.Kino` directly.

The ECharts 6 bundle is vendored, so charts work offline and do not depend on
a CDN.

---

## Installation

```elixir
Mix.install([{:kino_echarts, "~> 0.8"}])
```

`echarts` comes as a dependency; you do not need to install it separately.

For development against a checkout:

```elixir
Mix.install([{:kino_echarts, path: "/path/to/kino_echarts"}])
```

## Quick start

```elixir
KinoECharts.new(%{
  tooltip: %{trigger: "axis"},
  xAxis: %{type: "category", data: ["Mon", "Tue", "Wed", "Thu", "Fri"]},
  yAxis: %{type: "value"},
  series: [
    %{
      name: "Price",
      type: "line",
      smooth: true,
      showSymbol: false,
      data: [120, 200, 150, 80, 170]
    }
  ]
})
```

Use `KinoECharts.render/2` when you do not need to keep the kino around:

```elixir
KinoECharts.render(option, height: 360, theme: :dark)
```

Options are passed as a map with string or atom keys. They are sent to the
browser as JSON, so values must be JSON-encodable.

### Candlestick with volume

ECharts wants OHLC values as `[open, close, low, high]`:

```elixir
candles = [
  %{t: "2026-11-24", o: 100.0, h: 106.0, l: 98.0, c: 104.0, v: 1_200},
  %{t: "2026-11-25", o: 104.0, h: 109.0, l: 102.0, c: 107.0, v: 1_800},
  %{t: "2026-11-26", o: 107.0, h: 108.0, l: 99.0, c: 101.0, v: 2_100}
]

option = %{
  tooltip: %{trigger: "axis"},
  xAxis: %{type: "category", data: Enum.map(candles, & &1.t)},
  yAxis: %{type: "value", scale: true},
  dataZoom: [%{type: "inside", start: 0, end: 100}],
  series: [
    %{
      type: "candlestick",
      data: Enum.map(candles, &[&1.o, &1.c, &1.l, &1.h])
    }
  ]
}

KinoECharts.new(option, height: 420, theme: :dark)
```

## Live updates and events

`KinoECharts.new/2` returns a live kino, so a chart can be updated in place and
browser events can be delivered to Elixir:

```elixir
chart = KinoECharts.new(option)

# Update without re-evaluating the cell
KinoECharts.push(chart, updated_option)

# Receive click and legendselectchanged events
KinoECharts.subscribe(chart, :chart_events)

receive do
  {:chart_events, %{"type" => "click", "data" => data}} ->
    IO.inspect(data)
end
```

Subscribe to a single event with `KinoECharts.subscribe(chart, tag, :click)`,
or forward to another process with `KinoECharts.subscribe(chart, pid, tag)`.

## Options

`KinoECharts.new(option, opts)` accepts the options documented in
[`ECharts.Chart.new/2`](https://hexdocs.pm/echarts/ECharts.Chart.html#new/2):

| Option | Default | Description |
|---|---|---|
| `:height` | `420` | Chart height in pixels. |
| `:theme` | `nil` | `:light`, `:dark`, a custom theme name, or a theme map. |
| `:renderer` | `"canvas"` | `"canvas"` or `"svg"`. |
| `:gl` | `false` | Load `echarts-gl` for 3D series. |
| `:plugins` | `[]` | `"wordcloud"` and/or `"liquidfill"`. |
| `:maps` | `%{}` | GeoJSON maps registered before rendering. |
| `:functions` | `%{}` | JavaScript callbacks referenced as `%{"$function" => "name"}`. |
| `:events` | `["click", "legendselectchanged"]` | Events forwarded to subscribers. |

## Migrating from 0.7

- `KinoECharts.new/2` now returns a `%Kino.JS.Live{}` instead of `%Kino.JS{}`.
  The rendering API is unchanged, but code that pattern-matches on the struct
  must be updated.
- The assets moved from `kino_echarts/priv/static` to `echarts/priv/static`.
  If you copied `main.js` or the ECharts bundle by path, point at the
  `echarts` package instead.
- New features — live updates, event subscriptions, the SmartCell and the
  Phoenix integration — live in `ECharts.Kino` / `ECharts.Phoenix`.

## Gallery, docs and Phoenix

The 39-chart gallery, the SmartCell, the Phoenix LiveView component and the
static renderer are documented in the `echarts` package:

- [echarts on Hex](https://hex.pm/packages/echarts)
- [echarts documentation](https://hexdocs.pm/echarts)

## Security

Livebook assets are public. Never put secrets (API keys, private account data)
in the option map. Treat everything passed to `KinoECharts.new/2` as visible
to anyone who can load the notebook output.

## Development

This repository uses the sibling `echarts` checkout while developing:

```
~/Códigos/elixir/echarts
~/Códigos/elixir/kino_echarts
```

```bash
ECHARTS_PATH=../echarts mix deps.get
ECHARTS_PATH=../echarts mix format --check-formatted
ECHARTS_PATH=../echarts mix test
```

Releases resolve `{:echarts, "~> 0.1"}` from Hex; `ECHARTS_PATH` must not be
set when building a release.

## License

KinoECharts is released under the MIT License. Apache ECharts is bundled by
the `echarts` package under the Apache License 2.0; see [NOTICE](NOTICE).
