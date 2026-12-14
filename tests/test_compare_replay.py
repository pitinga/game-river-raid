import io
import json
import sys
import unittest
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts" / "simulation"))
from compare_replay import compare_states, compare_pixels, read_hmove_header, FIELDS, FRAME_BYTES


def row(frame):
    value = {name: 0 for name in FIELDS}
    for name in ("ids", "flags", "coarse_x", "blocks"):
        value[name] = [0] * 6
    value["terminal"] = False
    value["frame"] = frame
    return value


def lines(rows):
    return io.StringIO("".join(json.dumps(r) + "\n" for r in rows))


class ReplayComparison(unittest.TestCase):
    def test_identical_recorded_fields_not_full_parity(self):
        result = compare_states(lines([row(1),row(2)]),lines([row(1),row(2)]),2)
        self.assertEqual(result["status"],"PASS_RECORDED_FIELDS")
        self.assertFalse(result["full_parity"])
        self.assertEqual(result["compared_frames"],2)

    def test_first_difference_nested_slot(self):
        a,b = row(2),row(2)
        b["coarse_x"][4] = 3
        result = compare_states(lines([row(1),a]),lines([row(1),b]),2)
        self.assertEqual(result["status"],"FAIL")
        self.assertEqual(result["first_difference"],{"frame":2,"field":"coarse_x[4]","expected":0,"actual":3})

    def test_missing_fields_bad_types_and_frame_gaps(self):
        for bad in ({"frame":1},dict(row(1),fuel=True),dict(row(1),ids=[0]*5),row(2)):
            with self.subTest(bad=bad):
                self.assertEqual(compare_states(lines([row(1)]),lines([bad]),1)["status"],"NOT_VERIFIED")
        self.assertEqual(compare_states(lines([row(1)]),lines([]),1)["status"],"NOT_VERIFIED")
        self.assertEqual(compare_states(lines([row(1),row(2)]),lines([row(1),row(2)]),1)["status"],"NOT_VERIFIED")

    def test_action_is_not_ignored(self):
        self.assertEqual(compare_states(lines([row(1)]),lines([dict(row(1),action=1)]),1)["first_difference"]["field"],"action")

    def test_pixel_one_change_at_last_coordinate(self):
        a = bytes(FRAME_BYTES)
        b = bytearray(a)
        b[-1] = 1
        result = compare_pixels(io.BytesIO(a+a),io.BytesIO(a+b),2)
        self.assertEqual(result["status"],"FAIL")
        self.assertEqual(result["differing_pixels"],1)
        self.assertEqual(result["first_difference"],{"frame":2,"x":159,"y":159,"expected":[0,0,0],"actual":[0,0,1]})

    def test_pixel_full_extent_and_frame_count(self):
        a = bytes(FRAME_BYTES)
        self.assertEqual(compare_pixels(io.BytesIO(a),io.BytesIO(a),1)["status"],"PASS_PIXELS")
        for bad in (b"",a[:-1],a+b"x",a+a):
            self.assertEqual(compare_pixels(io.BytesIO(a),io.BytesIO(bad),1)["status"],"NOT_VERIFIED")

    def test_two_channels_count_as_one_pixel(self):
        a = bytes(FRAME_BYTES)
        b = bytes([1,1,1])+a[3:]
        self.assertEqual(compare_pixels(io.BytesIO(a),io.BytesIO(b),1)["differing_pixels"],1)

    def test_hmove_only_evidenced_left_columns(self):
        a = bytes(FRAME_BYTES)
        b = bytearray(a)
        b[7*3] = 100
        evidence = [{"frame":1,"rows":[0]}]
        result = compare_pixels(io.BytesIO(a),io.BytesIO(b),1,lines(evidence))
        self.assertEqual(result["status"],"PASS_PIXELS_HMOVE")
        self.assertEqual(result["excluded_pixels"],8)
        self.assertEqual(result["compared_pixels"],25592)
        self.assertEqual(result["hmove_affected_frames"],1)
        self.assertEqual(result["differing_frames"],0)
        b[8*3] = 100
        result = compare_pixels(io.BytesIO(a),io.BytesIO(b),1,lines(evidence))
        self.assertEqual(result["status"],"FAIL")
        self.assertEqual(result["first_difference"]["x"],8)
        self.assertEqual(result["differing_pixels"],1)

    def test_hmove_not_inferred_from_black_or_other_rows(self):
        a = bytes(FRAME_BYTES)
        b = bytearray(a)
        b[160*3] = 1
        for evidence in (None,lines([{"frame":1,"rows":[0]}])):
            result=compare_pixels(io.BytesIO(a),io.BytesIO(b),1,evidence)
            self.assertEqual(result["status"],"FAIL")
            self.assertEqual(result["first_difference"]["y"],1)

    def test_hmove_evidence_strict_rows_and_count(self):
        a = bytes(FRAME_BYTES)
        for bad in ([],[{"frame":2,"rows":[0]}],[{"frame":1,"rows":[160]}],
                    [{"frame":1,"rows":[0,0]}],[{"frame":1,"rows":[1,0]}],
                    [{"frame":1,"rows":[True]}],[{"frame":1,"rows":[0],"x":9}],
                    [{"frame":1,"rows":[]},{"frame":2,"rows":[]}]):
            with self.subTest(bad=bad):
                self.assertEqual(compare_pixels(io.BytesIO(a),io.BytesIO(a),1,lines(bad))["status"],"NOT_VERIFIED")

    def test_hmove_nonblack_reference_rejected_even_if_identical(self):
        a=bytes([1])+bytes(FRAME_BYTES-1)
        result=compare_pixels(io.BytesIO(a),io.BytesIO(a),1,lines([{"frame":1,"rows":[0]}]))
        self.assertEqual(result["status"],"NOT_VERIFIED")

    def test_hmove_header_binds_reference_and_count(self):
        h={"version":1,"reference_sha256":"a"*64,"frames":2,"provenance":"synthetic hardware event fixture"}
        self.assertEqual(read_hmove_header(lines([h]),"a"*64,2),h)
        for bad in (dict(h,reference_sha256="b"*64),dict(h,frames=1),dict(h,provenance=""),dict(h,version=True)):
            with self.assertRaises(ValueError):
                read_hmove_header(lines([bad]),"a"*64,2)

    def test_empty_and_invalid_count_never_pass(self):
        for count in (0,-1,True):
            self.assertEqual(compare_states(lines([]),lines([]),count)["status"],"NOT_VERIFIED")
            self.assertEqual(compare_pixels(io.BytesIO(),io.BytesIO(),count)["status"],"NOT_VERIFIED")


if __name__ == "__main__":
    unittest.main()
