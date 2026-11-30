Code.require_file(Path.expand("../examples/support/chart_gallery.ex", __DIR__))

defmodule ChartGalleryTest do
  use ExUnit.Case, async: true

  # `matrix` and calendar are coordinate systems that reuse the heatmap series,
  # so the 36 fixtures expose 34 distinct series types.
  @expected_series ~w(
    bar bar3D boxplot candlestick chord custom effectScatter flowGL funnel gauge
    graph graphGL heatmap line line3D lines lines3D linesGL liquidFill map map3D parallel
    pictorialBar pie polygons3D radar sankey scatter scatter3D scatterGL sunburst
    surface themeRiver tree treemap wordCloud
  )

  test "all gallery charts are well-formed option maps" do
    charts = ChartGallery.charts()

    assert length(charts) == 39

    Enum.each(charts, fn chart ->
      assert is_binary(chart.name)
      assert is_binary(chart.category)
      assert is_map(chart.option)
      assert is_list(chart.option["series"])
      assert chart.option["series"] != []
      assert is_integer(chart.height) and chart.height > 0
      assert is_map(chart.maps)
      assert is_map(chart.functions)
      assert is_boolean(chart.gl)
    end)
  end

  test "the gallery covers every built-in ECharts series type" do
    types =
      ChartGallery.charts()
      |> Enum.flat_map(fn chart -> Enum.map(chart.option["series"], & &1["type"]) end)
      |> MapSet.new()

    assert types == MapSet.new(@expected_series)
  end

  test "the map chart registers its GeoJSON" do
    map_chart = Enum.find(ChartGallery.charts(), &(&1.name == "Map"))

    assert Map.has_key?(map_chart.maps, "gallery-map")
    assert map_chart.maps["gallery-map"]["type"] == "FeatureCollection"
    assert length(map_chart.maps["gallery-map"]["features"]) == 4
  end

  test "kino/1 builds a kino for any gallery chart" do
    kino = ChartGallery.kino("Line")
    assert kino.module == KinoECharts

    light = ChartGallery.kino("Line", theme: :light)
    assert light.module == KinoECharts

    assert_raise ArgumentError, ~r/unknown gallery chart/, fn ->
      ChartGallery.kino("Missing")
    end
  end

  @gl_charts [
    "3D bar",
    "3D scatter",
    "3D line",
    "3D surface",
    "Globe",
    "3D map",
    "3D lines",
    "3D polygons",
    "Scatter GL",
    "Graph GL",
    "Lines GL",
    "Flow GL"
  ]

  test "every WebGL chart opts into the GL bundle" do
    Enum.each(@gl_charts, fn name ->
      assert ChartGallery.get!(name).gl, "#{name} must set gl: true"
    end)
  end

  test "plugin charts declare the bundle they need" do
    assert ChartGallery.get!("Word cloud").plugins == ["wordcloud"]
    assert ChartGallery.get!("Liquid fill").plugins == ["liquidfill"]
  end

  test "applies light and dark theme overrides" do
    default = ChartGallery.kino("Line")
    light = ChartGallery.kino("Line", theme: :light)
    dark = ChartGallery.kino("Line", theme: :dark)

    state = :sys.get_state(Kino.JS.DataStore)
    default_data = state.ref_with_data[default.ref].data
    light_data = state.ref_with_data[light.ref].data
    dark_data = state.ref_with_data[dark.ref].data

    assert default_data.theme == nil
    assert default_data.option["backgroundColor"] == "#ffffff"
    assert light_data.theme == nil
    assert light_data.option["backgroundColor"] == "#ffffff"
    assert dark_data.theme == "dark"
    assert dark_data.option["backgroundColor"] == "#0b0f14"
  end

  test "the 3D chart enables the GL renderer" do
    chart = Enum.find(ChartGallery.charts(), &(&1.name == "3D bar"))

    assert chart.gl
    assert [%{"type" => "bar3D"}] = chart.option["series"]
  end

  test "the custom chart carries a renderItem callback" do
    custom_chart = Enum.find(ChartGallery.charts(), &(&1.name == "Custom"))
    [series] = custom_chart.option["series"]

    assert series["type"] == "custom"
    assert series["renderItem"] == %{"$function" => "renderItem"}
    assert is_binary(custom_chart.functions["renderItem"])
  end
end
