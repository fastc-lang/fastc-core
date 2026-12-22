# AGENTS.md

**Status: facade over the fastC prelude.** The code is `mod uuid` in the fastC compiler's prelude. `src/lib.fc` re-exports it (capability-taking functions are wrappers); there is no separate implementation here.

## For agents

- In a plain fastC program, use the prelude directly: `use uuid::<name>;`. No dependency is needed.
- If the project depends on this package, import it as a module: `mod fastc_core_uuid;` then `use fastc_core_uuid::<name>;`. Add it with `fastc add https://github.com/fastc-lang/fastc-core --path packages/uuid --name fastc_core_uuid`.
- Never name the dependency or module `uuid`; it collides with the prelude module.
- `CapRand` comes from `caps::init()` in `main`; pass `addr(bundle.<field>)` down. Never fabricate it.
- The API is in README.md and matches the prelude exactly; do not invent functions that are not listed.

## What NOT to do

- Don't fabricate `Cap*` tokens: the compiler rejects them outside `mod caps`.
- Don't write `mod fastc-core-uuid;` (hyphens are not allowed in module names).
- Don't describe this package as an independent implementation; it is a facade.

## Where this lives

This package is the directory `packages/uuid` of [fastc-lang/fastc-core](https://github.com/fastc-lang/fastc-core) (one package per directory; formerly the repository `fastc-lang/fastc-core-uuid`). `fastc add --path` needs fastC main (unreleased); with fastC 1.5 or earlier use a path dependency on a checkout. See the repository's [AGENTS.md](../../AGENTS.md) for how to work in it.

## License

MIT.
