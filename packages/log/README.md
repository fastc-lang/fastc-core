# fastc-core-log

[![CI](https://github.com/fastc-lang/fastc-core-log/actions/workflows/ci.yml/badge.svg)](https://github.com/fastc-lang/fastc-core-log/actions/workflows/ci.yml) [![Release](https://img.shields.io/github/v/release/fastc-lang/fastc-core-log?sort=semver)](https://github.com/fastc-lang/fastc-core-log/releases) [![License](https://img.shields.io/github/license/fastc-lang/fastc-core-log)](LICENSE)

> **Status: shipped in the fastC prelude; this package is a facade over it.** The implementation is `mod log` in the fastC compiler's built-in prelude (since fastC 1.0), so every fastC program can already `use log::...;` with no dependency. `src/lib.fc` re-exports that surface so the package can be added with `fastc add`, pinned by commit and sha256, and imported under its own name. It has no implementation of its own; moving the code into this repository is tracked in [fastc-lang/fastC#65](https://github.com/fastc-lang/fastC/issues/65). CI builds and runs the example against the latest fastC release and against fastC main (built from source) on every push and weekly.
>
> *Correction (2026-12-20): up to and including the `v0.1.0` tag, `src/lib.fc` in this repository was comments only, and an earlier README described the package as not implemented or as shipping from this repository. 0.2.0 is the first version with code.*

Leveled, structured logging to stdout for [fastC](https://github.com/fastc-lang/fastC).

## Two ways to use it

**From the prelude (no dependency).** Works in any fastC program:

```c
use log::<name>;
```

**As a package.** Pins the code you depend on and shows its capabilities at `fastc add` time:

```bash
fastc add https://github.com/fastc-lang/fastc-core-log --name fastc_core_log
```

```c
mod fastc_core_log;
use fastc_core_log::<name>;
```

Both run the same code: the package calls into the prelude module. `--name fastc_core_log` is needed on fastC 1.3, where the default dependency name `fastc-core-log` cannot appear in a `mod` line; from fastC 1.4 the default works and is imported as `mod fastc_core_log;`. Do not name the dependency `log`: that collides with the prelude module (`redefinition of 'log'`).

## API

```c
pub fn debug(msg: raw(u8)) -> void      // "[DEBUG] msg"
pub fn info(msg: raw(u8)) -> void       // "[INFO] msg"
pub fn warn(msg: raw(u8)) -> void       // "[WARN] msg"
pub fn error(msg: raw(u8)) -> void      // "[ERROR] msg"
pub fn kv_int(key: raw(u8), value: i32) -> void        // key=value, same line as the next level call
pub fn kv_str(key: raw(u8), value: raw(u8)) -> void    // key="value" (no escaping)
pub fn level_debug() -> i32             // 0
pub fn level_info() -> i32              // 1
pub fn level_warn() -> i32              // 2
pub fn level_error() -> i32             // 3
```

## Notes

Every call writes to stdout and allocates nothing, so it is usable inside
`@noalloc` functions. There is no runtime level filter yet (every level is
printed), no file or syslog sink, and `kv_str` does not escape quotes.
No capability is needed.

## Capabilities

None. Every function here is a pure computation or a read of process state.

## Example

[`examples/smoke.fc`](examples/smoke.fc), run in a project that added this package (`fastc run`):

```c
// fastc-core-log smoke test. Prints two lines and exits 0.

mod fastc_core_log;

use fastc_core_log::info;
use fastc_core_log::warn;
use fastc_core_log::kv_int;
use fastc_core_log::kv_str;

fn main() -> i32 {
    kv_str(cstr("user"), cstr("alice"));
    kv_int(cstr("requests"), 42);
    info(cstr("hourly stats"));
    warn(cstr("disk 91% full"));
    return 0;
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
