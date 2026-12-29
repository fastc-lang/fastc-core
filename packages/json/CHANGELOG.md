# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Re-exports `json::i64_value` (prelude since fastC 1.5); the package now needs fastC 1.5 or later (#5).
- `src/lib.fc` now re-exports the `json` module from the fastC prelude, so the package can be added with `fastc add`, pinned by commit, and imported as `fastc_core_json` (version 0.2.0 in `fastc.toml`). This is the first version with code.
- CI builds and runs the example against the latest fastC release (cosign-verified) and against fastC main built from source, on Linux and macOS, and fails if `src/lib.fc` has no code.

### Changed
- Moved to [fastc-lang/fastc-core](https://github.com/fastc-lang/fastc-core) as `packages/json`, with its git history. Add it with `fastc add https://github.com/fastc-lang/fastc-core --path packages/json` (fastC main), or as a path dependency on a checkout with fastC 1.5 and earlier. The `fastc-lang/fastc-core-json` repository is retired. CI and releases are the repository's: release tags are now `json-vX.Y.Z`.
- README corrected: the implementation is `mod json` in the fastC prelude (since fastC 1.0); this repository is a facade over it.

## [0.1.0] - 2026-06-02

### Added
- Preview release with the planned public API documented in the README. This tag contains no code: `src/lib.fc` is comments only (see the correction in the release notes).

[Unreleased]: https://github.com/fastc-lang/fastc-core/commits/main/packages/json
[0.1.0]: https://github.com/fastc-lang/fastc-core/tree/49e67230dc5f3c492ec21392e933a5ad0d069265/packages/json (the `v0.1.0` tag of the former fastc-core-json repository)
