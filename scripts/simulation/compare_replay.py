#!/usr/bin/env python3
"""Exact streaming comparisons. No alignment, masks or tolerance.
Recorded telemetry comparison is deliberately not a full engine parity gate.
"""
import argparse
import gzip
import hashlib
import json
from pathlib import Path

# Schema of the archived curate.py post-action events, frame starts at 1.
FIELDS = ("action","reward","mode","lives","terminal","x","speed","acceleration",
          "shape","reflect","missile","fuel","level","bridge","sound","sound_count",
          "blast","shot","ids","flags","coarse_x","blocks","offset")
SLOTS = frozenset(("ids","flags","coarse_x","blocks"))
WIDTH = HEIGHT = 160
FRAME_BYTES = WIDTH * HEIGHT * 3
MAX_FRAMES = 360000
MAX_LINE = 65536


def valid_count(count):
    return type(count) is int and 1 <= count <= MAX_FRAMES


def invalid(frame, reason, compared=0):
    return {"status":"NOT_VERIFIED","frame":frame,"reason":reason,
            "compared_frames":compared,"full_parity":False}


def parse_row(stream, frame):
    line = stream.readline(MAX_LINE+1)
    if not line or len(line)>MAX_LINE:
        raise ValueError("missing or oversized telemetry row")
    row = json.loads(line)
    if not isinstance(row,dict) or set(row) != set(FIELDS)|{"frame"}:
        raise ValueError("telemetry schema mismatch")
    if type(row["frame"]) is not int or row["frame"] != frame:
        raise ValueError("frame index mismatch")
    for field in FIELDS:
        value = row[field]
        if field in SLOTS:
            if not isinstance(value,list) or len(value)!=6 or any(type(x) is not int or not 0<=x<=255 for x in value):
                raise ValueError("invalid slot field "+field)
        elif field=="terminal":
            if type(value) is not bool:
                raise ValueError("invalid terminal flag")
        elif type(value) is not int:
            raise ValueError("invalid integer field "+field)
        elif field=="reward":
            continue
        elif not 0<=value<=(65535 if field=="fuel" else 17 if field=="action" else 255):
            raise ValueError("out of range field "+field)
    return row


def compare_states(reference, candidate, expected_frames):
    if not valid_count(expected_frames):
        return invalid(0,"invalid expected frame count")
    first = None
    differing = 0
    for frame in range(1,expected_frames+1):
        try:
            a,b = parse_row(reference,frame),parse_row(candidate,frame)
        except (ValueError,TypeError,OSError,UnicodeError) as error:
            return invalid(frame,str(error),frame-1)
        for field in FIELDS:
            if a[field]!=b[field]:
                differing+=1
                if first is None:
                    name,want,got=field,a[field],b[field]
                    if field in SLOTS:
                        i=next(i for i in range(6) if want[i]!=got[i])
                        name,want,got=f"{field}[{i}]",want[i],got[i]
                    first={"frame":frame,"field":name,"expected":want,"actual":got}
                break
    if reference.read(1) or candidate.read(1):
        return invalid(expected_frames+1,"extra telemetry",expected_frames)
    return {"status":"FAIL" if first else "PASS_RECORDED_FIELDS",
            "compared_frames":expected_frames,"differing_frames":differing,
            "first_difference":first,"full_parity":False,
            "scope":"archived post-action telemetry only"}


def compare_pixels(reference,candidate,expected_frames):
    if not valid_count(expected_frames):
        return invalid(0,"invalid expected frame count")
    first=None
    different_frames=0
    different_pixels=0
    for frame in range(1,expected_frames+1):
        a,b=reference.read(FRAME_BYTES),candidate.read(FRAME_BYTES)
        if len(a)!=FRAME_BYTES or len(b)!=FRAME_BYTES:
            return invalid(frame,"missing or incomplete full logical RGB frame",frame-1)
        if a==b:
            continue
        different_frames+=1
        for i in range(0,FRAME_BYTES,3):
            if a[i:i+3]!=b[i:i+3]:
                different_pixels+=1
                if first is None:
                    cell=i//3
                    first={"frame":frame,"x":cell%WIDTH,"y":cell//WIDTH,
                           "expected":list(a[i:i+3]),"actual":list(b[i:i+3])}
    if reference.read(1) or candidate.read(1):
        return invalid(expected_frames+1,"extra RGB bytes",expected_frames)
    return {"status":"FAIL" if first else "PASS_PIXELS","compared_frames":expected_frames,
            "differing_frames":different_frames,"differing_pixels":different_pixels,
            "first_difference":first,"full_parity":False,
            "scope":"complete 160x160 logical RGB field; provenance and calibration separately required"}


def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream,"sha256").hexdigest()


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("mode",choices=("states","pixels"))
    p.add_argument("reference",type=Path)
    p.add_argument("candidate",type=Path)
    p.add_argument("--frames",required=True,type=int)
    p.add_argument("--reference-sha256",required=True)
    p.add_argument("--candidate-sha256",required=True)
    p.add_argument("--report",required=True,type=Path)
    args=p.parse_args()
    try:
        if digest(args.reference)!=args.reference_sha256 or digest(args.candidate)!=args.candidate_sha256:
            raise ValueError("input digest mismatch")
        if args.reference.resolve()==args.candidate.resolve():
            raise ValueError("reference and candidate must be separate sources")
        if args.mode=="states":
            def open_text(path):
                return gzip.open(path,"rt",encoding="utf-8") if path.suffix==".gz" else path.open(encoding="utf-8")
            with open_text(args.reference) as a,open_text(args.candidate) as b:
                result=compare_states(a,b,args.frames)
        else:
            with args.reference.open("rb") as a,args.candidate.open("rb") as b:
                result=compare_pixels(a,b,args.frames)
    except (OSError,ValueError,EOFError,UnicodeError) as error:
        result=invalid(0,str(error))
    result.update(reference_sha256=args.reference_sha256,candidate_sha256=args.candidate_sha256)
    with args.report.open("x",encoding="utf-8") as out:
        json.dump(result,out,indent=2)
        out.write("\n")
    print(json.dumps(result))
    return 0 if result["status"] in ("PASS_RECORDED_FIELDS","PASS_PIXELS") else 1


if __name__=="__main__":
    raise SystemExit(main())
