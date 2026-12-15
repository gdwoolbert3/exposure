defmodule Exposure do
  @moduledoc """
  `Exposure` implements snapshot testing for Elixir projects.

  For more information, see [Usage](README.md#usage).
  """

  @default_directory "__snapshots__"
  @default_test_paths ["test"]
  @default_tag :snapshot

  @inspect_opts %Inspect.Opts{
    printable_limit: :infinity,
    limit: :infinity,
    pretty: true
  }

  @snapshot_table :__exposure_snapshots__

  ################################
  # Public API
  ################################

  @doc """
  Returns whether or not snapshots are being pruned.

  > #### Usage {: .tip}
  >
  > Despite being implemented on top of
  > [`mix test`](README.md#custom-mix-tasks), `mix exposure.prune.snapshots`
  > does **NOT** run the underlying test. The primary purpose of this function
  > is to enable conditional skipping of unnecessary test setup.

  ## Examples

  ```elixir
  setup do
    if not Exposure.pruning?() do
      my_expensive_fun()
    end

    :ok
  end
  ```
  """
  @spec pruning? :: boolean()
  def pruning?, do: Application.get_env(:exposure, :__mode__) == :prune

  @doc """
  Defines a snapshot test.

  ## Examples

  ```elixir
  describe "my_fun/3" do
    test_snapshot "works as expected" do
      my_fun("foo", 123)
    end

    test_snapshot "works as expected with context", ctx do
      my_fun("foo", 123, ctx[:my_tag])
    end
  end
  ```
  """
  @spec test_snapshot(String.t(), Macro.t(), keyword()) :: Macro.t()
  defmacro test_snapshot(name, context \\ quote(do: _), opts) do
    expr = Keyword.fetch!(opts, :do)

    quote do
      @tag unquote(tag())
      test unquote(name), unquote(context) do
        snapshot = Exposure.snapshot_file(__ENV__)

        if Exposure.pruning?() do
          Exposure.mark_snapshot(snapshot)
        else
          Exposure.handle_snapshot(unquote(expr), snapshot)
        end
      end
    end
  end

  @doc false
  @spec directory :: Path.t()
  def directory do
    case Application.fetch_env(:exposure, :snapshot_directory) do
      {:ok, directory} when is_binary(directory) -> directory
      _ -> @default_directory
    end
  end

  @doc false
  @spec handle_snapshot(term(), Path.t()) :: :ok
  def handle_snapshot(value, snapshot) when is_binary(snapshot) do
    cond do
      Application.get_env(:exposure, :__mode__) == :generate ->
        snapshot
        |> Path.dirname()
        |> File.mkdir_p!()

        contents =
          value
          |> Inspect.Algebra.to_doc(@inspect_opts)
          |> Inspect.Algebra.group()
          |> Inspect.Algebra.concat(Inspect.Algebra.line())
          |> Inspect.Algebra.format(80)

        File.write!(snapshot, contents)

      File.exists?(snapshot) ->
        case Code.eval_file(snapshot) do
          {^value, _} ->
            :ok

          {expected, _} ->
            raise ExUnit.AssertionError,
              left: value,
              right: expected,
              expr: "value == snapshot",
              message: """
              Value does not match snapshot.

                #{Path.relative_to_cwd(snapshot)}
              """
        end

      true ->
        raise ExUnit.AssertionError, message: "No snapshot for test."
    end
  end

  @doc false
  @spec mark_snapshot(Path.t()) :: :ok
  def mark_snapshot(snapshot) when is_binary(snapshot) do
    with table when table != :undefined <- :ets.whereis(@snapshot_table) do
      :ets.delete(table, snapshot)
    end

    :ok
  end

  @doc false
  @spec snapshot_file(Macro.Env.t()) :: Path.t()
  def snapshot_file(%Macro.Env{file: file, function: {test, _}}) do
    project = Mix.Project.get!()
    file = Path.split(file)

    {paths, directory} =
      with nil <- :persistent_term.get({__MODULE__, project}, nil) do
        config = {split_test_paths(), directory()}
        :persistent_term.put({__MODULE__, project}, config)
        config
      end

    case Enum.find(paths, &List.starts_with?(file, &1)) do
      path when is_list(path) ->
        test = Atom.to_string(test)

        sub_path =
          file
          |> Enum.drop(length(path))
          |> List.update_at(-1, &Path.rootname/1)

        basename =
          :exposure
          |> Application.fetch_env(:snapshot_name)
          |> case do
            {:ok, {mod, fun, args}} when is_atom(mod) and is_atom(fun) and is_list(args) ->
              apply(mod, fun, [test | args])

            _ ->
              test
              |> String.downcase()
              |> String.replace(~r/[^a-z0-9]+/, "_")
          end
          |> Kernel.<>(".snap")

        path
        |> Enum.concat([directory | sub_path])
        |> List.insert_at(-1, basename)
        |> Path.join()

      nil ->
        raise ArgumentError, "Snapshot tests must be defined in a test path."
    end
  end

  @doc false
  @spec snapshot_table :: :ets.table()
  def snapshot_table, do: @snapshot_table

  @doc false
  @spec split_test_paths :: [[String.t()]]
  def split_test_paths do
    root_path = File.cwd!()

    Mix.Project.umbrella?()
    |> if do
      Enum.flat_map(Mix.Project.apps_paths(), fn {app, app_path} ->
        app_path = Path.expand(app_path, root_path)

        # credo:disable-for-next-line Credo.Check.Refactor.Nesting
        Mix.Project.in_project(app, app_path, fn _ ->
          app_test_paths(app_path)
        end)
      end)
    else
      app_test_paths(root_path)
    end
    |> Enum.map(&Path.split/1)
    |> Enum.sort()
    |> Enum.reduce([], fn
      path, [] ->
        [path]

      path, [last | _] = paths ->
        if List.starts_with?(path, last) do
          paths
        else
          [path | paths]
        end
    end)
  end

  @doc false
  @spec tag :: atom()
  def tag do
    case Application.fetch_env(:exposure, :snapshot_tag) do
      {:ok, tag} when is_atom(tag) and not is_nil(tag) -> tag
      _ -> @default_tag
    end
  end

  @doc false
  @spec __using__(keyword()) :: Macro.t()
  defmacro __using__(_) do
    quote do
      import Exposure, only: [test_snapshot: 2, test_snapshot: 3]
    end
  end

  ################################
  # Private API
  ################################

  defp app_test_paths(app_path) do
    Mix.Project.config()
    |> Keyword.get(:test_paths, @default_test_paths)
    |> Enum.map(&Path.expand(&1, app_path))
  end
end
