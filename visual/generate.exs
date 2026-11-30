# Build the browser payloads for the visual smoke run. The generated files are
# intentionally git-ignored; CI regenerates them from ChartGallery fixtures.
out = Path.join(__DIR__, ".generated")
File.rm_rf!(out)
File.mkdir_p!(out)

Code.require_file(Path.expand("../examples/support/chart_gallery.ex", __DIR__))

manifest =
  ChartGallery.charts()
  |> Enum.with_index()
  |> Enum.map(fn {chart, index} ->
    kino = ChartGallery.kino(chart.name)
    state = :sys.get_state(Kino.JS.DataStore)
    data = state.ref_with_data[kino.ref].data

    File.write!(Path.join(out, "#{index}.json"), JSON.encode!(data))

    %{
      index: index,
      name: chart.name,
      series: Enum.map(chart.option["series"], & &1["type"]),
      gl: chart.gl,
      plugins: chart.plugins
    }
  end)

File.write!(Path.join(out, "manifest.json"), JSON.encode!(manifest))
IO.puts("generated #{length(manifest)} chart payloads")
