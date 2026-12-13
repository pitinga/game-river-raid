# Source

`model.gd`: simulation; `screen.gd` / `screen.tscn`: provisional presentation. Root project.godot is editor entry point. Preserve native conventions, no tests/build output here.

Rendering: `rendering/render_scale.gd` centralizes the legacy/P02 transform; `game_renderer.gd` composes element-specific stateless renderers. `screen.gd` retains controls and layout. Appearance is still the provisional baseline, not the verified retro artwork.

Controls geometry and painting are separate under `controls/`; model.step() coordinates named deterministic phases, not rendering. Keep gameplay independent of display and input devices.
