# Handoff

## Current checkpoint — 2026-12-10
Owner tightened M1: only controls; preserve original 4:3 game panel and all gameplay/art. Remaining horizontal usable space 70% directional / 30% single Atari-style fire button. One continuous centered thumb control, not four distinct buttons; explore red center ball arcade variants. Ten visual-only proposals 01–10 defined in docs/plans/design-controls-m1-v1.md; left directional/right fire is visual assumption, no final selection, no pause placement approval. Await owner choice before programming. Prior migration source f2bc01277722504735d34b2a203dd77b42e67063 and model blob 025320242d29bbcdd1cd0174983c831b3fa0a7a5 preserved; migration PR #1 open to develop, prior CI 48686420523 successful at e057d84. This iteration changes only roadmap/plan/handoff; no code, assets, build or APK. Next approve selected concept, integrate migration with exact-head CI and authorization, then implement controls only and test on private APK. M2 fidelity and M3 graphics deferred. Plugins consulted as documented in plan.

## M1 — geometria confirmada
Owner explicitly requires full-height 4:3 game panel (HUD included), no frame: 1440×1080 within reference landscape 1920×1080 (75% width, 100% height). Equivalent logical 720×540 within 960×540. Remaining 480px split P01 240/240, P02 288/192, P03 336/144; selection pending. Directional 06 and fire B09 selected; English-only UI, symbols preferred, swap/pause/reset requested; preserve retro style, no gameplay changes. Concept images were not geometrically reliable; validate exact dimensions before approval. Documentation only, no code/build. Next refine exact layout. 

## M1 — P02 approved
Owner selected P02, 60/40 side allocation. 1920×1080 = 288 + 1440 + 192 px; logical 960×540 = 144 + 720 + 96. Supersedes provisional 70/30. Game full-height 4:3 unchanged. Directional 06 and B09 fire retained. Documentation only; no code/build. Next refine auxiliary controls or implement only when authorized; migration PR #1 still requires integration authorization.

## P02 visual archive checkpoint
Owner requested approved raster plus measured version in docs. Added docs/specifications/visual/P02-layout.svg and README.md with exact dimensions and SHA-256 of locally prepared PNGs. Binary PNG upload blocked: connector accepts text or base64 but no direct attachment-to-GitHub transfer; do not claim PNGs are in repository. Pending manual upload of P02.png and P02-dimensions.png to docs/specifications/visual/. Original raster 1920×1080 and annotation sheet 1920×1230; original content preserved. No runtime changes.

## P02 binary archive transfer
GitHubBinaryTransfer: both original blobs created from private Library staging using 256-line windows in groups of four, avoiding prior tool-call limit. Local SHA-256 and Git blob IDs confirmed: P02.png 1528483 bytes e2c07327a6215f089c5322312a6becccdeff4713; P02-dimensions.png 1551110 bytes ba811946c0b7577a716a11e6cafde9576052e6fd. Both added to docs/specifications/visual/ on existing migration PR; immutable read-back pending at this checkpoint. No game code changed.
