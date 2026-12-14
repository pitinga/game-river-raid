# M2-04 — V02A: apresentação de perda de vida

V01 aprovado. Revisão dos dados já coletados, sem nova execução do Atari, em game-mobile-builds (referência restrita) commit fbae6e842240609f13010268229137df7b6c8577, visual-sequences.json, replay best-distance, sequências player-collision e fuel-exhaustion. Decodificação RGB8 em janela ao redor do x do jogador, y140..161; comparação por cor RGB232/232/74.

| Estado | Colisão | Combustível | Observação |
|---|---|---|---|
| Impacto | 5508 | 4701 | shape223, último avião ainda visível; na colisão, projétil sobreposto pode contribuir 2 pixels |
| Fragmentos | 5509..5603 | 4702..4796 | amostras 5509,5510,5516,5530,4702,4715: máscara de 12 células idêntica, 7×11; não inferir animação de partículas de hashes de frames diferentes |
| Preparação | 5604..5683 | 4797..4876 | shape0, ausência confirmada nas amostras 5604,5605,5683,4797,4798,4876 |
| Retomada | 5684 | 4877 | shape187, 7×13/45 células, posição central |

Janela de perda shape223: 96 frames (1,60 s nominal a 60 Hz), incluindo impacto; depois 80 frames (1,333 s) de preparação; intervalo até reaparecer 176 frames (2,933 s). Posição x original permanece até a preparação, reserva diminui no penúltimo frame antes de reaparecer; não reproduzir essas transições agora com alteração de domínio. Capturas da colisão e esgotamento confirmam bbox fragmentos [119,147,7,11] e [133,147,7,11]. Recortes player-explosion e fuel-exhaustion-effect (5d98664045195ff0d3cad849664398b882265a66) também dão mesma máscara. Topo fragmentos duas linhas abaixo do nariz reto (y145); converter para y864 P02, 63×66, 12×54=648 pixels, cor #E8E84A, centro horizontal do avião. Registro fino de hardware não homologado.

## Arquitetura e escopo
O modelo atual chama lose(), decrementa vida e restaura imediatamente checkpoint/combustível, com imunidade 1s; no fim da partida congela tick. Substituir esse comportamento por 176 frames sem controle/movimento altera jogabilidade, clock, replay, colisões, estado de combustível e semântica de vidas. Não ocultar um avião ainda jogável ou congelar apenas a câmera para simular isso. V02A implementa arte de fragmentos em módulo independente e seleção explícita de três fases (FLIGHT, FRAGMENTS, ABSENT) no compositor. Default FLIGHT preserva a produção. Bancada GL renderiza fragmentos e ausência isoladamente e em composição real, sem disparar loss em jogo. V02A não é ativação automática da animação em gameplay. V02B (gatilho e ciclo de vida) deve ser planejado com M2-06; requer regressão de estado/clock, colisão e fuel, última vida, reset, pause e replay. Não inventar fases intermediárias, áudio ou temporização física. As capturas são previews explícitos, não evidência de execução de perda natural.

## Gate visual
20 fixtures (quatro novas); área/cor/âncora dos fragmentos, ausência exata; comparação das máscaras GL isoladas vs composição e igualdade de todos os pixels não pertencentes ao avião no mesmo cenário; controle negativo deliberadamente usa voo no lugar de fragmentos. Mantém CI histórica, modelo intacto, V01B e simulação. Sem bitmap, código ou mídia original em repo/CI pública. Próximo: CI, analisar PNGs, apresentar duas capturas lado a lado com fundo normalizado e explicar que composição é preview; aceite visual do proprietário. M2-06 continua responsável pela ativação automática e duração.

## Resultado V02A — evidência real

CI [49132521725](https://github.com/pitinga/game-river-raid/actions/runs/49132521725) SUCCESS. [Artefato produto 16684216043](https://github.com/pitinga/game-river-raid/actions/runs/49132521725/artifacts/16684216043) baixado e decodificado; recorte restrito player-explosion frame5516 recuperado novamente. Bbox original local [6,3,13,14) (7×11/12 células); fixture [688,453,751,519), composição [688,864,751,930), ambas 648 pixels #E8E84A. Máscaras alinhadas vs original ampliado X9/Y6: interseção=união=648, XOR0. Ausência: zero pixels da cor do avião na região correspondente, fixture e composição. CI também aprovou o teste de composição com controle negativo. Comparação inline apresentada com fundo normalizado. Sem afirmação de perda natural em execução: fase selecionada pela bancada de composição. Aceite visual pendente, V02B ciclo de vida e timing M2-06.
