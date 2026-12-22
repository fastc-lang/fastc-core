# AGENTS.md

**Status: facade over the fastC prelude.** The code is `mod toml` in the fastC compiler's prelude. `src/lib.fc` re-exports it; there is no separate implementation here.

## For agents

- In a plain fastC program, use the prelude directly: `use toml::<name>;`. No dependency is needed.
- If the project depends on this package, import it as a module: `mod fastc_core_toml;` then `use fastc_core_toml::<name>;`. Add it with `fastc add https://github.com/fastc-lang/fastc-core --path packages/toml --name fastc_core_toml`.
- Never name the dependency or module `toml`; it collides with the prelude module.
- The API is in README.md and matches the prelude exactly; do not invent functions that are not listed.

## What NOT to do

- Don't fabricate `Cap*` tokens: the compiler rejects them outside `mod caps`.
- Don't write `mod fastc-core-toml;` (hyphens are not allowed in module names).
- Don't describe this package as an independent implementation; it is a facade.

## Where this lives

This package is the directory `packages/toml` of [fastc-lang/fastc-core](https://github.com/fastc-lang/fastc-core) (one package per directory; formerly the repository `fastc-lang/fastc-core-toml`). `fastc add --path` needs fastC main (unreleased); with fastC 1.5 or earlier use a path dependency on a checkout. See the repository's [AGENTS.md](../../AGENTS.md) for how to work in it.

## License

MIT.
