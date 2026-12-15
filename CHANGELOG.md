# Change Log

All notable changes to this project will be documented in this file.

## [2.0.0] - 2026-12-14

### Changed

  * Default snapshot directory updated to `"__snapshots__"`.

  * Introduction of custom `Mix` tasks.

  * Define `Exposure.pruning?/0` to allow for test optimization.

  * Generation and Pruning modes are now set in application config
    (`EXPOSURE_OVERRIDE` is no longer used).

  * Snapshot matching uses stricter comparison (`===`).

  * `:snapshot_test_tag` configuration renamed to `:snapshot_tag`.

### Links

  * [GitHub](https://github.com/gdwoolbert3/exposure/releases/tag/v2.0.0)
  * [HexDocs](https://hexdocs.pm/exposure/2.0.0/readme.html)

## [1.1.1] - 2025-11-13

### Changed

  * Fetch snapshot directory configuration at runtime.

### Links

  * [GitHub](https://github.com/gdwoolbert3/exposure/releases/tag/v1.1.1)
  * [HexDocs](https://hexdocs.pm/exposure/1.1.1/readme.html)

## [1.1.0] - 2025-05-23

### Changed

  * Umbrella project bugfixes.

### Links

  * [GitHub](https://github.com/gdwoolbert3/exposure/releases/tag/v1.1.0)
  * [HexDocs](https://hexdocs.pm/exposure/1.1.0/readme.html)

## [1.0.0] - 2025-01-29

### Changed

  * Initial implementation.

### Links

  * [GitHub](https://github.com/gdwoolbert3/exposure/releases/tag/v1.0.0)
  * [HexDocs](https://hexdocs.pm/exposure/1.0.0/readme.html)
