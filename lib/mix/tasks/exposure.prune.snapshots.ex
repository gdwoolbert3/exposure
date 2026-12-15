defmodule Mix.Tasks.Exposure.Prune.Snapshots do
  @shortdoc "Prunes unused snapshots."

  @moduledoc """
  Prunes unused snapshots from a project.

  For additional information, see
  [Custom `Mix` Tasks](README.md#custom-mix-tasks).

  > #### Snapshot Coverage {: .warning}
  >
  > Active snapshots are determined by a `mix test` invocation that includes the
  > given options. Tests are not evaluated during this process (see
  > `Exposure.pruning?/0`) **BUT** they must be reachable. In practice,
  > unreachable tests (ie tests excluded by `ExUnit.configure/1`) will be pruned
  > regardless of whether or not they are active. In these cases, the `mix test`
  > configuration options should be used to _include_ tests that would be
  > excluded by default.

  ## Options

  In addition to `mix test` configuration, this task supports the following
  options:

    * `--delete` - Whether or not to delete unused snapshots. Unused snapshots
      are logged by default, **NOT** deleted. Note that deleting unused snapshot
      files requires explicit confirmation.

  ## Usage

  ```bash
  mix exposure.prune.snapshots

  mix exposure.prune.snapshots --delete --include my_skipped_tag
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
    directory = Exposure.directory()
    table = Exposure.snapshot_table()
    {delete?, args} = clean_args(args)
    :ets.new(table, [:set, :public, :named_table, {:write_concurrency, true}])

    snapshots =
      Enum.flat_map(Exposure.split_test_paths(), fn test_path ->
        test_path = Path.join(test_path)

        [test_path, directory, "**", "*.snap"]
        |> Path.join()
        |> Path.wildcard()
        |> Enum.map(&{&1})
      end)

    :ets.insert(table, snapshots)
    Application.put_env(:exposure, :__mode__, :prune)

    try do
      Mix.Exposure.test(["--only", Atom.to_string(Exposure.tag()) | args])

      snapshots =
        table
        |> :ets.tab2list()
        |> Enum.map(fn {snapshot} -> snapshot end)

      with [_ | _] <- snapshots do
        shell = Mix.shell()
        count = length(snapshots)

        shell.info("""
        The following snapshots are stale:

        #{Enum.map_join(snapshots, "\n", &"  - #{Path.relative_to_cwd(&1)}")}
        """)

        if delete? and shell.yes?("Delete #{count} snapshots?") do
          Enum.each(snapshots, &File.rm!/1)
        else
          Mix.raise("Found #{count} stale snapshots.")
        end
      end
    after
      Application.delete_env(:exposure, :__mode__)
      :ets.delete(table)
      Mix.Task.reenable("test")
    end

    :ok
  end

  ################################
  # Private API
  ################################

  # Manually handle `--delete` to retain remaining args.
  defp clean_args(args, delete? \\ false, acc \\ [])
  defp clean_args(["--delete" | args], _, acc), do: clean_args(args, true, acc)
  defp clean_args([arg | args], delete?, acc), do: clean_args(args, delete?, [arg | acc])
  defp clean_args([], delete?, acc), do: {delete?, Enum.reverse(acc)}
end
