import io
import json
import sys
import unittest
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"scripts"/"simulation"))
from audit_classic_stream import extract, compare
from compare_replay import FIELDS


def lines(values):
    return io.StringIO("".join(json.dumps(v)+"\n" for v in values))


def row(frame,offset):
    value = {name:0 for name in FIELDS}
    for name in ("ids","flags","coarse_x","blocks"):
        value[name] = [0]*6
    value.update(frame=frame,offset=offset,terminal=False,lives=4,level=1)
    value["ids"][5] = 7
    value["blocks"][5] = 4
    return value


class StreamAudit(unittest.TestCase):
    def reference(self):
        return extract(lines([row(1,31),row(2,0)]),[[0,2]],
                       {"frames":2,"score":0,"lives":4,"terminal":False})

    def test_match_is_partial(self):
        candidate = dict(event=1,level=1,road=False,light_land=True,placed_family="boat")
        self.assertEqual(compare(self.reference(),lines([candidate]))["status"],"PASS_STREAM_OBSERVABLES")
        self.assertEqual(compare(self.reference(),lines([dict(candidate,placed_family="heli")]))["status"],"FAIL")

    def test_reject_wrong_event_count_and_type(self):
        candidate = dict(event=1,level=1,road=False,light_land=True,placed_family="boat")
        for bad in ([],[candidate,candidate],[dict(candidate,road=0)],[dict(candidate,event=2)]):
            with self.assertRaises(ValueError):
                compare(self.reference(),lines(bad))

    def test_reject_loss_and_wrong_input(self):
        ref = self.reference()
        ref["loss_frames"] = [2]
        with self.assertRaises(ValueError):
            compare(ref,lines([]))
        with self.assertRaises(ValueError):
            extract(lines([row(1,31),row(2,0)]),[[1,2]],
                    {"frames":2,"score":0,"lives":4,"terminal":False})


if __name__=="__main__":
    unittest.main()
