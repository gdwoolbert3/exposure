defmodule Exposure.MixProject do
  use Mix.Project

  @version "2.0.0"

  ################################
  # Public API
  ################################

  def application do
    [
      extra_applications: [:logger]
    ]
  end

  def cli do
    [
      preferred_envs: [
        ci: :test,
        "exposure.gen.snapshots": :test,
        "exposure.prune.snapshots": :test
      ]
    ]
  end

  def project do
    [
      aliases: [
        ci: [
          "compile --warnings-as-errors",
          "format --check-formatted",
          "credo --strict",
          "test --cover --export-coverage default",
          "dialyzer --format github"
        ]
      ],
      app: :exposure,
      deps: [
        {:ex_doc, "~> 0.40.5", only: :dev, runtime: false},
        {:credo, "~> 1.7.19", only: [:dev, :test], runtime: false},
        {:dialyxir, "~> 1.4.9", only: [:dev, :test], runtime: false},
        {:styler, "~> 1.12.2", only: [:dev, :test], runtime: false}
      ],
      description: """
      Simple and lightweight snapshot testing for Elixir.
      """,
      dialyzer: [
        plt_file: {:no_warn, "dialyzer/dialyzer.plt"},
        plt_add_apps: [:ex_unit, :mix]
      ],
      docs: [
        extras: ["README.md", "CHANGELOG.md"],
        main: "readme",
        source_url: "https://github.com/gdwoolbert3/exposure",
        authors: ["Gordon Woolbert"]
      ],
      elixir: "~> 1.18",
      name: "Exposure",
      package: [
        files: ["lib", "mix.exs", "README*", "LICENSE"],
        maintainers: ["Gordon Woolbert"],
        licenses: ["MIT"],
        links: %{"GitHub" => "https://github.com/gdwoolbert3/exposure"}
      ],
      start_permanent: Mix.env() == :prod,
      version: @version
    ]
  end
end
