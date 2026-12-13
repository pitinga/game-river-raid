#!/usr/bin/env python3
"""Private audit of a cold-start, no-loss world stream against archived telemetry.
Never claims frame-level engine parity. Reference is observed; candidate is exported
by the independent Godot stream. No reference data is shipped with this tool.
"""
import argparse
import gzip
import json
from pathlib import Path
from compare_replay import parse_row, digest, valid_count
from convert_ale_trace import convert

FAMILIES = {4:"jet",5:"heli",6:"heli",7:"boat",8:"bridge",9:"house",10:"fuel"}
FIELDS = ("level","road","light_land","placed_family")
POSITION_FIELDS = ("post_jet_coarse_x","post_jet_flags")


def extract(stream, trace, result):
    count = result["frames"]
    if not valid_count(count):
        raise ValueError("invalid reference frame count")
    convert(trace, count)
    # Expand lazily; the number of actions is bounded by the verified trace.
    actions = (action for action, ticks in trace for _ in range(ticks))
    previous = None
    score = 0
    events = []
    losses = []
    for frame in range(1, count + 1):
        row = parse_row(stream, frame)
        if row["action"] != next(actions):
            raise ValueError(f"input mismatch at frame {frame}")
        score += row["reward"]
        if previous:
            if row["lives"] < previous["lives"]:
                losses.append(frame)
            if row["offset"] < previous["offset"]:
                events.append({"frame":frame,"level":row["level"],
                    "road":bool(row["blocks"][5] & 128),
                    "light_land":bool(row["blocks"][5] & 4),
                    "placed_family":FAMILIES.get(row["ids"][5]),"mode":row["mode"],
                    "post_jet_coarse_x":row["coarse_x"][5],
                    "post_jet_flags":row["flags"][5]})
        previous = row
    if stream.read(1):
        raise ValueError("extra telemetry")
    if (score, previous["lives"], previous["terminal"]) != (
            result["score"],result["lives"],result["terminal"]):
        raise ValueError("final result mismatch")
    return {"frames":count,"score":score,"lives":previous["lives"],
            "terminal":previous["terminal"],"loss_frames":losses,"events":events}


def compare(reference, candidate, spawn_positions=False):
    if reference["loss_frames"] or reference["terminal"]:
        raise ValueError("this stream-only gate requires a cold-start no-loss replay")
    observed = reference["events"]
    if not observed:
        raise ValueError("no generation events")
    fields = FIELDS + POSITION_FIELDS if spawn_positions else FIELDS
    first = None
    differing = 0
    for index, want in enumerate(observed,1):
        line = candidate.readline(65537)
        if not line or len(line)>65536:
            raise ValueError(f"missing/oversized candidate event {index}")
        got = json.loads(line)
        if type(got.get("event")) is not int or got["event"] != index:
            raise ValueError(f"event order mismatch at {index}")
        if want["placed_family"] is None:
            raise ValueError(f"unknown original family at frame {want['frame']}")
        if spawn_positions and want["placed_family"] == "jet" and want["mode"] != 0:
            raise ValueError("jet spawn outside active play is not covered")
        for field in fields:
            if field not in got or type(got[field]) is not type(want[field]):
                raise ValueError(f"missing or invalid {field} at event {index}")
        different = [field for field in fields if got[field]!=want[field]]
        if different:
            differing += 1
            if first is None:
                first = {"event":index,"frame":want["frame"],"field":different[0],
                    "expected":want[different[0]],"actual":got[different[0]]}
    if candidate.read(1):
        raise ValueError("extra candidate events")
    return {"status":"FAIL" if differing else "PASS_STREAM_OBSERVABLES",
            "compared_events":len(observed),"differing_events":differing,
            "first_difference":first,"full_parity":False,
            "scope":"level, road, land color, family and spawn position/flags after deterministic jet movement" if spawn_positions else "level, road, land color and final spawned family only"}


def main():
    p = argparse.ArgumentParser(description=__doc__)
    for name in ("events","trace","result","candidate","report"):
        p.add_argument(name,type=Path)
    p.add_argument("--events-sha256",required=True)
    p.add_argument("--trace-sha256",required=True)
    p.add_argument("--result-sha256",required=True)
    p.add_argument("--candidate-sha256",required=True)
    p.add_argument("--spawn-positions",action="store_true")
    args = p.parse_args()
    try:
        for name in ("events","trace","result","candidate"):
            if digest(getattr(args,name)) != getattr(args,name+"_sha256"):
                raise ValueError(name+" SHA256 mismatch")
        with gzip.open(args.events,"rt",encoding="utf-8") as source:
            reference = extract(source,json.loads(args.trace.read_text(encoding="utf-8")),
                                json.loads(args.result.read_text(encoding="utf-8")))
        with args.candidate.open(encoding="utf-8") as candidate:
            report = compare(reference,candidate,args.spawn_positions)
        report["reference_frames"] = reference["frames"]
    except (ValueError,TypeError,KeyError,AttributeError,OSError,EOFError) as error:
        report = {"status":"NOT_VERIFIED","reason":str(error),"full_parity":False}
    with args.report.open("x",encoding="utf-8") as output:
        json.dump(report,output,indent=2)
        output.write("\n")
    print(json.dumps(report))
    return 0 if report["status"]=="PASS_STREAM_OBSERVABLES" else 1


if __name__=="__main__":
    raise SystemExit(main())
