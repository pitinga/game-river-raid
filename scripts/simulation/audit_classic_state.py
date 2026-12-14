#!/usr/bin/env python3
"""Offline NTSC single-player replay audit. Reference data never enters the engine.

The pointer encoding is QA-only, for the pinned USA cartridge layout. Residual
registers are reconstructed from candidate history, not stored as game state.
"""
import argparse
import gzip
import hashlib
import itertools
import json
from collections import Counter
from pathlib import Path

# Low-byte addresses of the documented PF pattern labels (BankPtrTab).
BANK = (0, 161, 145, 127, 107, 85, 61, 35, 7, 169, 144, 117, 88, 57, 24)
DIRECT = ('action', 'reward', 'mode', 'x', 'speed', 'acceleration', 'missile',
          'fuel', 'level', 'offset', 'ids', 'lives', 'terminal', 'bridge',
          'sound', 'sound_count', 'blast', 'shot')
NATIVE = ('counter', 'motion_rng', 'rng', 'fraction', 'scroll_fraction')


def encode_terrain(previous, current, island):
    if not (type(previous) is int and type(current) is int and
            0 <= previous < len(BANK) and 0 <= current < len(BANK) and type(island) is bool):
        raise ValueError('invalid terrain pattern')
    delta = previous - current
    delta -= (delta > 0) - (delta < 0)
    wider = max(previous, current)
    pointer = (BANK[wider] + delta) & 255
    if wider < 9:
        first, second, pages = pointer, 0, int(wider != 0)
    else:
        first = 7 if min(previous, current) >= 8 else (previous if previous < current else 14-current)
        second, pages = pointer, 1
    return (second, first, ((pages & 1) << 1) | ((pages & 2) >> 1)) if island else (first, second, pages)


def encode_object(x, left, scale, blast):
    if not (type(x) is int and 0 <= x < 160 and type(left) is bool and
            type(scale) is int and scale in (1, 2, 4) and type(blast) is bool):
        raise ValueError('invalid object position')
    coarse, fine = divmod((x+1) % 160, 15)
    return coarse, ((fine ^ 7) << 4) | (8 if left else 0) | (1 if blast else {1: 0, 2: 5, 4: 7}[scale])


class RegisterHistory:
    """Derive historical register residue only from ordered candidate states."""
    def __init__(self):
        self.positions = [(0, 0)] * 6
        self.ids = [0] * 6
        self.offset = 0
        self.frame = 0
        self.missile_x = 0
        self.section_end = 0

    def advance(self, row):
        frame, offset, mode = row['frame'], row['offset'], row['mode']
        if (frame != self.frame+1 or row['engine_frame'] != frame or row['faulted'] is not False or
                type(offset) is not int or not 0 <= offset < 32 or len(row['slots']) != 6 or len(row['ids']) != 6):
            raise ValueError('invalid candidate sequence')
        if mode == 127:
            self.positions, self.ids = [(0, 0)]*6, [0]*6
            self.section_end = 0
        elif offset < self.offset:
            self.positions = self.positions[1:] + [(0, 0)]
            self.ids = self.ids[1:] + [0]
            if row['slots'][-1][7]:
                self.section_end = 0
        blocks, pf1, pf2 = [], [], []
        for i, (shape, slot) in enumerate(zip(row['ids'], row['slots'], strict=True)):
            x, left, scale, active, patrol, blast, light, road, island, prev, cur = slot
            if any(type(v) is not bool for v in (active, patrol, light, road)) or type(shape) is not int or not 0 <= shape <= 10:
                raise ValueError('invalid slot attributes')
            a, b, pages = encode_terrain(prev, cur, island)
            pf1.append(a)
            pf2.append(b)
            blocks.append(pages | (4 if light else 0) | (16 if patrol else 0) | (64 if active else 0) | (128 if road else 0))
            if shape:
                self.positions[i] = encode_object(x, left, scale, blast)
            if self.ids[i] == 8 and shape in (1, 2) and blast:
                self.section_end += 1
        if row['missile'] <= 167:
            self.missile_x = row['missile_x']
        self.ids, self.offset, self.frame = list(row['ids']), offset, frame
        return dict(coarse_x=[p[0] for p in self.positions], flags=[p[1] for p in self.positions],
                    blocks=blocks, pf1=pf1, pf2=pf2, missile_x=self.missile_x, section_end=self.section_end)


class Evidence:
    def __init__(self):
        self.total = 0
        self.differences = Counter()
        self.first = None
        self.counts = Counter()

    def check(self, frame, field, expected, actual):
        self.total += 1
        self.counts[field] += 1
        if type(expected) is not type(actual) or expected != actual or (
                isinstance(expected, list) and any(type(x) is not type(y) for x,y in zip(expected,actual))):
            self.differences[field] += 1
            if self.first is None:
                self.first = dict(frame=frame, field=field, expected=expected, actual=actual)


def compare_rows(original, native, candidate, actions, count):
    if type(count) is not int or count <= 0:
        raise ValueError('invalid expected frame count')
    evidence, history, score, frame = Evidence(), RegisterHistory(), 0, 0
    missing = object()
    for frame, (a, n, b, action) in enumerate(itertools.zip_longest(original, native, candidate, actions, fillvalue=missing), 1):
        if frame > count or any(v is missing for v in (a, n, b, action)):
            raise ValueError('frame coverage mismatch')
        if (any(type(r['frame']) is not int or r['frame'] != frame for r in (a,n,b)) or
                type(action) is not int or not 0 <= action < 18 or
                type(a['action']) is not int or type(b['action']) is not int or a['action'] != action or b['action'] != action):
            raise ValueError('frame or command mismatch')
        registers = history.advance(b)
        score += a['reward']
        for key in DIRECT:
            evidence.check(frame, key, a[key], b[key])
        evidence.check(frame, 'score', score, b['score'])
        evidence.check(frame, 'shape', a['shape'], (0,187,205,223)[b['observed_pose']])
        evidence.check(frame, 'reflect', a['reflect'], 8 if b['reflected'] else 0)
        for key in NATIVE:
            evidence.check(frame, key, n[key], b[key])
        for key in ('coarse_x','flags','blocks','pf1','pf2'):
            expected = (a if key in a else n)[key]
            if len(expected) != 6:
                raise ValueError('invalid reference slot count')
            for i,(x,y) in enumerate(zip(expected,registers[key],strict=True)):
                evidence.check(frame, key, x, y)
        for key in ('missile_x','section_end'):
            evidence.check(frame,key,n[key],registers[key])
    if frame != count:
        raise ValueError('incomplete replay')
    return dict(frames=frame, comparisons=evidence.total, counts=dict(evidence.counts),
                differences=dict(evidence.differences), first=evidence.first, score=score,
                lives=a['lives'], terminal=a['terminal'],
                status='PASS_MAPPED_REGISTERS' if not evidence.differences else 'FAIL', full_parity=False)


def json_rows(path):
    opener = gzip.open if path.suffix == '.gz' else open
    with opener(path, 'rt', encoding='utf-8') as stream:
        for line in stream:
            yield json.loads(line)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('original','native','candidate','trace','result','output'):
        parser.add_argument('--'+name, type=Path, required=True)
    args = parser.parse_args()
    result = json.loads(args.result.read_text(encoding='utf-8'))
    runs = json.loads(args.trace.read_text(encoding='utf-8'))
    if any(type(a) is not int or not 0 <= a < 18 or type(n) is not int or n < 1 for a,n in runs) or sum(n for _,n in runs) != result['frames']:
        raise ValueError('invalid reference trace')
    report = compare_rows(json_rows(args.original), json_rows(args.native), json_rows(args.candidate),
                          (a for a,n in runs for _ in range(n)),result['frames'])
    if any(report[k] != result[k] for k in ('score','lives','terminal')) or result['replay_verified'] is not True:
        raise ValueError('reference result mismatch')
    report['sha256'] = {}
    for name in ('original','native','candidate','trace','result'):
        with getattr(args,name).open('rb') as f:
            report['sha256'][name] = hashlib.file_digest(f,'sha256').hexdigest()
    with args.output.open('x',encoding='utf-8') as f:
        json.dump(report,f,indent=2)
        f.write('\n')
    print(json.dumps(report,sort_keys=True))
    return int(bool(report['differences']))


if __name__ == '__main__':
    raise SystemExit(main())
