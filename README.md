# Exposure

![CI](https://github.com/gdwoolbert3/exposure/actions/workflows/ci.yml/badge.svg)
[![Package](https://img.shields.io/hexpm/v/exposure.svg)](https://hex.pm/packages/exposure)

`Exposure` is a simple and lightweight snapshot testing library for Elixir

## Installation

This package can be installed by adding `:exposure` to your list of dependencies
in `mix.exs`:

```elixir
def deps do
  [
    {:exposure, "~> 2.0.0", only: [:dev, :test]}
  ]
end
```

## Documentation

For additional documentation, see
[HexDocs](https://hexdocs.pm/exposure/readme.html).

## Usage

`Exposure` is built directly on top of `ExUnit` and integrates seamlessly with
its features (test tags, `setup` and `setup_all` callbacks, `mix test` CLI
options, case templates etc.).

### Defining Snapshot Tests

Snapshot tests can be defined with the `test_snapshot` macro. This macro is
syntactically identical to the standard `test` macro:

```elixir
defmodule SampleTest do
  use ExUnit.Case
  use Exposure

  setup_all do
    %{foo: 1, bar: 2}
  end

  describe "Map.put/3" do
    @tag :sample_tag
    test_snapshot "will add a new pair to a map", ctx do
      ctx
      |> Map.put(:baz, 3)
      |> Map.take([:foo, :bar, :baz])
    end
  end
end
```

### Custom `Mix` Tasks

`Exposure` defines custom `Mix` tasks for common operations. These tasks are
built on top of `mix test` and must therefore be run in the `:test` environment:

```elixir
defmodule MyApp.MixProject do
  use Mix.Project

  def cli do
    [
      preferred_envs: [
        "exposure.gen.snapshots": :test,
        "exposure.prune.snapshots": :test
      ]
    ]
  end

  ...
end
```

#### [`exposure.gen.snapshots`](`Mix.Tasks.Exposure.Gen.Snapshots`)

Once a snapshot test is defined, a snapshot file can be generated with the
following `Mix` task:

```bash
mix exposure.gen.snapshots test/sample_test.exs:11
```

`Exposure` creates a snapshot directory for each test path and a snapshot file
for each test. The snapshot directory structure mirrors the test path directory
structure. For the task above, the command would generate a file at the
following location:

```
test/__snapshots__/sample_test/test_map_put_3_will_add_a_new_pair_to_a_map.snap
```

The generated snapshot files are also designed to be human-readable. The above
file would have the following contents:

```
%{bar: 2, baz: 3, foo: 1}
```

Once a snapshot file has been created, the snapshot test can be run in the same
way as a standard test.

#### [`exposure.prune.snapshots`](`Mix.Tasks.Exposure.Prune.Snapshots`)

`Exposure` also has a `Mix` task for pruning unused snapshots:

```
mix exposure.prune.snapshots
```

### Configuration

`Exposure` supports the following application configuration:

  * `:snapshot_directory` (`t:Path.t/0`) - The name of the directory where
    snapshots are stored. The default value is `"__snapshots__"`.

  * `:snapshot_tag` (`t:atom/0`) - The tag used to identify snapshot tests. The
    default value is `:snapshot`.

  * `:snapshot_name` (`t:mfa/0`) - The function used to construct the snapshot
    file basename from the test function name (`:"test <describe> <test>"`). The
    default implementation replaces consecutive non-alphanumeric characters with
    a single underscore.

    > #### Snapshot File Conflicts {: .tip}
    >
    > This configuration option can be used if the default name generation
    > results in snapshot file name conflicts.

### Test Paths

`Exposure` is designed to support both traditional and non-traditional
[test paths](https://hexdocs.pm/mix/Mix.Tasks.Test.html#module-configuration)
(within both standard and umbrella projects).

In general, `Exposure` creates a separate snapshot directory for each test path.
The only exception is if one test path contains another. In that case, a
snapshot directory is only created in the parent path. For example, consider a
project with the following configuration:

```elixir
defmodule MyApp.MixProject do
  use Mix.Project

  def project do
    [
      test_paths: ["test", "other_test", "other_test/dir"]
    ]
  end

  ...
end
```

`Exposure` would create **two** snapshot directories:

```
test/__snapshots__
other_test/__snapshots__
```

`Exposure` also requires that all snapshot tests exist within one of the project
test paths. In conjunction with the above simplification, this constraint
guarantees a consistent snapshot file location for every test.

## Other Libraries

The `Exposure` API is heavily inspired by the
[`Snapshy`](https://github.com/DCzajkowski/snapshy) library. For the vast
majority of cases, `Snapshy` is more than sufficient. The main differences are
relatively niche:

* `Exposure` has explicit support for non-traditional test paths and umbrella apps.

* `Exposure` supports custom naming rules for snapshot files.

* `Exposure` requires a snapshot to exist before running a test.

* `Exposure` implements custom `Mix` tasks for common operations.

If those differences are unimportant for your project, `Snapshy` may be a better
choice.

Additionally, no discussion of snapshot testing in Elixir would be complete
without mentioning the
[`assert_value`](https://github.com/assert-value/assert_value_elixir) package.
The concept of a snapshot is handled slightly differently in `assert_value` but
the library is robust and mature and definitely worth investigating.
