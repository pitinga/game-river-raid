# M1 — Visual controls exploration

Owner scope: controls only. No gameplay code or art change during concept selection. Preserve existing 4:3 game panel, including HUD, and distribute remaining horizontal safe width 60% to directional control and 40% to fire/auxiliary controls (P02 approved). Direction left, fire right. Sole reference 1920×1080: 288 + 1440 + 192 = 1920; panel shifted 48 units to right of screen center. At other landscape aspects apply same ratios within usable safe area, not fixed physical pixels. P02 side allocation approved; exact button sizes and placement pending.

Single continuous thumb zone: touch neutral center and slide left/right/up/down or diagonally, no need to lift and press individual keys. Visual cross is a single surface, not four buttons. Input mapping, dead zone and analog response are for a later approved implementation; no change to gameplay speeds or mechanics. Pause placement remains open; no extra visible lateral buttons in these concepts.

Ten original vector concept alternatives, all using identical schematic game illustration, not native screenshots:
01 NES classic: one dark molded cross on grey controller panel.
02 Black stealth: black rubberized cross, dark base.
03 NES arcade hybrid: cross with small red central ball.
04 Arcade round: circular base and red ball joystick.
05 Octagonal gate: eight-sided bezel and red ball.
06 Concave disc: single round directional thumbpad without a red ball.
07 Directional ring: circular marked ring with central red ball.
08 Square arcade plate: retro mounting plate and red ball.
09 Recessed metal: circular brushed-metal bezel, black inner gate and red ball.
10 Minimal floating: low-profile dark circular control with red thumb nub.

Fire button remains one red round Atari-inspired button in all concepts, independent of direction. No assets copied from NES/Atari; original geometric mockups. Concept art is not executable UI or actual game capture. User must select variant(s) before any game programming. Make a Game, Awesome AI-Built Games (Pong Arcade and Oyster Arcade descriptions, not played) and Awesome Gamedev Agent Skills UI/UX/art guidance consulted; no external builder, no source reuse. 

## Geometria obrigatória aprovada — 2026-12-10
Tela de referência em paisagem 16:9: 1920 × 1080 px. Painel completo do jogo (incluindo HUD) em 4:3: 1440 × 1080 px, exatamente 75% da largura e 100% da altura, sem moldura, margem superior ou inferior. Os 480 px restantes são exclusivos dos controles. P01: esquerda 240 / direita 240; P02: 288 / 192; P03: 336 / 144. P02 aprovada; P01 e P03 descartadas como referência de implementação. Validar geometricamente os mockups; não confiar na proporção aparente gerada por IA. Resolução lógica única: 1920 × 1080, painel 1440 × 1080. Não alterar gameplay. Em telas com outras proporções, preservar 4:3 e altura útil quando houver largura suficiente; política de adaptação ainda não aprovada.

## Approved P02 layout — 2026-12-10
Owner selected P02 (60/40 of remaining width), superseding the earlier provisional 70/30 split. Reference 1920×1080: directional left 288×1080, game 1440×1080 (x=288..1727), fire/auxiliary right 192×1080. Sole logical reference: 1920×1080. Full-height 4:3 game including HUD, no frame or vertical margins. Directional 06, fire B09, swap/pause/reset, English-only UI and symbols preferred remain selected/requested. Swap should mirror the lateral allocation; implementation details pending. This is layout approval only, not gameplay or implementation approval.

P02 reference archive: [visual specification and dimensional schematic](../specifications/visual/README.md). PNG files archived in the same visual folder; the schematic is supplementary.

## Referência única aprovada
A referência lógica e visual única aprovada para M1 é 1920 × 1080 (16:9), com painel de jogo 1440 × 1080 (4:3), direcional 288 × 1080 e disparo/auxiliares 192 × 1080. O escalonamento para dispositivos não altera a referência de projeto. A resolução interna de renderização e a adaptação a outros aspectos não estão definidas por esta decisão.

## M1 — critérios obrigatórios de aprovação

1. **Copilot — aprovação visual:** comparar a imagem de referência aprovada `docs/specifications/visual/P02.png` (e `P02-dimensions.png` para medidas) com uma captura real do jogo em execução, identificada pelo commit e pela resolução de 1920 × 1080. Conferir geometria 4:3 e distribuição P02 (288 + 1440 + 192), aparência dos controles 06 e B09, comandos auxiliares e ausência de molduras/margens na área do jogo. O cenário e o HUD existentes são preservados: não exigir que a arte provisória de gameplay reproduza a ilustração conceitual. Registrar a avaliação efetivamente emitida pelo Copilot, com referência, captura, divergências e veredito explícito. Corrigir divergências impeditivas e repetir a revisão. Não substituir por revisão de outra IA ou CI verde.
2. **Desenvolvedor — aprovação final:** após aprovação do Copilot, disponibilizar APK Android privada da versão avaliada, a captura real e a avaliação visual ao desenvolvedor (proprietário) para homologação dos controles e aprovação explícita. Não presumir aceite.

Os dois gates são cumulativos e sequenciais. Testes automatizados e preservação do gameplay continuam pré-requisitos técnicos, não substitutos das aprovações. Não concluir M1 nem iniciar M2 antes das duas aprovações. Não alterar gameplay nesta etapa.
