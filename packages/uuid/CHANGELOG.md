# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed
- CI checks that the example prints a lowercase version 4 UUID with the RFC 4122 variant (#10).
- Moved to [fastc-lang/fastc-core](https://github.com/fastc-lang/fastc-core) as `packages/uuid`, with its git history. Add it with `fastc add https://github.com/fastc-lang/fastc-core --path packages/uuid` (fastC main), or as a path dependency on a checkout with fastC 1.5 and earlier. The `fastc-lang/fastc-core-uuid` repository is retired. CI and releases are the repository's: release tags are now `uuid-vX.Y.Z`.

### Added

- `src/lib.fc` re-exports the fastC prelude's `mod uuid`, so the package can be added with `fastc add` and imported under its own name: UUID v4 generation, `nil`, `is_nil`, `equal`, `version`, `format` and `parse`. This is the first version with code; `fastc.toml` is at 0.2.0 and requires fastC 1.3 or later.
- `examples/smoke.fc`, a runnable example.
- CI that fails if `src/lib.fc` has no code, type-checks and format-checks the package, adds it to a new project with `fastc add` and runs the example, on Linux and macOS, against the latest fastC release (cosign-verified) and fastC main built from source.

### Fixed

- README and AGENTS.md now say what the package is: a facade over the fastC prelude, with no implementation of its own. Earlier text described it as an independent or finished implementation.

## [0.1.0] - 2026-06-06

### Added

- Preview of the planned API (RFC 4122 v4 UUID generation and parsing), documented in the README.

Note: `src/lib.fc` in this tag contained comments only, so the package had no code to vendor. See the correction on the [v0.1.0 release](https://github.com/fastc-lang/fastc-core-uuid/releases/tag/v0.1.0).

[Unreleased]: https://github.com/fastc-lang/fastc-core/commits/main/packages/uuid
[0.1.0]: https://github.com/fastc-lang/fastc-core/tree/8cd0c7be5ffbd0c80c6e57cc7713406c9c6ed953/packages/uuid (the `v0.1.0` tag of the former fastc-core-uuid repository)
