defmodule Mix.Tasks.Exposure.Gen.Snapshots do
  @shortdoc "Generates snapshots."

  @moduledoc """
  Generates snapshots for a project.

  For additional information, see
  [Custom `Mix` Tasks](README.md#custom-mix-tasks).

  ## Options

  This task supports all `mix test` configuration.

  ## Usage

  ```bash
  mix exposure.gen.snapshots

  mix exposure.gen.snapshots --include my_tag

  mix exposure.gen.snapshots test/my_app_test.exs
  ```
  """

  use Mix.Task

  ################################
  # Task Callbacks
  ################################

  @doc false
  @impl Mix.Task
  @spec run([binary()]) :: :ok
  def run(args) when is_list(args) do
    Application.put_env(:exposure, :__mode__, :generate)

    try do
      Mix.Exposure.test(["--only", Atom.to_string(Exposure.tag()) | args])
    after
      Application.delete_env(:exposure, :__mode__)
      Mix.Task.reenable("test")
    end

    :ok
  end
end
