import json
import pathlib
import sys
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
import synthetic_transport_contract as m

RAW = (ROOT / "tests/fixtures/transport_input.json").read_bytes()
PIN = "da39b3439b0fc0c0281e4cf5e35b797fba5719f9"
HEAD = "a" * 40
BRANCH = "feature/ci-transport-synthetic"

class TransportContracts(unittest.TestCase):
    def check(self, raw):
        return m.validate_input(raw, m.git_blob_id(raw))
    def route(self, metadata=None, branch=BRANCH, head=HEAD):
        return m.validate_destination({"id":42,"private":True} if metadata is None else metadata,42,branch,BRANCH,head,HEAD)
    def test_pinned_input(self):
        self.assertEqual(m.git_blob_id(RAW), PIN)
        self.assertEqual(m.receipt(RAW,PIN)["sum"],87)
    def test_modified_bytes(self):
        with self.assertRaises(ValueError): m.validate_input(RAW+b" ",PIN)
    def test_invalid_pin(self):
        with self.assertRaises(ValueError): m.validate_input(RAW,"")
    def test_oversize(self):
        with self.assertRaises(ValueError): self.check(b"x"*4097)
    def test_duplicate_key(self):
        with self.assertRaises(ValueError): self.check(RAW.replace(b'"schema": 1',b'"schema": 1, "schema": 1'))
    def test_wrong_classification(self):
        with self.assertRaises(ValueError): self.check(RAW.replace(b"SYNTHETIC_PUBLIC_SAFE",b"RESTRICTED"))
    def test_extra_field(self):
        data=json.loads(RAW); data["secret"]="not allowed"
        with self.assertRaises(ValueError): self.check(json.dumps(data).encode())
    def test_wrong_payload(self):
        data=json.loads(RAW); data["samples"][0]["value"]=99
        with self.assertRaises(ValueError): self.check(json.dumps(data).encode())
    def test_private_destination(self):
        self.assertTrue(self.route())
    def test_public_destination(self):
        with self.assertRaises(ValueError): self.route({"id":42,"private":False})
    def test_wrong_repository(self):
        with self.assertRaises(ValueError): self.route({"id":43,"private":True})
    def test_missing_privacy(self):
        with self.assertRaises(ValueError): self.route({"id":42})
    def test_wrong_branch(self):
        with self.assertRaises(ValueError): self.route(branch="main")
    def test_stale_head(self):
        with self.assertRaises(ValueError): self.route(head="b"*40)
    def test_invalid_utf8(self):
        with self.assertRaises(ValueError): self.check(b"\xff")
    def test_receipt_fields(self):
        r=m.receipt(RAW,PIN)
        self.assertEqual(set(r),{"schema","classification","case","input_blob","input_sha256","count","sum"})
        self.assertEqual(r["count"],3)

if __name__=="__main__":
    unittest.main()
