# fastc-core-cli

> **Status:** Available today in the fastC compiler's built-in prelude (`use cli::*`). This repository will hold the standalone package once the vendor flow lands; it contains no code yet (`src/lib.fc` is comments only, and so is the `v0.1.0` release). Tracking: [fastc-lang/fastC#65](https://github.com/fastc-lang/fastC/issues/65).

Argv access and flag parsing for [fastC](https://github.com/fastc-lang/fastC).

## Surface

```fc
use cli::count;          // i32 — argv count, including argv[0]
use cli::arg_at;         // (i: i32) -> raw(u8) — argv[i], null when OOB
use cli::program_name;   // raw(u8) — argv[0]

use cli::has_flag;       // (name: raw(u8)) -> bool
use cli::flag_value;     // (name: raw(u8)) -> raw(u8) — null if absent
use cli::flag_int;       // (name: raw(u8), fallback: i32) -> i32

use cli::is_null;        // (p: raw(u8)) -> bool
use cli::null_arg;       // () -> raw(u8) — the NULL sentinel
```

Flag forms accepted (first match wins, later duplicates ignored):

```
--name=value     (one-token, `=` separator)
--name value     (two-token, consumes the next argv slot)
```

## Example

```fc
use cli::flag_int;
use cli::flag_value;
use cli::is_null;
use io::println;
use io::print_int;
use io::put_char;

fn main() -> i32 {
    let n: i32 = flag_int(cstr("count"), 1);
    let name: raw(u8) = flag_value(cstr("name"));
    if (is_null(name)) {
        println(cstr("(no --name)"));
    }
    print_int(n);
    put_char(10);
    return 0;
}
```

## Capability policy

Argv is read-only process state the OS hands you. v1 treats it as
ambient like stdin — no `Cap*` token required. A `CapArgs` token
may be added if the threat model around argv-injection tightens.

## Status

Available in the fastC v1.0 built-in prelude (`use cli::*`). This repository contains no code yet: the `v0.1.0` tag and release mark the documented API, not a code release. It becomes an installable package via `fastc add` once the vendor-consumption flow lands ([fastc-lang/fastC#65](https://github.com/fastc-lang/fastC/issues/65)).

## License

MIT

## Part of fastC

[fastC](https://github.com/fastc-lang/fastC) is a systems language for verifiable AI-generated software: *specify once, generate freely, verify independently.* It compiles to portable C11. Contracts on public APIs are compiler obligations, and capabilities are typed arguments, so a signature shows what a function may do. See [www.fastc-lang.com](https://www.fastc-lang.com) and the [2.0 roadmap](https://github.com/fastc-lang/fastC/milestones).

**2.0:** this package is slated to be one of the first fully verified (V3) `fastc-core` modules, with every contract proven statically and no runtime contract checks left ([fastC#27](https://github.com/fastc-lang/fastC/issues/27), in progress).
