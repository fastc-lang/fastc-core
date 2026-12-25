# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- `src/lib.fc` now re-exports the `regex` module from the fastC prelude, so the package can be added with `fastc add`, pinned by commit, and imported as `fastc_core_regex` (version 0.2.0 in `fastc.toml`). This is the first version with code.
- CI builds and runs the example against the latest fastC release (cosign-verified) and against fastC main built from source, on Linux and macOS, and fails if `src/lib.fc` has no code.

### Changed
- The example prints the first match, its byte range and the match count. CI checks the output (#9).
- Moved to [fastc-lang/fastc-core](https://github.com/fastc-lang/fastc-core) as `packages/regex`, with its git history. Add it with `fastc add https://github.com/fastc-lang/fastc-core --path packages/regex` (fastC main), or as a path dependency on a checkout with fastC 1.5 and earlier. The `fastc-lang/fastc-core-regex` repository is retired. CI and releases are the repository's: release tags are now `regex-vX.Y.Z`.
- README corrected: the implementation is `mod regex` in the fastC prelude (since fastC 1.2); this repository is a facade over it.

## [0.1.0] - 2026-06-06

### Added
- Preview release with the planned public API documented in the README. This tag contains no code: `src/lib.fc` is comments only (see the correction in the release notes).

[Unreleased]: https://github.com/fastc-lang/fastc-core/commits/main/packages/regex
[0.1.0]: https://github.com/fastc-lang/fastc-core/tree/b842df9ffeb9fcf01bd49899fa5ee91c067ffd18/packages/regex (the `v0.1.0` tag of the former fastc-core-regex repository)
