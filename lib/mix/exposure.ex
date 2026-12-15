defmodule Mix.Exposure do
  @moduledoc false

  @test_task "test"

  ################################
  # Public API
  ################################

  @doc false
  @spec test([binary()]) :: :ok
  def test(args) when is_list(args) do
    @test_task
    |> Mix.Task.run(args)
    |> noop?()
    |> if do
      Mix.Task.rerun(@test_task, args)
    else
      Mix.Task.reenable(@test_task)
    end

    :ok
  end

  ################################
  # Private API
  ################################

  defp noop?(:noop), do: true
  defp noop?(list) when is_list(list), do: :noop in list
  defp noop?(_), do: false
end
