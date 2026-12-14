"""Synthetic coverage of the private-reference audit, without original assets."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'scripts/simulation'))
from audit_classic_state import RegisterHistory, encode_terrain, compare_rows


def slot(x=0, left=False, scale=1, blast=False, prev=12, cur=12, island=False):
    return [x, left, scale, False, False, blast, True, False, island, prev, cur]


def row(frame=1, offset=2, mode=126, ids=None, slots=None, missile=180, missile_x=0):
    return dict(frame=frame, engine_frame=frame, faulted=False, offset=offset, mode=mode,
                ids=ids if ids is not None else [0]*6, slots=slots if slots is not None else [slot() for _ in range(6)],
                missile=missile, missile_x=missile_x)


class StateAudit(unittest.TestCase):
    def test_terrain_page_and_bank_encoding(self):
        self.assertEqual(encode_terrain(12, 12, False), (7, 88, 1))
        self.assertEqual(encode_terrain(8, 2, False), (12, 0, 1))
        self.assertEqual(encode_terrain(9, 5, True), (172, 9, 2))
        self.assertEqual(encode_terrain(12, 3, False), (11, 96, 1))
        self.assertEqual(encode_terrain(0, 0, True), (0, 0, 0))
        for p in range(15):
            for c in range(15):
                a,b,f = encode_terrain(p,c,False)
                self.assertEqual(encode_terrain(p,c,True),(b,a,((f&1)<<1)|((f&2)>>1)))
        with self.assertRaises(ValueError):
            encode_terrain(15, 0, False)

    def test_residual_registers_and_reset(self):
        h = RegisterHistory()
        self.assertEqual(h.advance(row())['flags'], [0]*6)
        slots = [slot() for _ in range(5)] + [slot(63,scale=4)]
        first = h.advance(row(2,0,0,[0]*5+[8],slots,13,68))
        self.assertEqual(first['coarse_x'][-1],4)
        self.assertEqual(first['flags'][-1],55)
        slots[-1]=slot(68,blast=True)
        blast = h.advance(row(3,1,0,[0]*5+[1],slots,180,68))
        self.assertEqual(blast['flags'][-1],225)
        self.assertEqual(blast['section_end'],1)
        slots[-1]=slot(68)
        empty=h.advance(row(4,2,0,[0]*6,slots,180,68))
        self.assertEqual(empty['flags'][-1],225)
        self.assertEqual(empty['missile_x'],68)
        shifted=h.advance(row(5,0,0,[0]*6,[slot() for _ in range(6)]))
        self.assertEqual(shifted['flags'],[0,0,0,0,225,0])
        reset=h.advance(row(6,0,127))
        self.assertEqual(reset['flags'],[0]*6)
        self.assertEqual(reset['section_end'],0)
        self.assertEqual(reset['missile_x'],68)

    def test_complete_synthetic_frame_and_negative_control(self):
        from audit_classic_state import DIRECT, NATIVE
        b = row()
        b.update({k: 0 for k in DIRECT + NATIVE if k not in b})
        b.update(lives=4, terminal=False, observed_pose=0, reflected=False, score=0)
        a = {k: b[k] for k in DIRECT}
        a.update(frame=1, shape=0, reflect=0, coarse_x=[0]*6, flags=[0]*6, blocks=[5]*6)
        n = {k: b[k] for k in NATIVE}
        n.update(frame=1, missile_x=0, section_end=0, pf1=[7]*6, pf2=[88]*6)
        good = compare_rows([a],[n],[b],[0],1)
        self.assertEqual(good['status'],'PASS_MAPPED_REGISTERS')
        self.assertEqual(good['comparisons'],58)
        self.assertFalse(good['full_parity'])
        a['flags'][2]=1
        bad = compare_rows([a],[n],[b],[0],1)
        self.assertEqual(bad['differences'],{'flags':1})
        self.assertEqual(bad['status'],'FAIL')
        with self.assertRaises(ValueError):
            compare_rows([a],[n],[b],[0],2)
        with self.assertRaises(ValueError):
            compare_rows([a,a],[n],[b],[0],1)
        with self.assertRaises(ValueError):
            compare_rows([a],[n],[b],[1],1)

    def test_mismatch_and_frame_coverage(self):
        # Independent comparison helper rejects mismatched values, missing data,
        # and ambiguous scalar types rather than coercing them to equal.
        from audit_classic_state import Evidence
        e=Evidence()
        e.check(1,'flag',1,1)
        e.check(2,'flag',1,0)
        e.check(3,'flag',True,1)
        self.assertEqual(e.total,3)
        self.assertEqual(e.differences,{'flag':2})
        self.assertEqual(e.first['frame'],2)
        with self.assertRaises(ValueError):
            compare_rows([], [], [], [], 1)
        with self.assertRaises(ValueError):
            compare_rows([{}], [], [], [], 0)


if __name__ == '__main__':
    unittest.main()
