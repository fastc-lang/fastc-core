# AGENTS.md

This repository holds the fastC standard library packages, **one package per directory** under `packages/<name>/`. Each directory is a complete, independent package (its own `fastc.toml`, `src/lib.fc`, examples, README, CHANGELOG, LICENSE, and for `sqlite` its own test projects). There is no workspace manifest at the root and no code shared between packages.

## Using a package from another project

```bash
fastc add https://github.com/fastc-lang/fastc-core --path packages/json   # or ...fastc-core#packages/json
```

```c
mod fastc_core_json;
use fastc_core_json::new_builder;
```

- This needs a fastC with `fastc add --path` (fastC main, unreleased; milestone 2.0). With fastC 1.5 or earlier, use a path dependency on a checkout: `fastc-core-json = { path = "../fastc-core/packages/json" }`.
- The dependency name defaults to the package name (`fastc-core-json`) and is imported with underscores (`mod fastc_core_json;`). `--name sqlite` gives `mod sqlite;`.
- Never name a facade's dependency or module after its prelude module (`json`, `log`, `cli`, ...): it collides with the prelude.
- Eleven packages are **facades** over modules in the fastC prelude; a plain program can `use json::...;` with no dependency at all. Only `sqlite` has its own implementation. Each package's README lists its exact API; do not invent functions.

## Working in this repository

- Change one package per pull request unless the change is repository-wide (CI, docs). A package's content hash covers its whole directory, so any file you add there changes what consumers pin.
- Keep each package self-contained: no `path = "../<other package>"` dependencies between packages, no files outside its directory that it needs at build time.
- Before you finish, run the CI script for every package you touched, with `fastc` and `z3` on PATH. Each facade must pass `fastc prove --level V3 src/lib.fc`:

  ```bash
  scripts/ci-package.sh json
  ```

  It fails if `src/lib.fc` is only comments, runs `fastc check` and `fastc fmt --check`, adds the package to a fresh project at `HEAD` and runs its example against the expected output (and, for `sqlite`, the API and contract tests; needs libsqlite3). `http`'s example needs `python3 -m http.server 18080 --bind 127.0.0.1` running.
- A new package: `packages/<name>/` with `fastc.toml` (`name = "fastc-core-<name>"`, `type = "library"`, a `fastc = ">=X.Y"` requirement), `src/lib.fc`, one example in `examples/`, README (status line first: facade or real), CHANGELOG, LICENSE; add its expected example output to `scripts/ci-package.sh` and a row to the table in README.md.
- Bump `version` in the package's `fastc.toml` and move its CHANGELOG `[Unreleased]` entries under the new version when you release it; the tag is `<name>-v<X.Y.Z>`. Do not create tags in a pull request.

## What NOT to do

- Don't fabricate `Cap*` tokens: the compiler rejects them outside `mod caps`.
- Don't write `mod fastc-core-json;` (hyphens are not allowed in module names).
- Don't describe a facade as an independent implementation.
- Don't add a root `fastc.toml`: the repository is not a package.

## License

MIT.
