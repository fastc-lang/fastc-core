# fastc-core-http

> **Status:** Available today in the fastC compiler's built-in prelude (`use http::*`). This repository will hold the standalone package once the vendor flow lands; it contains no code yet (`src/lib.fc` is comments only, and so is the `v0.1.0` release). Tracking: [fastc-lang/fastC#65](https://github.com/fastc-lang/fastC/issues/65).

HTTP/1.1 client preview for [fastC](https://github.com/fastc-lang/fastC).

## Cap-typed surface

```fc
use http::get_status;
// (c: ref(CapNetConnect), host: raw(u8), port: i32, path: raw(u8)) -> i32
```

`get_status` opens a TCP connection, sends an HTTP/1.1 GET,
parses the response status code, and closes. Returns the 3-digit
status (200/404/etc.) or -1 on any error.

## The capability wedge

Every fastC function that reaches the network **must** declare
`c: ref(CapNetConnect)`. A function without that parameter
structurally cannot call `http::get_status` — the type system
makes it impossible. The cap can only be minted in `main` via
`caps::init()`; library code never fabricates it. The fabrication
check is enforced by the compiler (see fastC's `cap_check` pass).

## Example

```fc
use http::get_status;
use caps::init;
use io::println;
use io::print_int;
use io::put_char;

fn main() -> i32 {
    let bundle: Caps = init();
    let status: i32 = get_status(
        addr(bundle.net_connect),
        cstr("127.0.0.1"),
        8088,
        cstr("/"),
    );
    println(cstr("status:"));
    print_int(status);
    put_char(10);
    return status;
}
```

## v1 scope

| Capability | Status |
|---|---|
| GET request | ✓ |
| Status line parsing | ✓ |
| Capability-typed I/O via `CapNetConnect` | ✓ |
| Body delivery to caller | follow-up |
| Header inspection | follow-up |
| POST / other methods | follow-up |
| HTTP/2 | follow-up |
| TLS | needs `fastc-core-tls` (deferred) |
| Chunked transfer encoding | follow-up |
| Redirect following | follow-up |

## WASI

The fastC runtime ships link-compatible stubs for wasm32-wasi
that return -1. Full BSD-socket support follows the
`wasi:sockets` Preview 2 stabilization.

## Status

Available in the fastC v1.0 built-in prelude (`use http::*`). This repository contains no code yet: the `v0.1.0` tag and release mark the documented API, not a code release. It becomes an installable package via `fastc add` once the vendor-consumption flow lands ([fastc-lang/fastC#65](https://github.com/fastc-lang/fastC/issues/65)).

## License

MIT

## Part of fastC

[fastC](https://github.com/fastc-lang/fastC) is a systems language for verifiable AI-generated software: *specify once, generate freely, verify independently.* It compiles to portable C11. Contracts on public APIs are compiler obligations, and capabilities are typed arguments, so a signature shows what a function may do. See [www.fastc-lang.com](https://www.fastc-lang.com) and the [2.0 roadmap](https://github.com/fastc-lang/fastC/milestones).
