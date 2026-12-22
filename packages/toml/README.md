# fastc-core-toml

[![CI](https://github.com/fastc-lang/fastc-core-toml/actions/workflows/ci.yml/badge.svg)](https://github.com/fastc-lang/fastc-core-toml/actions/workflows/ci.yml) [![Release](https://img.shields.io/github/v/release/fastc-lang/fastc-core-toml?sort=semver)](https://github.com/fastc-lang/fastc-core-toml/releases) [![License](https://img.shields.io/github/license/fastc-lang/fastc-core-toml)](LICENSE)

> **Status: shipped in the fastC prelude; this package is a facade over it.** The implementation is `mod toml` in the fastC compiler's built-in prelude (since fastC 1.0), so every fastC program can already `use toml::...;` with no dependency. `src/lib.fc` re-exports that surface so the package can be added with `fastc add`, pinned by commit and sha256, and imported under its own name. It has no implementation of its own; moving the code into this repository is tracked in [fastc-lang/fastC#65](https://github.com/fastc-lang/fastC/issues/65). CI builds and runs the example against the latest fastC release and against fastC main (built from source) on every push and weekly.
>
> *Correction (2026-12-20): up to and including the `v0.1.0` tag, `src/lib.fc` in this repository was comments only, and an earlier README described the package as not implemented or as shipping from this repository. 0.2.0 is the first version with code.*

Read-only flat-table TOML lookups for [fastC](https://github.com/fastc-lang/fastC).

## Two ways to use it

**From the prelude (no dependency).** Works in any fastC program:

```c
use toml::<name>;
```

**As a package.** Pins the code you depend on and shows its capabilities at `fastc add` time:

```bash
fastc add https://github.com/fastc-lang/fastc-core-toml --name fastc_core_toml
```

```c
mod fastc_core_toml;
use fastc_core_toml::<name>;
```

Both run the same code: the package calls into the prelude module. `--name fastc_core_toml` is needed on fastC 1.3, where the default dependency name `fastc-core-toml` cannot appear in a `mod` line; from fastC 1.4 the default works and is imported as `mod fastc_core_toml;`. Do not name the dependency `toml`: that collides with the prelude module (`redefinition of 'toml'`).

## API

```c
pub fn find_int(text: raw(u8), key: raw(u8), fallback: i64) -> i64
pub fn find_bool(text: raw(u8), key: raw(u8), fallback: bool) -> bool
```

## Notes

Only keys of the root table are read: `[section]` headers end the search,
`# comments` are skipped. Arrays of tables, inline tables, dotted keys,
dates and multi-line strings are not supported. No capability is needed
(reading the file is up to you, for example with `fs::read_to_str`).

## Capabilities

None. Every function here is a pure computation or a read of process state.

## Example

[`examples/smoke.fc`](examples/smoke.fc), run in a project that added this package (`fastc run`):

```c
// fastc-core-toml smoke test. Exits 0 when both keys are found.

mod fastc_core_toml;

use fastc_core_toml::find_int;
use fastc_core_toml::find_bool;

fn main() -> i32 {
    let cfg: raw(u8) = cstr("# service\nport = 8080\ndebug = true\n\n[db]\nport = 5432\n");
    let port: i64 = find_int(cfg, cstr("port"), cast(i64, -1));
    let debug: bool = find_bool(cfg, cstr("debug"), false);
    let missing: i64 = find_int(cfg, cstr("timeout"), cast(i64, 30));
    if ((port == cast(i64, 8080)) && (debug && (missing == cast(i64, 30)))) {
        return 0;
    }
    return 1;
}
```

## CI

[`.github/workflows/ci.yml`](.github/workflows/ci.yml) fails if `src/lib.fc` has no code or no public items, installs fastC (the latest release, cosign-verified as in the fastC install docs, and in a second job fastC main built from source), type-checks and format-checks `src/lib.fc`, then creates a project with `fastc new`, adds this repository with `fastc add` at the commit under test, and runs `examples/smoke.fc`. It runs on Linux and macOS, on every push and pull request and weekly, so a change to the prelude surface breaks this build on fastC main before it ships in a release.

## Releasing

1. Update `CHANGELOG.md`: move the `[Unreleased]` entries under a new `## [X.Y.Z] - YYYY-MM-DD` heading, and bump `version` in `fastc.toml`.
2. Tag and push: `git tag vX.Y.Z && git push origin vX.Y.Z`.
3. [`.github/workflows/release.yml`](.github/workflows/release.yml) creates the GitHub Release with that changelog section as its notes. It fails if the section is missing.

## License

MIT

## Part of fastC

[fastC](https://github.com/fastc-lang/fastC) is a systems language for verifiable AI-generated software: *specify once, generate freely, verify independently.* It compiles to portable C11. Contracts on public APIs are compiler obligations, and capabilities are typed arguments, so a signature shows what a function may do. See [www.fastc-lang.com](https://www.fastc-lang.com) and the [2.0 roadmap](https://github.com/fastc-lang/fastC/milestones).
