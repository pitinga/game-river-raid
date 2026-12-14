# M1 — P02 measured control alignment

Reference: docs/specifications/visual/P02.png (SHA-256 a37e760be4f5b0147dda04673ccbe708ca43afc673f0d3c066d5acca90a389c6). Approved 1920x1080; game [288,1728) x [0,1080), left 288, right 192. Godot 4.7.2 GL Compatibility, Android QA. Baseline source 2c5609d19ea53fcaff28ef4fb61b808e6b89cae3; private capture/review run 48713037067, artifact 16485519609. Extracted both original images, checked SHA256SUMS.txt and inspected. RGB comparison of all pixels: left y=[0,1014) exactly identical (292032 pixels); right full exactly identical (207360 pixels); disc, fire and auxiliaries 100% exact. Only badge-removal area differs intentionally. Copilot's reported visual offset/highlight differences are not corroborated by pixel comparison; its raw Markdown PASS is recorded, formal gate failed on verdict formatting.

## Measured interactive regions (reference pixels)

OpenCV edge fits approximate visible rim centres and radii; integer rounding for hit testing. Neutral concavity and individual arrows measured separately; arrows localized with luminance threshold. No artwork moved, recolored, or resampled.

| Control | Center | Radii / feedback center |
| --- | --- | --- |
| Direction neutral | (147,570) | dead zone 24, unchanged |
| Direction outer rim | (145,568) | (132,134) |
| Fire outer rim | (1820,570) | (69,70) |
| Fire face | (1821,571) | feedback radius 52, unchanged |
| Swap | (1765,101) | (25,26) |
| Pause | (1824,101) | (25,26) |
| Reset | (1883,101) | (25,26) |
| Right/down/left/up arrows | (233,570), (148,659), (60,569), (148,480) | feedback radius 18, unchanged |

Side swap translates exact regions +1632 / -1728; no reflection. Preserve direction capture, diagonal logic, independent fire, gameplay model, central renderer and HUD. Tests cover measured boundaries, gaps and swapped mapping. Physical QA and pressed-state aesthetic approval pending. No universal other-aspect policy introduced. Reference is original approved project artwork; no third-party assets reused.

Skills consulted: Godot Visual Fidelity 0.1.1, GodotPrompter 2D Essentials, Awesome AI-Built Games catalog README (Godot examples Quasar Saz and Cookiesaner; no copying, no playing, no external design substitution). 
