defmodule KinoECharts do
  @moduledoc """
  Apache ECharts charts for [Livebook](https://livebook.dev), with no
  Vega-Lite layer in between.

  This package is a compatibility wrapper. The renderer and the Kino
  integration live in the [`echarts`](https://hex.pm/packages/echarts)
  package; `KinoECharts` keeps the `new/2` and `render/2` APIs working for
  existing notebooks. New code can call `ECharts.Kino` directly.

  ## Usage

      Mix.install([{:kino_echarts, "~> 0.8"}])

      KinoECharts.new(%{
        xAxis: %{type: "category", data: ["Mon", "Tue", "Wed"]},
        yAxis: %{type: "value"},
        series: [%{type: "line", data: [120, 200, 150]}]
      })

  Options are passed as a map with string or atom keys and sent to the browser
  as JSON.

  Assets are public, like any Livebook kino. Never put secrets in the option
  map.
  """

  @type kino :: ECharts.Kino.kino()

  @doc """
  Builds a live kino from an ECharts option map.

  See `ECharts.Kino.new/2` for the accepted options.
  """
  @spec new(ECharts.option() | ECharts.Chart.t(), keyword()) :: kino()
  defdelegate new(option_or_chart, opts \\ []), to: ECharts.Kino

  @doc """
  Renders the chart immediately and returns the kino.
  """
  @spec render(ECharts.option() | ECharts.Chart.t(), keyword()) :: kino()
  defdelegate render(option_or_chart, opts \\ []), to: ECharts.Kino

  @doc """
  Pushes a new chart to every connected client.
  """
  @spec push(kino(), ECharts.option() | ECharts.Chart.t()) :: :ok
  defdelegate push(kino, option_or_chart), to: ECharts.Kino

  @doc """
  Subscribes a process to chart events.
  """
  @spec subscribe(kino(), atom()) :: :ok
  defdelegate subscribe(kino, tag), to: ECharts.Kino

  @spec subscribe(kino(), atom(), atom() | String.t()) :: :ok
  def subscribe(kino, tag, filter) when is_atom(tag),
    do: ECharts.Kino.subscribe(kino, tag, filter)

  @spec subscribe(kino(), pid(), atom()) :: :ok
  def subscribe(kino, pid, tag) when is_pid(pid), do: ECharts.Kino.subscribe(kino, pid, tag)

  @spec subscribe(kino(), pid(), atom(), atom() | String.t()) :: :ok
  defdelegate subscribe(kino, pid, tag, filter), to: ECharts.Kino

  @doc false
  defdelegate dispatch_event(kino, payload), to: ECharts.Kino

  @doc false
  defdelegate __assets_info__(), to: ECharts.Kino
end
