"""Check facade references against the installed fastC prelude."""

import json
from pathlib import Path
import re
import subprocess
import sys


MODULES = {
    "base64": ("base64", "base32", "hex"),
    "bitset": (),
    "crypto-primitives": ("crypto",),
    "sqlite": (),
    "timer-queue": (),
}


def functions(module):
    output = subprocess.check_output(["fastc", "doc", module, "--json"])
    docs = json.loads(output)
    if docs["schema"] != "fastc.doc.v1":
        raise ValueError(f"unexpected fastc doc schema for {module}")
    names = [fn["name"] for m in docs["modules"] if m["name"] == module
             for fn in m["functions"]]
    if not names:
        raise ValueError(f"fastc doc returned no functions for {module}")
    return names


def check(package, source):
    # Ignore examples in comments and strings. Match whole names so that
    # e.g. base32::encode_hex cannot stand in for base32::encode.
    code = re.sub(r'//[^\n]*|/\*.*?\*/|"(?:\\.|[^"\\])*"', " ", source, flags=re.S)
    references = set(re.findall(r"\b(\w+)::(\w+)\b", code))
    ok = True
    for module in MODULES.get(package, (package,)):
        for name in functions(module):
            if (module, name) not in references:
                print(f"::error file=packages/{package}/src/lib.fc::{module}::{name} "
                      "is in the fastC prelude but not in this facade")
                ok = False
    return ok


if __name__ == "__main__":
    package = sys.argv[1]
    path = Path("packages") / package / "src/lib.fc"
    sys.exit(0 if check(package, path.read_text(encoding="utf-8")) else 1)
