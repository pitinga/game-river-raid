#!/usr/bin/env python3
"""Exact streaming comparisons. No alignment or tolerance.
Only separately evidenced HMOVE rows may exclude the first eight columns.
Recorded telemetry comparison is deliberately not a full engine parity gate.
"""
import argparse
import gzip
import hashlib
import json
from contextlib import ExitStack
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
HMOVE_WIDTH = 8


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


def evidence_record(stream):
    line = stream.readline(MAX_LINE+1)
    if not line or len(line)>MAX_LINE:
        raise ValueError("missing or oversized HMOVE evidence record")
    value = json.loads(line)
    if not isinstance(value,dict):
        raise ValueError("invalid HMOVE evidence record")
    return value


def read_hmove_header(stream, reference_sha256, expected_frames):
    value = evidence_record(stream)
    if set(value)!={"version","reference_sha256","frames","provenance"}:
        raise ValueError("invalid HMOVE evidence header")
    if type(value["version"]) is not int or value["version"]!=1:
        raise ValueError("invalid HMOVE evidence version")
    if value["reference_sha256"]!=reference_sha256 or type(value["frames"]) is not int or value["frames"]!=expected_frames:
        raise ValueError("HMOVE evidence does not bind to reference and frame count")
    if not isinstance(value["provenance"],str) or not value["provenance"].strip() or len(value["provenance"])>1024:
        raise ValueError("missing independent HMOVE provenance")
    return value


def read_hmove_rows(stream, frame):
    value = evidence_record(stream)
    if set(value)!={"frame","rows"} or type(value["frame"]) is not int or value["frame"]!=frame:
        raise ValueError("HMOVE frame index or schema mismatch")
    rows=value["rows"]
    if not isinstance(rows,list) or len(rows)>HEIGHT or any(type(y) is not int or not 0<=y<HEIGHT for y in rows):
        raise ValueError("invalid HMOVE scanline")
    if rows!=sorted(set(rows)):
        raise ValueError("HMOVE scanlines must be unique and ordered")
    return set(rows)


def compare_pixels(reference,candidate,expected_frames,hmoves=None):
    """hmoves is a separately verified, header-validated scanline stream.
    RGB black is only a consistency check; it never determines exclusions.
    """
    if not valid_count(expected_frames):
        return invalid(0,"invalid expected frame count")
    first=None
    different_frames=0
    different_pixels=0
    excluded_pixels=0
    affected_frames=0
    for frame in range(1,expected_frames+1):
        a,b=reference.read(FRAME_BYTES),candidate.read(FRAME_BYTES)
        if len(a)!=FRAME_BYTES or len(b)!=FRAME_BYTES:
            return invalid(frame,"missing or incomplete full logical RGB frame",frame-1)
        try:
            rows=read_hmove_rows(hmoves,frame) if hmoves is not None else set()
        except (ValueError,TypeError,OSError,UnicodeError) as error:
            return invalid(frame,str(error),frame-1)
        for y in rows:
            start=y*WIDTH*3
            if a[start:start+HMOVE_WIDTH*3]!=bytes(HMOVE_WIDTH*3):
                return invalid(frame,"HMOVE evidence conflicts with reference raster",frame-1)
        excluded_pixels+=len(rows)*HMOVE_WIDTH
        affected_frames+=bool(rows)
        if a==b:
            continue
        frame_diff=False
        for y in range(HEIGHT):
            left=y*WIDTH*3+(HMOVE_WIDTH*3 if y in rows else 0)
            right=(y+1)*WIDTH*3
            if a[left:right]==b[left:right]:
                continue
            for i in range(left,right,3):
                if a[i:i+3]!=b[i:i+3]:
                    different_pixels+=1
                    frame_diff=True
                    if first is None:
                        cell=i//3
                        first={"frame":frame,"x":cell%WIDTH,"y":cell//WIDTH,
                               "expected":list(a[i:i+3]),"actual":list(b[i:i+3])}
        different_frames+=frame_diff
    if reference.read(1) or candidate.read(1) or (hmoves is not None and hmoves.read(1)):
        return invalid(expected_frames+1,"extra RGB bytes or HMOVE records",expected_frames)
    return {"status":"FAIL" if first else ("PASS_PIXELS_HMOVE" if hmoves is not None else "PASS_PIXELS"),
            "compared_frames":expected_frames,"differing_frames":different_frames,"differing_pixels":different_pixels,
            "excluded_pixels":excluded_pixels,"compared_pixels":expected_frames*WIDTH*HEIGHT-excluded_pixels,
            "hmove_affected_frames":affected_frames,
            "first_difference":first,"full_parity":False,
            "scope":"160x160 logical RGB field; only independently evidenced HMOVE rows may exclude x0..7; provenance and calibration separately required"}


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
    p.add_argument("--hmove-evidence",type=Path)
    p.add_argument("--hmove-evidence-sha256")
    args=p.parse_args()
    provenance=None
    try:
        if bool(args.hmove_evidence)!=bool(args.hmove_evidence_sha256) or (args.mode!="pixels" and args.hmove_evidence):
            raise ValueError("HMOVE evidence and SHA256 must be supplied together for pixels mode only")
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
            with ExitStack() as stack:
                a=stack.enter_context(args.reference.open("rb"))
                b=stack.enter_context(args.candidate.open("rb"))
                evidence=None
                if args.hmove_evidence:
                    if args.hmove_evidence.resolve() in (args.reference.resolve(),args.candidate.resolve()):
                        raise ValueError("HMOVE evidence must be a separate source")
                    if digest(args.hmove_evidence)!=args.hmove_evidence_sha256:
                        raise ValueError("HMOVE evidence SHA256 mismatch")
                    evidence=stack.enter_context(args.hmove_evidence.open(encoding="utf-8"))
                    provenance=read_hmove_header(evidence,args.reference_sha256,args.frames)["provenance"]
                result=compare_pixels(a,b,args.frames,evidence)
    except (OSError,ValueError,EOFError,UnicodeError) as error:
        result=invalid(0,str(error))
    result.update(reference_sha256=args.reference_sha256,candidate_sha256=args.candidate_sha256)
    if args.hmove_evidence:
        result.update(hmove_evidence_sha256=args.hmove_evidence_sha256,hmove_provenance=provenance)
    with args.report.open("x",encoding="utf-8") as out:
        json.dump(result,out,indent=2)
        out.write("\n")
    print(json.dumps(result))
    return 0 if result["status"] in ("PASS_RECORDED_FIELDS","PASS_PIXELS","PASS_PIXELS_HMOVE") else 1


if __name__=="__main__":
    raise SystemExit(main())
