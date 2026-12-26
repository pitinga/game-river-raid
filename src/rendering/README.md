# Rendering

Baseline renderer modules (not final retro artwork). game_renderer.gd composes the individual stateless draw calls; render_scale.gd defines the logical-to-panel transform; render_palette.gd owns provisional shared colors. CanvasItem drawing is called only inside a draw callback. No renderer writes the simulation state. Future Retro/Enhanced implementations must share the same logical geometry and model. Missing explosion/directional phase rendering is an explicit fidelity gap, not a placeholder claimed as implemented.

`view_projection.gd` owns field height and player screen anchor. Model owns world-space position, collision, projectile range and generation buffer. All visual projection uses the shared anchor; changing it must not alter simulation. Default 148.5 is the approved camera anchor; historical characterization explicitly fixes 141. The world model remains unchanged.

`render_scale.gd` depends on pure geometry only; world() takes explicit distance/x/z/anchor. Camera and scale never mutate Model. Terrain and GameRenderer still read Model directly for world queries/composition; no artificial DTO layer until a real need. Element renderers receive visual arguments only.

Visual culling: each element renderer owns conservative bounds in legacy coordinates; Scale.visible_bounds tests intersection with the field, never collision geometry. The compositor does not discard by center. Bounds culling is not a complete raster clipping mask (HUD covers the lower edge in current composition); exact horizontal/letterbox clipping remains M2-04/M3. Update bounds with artwork and keep edge fixtures.

V01A straight player: independent geometric bands in logical units, shared Scale.LEGACY_PER_UNIT, no model imports; see docs/specifications/v01-player-straight.md. Other renderers remain provisional.

V01B: Player renderer accepts explicit signed bank visual value (default 0); compositor supplies sign of world vx without modifying it. Shared geometry, mirrored bank art, fixed nose and unchanged model/hitbox. Timing fidelity pending M2-06.

V02A player_loss_renderer owns static fragment geometry and explicit visual phase enum; composition selects phase, defaults to unchanged flight. No timer or event detection in renderer. Preview-only until life-cycle timing is resolved in M2-06. No hidden live player.

M204: retro_geometry.gd maps local logical rects to shared scale and clips to field. Individual modules own shape/palette. Compositor sends explicit side/rotor pose, flash/blast preview; no timers or writes to model. Dynamic timing remains M2-06.

## M4-01 — production path

The main scene uses classic_field_raster.gd for the native field. Option C separates the visible C09 RGBA sprite from the unchanged physical masks. The Classic composition keeps its original player and missile layers. Remastered composes the same base without the Classic aircraft, draws the independent C09 atlas region, then restores missile priority in the visual bounds. Both styles use the displayed pre-update pose and shared scale. H1080: straight 63 × 78 px; banked 45 × 84 px. Preparing, explosion and terminal phases retain the Classic presentation. No domain change; other elements remain Classic.
