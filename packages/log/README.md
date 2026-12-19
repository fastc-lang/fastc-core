# fastc-core-log

> **Status:** Available today in the fastC compiler's built-in prelude (`use log::*`). This repository will hold the standalone package once the vendor flow lands; it contains no code yet (`src/lib.fc` is comments only, and so is the `v0.1.0` release). Tracking: [fastc-lang/fastC#65](https://github.com/fastc-lang/fastC/issues/65).

Structured leveled logging for [fastC](https://github.com/fastc-lang/fastC).

## Surface

```fc
use log::debug;
use log::info;
use log::warn;
use log::error;
use log::kv_int;
use log::kv_str;

// Threshold levels:
use log::level_debug;   // 0
use log::level_info;    // 1
use log::level_warn;    // 2
use log::level_error;   // 3
```

## Example

```fc
use log::info;
use log::warn;
use log::kv_int;
use log::kv_str;

fn main() -> i32 {
    info(cstr("starting up"));
    kv_str(cstr("user"), cstr("alice"));
    kv_int(cstr("requests"), 42);
    info(cstr("hourly stats"));
    warn(cstr("disk usage high"));
    return 0;
}
```

Outputs:

```
[INFO] starting up
user="alice" requests=42 [INFO] hourly stats
[WARN] disk usage high
```

`kv_*` helpers emit on the same line without a terminator and
pair with a closing `info` / `warn` / `error` call. All log
functions allocate nothing — safe inside `@noalloc` blocks.

## Status

Available in the fastC v1.0 built-in prelude (`use log::*`). This repository contains no code yet: the `v0.1.0` tag and release mark the documented API, not a code release. It becomes an installable package via `fastc add` once the vendor-consumption flow lands ([fastc-lang/fastC#65](https://github.com/fastc-lang/fastC/issues/65)).

## License

MIT

## Part of fastC

[fastC](https://github.com/fastc-lang/fastC) is a systems language for verifiable AI-generated software: *specify once, generate freely, verify independently.* It compiles to portable C11. Contracts on public APIs are compiler obligations, and capabilities are typed arguments, so a signature shows what a function may do. See [www.fastc-lang.com](https://www.fastc-lang.com) and the [2.0 roadmap](https://github.com/fastc-lang/fastC/milestones).
