# fastc-core-toml

> **Status:** Available today in the fastC compiler's built-in prelude (`use toml::*`). This repository will hold the standalone package once the vendor flow lands; it contains no code yet (`src/lib.fc` is comments only, and so is the `v0.1.0` release). Tracking: [fastc-lang/fastC#65](https://github.com/fastc-lang/fastC/issues/65).

Read-only flat-table TOML parser for [fastC](https://github.com/fastc-lang/fastC).

## Surface

```fc
use toml::find_int;     // (text, key, fallback) -> i64
use toml::find_bool;    // (text, key, fallback) -> bool
```

Both lookups are scoped to the **root table**. Keys inside
`[section]` headers are skipped. Comments (`# ...`) are honored.

## Example

```fc
use toml::find_int;
use toml::find_bool;

let cfg: raw(u8) = cstr("\
# server config\n\
port = 8080\n\
debug = true\n\
\n\
[deploy]\n\
port = 9999   # section-scoped, NOT found by root lookup\n\
");

let port: i64 = find_int(cfg, cstr("port"), cast(i64, -1));     // 8080
let debug: bool = find_bool(cfg, cstr("debug"), false);          // true
let absent: i64 = find_int(cfg, cstr("missing"), cast(i64, 42)); // 42
```

## Out of scope (v1)

Arrays of tables, inline tables, dotted-key paths, date / time
values, multi-line strings, section-scoped lookups. The 80% case
is "pull a port / timeout / feature flag out of `fastc.toml`-shaped
config" — that's what v1 covers.

## Status

Available in the fastC v1.0 built-in prelude (`use toml::*`). This repository contains no code yet: the `v0.1.0` tag and release mark the documented API, not a code release. It becomes an installable package via `fastc add` once the vendor-consumption flow lands ([fastc-lang/fastC#65](https://github.com/fastc-lang/fastC/issues/65)).

## License

MIT

## Part of fastC

[fastC](https://github.com/fastc-lang/fastC) is a systems language for verifiable AI-generated software: *specify once, generate freely, verify independently.* It compiles to portable C11. Contracts on public APIs are compiler obligations, and capabilities are typed arguments, so a signature shows what a function may do. See [www.fastc-lang.com](https://www.fastc-lang.com) and the [2.0 roadmap](https://github.com/fastc-lang/fastC/milestones).
