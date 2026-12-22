# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed
- Moved to [fastc-lang/fastc-core](https://github.com/fastc-lang/fastc-core) as `packages/csv`, with its git history. Add it with `fastc add https://github.com/fastc-lang/fastc-core --path packages/csv` (fastC main), or as a path dependency on a checkout with fastC 1.5 and earlier. The `fastc-lang/fastc-core-csv` repository is retired. CI and releases are the repository's: release tags are now `csv-vX.Y.Z`.

### Added

- `src/lib.fc` re-exports the fastC prelude's `mod csv` (fastC 1.5 or later), so the package can be added with `fastc add` and imported under its own name: `parse_line`, a streaming `CsvReader` (`reader`, `next_record`), `write_record` and release helpers. `fastc.toml` is at 0.2.0.
- RFC 4180 parsing: quoted fields with delimiters, CR, LF and doubled quotes; LF or CRLF record ends; errors with line and column.
- `examples/smoke.fc`, a runnable example.
- CI that fails if `src/lib.fc` has no code, type-checks and format-checks the package, adds it to a new project with `fastc add` and runs the example, on Linux and macOS, against the latest fastC release (cosign-verified) and fastC main built from source.

[Unreleased]: https://github.com/fastc-lang/fastc-core/commits/main/packages/csv
