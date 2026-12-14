# Original River Raid gameplay benchmark

Atari 2600 NTSC, 1982. Independent calculations from [historical sources](historical-references.md), 2026-12-10. Static analysis, not emulator telemetry. Raw color clocks and scanlines are not square display pixels.

| Metric | Original estimate |
|---|---|
| Field (HUD excluded) | 160 horizontal clocks × 160 scanlines |
| Brake / cruise / boost | ~30 / 60 / 120 lines/s |
| Cruise field traversal | ~2.67s |
| Lateral maximum | ~60 clocks/s, 37.5% field width/s |
| Block / section | 32 lines / 16 blocks = 512 lines (~8.53s cruise) |
| Straight river | 72 clocks, 45% width |
| Early river width | ~40–70% |
| Bridge channel | ~32 clocks, 20% |
| Late theoretical extreme | ~10%, not a mobile target |
| Player straight visible silhouette | 7 clocks × 13 lines (4.4% width, 8.1% height) |
| Ship / heli / enemy jet width | Up to 16 / 8 / 8 clocks |
| Object slots | One per normal block; 5 full-block equivalents per field |
| Enemy selection | ~50–88% of eligible slots over progression |
| Fuel selection | ~24–6%; shares slots with enemies/houses |
| Enemy placement | ~0.9–1.65/s at cruise, theoretical before exclusions |

Original scroll uses two accumulator iterations per frame (comment incorrectly states three); speed register 64/~128/254 maps to ~0.5/1/2 lines/frame at 60Hz. PAL slower. Mirrored width for pattern i without islands = 160−2×(16+4i). Early enemies static; later boat/heli patrol one clock every other frame when activated; enemy planes from level 3 move every frame. Fuel drains with time. Continuous streaming replaces only blocks leaving display; successful bridge passage does not reset scene. Source anchors: constants 99–113, enemy motion 1193–1302, player movement 1475–1549, streaming 1847–1937, width 1982–2002, object generation 2074–2138, sprites 2815–2852, 3243–3356.

Calibrate with lawful emulator observations, repeatable input traces, visible enemy counts, speeds, acceleration, scale, collision, fuel, checkpoint continuity and 30/60/120 FPS replay. Exact original RNG/sequence and collision parity are not proven. Do not stretch sprites or normalize using a single hardware-pixel multiplier.
