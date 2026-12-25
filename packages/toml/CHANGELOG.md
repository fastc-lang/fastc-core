# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- `src/lib.fc` now re-exports the `toml` module from the fastC prelude, so the package can be added with `fastc add`, pinned by commit, and imported as `fastc_core_toml` (version 0.2.0 in `fastc.toml`). This is the first version with code.
- CI builds and runs the example against the latest fastC release (cosign-verified) and against fastC main built from source, on Linux and macOS, and fails if `src/lib.fc` has no code.

### Changed
- The example prints the port, debug flag and timeout fallback. CI checks the output (#9).
- Moved to [fastc-lang/fastc-core](https://github.com/fastc-lang/fastc-core) as `packages/toml`, with its git history. Add it with `fastc add https://github.com/fastc-lang/fastc-core --path packages/toml` (fastC main), or as a path dependency on a checkout with fastC 1.5 and earlier. The `fastc-lang/fastc-core-toml` repository is retired. CI and releases are the repository's: release tags are now `toml-vX.Y.Z`.
- README corrected: the implementation is `mod toml` in the fastC prelude (since fastC 1.0); this repository is a facade over it.

## [0.1.0] - 2026-06-02

### Added
- Preview release with the planned public API documented in the README. This tag contains no code: `src/lib.fc` is comments only (see the correction in the release notes).

[Unreleased]: https://github.com/fastc-lang/fastc-core/commits/main/packages/toml
[0.1.0]: https://github.com/fastc-lang/fastc-core/tree/465e19449fc4298a0e47dfa85ca482ba397404ab/packages/toml (the `v0.1.0` tag of the former fastc-core-toml repository)
