defmodule KinoEChartsTest do
  use ExUnit.Case, async: false

  @option %{
    "xAxis" => %{"type" => "category", "data" => ["a", "b", "c"]},
    "yAxis" => %{"type" => "value"},
    "series" => [%{"type" => "line", "data" => [1, 3, 2]}]
  }

  test "new/2 delegates to ECharts.Kino" do
    kino = KinoECharts.new(@option, height: 300, theme: :dark)

    assert %Kino.JS.Live{module: ECharts.Kino} = kino
    assert is_binary(kino.ref)

    chart = :sys.get_state(kino.pid).ctx.assigns.chart
    assert chart.option == @option
    assert chart.height == 300
    assert chart.theme == "dark"
  end

  test "accepts an ECharts.Chart" do
    chart = ECharts.new(@option, height: 240)
    kino = KinoECharts.new(chart)

    assert :sys.get_state(kino.pid).ctx.assigns.chart == chart
  end

  test "render/2 returns the kino" do
    kino = KinoECharts.render(@option, height: 360)
    assert %Kino.JS.Live{module: ECharts.Kino} = kino
  end

  test "push/2 updates the stored chart" do
    kino = KinoECharts.new(@option)
    new_option = %{@option | "series" => [%{"type" => "bar", "data" => [9]}]}

    assert :ok = KinoECharts.push(kino, new_option)
    assert :sys.get_state(kino.pid).ctx.assigns.chart.option == new_option
  end

  test "subscribe/3 receives events" do
    kino = KinoECharts.new(@option)

    assert :ok = KinoECharts.subscribe(kino, :events, :click)

    assert :ok =
             KinoECharts.dispatch_event(kino, %{"type" => "click", "data" => %{"name" => "a"}})

    assert_receive {:events, %{"type" => "click", "data" => %{"name" => "a"}}}
  end

  test "assets come from the echarts package" do
    assets = KinoECharts.__assets_info__()

    assert assets.js_path == "echarts_kino.js"
    assert File.exists?(assets.archive_path)
  end
end
