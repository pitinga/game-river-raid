#!/usr/bin/env python3
"""Verify the exact River Raid USA cartridge dump; never copy ROM bytes."""
import argparse
import hashlib
import json
import pathlib
import sys
import zlib

EXPECTED = {
    "size": 4096,
    "crc32": "c3eb7e1e",
    "md5": "393948436d1f4cc3192410bb918f9724",
    "sha1": "40329780402f8247f294fe884ffc56cc3da0c62d",
}


def fingerprint(data):
    return {
        "size": len(data),
        "crc32": f"{zlib.crc32(data):08x}",
        "md5": hashlib.md5(data, usedforsecurity=False).hexdigest(),
        "sha1": hashlib.sha1(data, usedforsecurity=False).hexdigest(),
        "sha256": hashlib.sha256(data).hexdigest(),
    }


def matches(actual, expected=EXPECTED):
    return all(actual.get(key) == value for key, value in expected.items())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("rom", type=pathlib.Path, help="Local raw .a26/.bin dump (not ZIP)")
    args = parser.parse_args()
    try:
        if not args.rom.is_file():
            raise ValueError("ROM file not found")
        with args.rom.open("rb") as source:
            data = source.read(EXPECTED["size"] + 1)
        if len(data) != EXPECTED["size"]:
            raise ValueError("Expected exactly 4096 raw ROM bytes")
    except (OSError, ValueError) as exc:
        print(json.dumps({"identity": "NOT VERIFIED", "error": str(exc)}), file=sys.stderr)
        return 2
    actual = fingerprint(data)
    ok = matches(actual)
    print(json.dumps({"edition": "River Raid (USA), Atari 2600", "identity": "PASS" if ok else "FAIL", "actual": actual, "expected": EXPECTED, "provenance": "NOT VERIFIED"}, indent=2))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
