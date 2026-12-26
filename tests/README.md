# Tests

After import, run `godot --headless --path . --script res://tests/test_model.gd`. Expected G01 PORT failures: 0. Extend deterministic regressions and record actual results; no fabricated evidence.

M2 scale regression: `godot --headless --path . --script res://tests/test_render_scale.gd`. Verifies mapping, round trip, anchor and mirrored layout; not visual fidelity approval.

M2 independent rendering fixture: `godot --path . --rendering-method gl_compatibility --script res://tests/capture_render_fixture.gd -- /tmp/river-fixtures player`. Omit the final case name to capture all 54. Requires a real GL backend (use Xvfb on Linux CI); PNGs and report.json contain only provisional product art, not original media. Metrics refer to foreground regions, not automatic original-fidelity approval.

Structural characterization: `characterize_model.gd` serializes every selected tick/state; `characterize_screen.gd` captures six full-screen scenarios at three sizes with real GL. Run the same scripts at the immutable checkpoint and candidate, compare state JSON and decoded/captured image files. This is bounded regression evidence, not exhaustive proof of fidelity.

M2 automation session: `godot --headless --path . --script res://tests/test_simulation_session.gd`. Integration trace in `tests/fixtures/simulation-demo.json`; see simulation guide.

Architecture guard: `python3 tests/test_architecture_boundaries.py` (literal GDScript imports, not a complete static analyzer). Real GL camera/acceleration test: `godot --path . --rendering-method gl_compatibility --script res://tests/test_camera_motion.gd -- /tmp/camera-motion`. 128 ticks, six paired full-screen captures at anchors 141/148.5; synthetic immunity isolates acceleration, test-only. Compares world state, fixed-world-point scroll delta, player masks and HUD. Product-art-specific mask must be updated with the visual contract in M2-04.

Field visibility: `godot --path . --rendering-method gl_compatibility --script res://tests/test_field_visibility.gd`. Production composition, 56 edge cases for seven kinds at 141/148.5, seven exact translated color-mask pairs and two terrain rows. CI runs the same test at the immutable pre-fix revision (expected explicit failures) and corrected revision (zero failures). Fixtures isolate visibility, not gameplay or original fidelity.

Fuel projection regression: compare exact red mask outside the fixed interior F-label region and assert body edges; font AA may vary at subpixel phase. Log differing pixel extent and reject any difference outside the label. Other entities retain full exact mask comparison.

V01A: fixture player contract 63×78/2430 foreground pixels/RGB232,232,74 and center; six camera pairs require same area. Historical compare_screen_captures.gd default exact, optional v01-player permits only differences inside expected historical player bounds carrying old/new player color. CI requires explicit RED on unchanged provisional player before GREEN. This is not original-image parity.

V01B: `test_player_bank.gd -- FIXTURE_DIRECTORY OUTPUT_DIRECTORY` uses real GL and five integrated steering states, exact fixture masks, shared anchor and world state parity; CI RED on pre-bank revision then GREEN. Fixtures player_left/player_right 45×84/1998 pixels. Original frames stay private.

V02A: `test_player_loss_preview.gd -- FIXTURE_DIRECTORY` validates three GL-captured phase masks at matched anchor, exact rest of scene, and absence; `negative-control` substitutes flight for fragments and must fail. Four new fixtures are explicit previews, not life-loss simulation. Normal flight gameplay stays unchanged.

M204 batch: new dimensions, 14 isolated/composed sprite comparisons, mirrors, HUD and palette, revised visibility masks without font exceptions. Historical RED test pinned to pre-batch commit; screen comparison m204-panel protects exact controls while permitting intended game panel changes. Full original comparisons private; no original masks in CI.

Classic candidate: `godot --headless --path . --script res://tests/test_classic_world_stream.gd` checks synthetic selection, full section restart, checkpoint decisions and detached typed snapshots. `python3 -B -m unittest discover -s tests -p 'test_compare_replay.py' -v` checks exact streaming comparison and negative cases. Neither establishes original replay parity.

Classic terrain geometry: `godot --headless --path . --script res://tests/test_classic_terrain_geometry.gd`. Exhaustive 3,600 pattern samples; 7,200 bank/island cases, 1,152,000 cell checks and independently derived reference fingerprint. This is the pattern/occupancy gate only, not the physical scanline or replay raster gate.

Classic nominal placement: `godot --headless --path . --script res://tests/test_classic_object_placement.gd`; boundary cases and 398-event nominal formula fingerprint. `classic_spawn_telemetry.gd` encodes positions for comparison with private archived telemetry; export includes pre-movement spawn values. No full replay parity claimed.

Classic movement: `godot --headless --path . --script res://tests/test_classic_enemy_motion.gd`; all 256 PRNG states, activation cadence, wrap, movement/animation and patrol rules. Private stream audit optionally uses `--spawn-positions` to compare actual slot5 registers after the deterministic jet displacement. Not a full frame replay.

Classic flight: `godot --headless --path . --script res://tests/test_classic_player_flight.gd`; 256 speeds, steering transitions and 65,536 scroll accumulator cases. Original active-frame formula comparison is separately recorded; CI does not prove entire replay parity.

Classic combat/fuel: `godot --headless --path . --script res://tests/test_classic_combat_fuel.gd`; exhaustive 65,536 fuel inputs with and without refuel, missile boundaries/latched hits, scoring/bonus/overflow. Does not validate physical collision detection.

Classic collision: `godot --headless --path . --script res://tests/test_classic_collision.gd`; synthetic exact occupancy, edge pixels, five contact truth table, latch overwrite/reset and contact priority. Does not validate original mask or scanline registration.

Classic lifecycle: `godot --headless --path . --script res://tests/test_classic_lifecycle.gd`; 79-tick preparation, 96-tick loss, held input and indefinite waiting, one reserve debit, terminal stability. These are source/telemetry-derived synthetic cases, not integrated replay evidence.

Classic composition: `godot --headless --path . --script res://tests/test_classic_frame_engine.gd`; synthetic occupancy projection, full window coverage, lifecycle and scoring/priority/reset composition. Does not establish actual original raster registration or replay parity.

Classic frame composition also checks all 5,120 terrain row addresses against a descending-line oracle, initial constant banks, island occupancy and identical restart geometry. Native profile comparison is a separate private partial diagnostic.

Concrete projection: `godot --headless --path . --script res://tests/test_classic_object_projection.gd`; generated mask contacts, shape coverage, transparent holes, window partition, deterministic 120 composed ticks. Does not substitute for independently calibrated native raster comparison.

Expanded replay export (QA only): `godot --headless --path . --script res://tests/export_classic_replay.gd -- input.json output.jsonl`. Supply a previously validated JSON object with `motion_seed`, `counter`, `reserves`, `guided`, `frames`, `runs` (pairs of ALE action and duration). Output must not exist. JSONL includes detached snapshot, semantic slot arrays (x,left,scale,activated,patrol,bridge_blast,light_land,road,island,previous_pattern,pattern), phase/pose/remaining aircraft and native counters/fractions. No expected states or original assets enter the exporter. Compare offline against separately verified reference telemetry; this is not the full-state comparison schema or a full-parity gate.

Classic combat/fuel and composition suites include effect timers, overlapping countdowns, refuel/loss priority, low fuel threshold, restart and snapshot isolation. Expanded product-only replay export now includes `bridge`, `sound`, `sound_count`, `blast`, `shot`. The private local audit matched all five fields on 72,208 frames (361,040 comparisons), in addition to the previous 29 groups. No original sound or images are included in CI.

Classic audio: `godot --headless --verbose --path . --script res://tests/test_classic_audio.gd` validates sound commands, four-bit volume, priority, polynomial cycle, divider, continuous deterministic mixing, and generator start/submit/stop. `godot --headless --path . --script res://tests/export_classic_audio_demo.gd -- /tmp/classic-audio.wav` generates a new product-only WAV; no reference samples. Private local comparison covered all 72,208 composed ticks, unchanged prior fields, native amplitude-set membership and isolated stable frequency/polynomial runs. It does not assert PCM phase equivalence or device playback fidelity.

`python3 -B -m unittest discover -s tests -p 'test_classic_state_audit.py' -v`: synthetic register encoding, bank swap, inactive residue and reset, exact frame/action coverage and negative mismatch controls; invoked by the reusable search contracts workflow. Actual three-replay register audit remains local/private and is not claimed by synthetic CI.

Classic field sampling: `godot --headless --path . --script res://tests/export_classic_field_samples.gd -- input.json frames.json new-output-dir` writes product-only RGB8/PNG, four masks and detached metadata at requested ascending frame indices. `python3 scripts/simulation/audit_classic_field_samples.py --frames frames.json --reference private-native-dir --product new-output-dir --output private-report.json` compares full native field rows 3..162, requires exact RGB extents, reports differences and missing samples, no exclusions. `test_classic_field_raster.gd` and `test_classic_field_audit.py` cover geometry isolation, road/flash, explosion pose, strict edge and incomplete coverage. No full parity claim.

Ciclo 9: `test_classic_screen.gd`, `test_classic_audio_integration.gd` e `capture_classic_screen.gd` validam a entrada principal clássica, ciclo de vida e áudio real de mixagem, e expansão GL em três resoluções/dois layouts. `export_classic_replay.gd` aceita saída RGB adicional para auditoria integral privada. Baseline histórico continua isolado.

Ciclo 10: `capture_classic_gauge.gd` gera 32 fixtures RGB próprias com OpenGL, valida expansão 9x6 e verifica uma transição real na cena integrada (fase anterior à atualização). Executar com Xvfb e caminho de saída novo. `smoke_classic_application.gd` inicia a cena configurada, executa relógio autônomo, notifica fechamento duas vezes e confirma parada de input/ticks; CI rejeita vazamento nesse caminho normal. Não representa encerramento forçado nem Android.

Ciclo 11: `test_classic_audio.gd` verifica registrador compartilhado, transição de fase e conversão 512→800 amostras. `test_classic_audio_lifecycle.gd` valida 100 reinícios rápidos/pausa-retomada e 26 saídas de players ativos por execução, com parada anterior ao EXIT_TREE. CI rejeita avisos de vazamento nos caminhos normais, não usa encerramento forçado como smoke. `export_classic_audio_pcm.gd` exporta do JSONL candidato completo para PCM unsigned 8-bit mono (512 bytes/quadro), sem ler referência; comparar comprimento, bytes e SHA-256 em ambiente privado. Os 36.970.496 bytes dos três replays coincidiram integralmente. Esta validação não mede reprodução física ou saída analógica.

Ciclo 13: o smoke da cena principal aceita `-- back` para simular a notificação Android Back; sem argumento preserva fechamento desktop. Ambos verificam política de quit, parada imediata de input/ticks/áudio, limpeza de comandos, duplicidade de evento, retomada indevida durante o drain e término controlado antes do watchdog. CI executa ambos os caminhos e exige RED específico no Back contra o arquivo de produção imutável 1fb7a21, sem aceitar falha de parser ou timeout. Não substitui a execução física no Android.

M3: `godot --headless --path . --script res://tests/test_m3_adaptive_layout.gd`; real GL `godot --path . --rendering-method gl_compatibility --audio-driver Dummy --script res://tests/capture_m3_screen.gd -- /tmp/m3-screen` (new output dir). Six M3-A2 reference captures, manifest and commit in CI artifact; other states and swaps tested without saving extra images. Physical ergonomics not proven.

M3-A3: `godot --headless --audio-driver Dummy --path . --script res://tests/test_m3_gestures.gd`; cinco PNGs de revisão na captura M3. M2 valida integralmente o campo subjacente com overlay separado e região central composta. Resultados físicos não inferidos.

M3-A3 revisão: capture_m3_screen.gd grava dez PNGs, normal e swap. Teste geométrico exige folga das diagonais e alinhamento Y740. Teste de integração clássico usa Dummy e aguarda drenagem do mixer nos ciclos rápidos de pause/reset; não elimina gate de vazamento.

M3-A4 B checks fixed grid/column visual gaps, centers, hitboxes and manifest, retaining ten real captures and gesture checks.

M3-A4 review: test_classic_screen exercises real Game Over input and confirmation, paused cancel. capture_m3_screen runs independent states and full-frame static comparison outside circular moving regions plus diagonal mutation negative control; retains ten PNGs.

M3-A5: synthetic camera insets and hybrid arrow/relative gesture tests, both orientations; no actual Android cutout simulation claimed as device proof.

ID-05: `python3 -m unittest discover -s tests -p test_prepare_evaluation_build.py -v` e `godot --headless --audio-driver Dummy --path . --script res://tests/test_evaluation.gd`; clocks synthetic, isolated user:// paths, real Classic screen for lock lifecycle. Actual APK/Android verification separate.

M4-01 — test_classic_screen.gd also runs m4_aircraft_checks.gd (75 phase/pose/position combinations, including clipping and missile priority) and exercises switching during play and pause. capture_classic_screen.gd adds three actual GL pairs at 2400×1080 under m4-aircraft/. Each enhanced field is checked against an independently composed alpha atlas over the player-free base, using the projection callback of an independent engine replay (after scroll, before committed tick), with missile priority and up to one byte of alpha rounding only on partially transparent non-missile texels. Classic, opaque/transparent texels, missile priority and pixels outside the visual envelope remain exact. A headless negative control rejects stale scroll registration at the same frame number; restored full frame must match Classic byte for byte. The 75 cases check phase, visual bounds, source clipping, missile overlap and unchanged physical masks. capture_m3_screen.gd restores Classic after testing FX so the swap comparison keeps one presentation.
