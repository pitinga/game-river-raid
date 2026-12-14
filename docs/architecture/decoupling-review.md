# M2-03 — segunda revisão de desacoplamento

Base 3ed01bd66924b987ffe1e1d4f8aef4e3a149ca67; CI anterior 49121210949 SUCCESS (2226 estados,18 imagens RGBA idênticas,14 fixtures,120 frames headless/gráfico idênticos,60 PNGs,MP4). Revisão inline com GodotPrompter component-system, dependency-injection, godot-code-review; Superpowers receiving-code-review e verification-before-completion; Trail of Bits audit-context-building, adjudicate-regression, code-improver. Escopo: fronteiras de câmera, composição, controles e ferramentas. Sem alteração intencional de aparência ou mecânica.

| ID | Evidência | Tratamento |
|---|---|---|
| D01 | model.gd não importa apresentação; _advance_flight usa speed, STEP, steer/throttle; projétil tem limite de mundo 147, colisões usam x/distance e PLAYER_HALF | Preservar byte a byte, reforçar gate estático e teste de movimento |
| D02 | render_scale.world recebia Model inteiro para ler distance, importava Model.W | Receber escalares; usar dimensão de referência e testar equivalência com largura do mundo |
| D03 | Scale.game_rect e ControlLayout repetiam larguras e offsets P02 | p02_layout.gd concentra geometria comum; arte/medidas de toque locais |
| D04 | run.gd desligava callbacks e atribuía screen.m, chamava _layout | método explícito attach_external_model pós-ready, sem reset do modelo recebido |
| D05 | sessão anterior testava projeção alternativa com throttle zero, sem comparação gráfica nessa posição | teste GL de 128 ticks com aceleração, frenagem, recuperação, seis pares de imagens 141/148.5, estado completo e HUD; fixture com imunidade artificial, não gameplay de produção |
| D06 | Model ainda reúne geração, colisões e movimento; compositor/terreno leem Model | Dependência unidirecional legítima. Não extrair DTO/entidades ou event bus especulativamente; considerar na M2-06 quando contratos dinâmicos definidos |
| D07 | Range147 e âncora148.5: projétil pode desaparecer antes da borda dependendo da discretização, não prova de defeito | Medir quando calibrar disparo; não derivar alcance de câmera. Culling/clip do campo, HUD e sprites com bordas, escala legada e futuras animações permanecem contratos de M2-04/06 |
| D08 | Entrada de teclado/touch continua Screen; InputMap e layout adaptativo pendentes | M3 conforme escopo aprovado |

A animação original de aceleração usa scroll, não movimento vertical do avião (fonte anotada linhas 108,1516–1548; render player atual polígono fixo). Não existe animação dedicada de aceleração a homologar. O teste novo compara deslocamento projetado por tick, velocidades esperadas e imagem real do jogador nos seis pontos; não afirma igualdade de cada pixel do terreno entre âncoras distintas (reamostragem e nova área visível são esperadas). Teste de dependências verifica imports literais, não garante ausência de dependência dinâmica. Futuro Retrô/Melhorado e áudio devem consumir estado visual/sonoro, não controlar o mundo. Sem novas dependências, merges, treino ou material original.

CI candidata pendente. Nenhuma aprovação de posição padrão 148.5: permanece 141. Sem revisão independente externa e sem execução RED/GREEN separada. Concluir após resultados, preservando comparação exata com checkpoint.

## Copilot follow-up — 2026-12-13

Independent review comment 7674378910 found center-only culling, missing trigger coverage, and incomplete graphical projection tests. Verified against 37c9d30d275c24a1d0aa16d57d3242b512220a9d. Candidate removes center heuristic and moves visual-bound intersection into each renderer; projectile uses its own stroke extents. No physical changes or complete raster clipping claim. PR events for relevant paths and stacked base replace workflow-file-only feature pushes; intentional deviation from recommendation for automatic standalone feature pushes to preserve GitFlow/CI budget. Real GL tests compare 56 edge cases, 7 translated masks, 2 terrain rows, run RED against immutable pre-fix and GREEN on candidate; preserve 2226-state and 18-image matched-anchor gate. Test-only fixtures, no new original media. Re-review required after CI; no M2-04 yet.

## Encerramento do gate — 2026-12-13

[Revisão final independente do Copilot](https://github.com/pitinga/game-river-raid/pull/2#issuecomment-7674732909) confirmou NO BLOCKING FINDINGS em 3176478, com os três achados resolvidos. CI 49124919161 e 49125760025 SUCCESS. A região interna da letra F (44×60) é exceção de teste, não equivalência integral de máscara: 48 pixels divergentes, zero fora da região, bordas iguais. Clipping integral e comparação original permanecem M2-04/05. M2-03 encerrada; V01 liberado, sem homologação visual presumida.
