# fastc-core-bitset

Store up to 64 flags in a `u64`. Zero is the empty set. Index 0 is the
least significant bit. Operations return values and allocate no memory.

```fastc
mod fastc_core_bitset;

fn main() -> i32 {
    let flags: u64 = fastc_core_bitset::insert(cast(u64, 0), cast(u64, 63));
    if (fastc_core_bitset::contains(flags, cast(u64, 63))) {
        return 0;
    }
    return 1;
}
```

`contains`, `insert` and `remove` require `index < 64`. Check external
indices before calling: an out-of-range index violates the entry contract.
`merge`, `intersection` and `difference` implement union, intersection
and left set difference. `count` scans all 64 positions.

Run `fastc prove --level V3 src/lib.fc` with Z3 available. Contracts
describe exact word operations, membership after insertion and removal,
and the upper bound on `count`. The exact population count is tested
by the consumer example; its proof covers only the bound.
