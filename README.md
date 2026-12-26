# fastc-core

[![CI](https://github.com/fastc-lang/fastc-core/actions/workflows/ci.yml/badge.svg)](https://github.com/fastc-lang/fastc-core/actions/workflows/ci.yml) [![License](https://img.shields.io/github/license/fastc-lang/fastc-core)](LICENSE)

The [fastC](https://github.com/fastc-lang/fastC) standard library packages: one repository, one package per directory.

Each directory under [`packages/`](packages) is a complete fastC package with its own `fastc.toml`, `src/lib.fc`, example, README, CHANGELOG and LICENSE. You depend on a package, not on the repository: `fastc add` fetches the repository at one commit, takes the package's directory, and records the commit, the directory and the SHA-256 of that directory alone in `fastc.lock`. A change to another package does not change the hash of yours.

## Packages

| Package | Directory | Kind | What it does | Capabilities |
|---|---|---|---|---|
| `fastc-core-base64` | [`packages/base64`](packages/base64) | Facade over the prelude (`mod base64`, `base32`, `hex`, since fastC 1.1) | RFC 4648 base64, base32 and hex encoding and decoding | none |
| `fastc-core-bitset` | [`packages/bitset`](packages/bitset) | Native fastC | Allocation-free sets of indices 0 through 63 | none |
| `fastc-core-cli` | [`packages/cli`](packages/cli) | Facade over the prelude (`mod cli`, since 1.0) | Argument and flag parsing | none |
| `fastc-core-crypto-primitives` | [`packages/crypto-primitives`](packages/crypto-primitives) | Facade over the prelude (`mod crypto`, since 1.2) | SHA-256, HMAC-SHA-256, constant-time compare, secure random bytes. **Not audited** | `CapRand` |
| `fastc-core-csv` | [`packages/csv`](packages/csv) | Facade over the prelude (`mod csv`, since 1.5) | RFC 4180 CSV reader and writer | none |
| `fastc-core-http` | [`packages/http`](packages/http) | Facade over the prelude (`mod http`, since 1.0) | Minimal HTTP/1.1 client (GET status) | `CapNetConnect` |
| `fastc-core-json` | [`packages/json`](packages/json) | Facade over the prelude (`mod json`, since 1.0) | JSON encoder and top-level integer-field decoder | none |
| `fastc-core-log` | [`packages/log`](packages/log) | Facade over the prelude (`mod log`, since 1.0) | Structured, leveled logging | none |
| `fastc-core-regex` | [`packages/regex`](packages/regex) | Facade over the prelude (`mod regex`, since 1.2) | Linear-time regular expressions (Thompson NFA / Pike VM, no backreferences) | none |
| `fastc-core-sqlite` | [`packages/sqlite`](packages/sqlite) | **Real package** (FFI, not in the prelude) | Contract-checked bindings to the system libsqlite3 (3.37+) | `CapFsRead` + `CapFsWrite` to open a file |
| `fastc-core-time` | [`packages/time`](packages/time) | Facade over the prelude (`mod time`, `now` since 1.0, the rest since 1.1) | Wall-clock and monotonic time, durations, ISO 8601 | `CapTimeRead` |
| `fastc-core-timer-queue` | [`packages/timer-queue`](packages/timer-queue) | Native fastC | Bounded timers with caller-supplied ticks and cancellation | none |
| `fastc-core-toml` | [`packages/toml`](packages/toml) | Facade over the prelude (`mod toml`, since 1.0) | Read-only flat-table TOML parsing | none |
| `fastc-core-uuid` | [`packages/uuid`](packages/uuid) | Facade over the prelude (`mod uuid`, since 1.1) | UUID v4 generation, parsing and formatting | `CapRand` |

The bitset and timer queue previews are version 0.1.0; the other twelve are version 0.2.0 previews. None has been through the audit cycle described in fastC's [docs/ecosystem.md](https://github.com/fastc-lang/fastC/blob/main/docs/ecosystem.md) yet.

**Facade or real?** A *facade* re-exports a module that ships in the fastC compiler's built-in prelude, so any fastC program can already `use json::...;` with no dependency. The package exists so the code can be added with `fastc add`, pinned by commit and hash, imported under its own name, and so `fastc add` reports the capabilities it uses (functions that take a capability are thin wrappers in `src/lib.fc`). Moving the implementations out of the prelude into these packages is tracked in [fastc-lang/fastC#65](https://github.com/fastc-lang/fastC/issues/65). `sqlite`, `bitset` and `timer-queue` have their own implementations.

## Adding a package

With a fastC that supports packages in a subdirectory of a repository ([fastc-lang/fastC#368](https://github.com/fastc-lang/fastC/pull/368): fastC main once it merges, unreleased, milestone 2.0; fastC 1.5 does not have it):

```bash
fastc add https://github.com/fastc-lang/fastc-core --path packages/json
# the same, as a URL fragment:
fastc add https://github.com/fastc-lang/fastc-core#packages/json
```

```c
mod fastc_core_json;
use fastc_core_json::new_builder;
```

`fastc add` shows the package's capabilities, linked libraries and content hash, then writes:

```toml
# fastc.toml
[dependencies]
fastc-core-json = { git = "https://github.com/fastc-lang/fastc-core", subdir = "packages/json", rev = "<commit>", sha256 = "<hash of packages/json>" }
```

and a `fastc.lock` entry with the same commit (`resolved`), `subdir = "packages/json"` and `sha256`. Add `--rev <commit>` to pin a commit other than the head of `main`, and `--name <name>` to import the package under another name (`fastc add ... --path packages/sqlite --name sqlite` gives `mod sqlite;`). Do not name a facade package after its prelude module (`json`, `log`, ...): the names collide.

**fastC 1.5 and earlier** cannot fetch a package from a subdirectory. Clone this repository and use a path dependency instead (it is pinned by your checkout, not by `fastc.lock`):

```toml
[dependencies]
fastc-core-json = { path = "../fastc-core/packages/json" }
```

## Layout

```text
packages/<name>/      one package: fastc.toml, src/lib.fc, examples/, README.md, CHANGELOG.md, LICENSE
packages/sqlite/tests api and contract test projects (path dependencies on the package)
scripts/ci-package.sh what CI runs for one package; run it locally the same way
.github/workflows/    ci.yml (every package), release.yml (per-package tags), scorecard.yml
```

## CI

[`ci.yml`](.github/workflows/ci.yml) runs on every push and pull request and weekly, on Linux and macOS, against two compilers: the latest fastC release (downloaded with `gh release download`, `SHA256SUMS` verified with cosign against fastC's release workflow identity, then the binary's SHA-256 checked) and fastC main built from source. For every package it runs [`scripts/ci-package.sh`](scripts/ci-package.sh): fail if `src/lib.fc` is only comments, `fastc check` and `fastc fmt --check`, then `fastc new` a project, add the package at the commit under test (with `--path` when the compiler has it, as a path dependency otherwise), run its example and compare the output. For `sqlite` it also installs libsqlite3 and runs the API tests and the contract tests (each misuse must stop on a contract violation).

For each facade, CI uses `fastc doc <module> --json` to check that `src/lib.fc` references every public prelude function through a re-export or wrapper.

CI also runs `fastc prove --level V3 src/lib.fc` in each facade package.
This covers the package's wrappers. Re-exports alone have no bodies to
prove here; prelude implementations and consumer programs need their own
verification. SQLite's FFI implementation still has unresolved obligations.

Run the same checks locally with `fastc` and `z3` on PATH:

```bash
for p in packages/*/; do scripts/ci-package.sh "$(basename "$p")"; done
```

(`http`'s example expects an HTTP server on `127.0.0.1:18080`: `python3 -m http.server 18080 --bind 127.0.0.1`.)

## Versions and releases

Each package is versioned on its own: `version` in its `fastc.toml` and its own `CHANGELOG.md`. A release is a tag `<package>-v<X.Y.Z>` (for example `json-v0.3.0`); [`release.yml`](.github/workflows/release.yml) creates the GitHub Release with the matching section of that package's CHANGELOG. Depend on a commit either way: `fastc add` pins one.

## History

Until December 2026 each package lived in its own repository, `fastc-lang/fastc-core-<name>`. Their full history is imported here under `packages/<name>/` (with `git filter-repo --to-subdirectory-filter`), so `git log -- packages/json` and `git blame` reach back to the first commit. Pull request references in those commit messages were rewritten to name the old repository (`fastc-lang/fastc-core-json#3`). The old repositories' `v0.1.0` tags and releases (documentation-only previews) were not carried over.

## Contributing, security, license

- [CONTRIBUTING.md](CONTRIBUTING.md): outside pull requests are welcome now; start with a `good first issue` and comment to claim it.
- [SECURITY.md](SECURITY.md): report vulnerabilities privately.
- [AGENTS.md](AGENTS.md): for coding agents working in this repository.
- MIT, see [LICENSE](LICENSE). Each package directory carries the same LICENSE, so a fetched package is complete on its own.

## Part of fastC

[fastC](https://github.com/fastc-lang/fastC) is a systems language for verifiable AI-generated software: *specify once, generate freely, verify independently.* It compiles to portable C11. Contracts on public APIs are compiler obligations, and capabilities are typed arguments, so a signature shows what a function may do. See [www.fastc-lang.com](https://www.fastc-lang.com) and the [2.0 roadmap](https://github.com/fastc-lang/fastC/milestones).
