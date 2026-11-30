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

      Mix.install([{:kino_echarts, "~> 0.6"}])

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
  @plugins ~w(wordcloud liquidfill)

  @type option :: map()

  @doc """
  Builds a kino from an ECharts option map.

  ## Options

    * `:height` - canvas height in pixels, defaults to `420`
    * `:theme` - `:light` (ECharts default light), `:dark` (built-in dark), a
      custom theme name, or a theme map
    * `:renderer` - `"canvas"` (default) or `"svg"`; SVG can be useful for
      crisp screenshots and printing, canvas is faster for large series.
      ECharts GL (`:gl`) requires canvas
    * `:gl` - set to `true` to load the bundled `echarts-gl` extension for
      `bar3D`, `scatter3D`, `line3D`, `surface`, `globe`, `map3D`, `lines3D`,
      `polygons3D`, `scatterGL`, `graphGL` and `flowGL` charts
    * `:maps` - map of `name => GeoJSON` registered with ECharts before the
      option is applied. Use this for `map`, `map3D`, `lines3D` and
      `polygons3D` charts
    * `:plugins` - optional list of bundled extensions. `"wordcloud"` loads
      `echarts-wordcloud` for `wordCloud` series and `"liquidfill"` loads
      `echarts-liquidfill` for `liquidFill` series. Both are loaded after the
      core ECharts bundle
    * `:functions` - map of callback name to JavaScript function source. Use
      `%{"$function" => "name"}` in the option where ECharts expects a
      function, such as a `custom` series' `renderItem`. Functions run in the
      browser and must be trusted code:

          KinoECharts.new(
            %{
              series: [
                %{
                  type: "custom",
                  renderItem: %{"$function" => "renderItem"},
                  data: [[0, 10], [1, 20]]
                }
              ]
            },
            functions: %{
              "renderItem" => "function (params, api) { ... }"
            }
          )

  ## Examples

      KinoECharts.new(%{
        xAxis: %{type: "category", data: ["a", "b", "c"]},
        yAxis: %{type: "value"},
        series: [%{type: "bar", data: [1, 3, 2]}]
      }, height: 300, theme: "dark")

  A map chart registers its GeoJSON first:

      KinoECharts.new(
        %{
          series: [%{type: "map", map: "demo", data: [%{name: "A", value: 10}]}]
        },
        maps: %{"demo" => geo_json}
      )

  """
  @spec new(option(), keyword()) :: %Kino.JS{}
  def new(option, opts \\ []) do
    # ECharts owns validation of the option internals. We only guard the JSON
    # boundary and the options this kino adds, so new series types do not need
    # a package release just to be accepted.
    unless is_map(option) do
      raise ArgumentError,
            "expected an ECharts option map, got: #{inspect(option)}"
    end

    opts =
      Keyword.validate!(opts,
        height: @default_height,
        theme: nil,
        renderer: @default_renderer,
        gl: false,
        plugins: [],
        maps: %{},
        functions: %{}
      )

    height = opts[:height]
    renderer = opts[:renderer]
    gl = opts[:gl]
    plugins = normalize_plugins(opts[:plugins])
    maps = opts[:maps]
    functions = opts[:functions]
    theme = normalize_theme(opts[:theme])

    unless is_integer(height) and height > 0 do
      raise ArgumentError, "expected :height to be a positive integer, got: #{inspect(height)}"
    end

    unless renderer in @renderers do
      raise ArgumentError,
            "expected :renderer to be one of #{inspect(@renderers)}, got: #{inspect(renderer)}"
    end

    unless is_nil(theme) or is_binary(theme) or is_map(theme) do
      raise ArgumentError,
            "expected :theme to be a string, atom or map, got: #{inspect(theme)}"
    end

    unless is_boolean(gl) do
      raise ArgumentError, "expected :gl to be a boolean, got: #{inspect(gl)}"
    end

    if gl and renderer == "svg" do
      raise ArgumentError,
            "ECharts GL requires the canvas renderer; got renderer: \"svg\" with gl: true"
    end

    unless Enum.all?(plugins, &(&1 in @plugins)) do
      raise ArgumentError,
            "expected :plugins to be a subset of #{inspect(@plugins)}, got: #{inspect(plugins)}"
    end

    unless is_map(maps) do
      raise ArgumentError, "expected :maps to be a map of name => GeoJSON, got: #{inspect(maps)}"
    end

    unless is_map(functions) and
             Enum.all?(functions, fn {name, source} ->
               (is_binary(name) or is_atom(name)) and is_binary(source)
             end) do
      raise ArgumentError,
            "expected :functions to be a map of name => JavaScript source, got: " <>
              inspect(functions)
    end

    Kino.JS.new(__MODULE__, %{
      option: option,
      height: height,
      theme: theme,
      renderer: renderer,
      gl: gl,
      plugins: plugins,
      maps: maps,
      functions: functions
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

  defp normalize_plugins(nil), do: []

  defp normalize_plugins(plugins) when is_list(plugins) do
    plugins
    |> Enum.map(fn
      plugin when is_atom(plugin) -> Atom.to_string(plugin)
      plugin -> plugin
    end)
    |> Enum.uniq()
  end

  defp normalize_plugins(plugins) do
    raise ArgumentError, "expected :plugins to be a list, got: #{inspect(plugins)}"
  end

  # `nil` is how ECharts selects its default light palette. `:light` is a
  # friendlier alias, while `:dark` maps to the built-in dark theme name.
  defp normalize_theme(nil), do: nil
  defp normalize_theme(:light), do: nil
  defp normalize_theme("light"), do: nil
  defp normalize_theme(:dark), do: "dark"
  defp normalize_theme("dark"), do: "dark"
  defp normalize_theme(theme) when is_atom(theme), do: Atom.to_string(theme)
  defp normalize_theme(theme), do: theme
end
