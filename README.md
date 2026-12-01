# KinoECharts

Apache ECharts charts for [Livebook](https://livebook.dev), with no Vega-Lite
layer in between.

> **0.8 is a compatibility wrapper.** The renderer, the assets and the Kino
> integration now live in the [`echarts`](https://hex.pm/packages/echarts)
> package. `KinoECharts` keeps the `new/2` and `render/2` API working for
> existing notebooks. New code can call `ECharts.Kino` directly.

## Installation

```elixir
Mix.install([{:kino_echarts, "~> 0.8"}])
```

The `echarts` package comes as a dependency; you do not need to install it
separately.

For development against a checkout:

```elixir
Mix.install([{:kino_echarts, path: "/path/to/kino_echarts"}])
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

Options are passed as a map with string or atom keys. They are sent to the
browser as JSON, so values must be JSON-encodable.

### Candlestick with volume

ECharts wants OHLC values as `[open, close, low, high]`:

```elixir
candles = [
  %{t: "2026-11-24", o: 100.0, h: 106.0, l: 98.0, c: 104.0, v: 1_200},
  %{t: "2026-11-25", o: 104.0, h: 109.0, l: 102.0, c: 107.0, v: 1_800}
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

The wrapper exposes the newer `ECharts.Kino` features:

```elixir
chart = KinoECharts.new(option)

# Update the chart without re-evaluating the cell
KinoECharts.push(chart, updated_option)

# Receive browser events
KinoECharts.subscribe(chart, :chart_events)

receive do
  {:chart_events, %{"type" => "click", "data" => data}} -> IO.inspect(data)
end
```

## Options

`KinoECharts.new(option, opts)` accepts the options documented in
[`ECharts.Chart.new/2`](https://hexdocs.pm/echarts/ECharts.Chart.html#new/2):
`:height`, `:theme`, `:renderer`, `:gl`, `:plugins`, `:maps`, `:functions`
and `:events`.

## Gallery and docs

The 39-chart gallery, the Phoenix LiveView integration, the static renderer
and the SmartCell live in the `echarts` repository:

- https://github.com/Mateus-M-Reis/echarts
- https://hexdocs.pm/echarts

## Security

Livebook assets are public. Never put secrets (API keys, private account data)
in the option map. Treat everything you pass to `KinoECharts.new/2` as visible
to anyone who can load the notebook output.

## Development

This repository expects the sibling `echarts` checkout, because `mix.exs` uses
a path dependency during development:

```
~/Códigos/elixir/echarts
~/Códigos/elixir/kino_echarts
```

```bash
mix deps.get
mix format --check-formatted
mix test
```

When publishing, depend on the released version instead:

```elixir
{:echarts, "~> 0.1"}
```

## License

KinoECharts is released under the MIT License. Apache ECharts is bundled by
the `echarts` package under the Apache License 2.0; see [NOTICE](NOTICE).
