# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- `src/lib.fc` now re-exports the `http` module from the fastC prelude, so the package can be added with `fastc add`, pinned by commit, and imported as `fastc_core_http` (version 0.2.0 in `fastc.toml`). This is the first version with code.
- CI builds and runs the example against the latest fastC release (cosign-verified) and against fastC main built from source, on Linux and macOS, and fails if `src/lib.fc` has no code.

### Changed
- Moved to [fastc-lang/fastc-core](https://github.com/fastc-lang/fastc-core) as `packages/http`, with its git history. Add it with `fastc add https://github.com/fastc-lang/fastc-core --path packages/http` (fastC main), or as a path dependency on a checkout with fastC 1.5 and earlier. The `fastc-lang/fastc-core-http` repository is retired. CI and releases are the repository's: release tags are now `http-vX.Y.Z`.
- README corrected: the implementation is `mod http` in the fastC prelude (since fastC 1.0); this repository is a facade over it.

## [0.1.0] - 2026-06-02

### Added
- Preview release with the planned public API documented in the README. This tag contains no code: `src/lib.fc` is comments only (see the correction in the release notes).

[Unreleased]: https://github.com/fastc-lang/fastc-core/commits/main/packages/http
[0.1.0]: https://github.com/fastc-lang/fastc-core/tree/85cb66c4ea312c92c9a673f882e2a99db50dd779/packages/http (the `v0.1.0` tag of the former fastc-core-http repository)
