# fastc-core-uuid

[![CI](https://github.com/fastc-lang/fastc-core/actions/workflows/ci.yml/badge.svg)](https://github.com/fastc-lang/fastc-core/actions/workflows/ci.yml) [![License](https://img.shields.io/github/license/fastc-lang/fastc-core)](LICENSE)

Package `packages/uuid` of [fastc-core](https://github.com/fastc-lang/fastc-core), the fastC standard library repository (one package per directory). It was the repository `fastc-lang/fastc-core-uuid` until December 2026; its history is kept here.

> **Status: shipped in the fastC prelude; this package is a facade over it.** The implementation is `mod uuid` in the fastC compiler's built-in prelude (since fastC 1.1), so every fastC program can already `use uuid::...;` with no dependency. `src/lib.fc` re-exports that surface (functions that take a capability are thin wrappers) so the package can be added with `fastc add`, pinned by commit and sha256, and imported under its own name. It has no implementation of its own; moving the code into this package is tracked in [fastc-lang/fastC#65](https://github.com/fastc-lang/fastC/issues/65). CI builds and runs the example against the latest fastC release and against fastC main (built from source) on every push and weekly.
>
> *Correction (2026-12-20): up to and including the `v0.1.0` tag, `src/lib.fc` in the former `fastc-lang/fastc-core-uuid` repository was comments only, and an earlier README described the package as not implemented or as shipping from that repository. 0.2.0 is the first version with code.*

RFC 9562 (RFC 4122) UUIDs: v4 generation, parse, format for [fastC](https://github.com/fastc-lang/fastC).

## Two ways to use it

**From the prelude (no dependency).** Works in any fastC program:

```c
use uuid::<name>;
```

**As a package.** Pins the code you depend on and shows its capabilities at `fastc add` time:

```bash
fastc add https://github.com/fastc-lang/fastc-core --path packages/uuid --name fastc_core_uuid
```

`--path` (or the URL form `https://github.com/fastc-lang/fastc-core#packages/uuid`) needs a fastC that can add a package from a subdirectory of a repository: fastC main, unreleased (milestone 2.0). With fastC 1.5 or earlier, clone [fastc-core](https://github.com/fastc-lang/fastc-core) and use a path dependency instead: `fastc_core_uuid = { path = "../fastc-core/packages/uuid" }` under `[dependencies]`.

```c
mod fastc_core_uuid;
use fastc_core_uuid::<name>;
```

Both run the same code: the package calls into the prelude module. `--name fastc_core_uuid` is needed on fastC 1.3, where the default dependency name `fastc-core-uuid` cannot appear in a `mod` line; from fastC 1.4 the default works and is imported as `mod fastc_core_uuid;`. Do not name the dependency `uuid`: that collides with the prelude module (`redefinition of 'uuid'`).

## API

```c
// Uuid { hi: u64, lo: u64 } is a prelude type (RFC byte layout, big-endian halves).
pub fn v4(c: ref(CapRand)) -> Uuid
pub fn nil() -> Uuid
pub fn is_nil(u: Uuid) -> bool
pub fn equal(a: Uuid, b: Uuid) -> bool
pub fn version(u: Uuid) -> i32
pub fn format(u: Uuid) -> Str                  // lower-case 8-4-4-4-12
pub fn parse(s: ref(Str)) -> opt(Uuid)         // 36-byte 8-4-4-4-12, either case
```

## Notes

`v4` needs `ref(CapRand)` and reads the OS secure source (`getrandom`,
`arc4random_buf`, WASI `random_get`), never the seedable `rand::next_u32`
stream. Its version and variant bits are `@ensures` clauses, checked at
run time. `parse` rejects braces, `urn:uuid:`, missing hyphens and
whitespace. Versions 1, 6 and 7 are not implemented.

## Capabilities

The functions that need `CapRand` take it as a `ref(...)` parameter; mint the token in `main` with `caps::init()` and pass it down. These functions are wrappers in `src/lib.fc` rather than re-exports, so `fastc add` finds `CapRand` in the package source and reports it before you approve the dependency.

## Example

[`examples/smoke.fc`](examples/smoke.fc), run in a project that added this package (`fastc run`):

```c
// fastc-core-uuid smoke test. Prints a random v4 UUID and exits 0.

mod fastc_core_uuid;

use fastc_core_uuid::v4;
use fastc_core_uuid::format;
use fastc_core_uuid::parse;
use fastc_core_uuid::version;
use fastc_core_uuid::equal;
use fastc_core_uuid::nil;
use fastc_core_uuid::is_nil;

fn main() -> i32 {
    let bundle: Caps = caps::init();
    let u: Uuid = v4(addr(bundle.rand));
    let s: Str = format(u);
    str::write_line(addr(s));
    let other: Uuid = v4(addr(bundle.rand));
    if let back = unwrap_checked(parse(addr(s))) {
        if ((version(back) == 4) && (equal(back, u) && (!equal(u, other) && is_nil(nil())))) {
            return 0;
        }
    }
    return 1;
}
```

## CI

The repository's [CI](../../.github/workflows/ci.yml) runs [`scripts/ci-package.sh uuid`](../../scripts/ci-package.sh) on Linux and macOS, against the latest fastC release (cosign-verified, as in the fastC install docs) and against fastC main built from source, on every push and pull request and weekly. It fails if `src/lib.fc` has no code or no public items, type-checks and format-checks `src/lib.fc` and the example, then creates a project with `fastc new`, adds this package at the commit under test (`fastc add --path packages/uuid` where the compiler supports it, a path dependency otherwise) and runs the example, checking its output.

## Releasing

1. In [CHANGELOG.md](CHANGELOG.md), move the `[Unreleased]` entries under a new `## [X.Y.Z] - YYYY-MM-DD` heading, and set `version` in `fastc.toml` to `X.Y.Z`.
2. Tag the commit on `main` and push: `git tag uuid-vX.Y.Z && git push origin uuid-vX.Y.Z`.

The repository's [release workflow](../../.github/workflows/release.yml) then creates the GitHub Release `uuid-vX.Y.Z` with that changelog section as its notes. It fails if `fastc.toml` has another version or CHANGELOG.md has no section for it.

## License

MIT

## Part of fastC

[fastC](https://github.com/fastc-lang/fastC) is a systems language for verifiable AI-generated software: *specify once, generate freely, verify independently.* It compiles to portable C11. Contracts on public APIs are compiler obligations, and capabilities are typed arguments, so a signature shows what a function may do. See [www.fastc-lang.com](https://www.fastc-lang.com) and the [2.0 roadmap](https://github.com/fastc-lang/fastC/milestones).
