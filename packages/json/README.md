# fastc-core-json

[![CI](https://github.com/fastc-lang/fastc-core/actions/workflows/ci.yml/badge.svg)](https://github.com/fastc-lang/fastc-core/actions/workflows/ci.yml) [![License](https://img.shields.io/github/license/fastc-lang/fastc-core)](LICENSE)

Package `packages/json` of [fastc-core](https://github.com/fastc-lang/fastc-core), the fastC standard library repository (one package per directory). It was the repository `fastc-lang/fastc-core-json` until December 2026; its history is kept here.

> **Status: shipped in the fastC prelude; this package is a facade over it.** The implementation is `mod json` in the fastC compiler's built-in prelude (since fastC 1.0), so every fastC program can already `use json::...;` with no dependency. `src/lib.fc` re-exports that surface so the package can be added with `fastc add`, pinned by commit and sha256, and imported under its own name. It has no implementation of its own; moving the code into this package is tracked in [fastc-lang/fastC#65](https://github.com/fastc-lang/fastC/issues/65). CI builds and runs the example against the latest fastC release and against fastC main (built from source) on every push and weekly.
>
> *Correction (2026-12-20): up to and including the `v0.1.0` tag, `src/lib.fc` in the former `fastc-lang/fastc-core-json` repository was comments only, and an earlier README described the package as not implemented or as shipping from that repository. 0.2.0 is the first version with code.*

JSON encoder and top-level integer decoder for [fastC](https://github.com/fastc-lang/fastC).

## Two ways to use it

**From the prelude (no dependency).** Works in any fastC program:

```c
use json::<name>;
```

**As a package.** Pins the code you depend on and shows its capabilities at `fastc add` time:

```bash
fastc add https://github.com/fastc-lang/fastc-core --path packages/json --name fastc_core_json
```

`--path` (or the URL form `https://github.com/fastc-lang/fastc-core#packages/json`) needs a fastC that can add a package from a subdirectory of a repository: fastC main, unreleased (milestone 2.0). With fastC 1.5 or earlier, clone [fastc-core](https://github.com/fastc-lang/fastc-core) and use a path dependency instead: `fastc_core_json = { path = "../fastc-core/packages/json" }` under `[dependencies]`.

```c
mod fastc_core_json;
use fastc_core_json::<name>;
```

Both run the same code: the package calls into the prelude module. The package requires fastC 1.5 or later for `i64_value`. Import the default dependency name as `mod fastc_core_json;`. Do not name the dependency `json`: that collides with the prelude module (`redefinition of 'json'`).

## API

```c
// Encoder: a builder over a Str. JsonBuilder is a prelude type.
pub fn new_builder() -> JsonBuilder
pub fn obj_start(b: mref(JsonBuilder)) -> void
pub fn obj_end(b: mref(JsonBuilder)) -> void
pub fn arr_start(b: mref(JsonBuilder)) -> void
pub fn arr_end(b: mref(JsonBuilder)) -> void
pub fn key(b: mref(JsonBuilder), k: raw(u8)) -> void
pub fn str_value(b: mref(JsonBuilder), s: raw(u8)) -> void     // escapes " \ and control bytes
pub fn int_value(b: mref(JsonBuilder), n: i32) -> void
pub fn i64_value(b: mref(JsonBuilder), n: i64) -> void
pub fn bool_value(b: mref(JsonBuilder), v: bool) -> void
pub fn null_value(b: mref(JsonBuilder)) -> void
pub fn release_builder(b: mref(JsonBuilder)) -> void

// Decoder slice: an integer field of the top-level object.
pub fn find_int(text: raw(u8), key: raw(u8), fallback: i64) -> i64
```

## Notes

The decoder only extracts top-level integer fields; nested matches are
skipped. A full decoder is planned
([fastc-core#4](https://github.com/fastc-lang/fastc-core/issues/4)).
No capability is needed.

## Capabilities

None. Every function here is a pure computation or a read of process state.

## Example

[`examples/smoke.fc`](examples/smoke.fc), run in a project that added this package (`fastc run`):

```c
// fastc-core-json smoke test. The big field exceeds the i32 range.

mod fastc_core_json;

use fastc_core_json::new_builder;
use fastc_core_json::obj_start;
use fastc_core_json::obj_end;
use fastc_core_json::key;
use fastc_core_json::int_value;
use fastc_core_json::i64_value;
use fastc_core_json::str_value;
use fastc_core_json::bool_value;
use fastc_core_json::release_builder;
use fastc_core_json::find_int;

fn main() -> i32 {
    let b: JsonBuilder = new_builder();
    obj_start(addrm(b));
    key(addrm(b), cstr("id"));
    int_value(addrm(b), 42);
    key(addrm(b), cstr("big"));
    i64_value(addrm(b), cast(i64, 5000000000));
    key(addrm(b), cstr("name"));
    str_value(addrm(b), cstr("alice"));
    key(addrm(b), cstr("ok"));
    bool_value(addrm(b), true);
    obj_end(addrm(b));
    str::write_line(addr(b.out));
    let expected: raw(u8) = cstr("{\"id\":42,\"big\":5000000000,\"name\":\"alice\",\"ok\":true}");
    let want: Str = str::from_cstr(expected);
    let same: bool = str::eq(addr(b.out), addr(want));
    str::dispose(addrm(want));
    release_builder(addrm(b));
    let input: raw(u8) = cstr("{\"id\": 42, \"inner\": {\"count\": 9}, \"count\": 7}");
    let id: i64 = find_int(input, cstr("count"), cast(i64, -1));
    if (same && (id == cast(i64, 7))) {
        return 0;
    }
    return 1;
}
```

## CI

The repository's [CI](../../.github/workflows/ci.yml) runs [`scripts/ci-package.sh json`](../../scripts/ci-package.sh) on Linux and macOS, against the latest fastC release (cosign-verified, as in the fastC install docs) and against fastC main built from source, on every push and pull request and weekly. It fails if `src/lib.fc` has no code or no public items, type-checks and format-checks `src/lib.fc` and the example, then creates a project with `fastc new`, adds this package at the commit under test (`fastc add --path packages/json` where the compiler supports it, a path dependency otherwise) and runs the example, checking its output.

## Releasing

1. In [CHANGELOG.md](CHANGELOG.md), move the `[Unreleased]` entries under a new `## [X.Y.Z] - YYYY-MM-DD` heading, and set `version` in `fastc.toml` to `X.Y.Z`.
2. Tag the commit on `main` and push: `git tag json-vX.Y.Z && git push origin json-vX.Y.Z`.

The repository's [release workflow](../../.github/workflows/release.yml) then creates the GitHub Release `json-vX.Y.Z` with that changelog section as its notes. It fails if `fastc.toml` has another version or CHANGELOG.md has no section for it.

## License

MIT

## Part of fastC

[fastC](https://github.com/fastc-lang/fastC) is a systems language for verifiable AI-generated software: *specify once, generate freely, verify independently.* It compiles to portable C11. Contracts on public APIs are compiler obligations, and capabilities are typed arguments, so a signature shows what a function may do. See [www.fastc-lang.com](https://www.fastc-lang.com) and the [2.0 roadmap](https://github.com/fastc-lang/fastC/milestones).
