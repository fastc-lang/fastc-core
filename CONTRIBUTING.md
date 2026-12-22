# Contributing to fastc-core

Thank you for your interest in the fastC standard library.

## When contributions open

Outside pull requests are accepted **after the fastC 2.0 release**, as for the [compiler](https://github.com/fastc-lang/fastC/blob/main/CONTRIBUTING.md). Until then the core team is moving implementations out of the compiler prelude into these packages ([fastc-lang/fastC#65](https://github.com/fastc-lang/fastC/issues/65)) and changing the packaging model, so outside patches would conflict constantly. Until then:

- **Bug reports, missing APIs and documentation gaps are welcome now.** Open an issue here and name the package in the title (`json: ...`).
- **Design feedback is welcome now**, on issues here or on the packaging and standard-library issues in [fastc-lang/fastC](https://github.com/fastc-lang/fastC/issues).
- A change to a prelude module (the implementation behind a facade package) belongs in [fastc-lang/fastC](https://github.com/fastc-lang/fastC); the package here follows it.

Security problems are always welcome, privately: see [SECURITY.md](SECURITY.md).

## Once contributions open

- One package per pull request, unless the change is repository-wide.
- Run `scripts/ci-package.sh <name>` for each package you touch (see [README.md](README.md#ci)); CI runs the same script for every package against the latest fastC release and fastC main.
- Add an entry under `[Unreleased]` in the package's `CHANGELOG.md`.
- Every public function documents its contract and the capabilities it takes; a facade's API matches its prelude module exactly.
- By contributing you agree that your contribution is licensed under the MIT License.

## Code of Conduct

By participating in this project, you agree to abide by the [fastC Code of Conduct](https://github.com/fastc-lang/.github/blob/main/CODE_OF_CONDUCT.md).
