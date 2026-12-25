# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed
- The Base32 and hex encoder wrappers now declare the prelude's input length limits so V3 can prove all six calls (#1).
- Moved to [fastc-lang/fastc-core](https://github.com/fastc-lang/fastc-core) as `packages/base64`, with its git history. Add it with `fastc add https://github.com/fastc-lang/fastc-core --path packages/base64` (fastC main), or as a path dependency on a checkout with fastC 1.5 and earlier. The `fastc-lang/fastc-core-base64` repository is retired. CI and releases are the repository's: release tags are now `base64-vX.Y.Z`.

### Added

- `src/lib.fc` re-exports the fastC prelude's `mod base64`, `mod base32` and `mod hex`, so the package can be added with `fastc add` and imported under its own name: RFC 4648 base64 (standard and URL-safe), base32 (standard and extended hex) and hex encoders and decoders. This is the first version with code; `fastc.toml` is at 0.2.0 and requires fastC 1.3 or later.
- `examples/smoke.fc`, a runnable example.
- CI that fails if `src/lib.fc` has no code, type-checks and format-checks the package, adds it to a new project with `fastc add` and runs the example, on Linux and macOS, against the latest fastC release (cosign-verified) and fastC main built from source.

### Fixed

- README and AGENTS.md now say what the package is: a facade over the fastC prelude, with no implementation of its own. Earlier text described it as an independent or finished implementation.

## [0.1.0] - 2026-06-06

### Added

- Preview of the planned API (RFC 4648 base64 encode/decode), documented in the README.

Note: `src/lib.fc` in this tag contained comments only, so the package had no code to vendor. See the correction on the [v0.1.0 release](https://github.com/fastc-lang/fastc-core-base64/releases/tag/v0.1.0).

[Unreleased]: https://github.com/fastc-lang/fastc-core/commits/main/packages/base64
[0.1.0]: https://github.com/fastc-lang/fastc-core/tree/fdd80c551a95057605c7af5e84b78494944a1d6e/packages/base64 (the `v0.1.0` tag of the former fastc-core-base64 repository)
