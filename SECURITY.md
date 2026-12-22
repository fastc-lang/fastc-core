# Security policy

## Reporting a vulnerability

Please report security issues privately through GitHub:
**[Report a vulnerability](https://github.com/fastc-lang/fastc-core/security/advisories/new)**
(Security tab → "Report a vulnerability"). Name the package (`packages/<name>`) and the commit.

Please do not open a public issue for a security problem.

We aim to acknowledge reports within 5 working days and to agree a fix and disclosure timeline with you.

A problem in a facade package is usually a problem in the fastC prelude module it re-exports; report those to [fastc-lang/fastC](https://github.com/fastc-lang/fastC/security/advisories/new) (or here, and we will move it).

## Supported versions

Security fixes go into `main` and the latest release of the affected package. Older versions are not patched. `crypto-primitives` has not been audited: do not use it for production secrets.
