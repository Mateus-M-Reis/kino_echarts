defmodule KinoECharts do
  @moduledoc """
  Apache ECharts charts for Livebook.

  This kino renders a raw [ECharts option](https://echarts.apache.org/en/option.html)
  map. It is lower-level than a grammar-of-graphics library on purpose: you
  get candlesticks, dataZoom, financial tooltips and multi-grid layouts
  without leaving Elixir or paying for a Vega-Lite abstraction you do not
  need.

  The ECharts bundle is vendored, so charts work offline and do not depend on
  a CDN.

  ## Usage

      Mix.install([{:kino_echarts, "~> 0.1"}])

      KinoECharts.new(%{
        xAxis: %{type: "category", data: ["Mon", "Tue", "Wed"]},
        yAxis: %{type: "value"},
        series: [%{type: "line", data: [120, 200, 150]}]
      })

  Options are passed as a map with string or atom keys. They are sent to the
  browser as JSON, so values must be JSON-encodable.

  Assets are public, like any Livebook kino. Never put secrets (API keys,
  account balances you would not show on screen) in the option map.
  """

  use Kino.JS, assets_path: Path.expand("../priv/static", __DIR__)

  @default_height 420
  @default_renderer "canvas"
  @renderers ~w(canvas svg)

  @type option :: map()

  @doc """
  Builds a kino from an ECharts option map.

  ## Options

    * `:height` - canvas height in pixels, defaults to `420`
    * `:theme` - optional ECharts theme, for example `"dark"` or `:dark`
    * `:renderer` - `"canvas"` (default) or `"svg"`; SVG can be useful for
      crisp screenshots and printing, canvas is faster for large series

  ## Examples

      KinoECharts.new(%{
        xAxis: %{type: "category", data: ["a", "b", "c"]},
        yAxis: %{type: "value"},
        series: [%{type: "bar", data: [1, 3, 2]}]
      }, height: 300, theme: "dark")

  """
  @spec new(option(), keyword()) :: %Kino.JS{}
  def new(option, opts \\ []) do
    unless is_map(option) do
      raise ArgumentError,
            "expected an ECharts option map, got: #{inspect(option)}"
    end

    opts =
      Keyword.validate!(opts,
        height: @default_height,
        theme: nil,
        renderer: @default_renderer
      )

    height = opts[:height]
    renderer = opts[:renderer]
    theme = normalize_theme(opts[:theme])

    unless is_integer(height) and height > 0 do
      raise ArgumentError, "expected :height to be a positive integer, got: #{inspect(height)}"
    end

    unless renderer in @renderers do
      raise ArgumentError,
            "expected :renderer to be one of #{inspect(@renderers)}, got: #{inspect(renderer)}"
    end

    unless is_nil(theme) or is_binary(theme) do
      raise ArgumentError, "expected :theme to be a string or atom, got: #{inspect(theme)}"
    end

    Kino.JS.new(__MODULE__, %{
      option: option,
      height: height,
      theme: theme,
      renderer: renderer
    })
  end

  @doc """
  Renders the chart immediately and returns the kino.

  This is a convenience for notebook cells where you do not need to keep a
  reference to the kino:

      KinoECharts.render(option, height: 360)

  """
  @spec render(option(), keyword()) :: %Kino.JS{}
  def render(option, opts \\ []) do
    kino = new(option, opts)
    Kino.render(kino)
    kino
  end

  defp normalize_theme(nil), do: nil
  defp normalize_theme(theme) when is_atom(theme), do: Atom.to_string(theme)
  defp normalize_theme(theme), do: theme
end
