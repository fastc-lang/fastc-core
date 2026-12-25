# fastc-core-crypto-primitives

[![CI](https://github.com/fastc-lang/fastc-core/actions/workflows/ci.yml/badge.svg)](https://github.com/fastc-lang/fastc-core/actions/workflows/ci.yml) [![License](https://img.shields.io/github/license/fastc-lang/fastc-core)](LICENSE)

Package `packages/crypto-primitives` of [fastc-core](https://github.com/fastc-lang/fastc-core), the fastC standard library repository (one package per directory). It was the repository `fastc-lang/fastc-core-crypto-primitives` until December 2026; its history is kept here.

> **Status: shipped in the fastC prelude; this package is a facade over it.** The implementation is `mod crypto` in the fastC compiler's built-in prelude (since fastC 1.2), so every fastC program can already `use crypto::...;` with no dependency. `src/lib.fc` re-exports that surface (functions that take a capability are thin wrappers) so the package can be added with `fastc add`, pinned by commit and sha256, and imported under its own name. It has no implementation of its own; moving the code into this package is tracked in [fastc-lang/fastC#65](https://github.com/fastc-lang/fastC/issues/65). CI builds and runs the example against the latest fastC release and against fastC main (built from source) on every push and weekly.
>
> *Correction (2026-12-20): up to and including the `v0.1.0` tag, `src/lib.fc` in the former `fastc-lang/fastc-core-crypto-primitives` repository was comments only, and an earlier README described the package as not implemented or as shipping from that repository. 0.2.0 is the first version with code.*

SHA-256, HMAC-SHA-256, constant-time compare, secure random bytes for [fastC](https://github.com/fastc-lang/fastC).

## Two ways to use it

**From the prelude (no dependency).** Works in any fastC program:

```c
use crypto::<name>;
```

**As a package.** Pins the code you depend on and shows its capabilities at `fastc add` time:

```bash
fastc add https://github.com/fastc-lang/fastc-core --path packages/crypto-primitives --name fastc_core_crypto_primitives
```

`--path` (or the URL form `https://github.com/fastc-lang/fastc-core#packages/crypto-primitives`) needs a fastC that can add a package from a subdirectory of a repository: fastC main, unreleased (milestone 2.0). With fastC 1.5 or earlier, clone [fastc-core](https://github.com/fastc-lang/fastc-core) and use a path dependency instead: `fastc_core_crypto_primitives = { path = "../fastc-core/packages/crypto-primitives" }` under `[dependencies]`.

```c
mod fastc_core_crypto_primitives;
use fastc_core_crypto_primitives::<name>;
```

Both run the same code: the package calls into the prelude module. `--name fastc_core_crypto_primitives` is needed on fastC 1.3, where the default dependency name `fastc-core-crypto-primitives` cannot appear in a `mod` line; from fastC 1.4 the default works and is imported as `mod fastc_core_crypto_primitives;`. Do not name the dependency `crypto`: that collides with the prelude module (`redefinition of 'crypto'`).

## API

```c
pub fn sha256(data: ref(Vec[u8])) -> Vec[u8]                          // 32 bytes
pub fn hmac_sha256(key: ref(Vec[u8]), data: ref(Vec[u8])) -> Vec[u8]  // 32 bytes
pub fn constant_time_compare(a: ref(Vec[u8]), b: ref(Vec[u8])) -> bool
pub fn random_bytes(c: ref(CapRand), n: usize) -> Vec[u8]
// Streaming SHA-256; Sha256 is re-exported (use fastc_core_crypto_primitives::Sha256;)
pub fn sha256_new() -> Sha256
pub fn sha256_update(ctx: mref(Sha256), data: ref(Vec[u8])) -> void
pub fn sha256_finish(ctx: mref(Sha256)) -> Vec[u8]                   // frees the state
```

## Notes

**Not audited and not certified** (no FIPS 140-3, no CAVP). It passes the
NIST SHA-256 examples and RFC 4231 HMAC test cases 1 to 7, and
`constant_time_compare` has no data-dependent branches in the generated C,
but a C compiler could still introduce some. For production secrets use
libsodium or another vetted library through FFI. There is no password
hashing and no encryption. `random_bytes` needs `ref(CapRand)` and reads
the OS secure source.

## Capabilities

The functions that need `CapRand` take it as a `ref(...)` parameter; mint the token in `main` with `caps::init()` and pass it down. These functions are wrappers in `src/lib.fc` rather than re-exports, so `fastc add` finds `CapRand` in the package source and reports it before you approve the dependency.

## Example

[`examples/smoke.fc`](examples/smoke.fc), run in a project that added this package (`fastc run`):

```c
// fastc-core-crypto-primitives smoke test. Prints SHA-256("abc") in hex and exits 0.

mod fastc_core_crypto_primitives;

use fastc_core_crypto_primitives::Sha256;
use fastc_core_crypto_primitives::sha256;
use fastc_core_crypto_primitives::sha256_new;
use fastc_core_crypto_primitives::sha256_update;
use fastc_core_crypto_primitives::sha256_finish;
use fastc_core_crypto_primitives::hmac_sha256;
use fastc_core_crypto_primitives::constant_time_compare;
use fastc_core_crypto_primitives::random_bytes;

fn main() -> i32 {
    let bundle: Caps = caps::init();
    let msg: Str = str::from_cstr(cstr("abc"));
    let d: Vec[u8] = sha256(addr(msg.data));
    let h: Str = hex::encode(addr(d));
    str::write_line(addr(h));
    let ctx: Sha256 = sha256_new();
    let a: Str = str::from_cstr(cstr("a"));
    let bc: Str = str::from_cstr(cstr("bc"));
    sha256_update(addrm(ctx), addr(a.data));
    sha256_update(addrm(ctx), addr(bc.data));
    let d2: Vec[u8] = sha256_finish(addrm(ctx));
    let key: Vec[u8] = random_bytes(addr(bundle.rand), cast(usize, 32));
    let tag: Vec[u8] = hmac_sha256(addr(key), addr(msg.data));
    let again: Vec[u8] = hmac_sha256(addr(key), addr(msg.data));
    let digest_ok: bool = constant_time_compare(addr(d), addr(d2));
    let tag_ok: bool = constant_time_compare(addr(tag), addr(again));
    if (digest_ok && (tag_ok && (vec::len(addr(key)) == cast(usize, 32)))) {
        return 0;
    }
    return 1;
}
```

## CI

The repository's [CI](../../.github/workflows/ci.yml) runs [`scripts/ci-package.sh crypto-primitives`](../../scripts/ci-package.sh) on Linux and macOS, against the latest fastC release (cosign-verified, as in the fastC install docs) and against fastC main built from source, on every push and pull request and weekly. It fails if `src/lib.fc` has no code or no public items, type-checks and format-checks `src/lib.fc` and the example, then creates a project with `fastc new`, adds this package at the commit under test (`fastc add --path packages/crypto-primitives` where the compiler supports it, a path dependency otherwise) and runs the example, checking its output.

## Releasing

1. In [CHANGELOG.md](CHANGELOG.md), move the `[Unreleased]` entries under a new `## [X.Y.Z] - YYYY-MM-DD` heading, and set `version` in `fastc.toml` to `X.Y.Z`.
2. Tag the commit on `main` and push: `git tag crypto-primitives-vX.Y.Z && git push origin crypto-primitives-vX.Y.Z`.

The repository's [release workflow](../../.github/workflows/release.yml) then creates the GitHub Release `crypto-primitives-vX.Y.Z` with that changelog section as its notes. It fails if `fastc.toml` has another version or CHANGELOG.md has no section for it.

## License

MIT

## Part of fastC

[fastC](https://github.com/fastc-lang/fastC) is a systems language for verifiable AI-generated software: *specify once, generate freely, verify independently.* It compiles to portable C11. Contracts on public APIs are compiler obligations, and capabilities are typed arguments, so a signature shows what a function may do. See [www.fastc-lang.com](https://www.fastc-lang.com) and the [2.0 roadmap](https://github.com/fastc-lang/fastC/milestones).
