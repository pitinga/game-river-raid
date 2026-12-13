# Tests

After import, run `godot --headless --path . --script res://tests/test_model.gd`. Expected G01 PORT failures: 0. Extend deterministic regressions and record actual results; no fabricated evidence.

M2 scale regression: `godot --headless --path . --script res://tests/test_render_scale.gd`. Verifies mapping, round trip, anchor and mirrored layout; not visual fidelity approval.

M2 independent rendering fixture: `godot --path . --rendering-method gl_compatibility --script res://tests/capture_render_fixture.gd -- /tmp/river-fixtures player`. Omit the final case name to capture all 14. Requires a real GL backend (use Xvfb on Linux CI); PNGs and report.json contain only provisional product art, not original media. Metrics refer to foreground regions, not automatic original-fidelity approval.
