# Gameplay requirements
Faithful original visual, audio and gameplay experience in M2, independently implemented; modern audiovisual presentation in M4. Sole code baseline is standalone classic prototype.

| ID | Requirement | Acceptance |
|---|---|---|
| RR-01 | Continuous flight | No successful bridge/sector reset of world distance, terrain, shots, input or fuel; separate death retry |
| RR-02 | Faithful handling and pacing | Compare original benchmark and live play: speeds, widths, scale, encounters, patrols and fuel |
| RR-03 | Deterministic bounded streaming | Seeded blocks, stable entities, bounded memory, 30/60/120 FPS replay, traversable routes |
| RR-04 | Fair collisions/refueling | Readable silhouettes, viable routes, original destructible FUEL (+80 points), according to the classic replay contract |
| RR-05 | Display experiments | Matched 4:3 landscape side controls, 16:9 and portrait variants without stretching or hidden simulation changes |
| RR-06 | Classical visual and audio fidelity (M2); modern presentation (M4) | Verified original Atari 2600 reference, independently recreated art/audio, documented comparison; modern polish after M3; visual instructions, low fuel HUD/audio only, subject to explicit owner decisions |
| RR-07 | Android QA | Isolated private ARM64 APK and physical playtest; no store/release without authorization |

Prototype covers a subset; final parity and orientation unapproved. No historical art archive or old implementation transferred.

## Geometria obrigatória aprovada — 2026-12-10
Tela de referência em paisagem 16:9: 1920 × 1080 px. Painel completo do jogo (incluindo HUD) em 4:3: 1440 × 1080 px, exatamente 75% da largura e 100% da altura, sem moldura, margem superior ou inferior. Os 480 px restantes são exclusivos dos controles. P01: esquerda 240 / direita 240; P02: 288 / 192; P03: 336 / 144. P02 aprovada; P01 e P03 não são referências de implementação. Validar geometricamente os mockups; não confiar na proporção aparente gerada por IA. Resolução lógica única: 1920 × 1080, painel 1440 × 1080. Não alterar gameplay. Em telas com outras proporções, preservar 4:3 e altura útil quando houver largura suficiente; política de adaptação ainda não aprovada.

## Approved P02 layout — 2026-12-10
Owner selected P02 (60/40 of remaining width), superseding the earlier provisional 70/30 split. Reference 1920×1080: directional left 288×1080, game 1440×1080 (x=288..1727), fire/auxiliary right 192×1080. Sole logical reference: 1920×1080. Full-height 4:3 game including HUD, no frame or vertical margins. Directional 06, fire B09, swap/pause/reset, English-only UI and symbols preferred remain selected/requested. Swap should mirror the lateral allocation; implementation details pending. This is layout approval only, not gameplay or implementation approval.

## Referência única aprovada
A referência lógica e visual única aprovada para M1 é 1920 × 1080 (16:9), com painel de jogo 1440 × 1080 (4:3), direcional 288 × 1080 e disparo/auxiliares 192 × 1080. O escalonamento para dispositivos não altera a referência de projeto. A resolução interna de renderização e a adaptação a outros aspectos não estão definidas por esta decisão.

## M1 — critérios obrigatórios de aprovação

1. **Copilot — aprovação visual:** comparar a imagem de referência aprovada `docs/specifications/visual/P02.png` (e `P02-dimensions.png` para medidas) com uma captura real do jogo em execução, identificada pelo commit e pela resolução de 1920 × 1080. Conferir geometria 4:3 e distribuição P02 (288 + 1440 + 192), aparência dos controles 06 e B09, comandos auxiliares e ausência de molduras/margens na área do jogo. O cenário e o HUD existentes são preservados: não exigir que a arte provisória de gameplay reproduza a ilustração conceitual. Registrar a avaliação efetivamente emitida pelo Copilot, com referência, captura, divergências e veredito explícito. Corrigir divergências impeditivas e repetir a revisão. Não substituir por revisão de outra IA ou CI verde.
2. **Desenvolvedor — aprovação final:** após aprovação do Copilot, disponibilizar APK Android privada da versão avaliada, a captura real e a avaliação visual ao desenvolvedor (proprietário) para homologação dos controles e aprovação explícita. Não presumir aceite.

Os dois gates são cumulativos e sequenciais. Testes automatizados e preservação do gameplay continuam pré-requisitos técnicos, não substitutos das aprovações. Não concluir M1 nem iniciar M2 antes das duas aprovações. Não alterar gameplay nesta etapa.

## M2 — Fidelidade integral
Aprovação de M1 não encerra fidelidade do jogo. M2 exige acervo de evidências do River Raid Atari 2600 original (sem clones/ports/remakes), comparação visual, sonora e dinâmica e homologação dos três eixos. Ver [plano M2](../plans/feature-original-fidelity-m2-v1.md). Referências originais restritas segundo direitos aplicáveis; não importar ROM, código ou mídia protegida para produção. A exceção histórica de FUEL indestrutível foi revogada em 2026-12-13; preservar apenas as demais decisões vigentes. M3 trata controles; M4 modernização audiovisual.

## M2 — Exceção HUD aprovada em 2026-12-11
**M2-HUD-01 — exceção visual aprovada:** manter fundo cinza, cores, tipografia e aparência clássica do medidor central de combustível; deslocar contador de vidas/reservas para a esquerda e pontuação para a direita do medidor; omitir a marca Activision; reduzir a altura da faixa inferior apenas o necessário para ampliar a área útil do cenário. Preservar legibilidade e proporção 4:3 do painel completo, sem distorcer sprites ou alterar mecânicas. Altura exata e espaçamentos a homologar. Tratar como divergência intencional, não falha de fidelidade; 99% é objetivo qualitativo, não medição comprovada.

## M2 — Equivalência lógica integral (decisão posterior)
O motor clássico deve repetir a mesma trajetória com as mesmas ações a cada quadro, inclusive geração, movimento de inimigos, colisões, combustível, pontuação e vidas. Gate obrigatório: [replay de 34.733 quadros e complementares](classic-replay-parity.md). Valores de estado são distintos da disposição visual do HUD. A regra antiga de combustível indestrutível foi explicitamente revogada pelo proprietário; restaurar a lógica original na migração do motor clássico. O critério normativo é equivalência exata, não aproximação de 99%.
