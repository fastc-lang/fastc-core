"""Regression tests using the same compiler as the package checks."""

from contextlib import redirect_stdout
from io import StringIO
from pathlib import Path
import unittest
from unittest.mock import patch

from check_facade import check


def source(package):
    return Path("packages", package, "src/lib.fc").read_text(encoding="utf-8")


class FacadeTests(unittest.TestCase):
    def test_exports_and_wrappers(self):
        for package in ("json", "base64", "crypto-primitives"):
            with self.subTest(package=package):
                self.assertTrue(check(package, source(package)))

    def test_missing_references(self):
        for package, reference in (
            ("json", "json::i64_value"),
            ("base64", "base64::encode"),
            ("base64", "base32::encode"),
            ("base64", "hex::encode"),
            ("crypto-primitives", "crypto::random_bytes"),
        ):
            with self.subTest(reference=reference):
                # Keep longer names such as encode_url and mentions in comments.
                code = source(package).replace(f"pub use {reference};", "")
                code = code.replace(f"return {reference}(", "return other(")
                output = StringIO()
                with redirect_stdout(output):
                    self.assertFalse(check(package, code + f"\n// {reference}\n"))
                self.assertEqual(output.getvalue(),
                                 f"::error file=packages/{package}/src/lib.fc::{reference} "
                                 "is in the fastC prelude but not in this facade\n")

    def test_sqlite_skips_docs(self):
        with patch("check_facade.functions") as docs:
            self.assertTrue(check("sqlite", ""))
            docs.assert_not_called()

    def test_empty_docs_fail(self):
        with patch("subprocess.check_output", return_value=b'{"schema":"fastc.doc.v1","modules":[]}'):
            with self.assertRaises(ValueError):
                check("json", "")


if __name__ == "__main__":
    unittest.main()
