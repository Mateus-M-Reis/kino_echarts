Code.require_file(Path.expand("../examples/support/chart_gallery.ex", __DIR__))

defmodule ChartGalleryTest do
  use ExUnit.Case, async: true

  @expected_series ~w(
    bar boxplot candlestick chord custom effectScatter funnel gauge graph
    heatmap line lines map parallel pictorialBar pie radar sankey scatter
    sunburst themeRiver tree treemap
  )

  test "all gallery charts are well-formed option maps" do
    charts = ChartGallery.charts()

    assert length(charts) == 25

    Enum.each(charts, fn chart ->
      assert is_binary(chart.name)
      assert is_binary(chart.category)
      assert is_map(chart.option)
      assert is_list(chart.option["series"])
      assert chart.option["series"] != []
      assert is_integer(chart.height) and chart.height > 0
      assert is_map(chart.maps)
      assert is_map(chart.functions)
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

  test "the custom chart carries a renderItem callback" do
    custom_chart = Enum.find(ChartGallery.charts(), &(&1.name == "Custom"))
    [series] = custom_chart.option["series"]

    assert series["type"] == "custom"
    assert series["renderItem"] == %{"$function" => "renderItem"}
    assert is_binary(custom_chart.functions["renderItem"])
  end
end
