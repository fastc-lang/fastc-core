# fastc-core-json

> **Status:** Available today in the fastC compiler's built-in prelude (`use json::*`). This repository will hold the standalone package once the vendor flow lands; it contains no code yet (`src/lib.fc` is comments only, and so is the `v0.1.0` release). Tracking: [fastc-lang/fastC#65](https://github.com/fastc-lang/fastC/issues/65).

JSON encoder + integer-field decoder for [fastC](https://github.com/fastc-lang/fastC).

## Encoder

Builder model over an owned `Str` buffer:

```fc
use json::new_builder;
use json::obj_start;
use json::key;
use json::int_value;
use json::str_value;
use json::obj_end;

fn render() -> Str {
    let b: JsonBuilder = new_builder();
    obj_start(addrm(b));
        key(addrm(b), cstr("id"));     int_value(addrm(b), 42);
        key(addrm(b), cstr("name"));   str_value(addrm(b), cstr("alice"));
    obj_end(addrm(b));
    return (deref(addr(b))).out;
}
```

Produces `{"id":42,"name":"alice"}`.

## Decoder slice

`find_int(text, key, fallback)` — locate a top-level
`"key": <integer>` and return the parsed `i64`. Returns
`fallback` for absent keys, non-integer values, malformed JSON,
or keys nested below the top level.

```fc
use json::find_int;
let resp: raw(u8) = cstr("{\"id\": 42, \"count\": 7}");
let id: i64 = find_int(resp, cstr("id"), cast(i64, -1));     // 42
let absent: i64 = find_int(resp, cstr("x"), cast(i64, -1));  // -1
```

v1 covers the 80% "pull an int out of an HTTP response" case.
Full DOM + streaming decoder lands when there's user demand.

## Status

Available in the fastC v1.0 built-in prelude (`use json::*`). This repository contains no code yet: the `v0.1.0` tag and release mark the documented API, not a code release. It becomes an installable package via `fastc add` once the vendor-consumption flow lands ([fastc-lang/fastC#65](https://github.com/fastc-lang/fastC/issues/65)).

## License

MIT

## Part of fastC

[fastC](https://github.com/fastc-lang/fastC) is a systems language for verifiable AI-generated software: *specify once, generate freely, verify independently.* It compiles to portable C11. Contracts on public APIs are compiler obligations, and capabilities are typed arguments, so a signature shows what a function may do. See [www.fastc-lang.com](https://www.fastc-lang.com) and the [2.0 roadmap](https://github.com/fastc-lang/fastC/milestones).

**2.0:** this package is slated to be one of the first fully verified (V3) `fastc-core` modules, with every contract proven statically and no runtime contract checks left ([fastC#27](https://github.com/fastc-lang/fastC/issues/27), in progress).
