#!/usr/bin/env python3
"""Strict sampled 160x160 RGB audit, no tolerances or HMOVE exclusions."""
import argparse
import hashlib
import json
from pathlib import Path

WIDTH = HEIGHT = 160
NATIVE_HEIGHT = 210
NATIVE_TOP = 3
ROW_BYTES = WIDTH * 3


def audit(frames, reference, product):
    if (not isinstance(frames, list) or not frames or
            any(type(f) is not int or f < 1 for f in frames) or
            frames != sorted(set(frames))):
        raise ValueError("expected unique increasing positive frame indices")
    rows = []
    for frame in frames:
        try:
            original = (reference / f"{frame}.rgb").read_bytes()
            candidate = (product / f"{frame}.rgb").read_bytes()
            if len(original) != NATIVE_HEIGHT * ROW_BYTES or len(candidate) != HEIGHT * ROW_BYTES:
                raise ValueError("incorrect RGB extent")
        except (OSError, ValueError) as exc:
            rows.append({"frame": frame, "status": "NOT_VERIFIED", "reason": str(exc)})
            continue
        field = original[NATIVE_TOP*ROW_BYTES:(NATIVE_TOP+HEIGHT)*ROW_BYTES]
        left = outside = 0
        first = None
        for cell in range(WIDTH*HEIGHT):
            i = cell*3
            a, b = field[i:i+3], candidate[i:i+3]
            if a != b:
                y, x = divmod(cell, WIDTH)
                if x < 8:
                    left += 1
                else:
                    outside += 1
                if first is None:
                    first = {"x": x, "y": y, "original": list(a), "candidate": list(b)}
        rows.append({"frame": frame, "status": "FAIL" if first else "PASS_PIXELS",
                     "compared_cells": WIDTH*HEIGHT, "differing_cells": left+outside,
                     "left_8_differences": left, "other_differences": outside,
                     "first_difference": first,
                     "reference_sha256": hashlib.sha256(original).hexdigest(),
                     "candidate_sha256": hashlib.sha256(candidate).hexdigest()})
    complete = [r for r in rows if r["status"] != "NOT_VERIFIED"]
    status = ("NOT_VERIFIED" if len(complete) != len(rows) else
              "FAIL" if any(r["status"] == "FAIL" for r in complete) else "PASS_PIXELS")
    totals = {k: sum(r[k] for r in complete) for k in (
        "compared_cells", "differing_cells", "left_8_differences", "other_differences")}
    return {"status": status, "full_parity": False, "expected_frames": len(frames),
            "compared_frames": len(complete), "excluded_cells": 0, **totals,
            "frames_without_other_differences": sum(r["other_differences"] == 0 for r in complete),
            "frames": rows}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--frames", type=Path, required=True)
    parser.add_argument("--reference", type=Path, required=True)
    parser.add_argument("--product", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    result = audit(json.loads(args.frames.read_text(encoding="utf-8")), args.reference, args.product)
    with args.output.open("x", encoding="utf-8") as stream:
        json.dump(result, stream, indent=2)
        stream.write("\n")
    print(json.dumps({k:v for k,v in result.items() if k != "frames"}))
    return 0 if result["status"] == "PASS_PIXELS" else 1


if __name__ == "__main__":
    raise SystemExit(main())
