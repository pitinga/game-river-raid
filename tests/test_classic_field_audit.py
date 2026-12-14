import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts" / "simulation"))
from audit_classic_field_samples import audit, WIDTH, HEIGHT, NATIVE_HEIGHT, NATIVE_TOP, ROW_BYTES


class FieldAudit(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        root = Path(self.tmp.name)
        self.reference = root / "reference"
        self.product = root / "product"
        self.reference.mkdir()
        self.product.mkdir()
        self.original = bytearray(NATIVE_HEIGHT * ROW_BYTES)
        self.candidate = bytearray(HEIGHT * ROW_BYTES)
        self.original[:NATIVE_TOP*ROW_BYTES] = bytes([255]) * (NATIVE_TOP*ROW_BYTES)
        self.original[(NATIVE_TOP+HEIGHT)*ROW_BYTES:] = bytes([255]) * ((NATIVE_HEIGHT-NATIVE_TOP-HEIGHT)*ROW_BYTES)

    def write(self):
        (self.reference / "1.rgb").write_bytes(self.original)
        (self.product / "1.rgb").write_bytes(self.candidate)

    def test_fixed_field_and_no_hud_comparison(self):
        self.write()
        r = audit([1], self.reference, self.product)
        self.assertEqual(r["status"], "PASS_PIXELS")
        self.assertEqual(r["compared_cells"], WIDTH*HEIGHT)
        self.assertEqual(r["excluded_cells"], 0)
        self.assertFalse(r["full_parity"])

    def test_left_differences_are_never_excluded(self):
        self.candidate[0] = 1
        self.candidate[8*3] = 1
        self.write()
        r = audit([1], self.reference, self.product)
        self.assertEqual(r["status"], "FAIL")
        self.assertEqual((r["left_8_differences"], r["other_differences"], r["differing_cells"]), (1,1,2))
        self.assertEqual(r["frames"][0]["first_difference"]["x"], 0)
        self.assertEqual(r["excluded_cells"], 0)

    def test_incomplete_and_invalid_extent_fail_closed(self):
        self.write()
        r = audit([1,2], self.reference, self.product)
        self.assertEqual((r["status"], r["compared_frames"]), ("NOT_VERIFIED",1))
        (self.product / "1.rgb").write_bytes(b"short")
        self.assertEqual(audit([1], self.reference, self.product)["status"], "NOT_VERIFIED")

    def test_rejects_bad_frame_lists(self):
        for frames in ([], [0], [True], [2,1], [1,1], [1.0]):
            with self.assertRaises(ValueError):
                audit(frames, self.reference, self.product)
