defmodule KinoEChartsTest do
  use ExUnit.Case, async: false

  @option %{
    "xAxis" => %{"type" => "category", "data" => ["a", "b", "c"]},
    "yAxis" => %{"type" => "value"},
    "series" => [%{"type" => "line", "data" => [1, 3, 2]}]
  }

  test "builds a Kino.JS output from an ECharts option" do
    kino = KinoECharts.new(@option)

    assert %Kino.JS{module: KinoECharts} = kino
    assert is_binary(kino.ref)
  end

  test "passes height, theme and renderer to the client" do
    kino = KinoECharts.new(@option, height: 300, theme: :dark, renderer: "svg")

    state = :sys.get_state(Kino.JS.DataStore)
    %{data: data} = state.ref_with_data[kino.ref]

    assert data.option == @option
    assert data.height == 300
    assert data.theme == "dark"
    assert data.renderer == "svg"
  end

  test "uses canvas at 420px by default" do
    kino = KinoECharts.new(@option)

    state = :sys.get_state(Kino.JS.DataStore)
    %{data: data} = state.ref_with_data[kino.ref]

    assert data.height == 420
    assert data.theme == nil
    assert data.renderer == "canvas"
    assert data.gl == false
    assert data.maps == %{}
  end

  test "normalizes light and dark presets" do
    light = KinoECharts.new(@option, theme: :light)
    dark = KinoECharts.new(@option, theme: :dark)
    custom = KinoECharts.new(@option, theme: "corporate")

    state = :sys.get_state(Kino.JS.DataStore)

    assert state.ref_with_data[light.ref].data.theme == nil
    assert state.ref_with_data[dark.ref].data.theme == "dark"
    assert state.ref_with_data[custom.ref].data.theme == "corporate"
  end

  test "passes optional plugin bundles to the client" do
    wordcloud = KinoECharts.new(@option, plugins: ["wordcloud"])
    liquidfill = KinoECharts.new(@option, plugins: [:liquidfill])
    state = :sys.get_state(Kino.JS.DataStore)

    assert state.ref_with_data[wordcloud.ref].data.plugins == ["wordcloud"]
    assert state.ref_with_data[liquidfill.ref].data.plugins == ["liquidfill"]
  end

  test "rejects unknown plugins" do
    assert_raise ArgumentError, ~r/subset of/, fn ->
      KinoECharts.new(@option, plugins: ["flash"])
    end

    assert_raise ArgumentError, ~r/:plugins to be a list/, fn ->
      KinoECharts.new(@option, plugins: "wordcloud")
    end
  end

  test "rejects SVG for the GL renderer" do
    assert_raise ArgumentError, ~r/requires the canvas renderer/, fn ->
      KinoECharts.new(@option, gl: true, renderer: "svg")
    end
  end

  test "passes the 3D renderer flag to the client" do
    kino = KinoECharts.new(@option, gl: true)

    state = :sys.get_state(Kino.JS.DataStore)
    %{data: data} = state.ref_with_data[kino.ref]

    assert data.gl == true
  end

  test "passes GeoJSON maps and theme maps to the client" do
    geo_json = %{
      "type" => "FeatureCollection",
      "features" => []
    }

    theme = %{"color" => ["#38bdf8", "#f59e0b"]}

    kino = KinoECharts.new(@option, maps: %{"demo" => geo_json}, theme: theme)

    state = :sys.get_state(Kino.JS.DataStore)
    %{data: data} = state.ref_with_data[kino.ref]

    assert data.maps == %{"demo" => geo_json}
    assert data.theme == theme
  end

  test "passes JavaScript callback sources to the client" do
    functions = %{"renderItem" => "function (params, api) { return null; }"}

    kino = KinoECharts.new(@option, functions: functions)

    state = :sys.get_state(Kino.JS.DataStore)
    %{data: data} = state.ref_with_data[kino.ref]

    assert data.functions == functions
  end

  test "rejects options that are not maps" do
    invalid_option = [%{"type" => "line"}]

    assert_raise ArgumentError, ~r/expected an ECharts option map/, fn ->
      apply(KinoECharts, :new, [invalid_option])
    end
  end

  test "rejects invalid rendering options" do
    assert_raise ArgumentError, ~r/:height/, fn ->
      KinoECharts.new(@option, height: 0)
    end

    assert_raise ArgumentError, ~r/:renderer/, fn ->
      KinoECharts.new(@option, renderer: "webgl")
    end

    assert_raise ArgumentError, ~r/unknown keys/, fn ->
      KinoECharts.new(@option, width: 800)
    end

    assert_raise ArgumentError, ~r/:maps/, fn ->
      KinoECharts.new(@option, maps: "not a map")
    end

    assert_raise ArgumentError, ~r/:functions/, fn ->
      KinoECharts.new(@option, functions: %{"renderItem" => :not_source})
    end

    assert_raise ArgumentError, ~r/:gl/, fn ->
      KinoECharts.new(@option, gl: :yes)
    end
  end

  test "packages both the client entrypoint and the ECharts bundle" do
    assets = KinoECharts.__assets_info__()
    assert assets.js_path == "main.js"
    assert File.exists?(assets.archive_path)

    {:ok, entries} = :erl_tar.table(String.to_charlist(assets.archive_path), [:compressed])
    files = Enum.map(entries, &List.to_string/1)

    assert "main.js" in files
    assert "echarts.min.js" in files
    assert "echarts-gl.min.js" in files
  end
end
