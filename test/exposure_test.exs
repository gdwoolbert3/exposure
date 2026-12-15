defmodule ExposureTest do
  use ExUnit.Case, async: false
  use Exposure

  setup_all do
    # Record the :__mode__ that the suite was run with
    default = Application.get_env(:exposure, :__mode__, :compare)
    {:ok, %{default_mode: default}}
  end

  setup ctx do
    # Mode overrides only apply if suite was run normally
    if ctx[:default_mode] == :compare do
      mode = Access.get(ctx, :__mode__, :compare)
      Application.put_env(:exposure, :__mode__, mode)
    end

    :ok
  end

  describe "test_snapshot/3" do
    test_snapshot "will compare result with snapshot" do
      date = ~D[2023-07-15]
      time = ~T[21:00:00.000]

      %{
        date: date,
        datetime: DateTime.new!(date, time),
        float: 3.141592654,
        keyword: [a: 1, b: 2, c: 3],
        list: ["apple", "banana", "orange"],
        map: %{"key" => "value", 1 => "foo"},
        integer: 69_420,
        string: "This is a string.",
        time: time,
        tuple: {:ok, 200}
      }
    end

    @tag :test_tag
    test_snapshot "will access test context", ctx do
      %{context: :old}
      |> Map.merge(ctx)
      |> Map.take([:snapshot, :test_tag])
    end

    # Snapshot generation will fail for this test
    @tag __mode__: :prune
    test_snapshot "will not run test when pruning" do
      # Wrap flunk/0 call with apply/3 to silence dialyzer
      # credo:disable-for-next-line Credo.Check.Refactor.Apply
      apply(ExUnit.Assertions, :flunk, [])
    end

    test "will fail when result doesn't match snapshot" do
      snapshot = Exposure.snapshot_file(__ENV__)

      assert_raise ExUnit.AssertionError, fn ->
        Exposure.handle_snapshot("wrong", snapshot)
      end
    end

    test "will fail with a missing snapshot" do
      snapshot = Exposure.snapshot_file(__ENV__)

      assert_raise ExUnit.AssertionError, fn ->
        Exposure.handle_snapshot(:ok, snapshot)
      end
    end

    @tag __mode__: :generate
    test "will generate a snapshot" do
      snapshot = Exposure.snapshot_file(__ENV__)
      Exposure.handle_snapshot(:ok, snapshot)
      on_exit(fn -> File.rm(snapshot) end)

      assert {:ok, _} = Code.eval_file(snapshot)
    end
  end
end
