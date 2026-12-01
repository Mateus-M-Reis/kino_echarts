defmodule KinoECharts.MixProject do
  use Mix.Project

  @version "0.8.0"
  @source_url "https://github.com/Mateus-M-Reis/kino_echarts"

  def project do
    [
      app: :kino_echarts,
      version: @version,
      elixir: "~> 1.15",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      description: "Apache ECharts charts for Livebook",
      package: package(),
      source_url: @source_url,
      homepage_url: @source_url,
      docs: [main: "readme", extras: ["README.md", "CHANGELOG.md", "NOTICE"]]
    ]
  end

  def application do
    [
      extra_applications: [:logger]
    ]
  end

  defp deps do
    [
      {:echarts, echarts_dep()},
      {:kino, "~> 0.19"},
      {:ex_doc, "~> 0.34", only: :dev, runtime: false}
    ]
  end

  # Releases depend on the published core package. For local development
  # against the sibling checkout, run commands with ECHARTS_PATH set:
  #
  #     ECHARTS_PATH=../echarts mix test
  defp echarts_dep do
    case System.get_env("ECHARTS_PATH") do
      nil -> "~> 0.1"
      path -> [path: path]
    end
  end

  defp package do
    [
      licenses: ["MIT"],
      files: ~w(lib README.md LICENSE NOTICE CHANGELOG.md .formatter.exs mix.exs),
      links: %{"GitHub" => @source_url}
    ]
  end
end
