# KinoECharts

Apache ECharts charts for [Livebook](https://livebook.dev), with no Vega-Lite
layer in between.

`KinoECharts` renders a raw [ECharts option](https://echarts.apache.org/en/option.html)
map. That keeps the full ECharts surface available: candlesticks, `dataZoom`,
financial tooltips, multiple grids, custom axes and any series type ECharts
supports. The ECharts 6 bundle is vendored, so charts work offline.

## Installation

Once published on Hex:

```elixir
Mix.install([{:kino_echarts, "~> 0.1"}])
```

Until then, install straight from GitHub:

```elixir
Mix.install([
  {:kino, "~> 0.19"},
  {:kino_echarts, github: "Mateus-M-Reis/kino_echarts"}
])
```

## Usage

```elixir
KinoECharts.new(%{
  xAxis: %{type: "category", data: ["Mon", "Tue", "Wed", "Thu", "Fri"]},
  yAxis: %{type: "value"},
  series: [
    %{type: "line", data: [120, 200, 150, 80, 170], smooth: true}
  ]
})
```

Use `KinoECharts.render/2` when you do not need to keep the kino around:

```elixir
KinoECharts.render(option, height: 360)
```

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

KinoECharts.new(option, height: 420, theme: "dark")
```

## Options

`KinoECharts.new(option, opts)` accepts:

| Option | Default | Description |
|---|---|---|
| `:height` | `420` | Chart height in pixels. |
| `:theme` | `nil` | ECharts theme, such as `"dark"` or `:dark`. |
| `:renderer` | `"canvas"` | `"canvas"` or `"svg"`. SVG is useful for printing and crisp screenshots. |

The option map can use atom or string keys. It is JSON-encoded before being
sent to the browser, so all values must be JSON-encodable.

## Security

Livebook assets are public. Never put secrets (API keys, private account data)
in the option map. Treat everything you pass to `KinoECharts.new/2` as visible
to anyone who can load the notebook output.

## Development

There is a runnable notebook at [examples/basic.livemd](examples/basic.livemd).
Run `livebook server examples` from the repository root.

```bash
mix deps.get
mix format
mix test
mix docs
```

The ECharts bundle lives in `priv/static/echarts.min.js` (Apache 2.0). The
client entrypoint is `priv/static/main.js`.

## License

KinoECharts is released under the MIT License. Apache ECharts is bundled under
the Apache License 2.0; see [NOTICE](NOTICE).
