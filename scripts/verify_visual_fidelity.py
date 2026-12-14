#!/usr/bin/env python3
"""Private exact raster audit. No original images or pixel data in the report."""
import argparse
import hashlib
import io
import json
from pathlib import Path
import zipfile
from PIL import Image

REQUIRED = (
    'V01-straight', 'V01-left', 'V01-right', 'V02-fragments', 'V02-absent',
    'V03-boat', 'V03-mirror', 'V04-0', 'V04-0-mirror', 'V04-1', 'V04-1-mirror',
    'V05-jet', 'V05-mirror', 'V06-fuel', 'V07-house-tree', 'V08-projectile',
    'V09-intact', 'V09-open', 'V10-early', 'V10-late',
    'V11-wide', 'V11-narrow', 'V11-island', 'V11-transition', 'V11-flash',
    'V12-gauge-low', 'V12-gauge-mid', 'V12-gauge-high', 'V12-gauge-full',
    'V13-preparation', 'V13-terminal', 'V14-anchor', 'V15-field',
)
EXCEPTIONS = ('V13-pause', 'V12-score-lives')
SCALE = (9, 6)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def decode(data):
    with Image.open(io.BytesIO(data)) as image:
        return image.convert('RGB')


def pixels(image):
    return image.get_flattened_data() if hasattr(image, 'get_flattened_data') else image.getdata()


def normalize(image, spec):
    if 'crop' in spec:
        box = tuple(spec['crop'])
        if not (0 <= box[0] < box[2] <= image.width and 0 <= box[1] < box[3] <= image.height):
            raise ValueError('crop outside image')
        image = image.crop(box)
    bg = {tuple(c) for c in spec.get('background', [])}
    keep = {tuple(c) for c in spec.get('keep', [])}
    if bg and keep:
        raise ValueError('ambiguous mask')
    if bg or keep:
        rgba = Image.new('RGBA', image.size)
        rgba.putdata([(*rgb, 255) if (rgb in keep if keep else rgb not in bg)
                      else (0, 0, 0, 0) for rgb in pixels(image)])
        if spec.get('trim'):
            bounds = rgba.getchannel('A').getbbox()
            if not bounds:
                raise ValueError('empty foreground')
            rgba = rgba.crop(bounds)
        return rgba
    if spec.get('trim'):
        raise ValueError('trim requires a declared foreground rule')
    return image.convert('RGBA')


def compare(reference, product, scale=SCALE):
    w, h = product.size
    sx, sy = scale
    if w % sx or h % sy:
        return {'status': 'FAIL', 'reason': 'nonintegral logical dimensions', 'product_pixels': [w, h]}
    logical = product.resize((w // sx, h // sy), Image.Resampling.NEAREST)
    if logical.resize(product.size, Image.Resampling.NEAREST).tobytes() != product.tobytes():
        return {'status': 'FAIL', 'reason': 'nonuniform logical cells'}
    if logical.size != reference.size:
        return {'status': 'FAIL', 'reason': 'logical dimensions differ',
                'reference_size': list(reference.size), 'product_size': list(logical.size)}
    difference = sum(a != b for a, b in zip(pixels(reference), pixels(logical)))
    return {'status': 'FAIL' if difference else 'PASS', 'differing_cells': difference,
            'logical_size': list(logical.size)}


def audit(manifest, root, archive):
    if sha(archive) != manifest['artifact_sha256']:
        raise ValueError('artifact SHA256 mismatch')
    cases = manifest['cases']
    indexed = {case['id']: case for case in cases}
    if len(indexed) != len(cases) or set(indexed) - set(REQUIRED):
        raise ValueError('duplicate or unexpected case')
    results = []
    with zipfile.ZipFile(io.BytesIO(archive)) as z:
        for case_id in REQUIRED:
            case = indexed.get(case_id)
            if not case or not case.get('matched_state'):
                results.append({'id': case_id, 'status': 'NOT_VERIFIED', 'reason': 'matched evidence missing'})
                continue
            try:
                source = (root / case['reference']['file']).resolve()
                if not source.is_relative_to(root.resolve()):
                    raise ValueError('reference outside private root')
                data = source.read_bytes()
                if sha(data) != case['reference']['sha256']:
                    raise ValueError('reference SHA256 mismatch')
                ref = normalize(decode(data), case['reference'])
                fixture = case['product']['fixture'] + '.png'
                entries = [name for name in z.namelist() if Path(name).name == fixture]
                if len(entries) != 1:
                    raise ValueError('missing or ambiguous product fixture')
                product = normalize(decode(z.read(entries[0])), case['product'])
                result = compare(ref, product)
            except (OSError, KeyError, ValueError) as error:
                result = {'status': 'NOT_VERIFIED', 'reason': str(error)}
            results.append({'id': case_id, **result})
    return {'source_commit': manifest['source_commit'], 'results': results,
            'exceptions': list(EXCEPTIONS), 'pass': all(r['status'] == 'PASS' for r in results)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--manifest', type=Path, required=True)
    parser.add_argument('--reference-root', type=Path, required=True)
    parser.add_argument('--artifact', type=Path, required=True)
    parser.add_argument('--report', type=Path, required=True)
    args = parser.parse_args()
    result = audit(json.loads(args.manifest.read_text()), args.reference_root, args.artifact.read_bytes())
    args.report.write_text(json.dumps(result, indent=2) + '\n')
    for row in result['results']:
        print(row['id'], row['status'], row.get('differing_cells', row.get('reason', '')))
    return 0 if result['pass'] else 1


if __name__ == '__main__':
    raise SystemExit(main())
