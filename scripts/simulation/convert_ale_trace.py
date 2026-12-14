"""Convert archived ALE player-A action runs to the product's QA trace.
This adapter preserves inputs, not game-state parity.
"""
import argparse
import json
from pathlib import Path

# Digital joystick semantics, ALE 0.12.1 action IDs 0..17.
# (steer, throttle, fire). Up accelerates; right is positive steer.
DIRECTIONS = ((0, 0), (0, 1), (1, 0), (-1, 0), (0, -1),
              (1, 1), (-1, 1), (1, -1), (-1, -1))
ACTIONS = ([(0, 0, False), (0, 0, True)]
           + [(x, y, False) for x, y in DIRECTIONS[1:]]
           + [(x, y, True) for x, y in DIRECTIONS[1:]])
MAX_COMMANDS = 10000
MAX_TICKS = 360000
MAX_BYTES = 1048576
CLASSIC_SEED = 0xA814


def convert(runs, expected_frames, seed=CLASSIC_SEED):
    if type(expected_frames) is not int or not 1 <= expected_frames <= MAX_TICKS:
        raise ValueError("invalid expected frame count")
    if type(seed) is not int or not 0 <= seed <= 2147483647:
        raise ValueError("invalid seed")
    if not isinstance(runs, list) or not 1 <= len(runs) <= MAX_COMMANDS:
        raise ValueError("invalid action run count")
    commands = []
    total = 0
    for run in runs:
        if not isinstance(run, list) or len(run) != 2:
            raise ValueError("expected [action, frames]")
        action, ticks = run
        if type(action) is not int or not 0 <= action < len(ACTIONS):
            raise ValueError("unsupported ALE action")
        if type(ticks) is not int or not 1 <= ticks <= MAX_TICKS:
            raise ValueError("invalid action duration")
        total += ticks
        if total > MAX_TICKS:
            raise ValueError("tick budget exceeded")
        steer, throttle, fire = ACTIONS[action]
        commands.append({"ticks": ticks, "steer": steer, "throttle": throttle, "fire": fire})
    if total != expected_frames:
        raise ValueError(f"frame count mismatch: {total} != {expected_frames}")
    return {"version": 1, "seed": seed, "commands": commands}


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("source", type=Path)
    p.add_argument("output", type=Path)
    p.add_argument("--expected-frames", required=True, type=int)
    p.add_argument("--seed", type=lambda value: int(value, 0), default=CLASSIC_SEED)
    a = p.parse_args()
    try:
        if a.source.stat().st_size > MAX_BYTES:
            raise ValueError("input too large")
        result = convert(json.loads(a.source.read_text(encoding="utf-8")), a.expected_frames, a.seed)
        encoded = json.dumps(result, separators=(",", ":")) + "\n"
        if len(encoded.encode("utf-8")) > MAX_BYTES:
            raise ValueError("output exceeds simulator limit")
        # Never replace an existing trace.
        with a.output.open("x", encoding="utf-8") as out:
            out.write(encoded)
    except (OSError, ValueError) as error:
        p.exit(1, f"Trace conversion failed: {error}\n")
    print(f"Converted {len(result['commands'])} runs, {a.expected_frames} ticks; no parity claim.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
