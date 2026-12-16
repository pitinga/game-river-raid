"""Build-time stamp and preset tests. No network or Android export."""
from pathlib import Path
import tempfile
import unittest
from scripts.prepare_evaluation_build import render_stamp, write_stamp, build_metadata

ROOT = Path(__file__).resolve().parents[1]

class EvaluationBuildTests(unittest.TestCase):
    def test_default_thirty_days(self):
        m = build_metadata("EVALUATION", 1797292800)
        self.assertEqual(m["evaluation_days"], 30)
        self.assertEqual(m["expiration_utc"] - m["build_utc"], 30 * 86400)

    def test_release_has_no_dates(self):
        m = build_metadata("RELEASE", 1797292800)
        self.assertEqual((m["build_utc"], m["expiration_utc"], m["evaluation_days"]), (0, 0, 0))
        self.assertEqual((ROOT / "src/evaluation/build_stamp.gd").read_text(encoding="utf-8"), render_stamp(m))

    def test_reject_invalid_metadata(self):
        for mode, days, now in [("BAD", 30, 1797292800), ("EVALUATION", 0, 1797292800), ("EVALUATION", 366, 1797292800), ("EVALUATION", 30, 0), ("EVALUATION", 30, 4102444800)]:
            with self.subTest(mode=mode, days=days, now=now):
                with self.assertRaises(ValueError):
                    build_metadata(mode, now, days)

    def test_configurable_duration(self):
        m = build_metadata("EVALUATION", 1797292800, 7)
        self.assertEqual(m["expiration_utc"], 1797292800 + 7 * 86400)

    def test_atomic_replacement_and_release_reset(self):
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp) / "build_stamp.gd"
            write_stamp(p, build_metadata("EVALUATION", 1797292800))
            self.assertIn('BUILD_TYPE := "EVALUATION"', p.read_text())
            write_stamp(p, build_metadata("RELEASE", 1797292800))
            self.assertIn('BUILD_TYPE := "RELEASE"', p.read_text())
            self.assertEqual(list(p.parent.iterdir()), [p])

    def test_presets_keep_package_identity_and_eval_feature(self):
        raw = (ROOT / "export_presets.cfg").read_text(encoding="utf-8")
        release, evaluation = raw.split("[preset.1]", 1)
        self.assertIn('name="Android"', release)
        self.assertIn('custom_features="g01_classic_qa"', release)
        self.assertIn('name="Android Evaluation"', evaluation)
        self.assertIn('custom_features="g01_classic_qa,evaluation"', evaluation)
        for block in (release, evaluation):
            self.assertIn('package/name="RIVER RΛID"', block)
            self.assertIn('package/unique_name="com.pitinga.retroarcademobile.g01classicqa"', block)
            self.assertIn('permissions/internet=false', block)
            self.assertIn('launcher_icons/main_192x192="res://assets/branding/I24.png"', block)

if __name__ == "__main__":
    unittest.main(verbosity=2)
