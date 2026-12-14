"""Static dependency regression: literal GDScript resource imports only."""
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]
IMPORT = re.compile(r'(?:preload|load)\s*\(\s*["\x27]res://([^"\x27]+)["\x27]')
EXTENDS = re.compile(r'^\s*extends\s+["\x27]res://([^"\x27]+)["\x27]', re.MULTILINE)
LEAF_EXCEPTIONS = {"game_renderer.gd", "terrain_renderer.gd"}


def dependency_graph():
    return {
        p.relative_to(ROOT).as_posix(): {
            x for x in (IMPORT.findall(p.read_text(encoding="utf-8")) + EXTENDS.findall(p.read_text(encoding="utf-8"))) if x.endswith(".gd")
        }
        for p in (ROOT / "src").rglob("*.gd")
    }


def cycles(graph):
    active, done, errors = set(), set(), []

    def visit(node):
        if node in active:
            errors.append(node)
            return
        if node in done:
            return
        active.add(node)
        for target in sorted(graph.get(node, ())):
            visit(target)
        active.remove(node)
        done.add(node)

    for node in sorted(graph):
        visit(node)
    return errors


DOMAIN_ROOTS = {"src/model.gd", "src/terrain_sequence.gd", "src/classic_world_stream.gd"}


def domain_violations(graph):
    # Closed allowlist: new domain modules must be under src/domain or registered.
    def domain(path):
        return path in DOMAIN_ROOTS or path.startswith("src/domain/")
    violations = []
    for path, deps in graph.items():
        if domain(path):
            violations.extend((path, dep) for dep in deps if not domain(dep) or dep not in graph)
    return sorted(violations)


class ArchitectureBoundaries(unittest.TestCase):
    def test_domain_has_no_presentation_dependency(self):
        graph = dependency_graph()
        self.assertTrue(DOMAIN_ROOTS <= graph.keys())
        self.assertEqual(domain_violations(graph), [])

    def test_domain_dependency_negative_controls(self):
        graph = {"src/model.gd":{"src/domain/physics.gd"},
                 "src/domain/physics.gd":{"src/terrain_sequence.gd"},
                 "src/terrain_sequence.gd":set(),
                 "src/classic_world_stream.gd":{"src/terrain_sequence.gd"}}
        self.assertEqual(domain_violations(graph),[])
        graph["src/terrain_sequence.gd"].add("src/rendering/view_projection.gd")
        self.assertEqual(domain_violations(graph),
                         [("src/terrain_sequence.gd","src/rendering/view_projection.gd")])
        graph["src/terrain_sequence.gd"]={"src/domain/missing.gd"}
        self.assertTrue(domain_violations(graph))

    def test_pure_geometry_has_no_model_dependency(self):
        graph = dependency_graph()
        for name in ("src/p02_layout.gd", "src/rendering/view_projection.gd", "src/rendering/render_scale.gd"):
            self.assertIn(name, graph)
            self.assertNotIn("src/model.gd", graph[name])
            self.assertNotIn("src/screen.gd", graph[name])

    def test_leaf_renderers_do_not_import_model_or_screen(self):
        for path, deps in dependency_graph().items():
            if path.startswith("src/rendering/") and Path(path).name not in LEAF_EXCEPTIONS:
                self.assertFalse({"src/model.gd", "src/screen.gd"} & deps, path)

    def test_production_does_not_depend_on_tools_or_tests(self):
        for path, deps in dependency_graph().items():
            self.assertTrue(all(dep.startswith("src/") for dep in deps), path)

    def test_no_import_cycle(self):
        self.assertEqual(cycles(dependency_graph()), [])

    def test_main_scene_does_not_depend_on_historical_model(self):
        self.assertIn('run/main_scene="res://src/classic_screen.tscn"', (ROOT / "project.godot").read_text())
        self.assertIn('path="res://src/classic_screen.gd"', (ROOT / "src/classic_screen.tscn").read_text())
        graph = dependency_graph()
        seen, pending = set(), ["src/classic_screen.gd"]
        while pending:
            node = pending.pop()
            if node not in seen:
                seen.add(node)
                pending.extend(graph[node])
        self.assertIn("src/domain/classic_frame_engine.gd", seen)
        self.assertIn("src/audio/classic_audio_player.gd", seen)
        self.assertFalse({"src/screen.gd", "src/model.gd"} & seen)

    def test_cycle_detector_negative_control(self):
        self.assertTrue(cycles({"a": {"b"}, "b": {"a"}}))
        self.assertFalse(cycles({"a": {"b"}, "b": set()}))


if __name__ == "__main__":
    unittest.main(verbosity=2)
