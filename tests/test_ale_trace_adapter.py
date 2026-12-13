import sys
from pathlib import Path
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts" / "simulation"))
from convert_ale_trace import convert


class TestALETrace(unittest.TestCase):
    def test_every_action(self):
        expected = [
            (0,0,False),(0,0,True),(0,1,False),(1,0,False),(-1,0,False),
            (0,-1,False),(1,1,False),(-1,1,False),(1,-1,False),(-1,-1,False),
            (0,1,True),(1,0,True),(-1,0,True),(0,-1,True),
            (1,1,True),(-1,1,True),(1,-1,True),(-1,-1,True),
        ]
        trace = convert([[a, a+1] for a in range(18)],171)
        self.assertEqual(trace["seed"],0xA814)
        self.assertEqual(trace["version"],1)
        self.assertEqual([c["ticks"] for c in trace["commands"]],list(range(1,19)))
        self.assertEqual([(c["steer"],c["throttle"],c["fire"]) for c in trace["commands"]],expected)

    def test_preserves_runs_without_retiming(self):
        trace = convert([[1,840],[10,12],[10,24],[0,3]],879)
        self.assertEqual([x["ticks"] for x in trace["commands"]],[840,12,24,3])

    def test_rejects_bad_input(self):
        for bad in ([], [[18,1]], [[True,1]], [[0,False]], [[0,0]], [[0,1.0]],
                    [[0,1,1]], [[0,-1]], [[0,360001]], [[0,1],[1,1]]):
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                convert(bad,1)

    def test_rejects_invalid_expected_frames_and_seed(self):
        for expected,seed in ((0,1),(True,1),(1,-1),(1,True)):
            with self.subTest(expected=expected,seed=seed), self.assertRaises(ValueError):
                convert([[0,1]],expected,seed)


if __name__ == "__main__":
    unittest.main()
