# AGENTS.md

**Status: facade over the fastC prelude.** The code is `mod crypto` in the fastC compiler's prelude. `src/lib.fc` re-exports it (capability-taking functions are wrappers); there is no separate implementation here.

## For agents

- In a plain fastC program, use the prelude directly: `use crypto::<name>;`. No dependency is needed.
- If the project depends on this package, import it as a module: `mod fastc_core_crypto_primitives;` then `use fastc_core_crypto_primitives::<name>;`. Add it with `fastc add https://github.com/fastc-lang/fastc-core --path packages/crypto-primitives --name fastc_core_crypto_primitives`.
- Never name the dependency or module `crypto`; it collides with the prelude module.
- `CapRand` comes from `caps::init()` in `main`; pass `addr(bundle.<field>)` down. Never fabricate it.
- The API is in README.md and matches the prelude exactly; do not invent functions that are not listed.

## What NOT to do

- Don't fabricate `Cap*` tokens: the compiler rejects them outside `mod caps`.
- Don't write `mod fastc-core-crypto-primitives;` (hyphens are not allowed in module names).
- Don't describe this package as an independent implementation; it is a facade.

## Where this lives

This package is the directory `packages/crypto-primitives` of [fastc-lang/fastc-core](https://github.com/fastc-lang/fastc-core) (one package per directory; formerly the repository `fastc-lang/fastc-core-crypto-primitives`). `fastc add --path` needs fastC main (unreleased); with fastC 1.5 or earlier use a path dependency on a checkout. See the repository's [AGENTS.md](../../AGENTS.md) for how to work in it.

## License

MIT.
