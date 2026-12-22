# AGENTS.md

**Status: facade over the fastC prelude.** The code is `mod http` in the fastC compiler's prelude. `src/lib.fc` re-exports it (capability-taking functions are wrappers); there is no separate implementation here.

## For agents

- In a plain fastC program, use the prelude directly: `use http::<name>;`. No dependency is needed.
- If the project depends on this package, import it as a module: `mod fastc_core_http;` then `use fastc_core_http::<name>;`. Add it with `fastc add https://github.com/fastc-lang/fastc-core-http --name fastc_core_http`.
- Never name the dependency or module `http`; it collides with the prelude module.
- `CapNetConnect` comes from `caps::init()` in `main`; pass `addr(bundle.<field>)` down. Never fabricate it.
- The API is in README.md and matches the prelude exactly; do not invent functions that are not listed.

## What NOT to do

- Don't fabricate `Cap*` tokens: the compiler rejects them outside `mod caps`.
- Don't write `mod fastc-core-http;` (hyphens are not allowed in module names).
- Don't describe this repository as an independent implementation; it is a facade.

## License

MIT.
