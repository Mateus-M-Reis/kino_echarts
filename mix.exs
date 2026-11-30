defmodule KinoECharts.MixProject do
  use Mix.Project

  @version "0.3.0"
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
      {:kino, "~> 0.19"},
      {:ex_doc, "~> 0.34", only: :dev, runtime: false}
    ]
  end

  defp package do
    [
      licenses: ["MIT"],
      files: ~w(lib priv README.md LICENSE NOTICE CHANGELOG.md .formatter.exs mix.exs),
      links: %{"GitHub" => @source_url}
    ]
  end
end
