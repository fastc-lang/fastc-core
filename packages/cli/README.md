# fastc-core-cli

[![CI](https://github.com/fastc-lang/fastc-core/actions/workflows/ci.yml/badge.svg)](https://github.com/fastc-lang/fastc-core/actions/workflows/ci.yml) [![License](https://img.shields.io/github/license/fastc-lang/fastc-core)](LICENSE)

Package `packages/cli` of [fastc-core](https://github.com/fastc-lang/fastc-core), the fastC standard library repository (one package per directory). It was the repository `fastc-lang/fastc-core-cli` until December 2026; its history is kept here.

> **Status: shipped in the fastC prelude; this package is a facade over it.** The implementation is `mod cli` in the fastC compiler's built-in prelude (since fastC 1.0), so every fastC program can already `use cli::...;` with no dependency. `src/lib.fc` re-exports that surface so the package can be added with `fastc add`, pinned by commit and sha256, and imported under its own name. It has no implementation of its own; moving the code into this package is tracked in [fastc-lang/fastC#65](https://github.com/fastc-lang/fastC/issues/65). CI builds and runs the example against the latest fastC release and against fastC main (built from source) on every push and weekly.
>
> *Correction (2026-12-20): up to and including the `v0.1.0` tag, `src/lib.fc` in the former `fastc-lang/fastc-core-cli` repository was comments only, and an earlier README described the package as not implemented or as shipping from that repository. 0.2.0 is the first version with code.*

Command-line arguments and flag parsing for [fastC](https://github.com/fastc-lang/fastC).

## Two ways to use it

**From the prelude (no dependency).** Works in any fastC program:

```c
use cli::<name>;
```

**As a package.** Pins the code you depend on and shows its capabilities at `fastc add` time:

```bash
fastc add https://github.com/fastc-lang/fastc-core --path packages/cli --name fastc_core_cli
```

`--path` (or the URL form `https://github.com/fastc-lang/fastc-core#packages/cli`) needs a fastC that can add a package from a subdirectory of a repository: fastC main, unreleased (milestone 2.0). With fastC 1.5 or earlier, clone [fastc-core](https://github.com/fastc-lang/fastc-core) and use a path dependency instead: `fastc_core_cli = { path = "../fastc-core/packages/cli" }` under `[dependencies]`.

```c
mod fastc_core_cli;
use fastc_core_cli::<name>;
```

Both run the same code: the package calls into the prelude module. `--name fastc_core_cli` is needed on fastC 1.3, where the default dependency name `fastc-core-cli` cannot appear in a `mod` line; from fastC 1.4 the default works and is imported as `mod fastc_core_cli;`. Do not name the dependency `cli`: that collides with the prelude module (`redefinition of 'cli'`).

## API

```c
pub fn count() -> i32                                  // argc, including argv[0]
pub fn arg_at(i: i32) -> raw(u8)                        // argv[i]; NULL when out of range
pub fn program_name() -> raw(u8)                        // argv[0]
pub fn has_flag(name: raw(u8)) -> bool                  // --name or --name=value present
pub fn flag_value(name: raw(u8)) -> raw(u8)             // --name=value / --name value; NULL if absent
pub fn flag_int(name: raw(u8), fallback: i32) -> i32    // flag_value parsed as i32, else fallback
pub fn is_null(p: raw(u8)) -> bool
pub fn null_arg() -> raw(u8)
```

## Notes

Two flag forms are recognised, `--name=value` and `--name value`; the
first match wins. Single-dash short flags, positionals and generated
usage text are not implemented
([fastc-core-cli#2](https://github.com/fastc-lang/fastc-core-cli/issues/2)).
No capability is needed: argv is a read-only view of process state.

## Capabilities

None. Every function here is a pure computation or a read of process state.

## Example

[`examples/smoke.fc`](examples/smoke.fc), run in a project that added this package (`fastc run -- --count 3 --verbose`):

```c
// fastc-core-cli smoke test. Run with: fastc run -- --count 3 --verbose
// Exits 0 when the flags were parsed as expected.

mod fastc_core_cli;

use fastc_core_cli::flag_int;
use fastc_core_cli::has_flag;
use fastc_core_cli::count;
use io::println;

fn main() -> i32 {
    let n: i32 = flag_int(cstr("count"), 1);
    if (has_flag(cstr("verbose"))) {
        println(cstr("verbose"));
    }
    if ((n == 3) && (has_flag(cstr("verbose")) && (count() == 4))) {
        return 0;
    }
    return 1;
}
```

## CI

The repository's [CI](../../.github/workflows/ci.yml) runs [`scripts/ci-package.sh cli`](../../scripts/ci-package.sh) on Linux and macOS, against the latest fastC release (cosign-verified, as in the fastC install docs) and against fastC main built from source, on every push and pull request and weekly. It fails if `src/lib.fc` has no code or no public items, type-checks and format-checks `src/lib.fc` and the example, then creates a project with `fastc new`, adds this package at the commit under test (`fastc add --path packages/cli` where the compiler supports it, a path dependency otherwise) and runs the example, checking its output.

## Releasing

1. In [CHANGELOG.md](CHANGELOG.md), move the `[Unreleased]` entries under a new `## [X.Y.Z] - YYYY-MM-DD` heading, and set `version` in `fastc.toml` to `X.Y.Z`.
2. Tag the commit on `main` and push: `git tag cli-vX.Y.Z && git push origin cli-vX.Y.Z`.

The repository's [release workflow](../../.github/workflows/release.yml) then creates the GitHub Release `cli-vX.Y.Z` with that changelog section as its notes. It fails if `fastc.toml` has another version or CHANGELOG.md has no section for it.

## License

MIT

## Part of fastC

[fastC](https://github.com/fastc-lang/fastC) is a systems language for verifiable AI-generated software: *specify once, generate freely, verify independently.* It compiles to portable C11. Contracts on public APIs are compiler obligations, and capabilities are typed arguments, so a signature shows what a function may do. See [www.fastc-lang.com](https://www.fastc-lang.com) and the [2.0 roadmap](https://github.com/fastc-lang/fastC/milestones).
