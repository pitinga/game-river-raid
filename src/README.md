# Source

`model.gd`: simulation; `screen.gd` / `screen.tscn`: provisional presentation. Root project.godot is editor entry point. Preserve native conventions, no tests/build output here.

Rendering: `rendering/render_scale.gd` centralizes the legacy/P02 transform; `game_renderer.gd` composes element-specific stateless renderers. `screen.gd` retains controls and layout. Appearance is still the provisional baseline, not the verified retro artwork.

Controls geometry and painting are separate under `controls/`; model.step() coordinates named deterministic phases, not rendering. Keep gameplay independent of display and input devices.

`p02_layout.gd` is the shared reference geometry for controls and panel. `render_scale.gd` accepts scalar world coordinates, not Model. The offline capture adapter binds its model through `Screen.attach_external_model()` after ready, disabling autonomous input and ticks.

Classic candidate: `terrain_sequence.gd` (pure PRNG), `classic_world_stream.gd` (part selection and checkpoint choice, detached typed snapshots). Not yet integrated with `model.gd`. Domain modules must not import presentation or controls; see architecture guard.

- `domain/classic_terrain_geometry.gd`: pure integer playfield occupancy, four-pixel bank/island cells, 16 samples per part; no rendering dependency. Not integrated into the provisional production model; physical scanline registration still requires original replay validation.

- `domain/classic_object_placement.gd`: pure nominal spawn X, facing and width scale, separate from movement and presentation. QA encoder in tests only. Not integrated into provisional model.

- `domain/classic_motion_sequence.gd` and `domain/classic_enemy_motion.gd`: independent pure movement PRNG and per-slot enemy update. Caller owns frame phase, seed, activation and collision latch; no dependency on terrain stream, controls or presentation. Not integrated.

- `domain/classic_player_flight.gd` and `domain/classic_scroll.gd`: pure active digital flight state transition and independent fixed-point vertical accumulator. No mode/collision scheduling or provisional model integration.

- `domain/classic_fuel.gd`, `domain/classic_missile.gd`, `domain/classic_score.gd`: pure active-tick transitions; external collision/contact latches, death scheduling and sound are not implemented here. No integration.

- `domain/classic_collision_latches.gd` and `domain/classic_collision_rules.gd`: pure logical scanline contacts and contact priority/shape interpretation; inputs must be calibrated by a separate kernel-independent domain projection. No render/texture dependencies. Not integrated.

- `domain/classic_lifecycle.gd`: single-player preparation/wait/active/explosion/terminal state transition; reset, debit and start signals only, no ownership of reserve count, checkpoints, audio or renderer. Not integrated.

- `domain/classic_occupancy_projection.gd`: complete logical masks and explicit row/window contract; geometry remains domain-owned. `domain/classic_frame_engine.gd`: candidate phase composition, requiring an occupancy provider and explicit initial seed/counter. No reference trace or renderer import. Not connected to the historical model; real calibrated provider required.

- `Snapshot.terrain_mask()` exposes the detached, full-width candidate terrain occupancy using the shared terrain row address (offset/slot/sample); no RGB or renderer dependency. Native profile diagnostic supports the candidate but does not certify sprite/latch-window registration or full parity.

- `domain/classic_sprite_geometry.gd`: geometry authored in the product, shared by the concrete classic occupancy provider and existing leaf renderers. `domain/classic_object_projection.gd`: candidate projection from detached engine snapshot to logical masks and contact windows. No reference data or renderer dependency; production integration and exact native parity still pending.

- `domain/classic_effects.gd`: detached deterministic effect counters, advanced by gameplay events and display/tick boundaries. No dependency on playback, rendering or wall-clock time. Native timing compared on all three replays; channel register values and PCM synthesis not implemented.

- `domain/classic_sound_channels.gd`: independent TIA-style channel commands; `classic_effects.gd` owns pre-decay commands in detached effect state. `audio/classic_audio_synth.gd` generates continuous two-voice PCM, with reference-format export and a separate 48 kHz device conversion; `audio/classic_audio_player.gd` is a presentation-only bounded generator adapter connected to the classic main scene. See `audio/README.md`.

- `rendering/classic_field_raster.gd`: candidate native 160×160 RGB composition from the pre-update snapshot and masks. Shared geometry-only placement descriptor in the domain; nonlethal fragment visual registration remains separate from collision masks. Not connected to the historical scene. No HMOVE masking or imported media.

## Cena principal clássica (ciclo 9)
`classic_screen.tscn` / `classic_screen.gd` são a entrada do projeto; `controls/game_screen.gd` compartilha P02 e entrada digital. `screen.tscn`/`screen.gd` e `model.gd` permanecem exclusivamente como baseline histórico para testes. A cena clássica retém projeção pré-update, atualiza textura nearest e consome HUD/áudio após commit, sem dependência reversa. As descrições anteriores de não integração são históricas.

`evaluation/`: metadata de build, gate de avaliação offline (fora do domínio), notice para shell. Classic screen coordena lifecycle; nenhuma dependência de `src/domain` em evaluation.
