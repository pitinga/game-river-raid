---
goal: "Melhorar a ergonomia e a previsibilidade do direcional touch na M3"
version: "1.0"
date_created: "2026-12-11"
last_updated: "2026-12-14"
owner: "Desenvolvedor do projeto"
status: Planned
tags: [M3, controls, touch, godot]
---

# M3 — Direcional touch: requisitos de implementação

## Introduction

Complementado pelo [plano consolidado M3](feature-adaptive-controls-m3-v1.md). M2 homologada em 2026-12-14 e sua entrada digital -1/0/+1 deve permanecer; calibração altera somente o reconhecimento de gestos. Baseline atual da composição principal: src/controls/game_screen.gd, src/controls/control_layout.gd e src/controls/controls_renderer.gd; referências anteriores a src/screen.gd são históricas. DEP-001 satisfeita, DEP-002 ainda pendente.

M1 aprovada com ressalvas. Em homologação física, o proprietário relatou dificuldade no uso do direcional: sensação de um joystick minúsculo na mão de um gigante. O centro desenhado deve ser apenas referência visual; arrastar o dedo para os lados deve comandar o avião de maneira confortável. Em 2026-12-11 o proprietário aceitou formalizar a proposta de área ampliada, âncora dinâmica, gesto relativo, zona morta menor e prioridade horizontal. Este plano não autoriza antecipar M3 nem alterar M2.

Baseline observado em src/screen.gd no commit daa38d8046f50dd2bb2555d103ed4eae53bda55d: action_at exige início dentro da elipse do direcional; direction_at usa coordenadas absolutas relativas a direction_center e zona morta de 24 unidades; drag_action já mantém o comando direcional após sair da elipse, mas continua usando o centro fixo. A entrada atual é digital (-1, 0, +1). Não confundir o problema ergonômico relatado com uma perda de captura fora do círculo, que o código atual não demonstra.

## 1. Requirements & Constraints

| ID | Requisito |
|---|---|
| DIR-01 | Centro desenhado serve apenas como referência visual. Não exigir que o toque inicial coincida com ele. |
| DIR-02 | Área de captura ampla no painel dedicado ao direcional, maior que o desenho, respeitando áreas seguras e demais comandos. Não capturar toques iniciados no jogo ou nos outros comandos. |
| DIR-03 | Toque inicial válido neutro estabelece âncora dinâmica própria. Calcular deslocamento da posição atual em relação à âncora, em coordenadas consistentes com o layout e a resolução. |
| DIR-04 | Reter a propriedade do gesto pelo índice do dedo até soltura/cancelamento, mesmo fora do círculo e do painel; não transferir para disparo, pausa, reset ou inversão durante arrasto. |
| DIR-05 | Resposta confortável, previsível e progressiva. M2 preserva entrada digital: usar limiares sensíveis e manter velocidade aprovada. Não introduzir intensidade analógica; limiares e histerese dependem do playtest. |
| DIR-06 | Zona morta pequena e ajustável; filtrar ruído sem exigir deslocamento excessivo. Usar histerese se necessária para evitar oscilação. Valores calibrados em dispositivos reais, não arbitrariamente fixados agora. |
| DIR-07 | Priorizar intenção horizontal; pequenos desvios verticais não provocam aceleração/desaceleração involuntária. Preservar gestos verticais deliberados e diagonais, conforme M2. |
| DIR-08 | Reverter esquerda/direita sem levantar o dedo. Voltar à região neutra da âncora interrompe o comando. Avaliar recentralização adaptativa limitada apenas se necessário para evitar gestos excessivos; não impor sem validação. |
| DIR-09 | Direção e disparo simultâneos e independentes. Um segundo dedo não substitui a âncora direcional ativa; ausência de comandos presos após soltura de qualquer dedo. |
| DIR-10 | Inversão preserva a semântica esquerda/direita, sem espelhar o vetor de entrada. Âncora pertence ao gesto e é descartada ao inverter o layout. |
| DIR-11 | Soltura, cancelamento, pausa, reset, game over, perda de foco, suspensão, mudança de tamanho ou layout limpam estado direcional; retomar exige gesto novo. Preservar teclado e mouse onde suportados. |
| DIR-12 | Feedback visual reflete comando efetivo, inclusive direção, neutro e combinações. Não exigir que o dedo cubra a seta correspondente. |

Contrato: toque sem deslocamento = neutro; arrastar esquerda/direita = mover; arrastar cima/baixo = acelerar/desacelerar segundo M2; diagonal deliberada = combinar; manter deslocamento = manter comando; retorno à zona neutra ou soltura = neutro. Proibido teletransportar aeronave ou converter deslocamento do dedo diretamente em coordenada absoluta da aeronave.

- CON-001: preservar mecânicas, velocidades, HUD, arte central e modelo homologados na M2. Alterações de física ou comportamento original exigem autorização própria.
- CON-002: preservar geometria 4:3 sem distorção, respeitar layout M3 a aprovar; não redefinir a referência P02 da M1.
- CON-003: sem dependências novas, publicação pública de APK, merge ou redesenho sem autorização.

## 2. Implementation Steps

| Task | Description | Completed | Date |
|---|---|---|---|
| TASK-001 | Medir ergonomia e registrar contrato de entrada após M2; aprovar dimensões e área útil do painel em 16:9 e 20:9. | No | |
| TASK-002 | Separar região de captura, âncora por gesto, transformação de coordenadas e cálculo de comando; testar neutralidade e propriedade do gesto. | No | |
| TASK-003 | Calibrar zona morta, prioridade de eixo, resposta e reversão; manter modelo de voo aprovado. | No | |
| TASK-004 | Integrar multitouch, limpeza de estado e feedback gráfico; manter teclado/mouse e inversão. | No | |
| TASK-005 | Executar testes, capturar estados reais, revisão independente do Copilot e exportar APK privada do mesmo commit. Homologar conforto em aparelho físico com o proprietário. | No | |

## 3. Alternatives

- ALT-001: centro fixo absoluto (M1): rejeitado como abordagem ergonômica principal.
- ALT-002: âncora inicial dinâmica, visual estático: abordagem escolhida.
- ALT-003: âncora recentralizável durante gesto: alternativa a testar apenas se ALT-002 ainda limitar reversões confortáveis. Nenhum modo de controle adicional aprovado.

## 4. Dependencies

- DEP-001: conclusão e aprovação de M2; usar sua mecânica e contrato de movimento como baseline.
- DEP-002: referência visual e layout M3 aprovados pelo proprietário.
- DEP-003: pipeline privado, Copilot para avaliação visual, APK de homologação e aprovação física explícita.

## 5. Files

- FILE-001: src/screen.gd e eventual módulo de entrada dedicado, apenas se necessário para testabilidade; preservar arquitetura vigente.
- FILE-002: tests/test_controls.gd, novos casos de gesto, multitouch, limiares e ciclo de vida.
- FILE-003: especificações visuais M3 e evidências de revisão/QA, sem substituir P02.
- FILE-004: HANDOFF.md, ROADMAP.md, estado e evidências reais; workflows privados quando aplicáveis.

## 6. Testing

| ID | Critério de teste obrigatório |
|---|---|
| TEST-001 | Iniciar em vários pontos da área útil, inclusive fora do círculo; todos neutros até deslocamento deliberado. Fora da área útil não captura. |
| TEST-002 | Arrastar para os lados, manter, retornar à zona neutra e inverter sem soltar; sinais corretos, nenhuma oscilação involuntária. |
| TEST-003 | Ruído vertical pequeno não altera velocidade durante gesto lateral; gestos verticais deliberados e diagonais seguem contrato M2. |
| TEST-004 | Continuar arrasto para fora do desenho/painel; nenhum acionamento acidental de outro controle. |
| TEST-005 | Dois dedos direção/disparo, soltar em ambas as ordens; terceiro dedo não rouba âncora, sem comando preso. |
| TEST-006 | Cancelamento, foco, suspensão, pausa, reset, game over, resize e swap limpam estado; novo toque reinicia âncora. |
| TEST-007 | Coordenadas equivalentes em 16:9 e 20:9, layout normal e invertido; sem distorção ou direção invertida. |
| TEST-008 | Regressão do modelo, teclado, importação, smoke e CI aprovados no commit exato; capturas de repouso, toque, direção, disparo simultâneo e inversão. |
| TEST-009 | Copilot aprova fidelidade visual; proprietário testa APK privada em Android físico e confirma conforto, controle lateral e ausência de aceleração involuntária. Captura visual não substitui playtest. |

## 7. Risks & Assumptions

- RISK-001: zona morta pequena amplifica ruído; calibrar em aparelho real, aplicar histerese quando necessária.
- RISK-002: área ampla captura gestos indesejados; delimitar painel e propriedade do toque.
- RISK-003: resposta proporcional altera jogabilidade digital; não introduzir sem compatibilidade e aprovação M2.
- ASSUMPTION-001: manter pressão deslocada representa intenção contínua; confirmar em playtest.
- Rollback: manter baseline M1/M2 e reverter exclusivamente alterações de entrada M3 se houver regressão.

## 8. Related Specifications / Further Reading

- ROADMAP.md — M3 segunda rodada de aprimoramento dos controles.
- docs/plans/design-controls-m1-v1.md — P02 original.
- docs/specifications/visual/P02-control-alignment.md — medição M1.
- GodotPrompter input-handling consultada durante planejamento; usar Godot Visual Fidelity nas capturas e revisão M3.
- Documento de planejamento; código, testes, build e validações de comportamento ainda não executados.

## Revisão M3-A3 aprovada
[Contrato vigente](../specifications/visual/m3-a3-adaptive-ergonomics.md). DIR-02 agora admite início na parte da região de controle que invade o campo, mas não em região central livre nem outro comando. Implementação candidata usa âncora inicial neutra, histerese 24/16, prioridade horizontal, dono por índice, limpeza e mouse; testes sintéticos adicionados. Calibração e aceitação físicas pendentes.

## M3-A5 — revisão de ergonomia após teste Android (prevalece)
- APK A4 B testada pelo proprietário; direcional encostou no campo com faixa da câmera inutilizada e gesto relativo excessivamente sensível. Não homologada fisicamente. Layout 420/220 Y740, auxiliares, jogo 4:3, decoração, motor/HUD/áudio permanecem.
- Android: recuperar somente insets horizontais explicados pelo recorte real informado por DisplayServer.get_display_cutouts(), com margem 8 normalizada; testar ambos os swaps antes de selecionar a expansão máxima (até 16 passos). Preservar outros insets, altura e fallback conservador sem recorte conhecido. Bloquear início do toque no recorte com margem. Não confundir simulação sintética de câmera com teste físico.
- Direcional híbrido: toque cardinal na coroa (raio 104–234, predominância 1,25) inicia comando imediatamente; arrastar no modo cardinal preserva eixo junto à fronteira e neutraliza abaixo de raio 76. Início central ou fora da zona de setas continua relativo ao primeiro toque, neutro, horizontal 64/40 e vertical 80/48 (entrada/saída), diagonal apenas com ambos os limiares e razão mínima 0,85 na entrada e 0,75 para manter diagonal. Modo fixo por dedo, limpeza no ciclo de vida, disparo independente. Sem alterar velocidade, física, relógio, teclado ou P02 histórico. Parâmetros experimentais sujeitos a homologação física.
- Testes: recortes esquerdo/direito, notch grande, inset desconhecido e vertical, botão/recorte sem colisão nos swaps, taps nas quatro setas, mouse, ruído, histerese, reversão e multitouch. CI e Copilot pendentes. Referências: GodotPrompter input/responsive/mobile, Awesome Gamedev input-systems/game-ui-ux, Awesome AI-Built Games (Ophidian, controles móveis de setas; apenas inspiração), Make a Game (revisão de mecânica existente, sem novo projeto), Superpowers e Trail of Bits regression.

## M3-A6 — calibração de sensibilidade (2026-12-15; prevalece sobre os limiares A5)
- Decisão do proprietário: aumentar em exatamente 20% a distância de arrasto relativa (não reduzir velocidade do avião nem modificar a física). Unidades normalizadas à altura 1080: H entrada 64→76,8, saída 40→48; V entrada 80→96, saída 48→57,6. Preservar histerese relativa, razões diagonais 0,85/0,75, modo cardinal direto e seus limites, geometria, multitouch e ciclo de vida.
- Implementação mínima em src/controls/relative_direction.gd; testes comportamentais de fronteira, reversão, diagonal e modo direto em tests/test_m3_gestures.gd, incluindo entrada real em três viewports e ambos os swaps. Godot 4.7.2 local, 23 verificações isoladas do módulo real: RED 5 falhas esperadas no A5; GREEN zero no A6. CI completo, revisão independente Copilot e aceite físico ainda pendentes. Não concluir M3, merge ou release sem os gates.
