# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Fixed
- Separate handle operations from the state updates in `close`, `finalize` and `reset` so a verifier with mutable field support can check their postconditions.
- `column_text` and `column_blob` share a counted copy loop that checks for NULL and nonpositive sizes before allocating or reading.
- `open` and `open_memory` explicitly initialize SQLite, including builds with `SQLITE_OMIT_AUTOINIT`.
- `prepare` returns SQLITE_ERROR for input with no SQL statement, including empty strings and comments (#7).

### Added
- `column_name` returns an owned copy of a result column's name or alias, including before the first `step` (#8).
- First implementation: FFI bindings to the system libsqlite3 with a safe, contract-checked layer on top. Misuse (reading a column before `step`, binding index 0, double close, ...) stops on a contract violation.
- The package can be added with `fastc add` (version 0.2.0 in `fastc.toml`).
- API tests and contract tests in CI, run against the latest fastC release (cosign-verified) and against fastC main built from source, on Linux and macOS.

### Changed
- Moved to [fastc-lang/fastc-core](https://github.com/fastc-lang/fastc-core) as `packages/sqlite`, with its git history. Add it with `fastc add https://github.com/fastc-lang/fastc-core --path packages/sqlite` (fastC main), or as a path dependency on a checkout with fastC 1.5 and earlier. The `fastc-lang/fastc-core-sqlite` repository is retired. CI and releases are the repository's: release tags are now `sqlite-vX.Y.Z`.
- Requires fastC 1.5 or later: the FFI wrappers are marked `@panics(no_explicit)`, which fastC 1.4 and earlier cannot parse.
- README corrected: an earlier version said the implementation shipped in the fastC prelude; it did not.

## [0.1.0] - 2026-06-06

### Added
- Preview release with the planned public API documented in the README. This tag contains no code: `src/lib.fc` is comments only (see the correction in the release notes).

[Unreleased]: https://github.com/fastc-lang/fastc-core/commits/main/packages/sqlite
[0.1.0]: https://github.com/fastc-lang/fastc-core/tree/29cc93aa29b7366e0a9fb9ad8f4a8ed25f391c34/packages/sqlite (the `v0.1.0` tag of the former fastc-core-sqlite repository)
