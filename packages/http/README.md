# fastc-core-http

[![CI](https://github.com/fastc-lang/fastc-core/actions/workflows/ci.yml/badge.svg)](https://github.com/fastc-lang/fastc-core/actions/workflows/ci.yml) [![License](https://img.shields.io/github/license/fastc-lang/fastc-core)](LICENSE)

Package `packages/http` of [fastc-core](https://github.com/fastc-lang/fastc-core), the fastC standard library repository (one package per directory). It was the repository `fastc-lang/fastc-core-http` until December 2026; its history is kept here.

> **Status: shipped in the fastC prelude; this package is a facade over it.** The implementation is `mod http` in the fastC compiler's built-in prelude (since fastC 1.0), so every fastC program can already `use http::...;` with no dependency. `src/lib.fc` re-exports that surface (functions that take a capability are thin wrappers) so the package can be added with `fastc add`, pinned by commit and sha256, and imported under its own name. It has no implementation of its own; moving the code into this package is tracked in [fastc-lang/fastC#65](https://github.com/fastc-lang/fastC/issues/65). CI builds and runs the example against the latest fastC release and against fastC main (built from source) on every push and weekly.
>
> *Correction (2026-12-20): up to and including the `v0.1.0` tag, `src/lib.fc` in the former `fastc-lang/fastc-core-http` repository was comments only, and an earlier README described the package as not implemented or as shipping from that repository. 0.2.0 is the first version with code.*

HTTP/1.1 GET status client, gated on CapNetConnect for [fastC](https://github.com/fastc-lang/fastC).

## Two ways to use it

**From the prelude (no dependency).** Works in any fastC program:

```c
use http::<name>;
```

**As a package.** Pins the code you depend on and shows its capabilities at `fastc add` time:

```bash
fastc add https://github.com/fastc-lang/fastc-core --path packages/http --name fastc_core_http
```

`--path` (or the URL form `https://github.com/fastc-lang/fastc-core#packages/http`) needs a fastC that can add a package from a subdirectory of a repository: fastC main, unreleased (milestone 2.0). With fastC 1.5 or earlier, clone [fastc-core](https://github.com/fastc-lang/fastc-core) and use a path dependency instead: `fastc_core_http = { path = "../fastc-core/packages/http" }` under `[dependencies]`.

```c
mod fastc_core_http;
use fastc_core_http::<name>;
```

Both run the same code: the package calls into the prelude module. `--name fastc_core_http` is needed on fastC 1.3, where the default dependency name `fastc-core-http` cannot appear in a `mod` line; from fastC 1.4 the default works and is imported as `mod fastc_core_http;`. Do not name the dependency `http`: that collides with the prelude module (`redefinition of 'http'`).

## API

```c
pub fn get_status(c: ref(CapNetConnect), host: raw(u8), port: i32, path: raw(u8)) -> i32
```

## Notes

v1 covers `GET` and the status code only: no bodies, headers, other
methods, redirects or TLS. On WASI the runtime returns -1 until
`wasi:sockets` is stable. The `CapNetConnect` token is minted in `main`
with `caps::init()`; code without it in its signature cannot reach the
network.

## Capabilities

The functions that need `CapNetConnect` take it as a `ref(...)` parameter; mint the token in `main` with `caps::init()` and pass it down. These functions are wrappers in `src/lib.fc` rather than re-exports, so `fastc add` finds `CapNetConnect` in the package source and reports it before you approve the dependency.

## Example

[`examples/smoke.fc`](examples/smoke.fc), run in a project that added this package (`fastc run`):

```c
// fastc-core-http smoke test. Expects an HTTP server on 127.0.0.1:18080
// (CI starts `python3 -m http.server`). Exits 0 when it answers 200.

mod fastc_core_http;

use fastc_core_http::get_status;
use io::print_int;

fn main() -> i32 {
    let bundle: Caps = caps::init();
    let status: i32 = get_status(addr(bundle.net_connect), cstr("127.0.0.1"), 18080, cstr("/"));
    print_int(status);
    if (status == 200) {
        return 0;
    }
    return 1;
}
```

## CI

The repository's [CI](../../.github/workflows/ci.yml) runs [`scripts/ci-package.sh http`](../../scripts/ci-package.sh) on Linux and macOS, against the latest fastC release (cosign-verified, as in the fastC install docs) and against fastC main built from source, on every push and pull request and weekly. It fails if `src/lib.fc` has no code or no public items, type-checks and format-checks `src/lib.fc` and the example, then creates a project with `fastc new`, adds this package at the commit under test (`fastc add --path packages/http` where the compiler supports it, a path dependency otherwise) and runs the example, checking its output.

## Releasing

1. In [CHANGELOG.md](CHANGELOG.md), move the `[Unreleased]` entries under a new `## [X.Y.Z] - YYYY-MM-DD` heading, and set `version` in `fastc.toml` to `X.Y.Z`.
2. Tag the commit on `main` and push: `git tag http-vX.Y.Z && git push origin http-vX.Y.Z`.

The repository's [release workflow](../../.github/workflows/release.yml) then creates the GitHub Release `http-vX.Y.Z` with that changelog section as its notes. It fails if `fastc.toml` has another version or CHANGELOG.md has no section for it.

## License

MIT

## Part of fastC

[fastC](https://github.com/fastc-lang/fastC) is a systems language for verifiable AI-generated software: *specify once, generate freely, verify independently.* It compiles to portable C11. Contracts on public APIs are compiler obligations, and capabilities are typed arguments, so a signature shows what a function may do. See [www.fastc-lang.com](https://www.fastc-lang.com) and the [2.0 roadmap](https://github.com/fastc-lang/fastC/milestones).
