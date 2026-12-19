# fastc-core-uuid

> **Not implemented yet.** Planned for a 1.x release; track [fastc-lang/fastC#65](https://github.com/fastc-lang/fastC/issues/65). There is no `uuid` module in the fastC compiler or its prelude, and this repository contains no code (`src/lib.fc` is comments only, and so is the `v0.1.0` release). The API below is a design plan, not a shipped surface.
>
> *Correction (2026-12-19): earlier versions of this README said the implementation shipped in the fastC v1.0 prelude. It did not.*

UUID v4 generation and parsing for [fastC](https://github.com/fastc-lang/fastC).

## Planned API

Design intent only. None of these functions exist yet, and the signatures may change before they ship.

```fc
use uuid::Uuid;          // struct Uuid { bytes: arr(u8, 16) }

use uuid::v4;            // (cap: ref(CapRand)) -> Uuid
                         //   RFC 4122 §4.4 random UUID
use uuid::nil;           // () -> Uuid — the all-zero UUID

use uuid::parse;         // (s: Str) -> opt(Uuid)
                         //   8-4-4-4-12 hex; None on malformed input
use uuid::format;        // (u: Uuid) -> Str
                         //   canonical lowercase hyphenated form
```

The canonical textual form is the 36-character lowercase hyphenated
representation:

```
xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
```

`parse` accepts upper- or lowercase hex and returns `None` on any
malformed input (wrong length, wrong hyphen positions, non-hex
character). `format` always emits lowercase.

## Planned usage

Illustrative only: this does not compile today.

```fc
use uuid::v4;
use uuid::parse;
use uuid::format;
use caps::CapRand;
use io::println;

fn main(cap: ref(CapRand)) -> i32 {
    let u: Uuid = v4(cap);
    let s: Str = format(u);
    println(s);

    // Round-trip: format then parse yields the same value.
    let back: opt(Uuid) = parse(s);
    return 0;
}
```

## Capability policy (planned)

`v4` needs `ref(CapRand)` — the OS RNG is the source of randomness,
and every call to `v4` is auditable through the capability surface.
`nil`, `parse`, and `format` are pure: they touch no ambient state
and require no capability token.

## Status

**Not implemented.** The `v0.1.0` tag and release contain no code. Planned for a 1.x release; track [fastc-lang/fastC#65](https://github.com/fastc-lang/fastC/issues/65).

## License

MIT

## Part of fastC

[fastC](https://github.com/fastc-lang/fastC) is a systems language for verifiable AI-generated software: *specify once, generate freely, verify independently.* It compiles to portable C11. Contracts on public APIs are compiler obligations, and capabilities are typed arguments, so a signature shows what a function may do. See [www.fastc-lang.com](https://www.fastc-lang.com) and the [2.0 roadmap](https://github.com/fastc-lang/fastC/milestones).

**2.0:** this package is slated to be one of the first fully verified (V3) `fastc-core` modules, with every contract proven statically and no runtime contract checks left ([fastC#27](https://github.com/fastc-lang/fastC/issues/27), in progress).
