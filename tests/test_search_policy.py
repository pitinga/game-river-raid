#!/usr/bin/env python3
"""Pure contract tests; runtime replay and media checks run separately."""
import importlib.util
import pathlib
import unittest

p=pathlib.Path(__file__).resolve().parents[1]/"scripts"/"river_raid_search_policy.py"
spec=importlib.util.spec_from_file_location("rr_v5",p)
m=importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

def cell(frames,bridges,lives,score,fuel=90):
    return {"frames":frames,"bridge_reward_candidates":bridges,"lives":lives,"score":score,
            "fuel_marker":fuel,"trace":[[1,frames]],"screen_sha256":"x","game_over":lives==0}

class Contracts(unittest.TestCase):
    def test_trace_roundtrip(self):
        self.assertEqual(m.expand(m.pack([1,1,0,0,1])),[1,1,0,0,1])
    def test_checkpoint_key_diversifies_lives(self):
        self.assertNotEqual(m.cell_key(cell(1000,1,4,500)),m.cell_key(cell(1000,1,1,500)))
    def test_terminal_never_in_frontier(self):
        self.assertFalse(m.trim([cell(5000,5,0,5000)]))
    def test_frontier_keeps_later_and_high_life(self):
        a,b=cell(1200,1,4,700),cell(4900,5,1,4900)
        self.assertEqual(len(m.trim([a,b])),2)
    def test_champion_prioritizes_time(self):
        self.assertLess(m.rank(cell(5000,5,0,5000)),m.rank(cell(9000,3,3,100)))
    def test_score_and_bridge_count_not_objective(self):
        self.assertEqual(m.rank(cell(5000,5,2,5000)),m.rank(cell(5000,1,2,100)))
    def test_collision_dominates_fuel_and_fire(self):
        w={"fuel_weight":24,"fuel_hit_penalty":180,"fire_bias":24,"forward_bias":8,"brake_penalty":24}
        self.assertGreater(m.flight_quality(True,120,80,78,0,120,0,0,w),m.flight_quality(False,119,80,99,0,119,0,119,w))
    def test_refuel_and_fire_without_destroying_fuel(self):
        w={"fuel_weight":24,"fuel_hit_penalty":180,"fire_bias":24,"forward_bias":8,"brake_penalty":24}
        self.assertGreater(m.flight_quality(True,120,80,90,0,0,0,0,w),m.flight_quality(True,120,80,78,1,120,0,0,w))
        self.assertGreater(m.flight_quality(True,120,90,89,0,120,0,0,w),m.flight_quality(True,120,90,89,0,0,0,0,w))
    def test_frontier_bounded(self):
        data=[cell(120*i,i%8,1+i%4,100*i) for i in range(1,200)]
        self.assertLessEqual(len(m.trim(data)),m.FRONTIER_LIMIT)
        self.assertTrue(all(x["lives"]>0 for x in m.trim(data)))
    def test_duplicate_cell_keeps_better(self):
        a,b=cell(1200,1,3,700),cell(1201,1,3,701)
        self.assertEqual(m.trim([a,b]),[b])
    def test_replay_rejects_invalid_trace(self):
        with self.assertRaises(ValueError):
            m.expand([[1,0]])
        with self.assertRaises(ValueError):
            m.expand([[99,1]])
    def test_focus_preserves_lives_without_replacing_global_objective(self):
        a,b=cell(1200,1,4,500),cell(3000,4,2,2000)
        self.assertGreater(m.focus_rank(a),m.focus_rank(b))
        self.assertLess(m.rank(a),m.rank(b))
    def test_focus_pool_bounded_and_live(self):
        data=[cell(120*i,1,1+i%4,100*i) for i in range(1,100)]
        result=m.trim_focus(data)
        self.assertLessEqual(len(result),m.FOCUS_LIMIT)
        self.assertTrue(all(600<=c["frames"]<=m.FOCUS_END and c["lives"]>=2 for c in result))
    def test_focus_fraction(self):
        self.assertEqual(sum(m.focus_trial(i) for i in range(100)),75)
    def test_focus_anchor_rotation(self):
        import random
        a,b=cell(840,1,4,500),cell(1080,1,4,500)
        self.assertEqual(m.focus_parent([b],[a,b],0,random.Random(1),{}),a)
        self.assertEqual(m.focus_parent([b],[a,b],8,random.Random(1),{}),b)
    def test_focus_extends_beyond_old_cap(self):
        a,b=cell(4500,5,4,4500),cell(5160,6,3,4500)
        result=m.trim_focus([a,b])
        self.assertIn(a,result)
        self.assertIn(b,result)
        self.assertEqual(m.best_four_frame(result),4500)
    def test_focus_reserves_lower_life_diversity(self):
        data=[cell(120*i,1,life,0) for life in (2,3,4) for i in range(6,40)]
        result=m.trim_focus(data)
        self.assertEqual(len(result),24)
        self.assertEqual([sum(c["lives"]==life for c in result) for life in (4,3,2)],[12,8,4])
    def test_progressive_parent_and_general_rotation(self):
        import random
        a,b,c=cell(720,0,4,0),cell(4440,5,4,4400),cell(5160,6,3,4500)
        for i in (1,2,4,5):
            self.assertEqual(m.focus_parent([b,c],[a],i,random.Random(1),{}),b)
        self.assertEqual(m.focus_parent([b,c],[a],6,random.Random(1),{}),c)
        self.assertEqual([m.general_slot(i)%4 for i in (3,7,11,15)],[0,1,2,3])
    def test_parent_pool_retains_diverse_early_states(self):
        data=[cell(1200,1,4,700),cell(2000,2,3,1400),cell(4900,5,1,4900)]
        import random
        chosen=[m.choose_parent(data,i,random.Random(1)) for i in range(8)]
        self.assertIn(data[0],chosen)
        self.assertIn(data[2],chosen)

if __name__=="__main__":
    unittest.main()
