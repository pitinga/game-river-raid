# Roadmap — Planejamento macro

Objetivo: reproduzir fielmente a experiência de jogo do River Raid original com apresentação audiovisual moderna e própria. O protótipo clássico migrado é a única base de implementação.

## M1 — Ajustar controles
**Prioridade atual.** Validar direção, aceleração, desaceleração, disparo, pausa e resposta ao toque simultâneo. Avaliar ergonomia dos controles virtuais laterais e comportamento ao soltar/cancelar o toque. Testar orientação e distribuição da área útil quando necessário para definir controles confortáveis; não presumir a decisão final. Preservar teclado para testes.
**Aceite:** controles previsíveis, precisos e confortáveis, homologados pelo proprietário em APK Android privada. Sem iniciar o aprimoramento gráfico.

## M2 — Fidelidade ao jogo original
Somente após M1. Estudar o [manual e a desassemblagem](docs/specifications/historical-references.md), calibrar contra o [benchmark original](docs/specifications/original-gameplay-benchmark.md) e validar a experiência com observações em emulador legalmente obtido e playtests. Ajustar velocidade, aceleração, escala, geometria, fluxo contínuo entre pontes, densidade e comportamento dos inimigos, combustível, pontuação, vidas, progressão e colisões. Avaliar pequenas variações de proporção e ritmo; não copiar código, ROM ou assets proprietários. Preservar decisões explícitas do proprietário.
**Aceite:** jogabilidade reconhecível e aprovada pelo proprietário, com testes determinísticos, continuidade, rotas viáveis e homologação física. Arte provisória suficiente para avaliar a jogabilidade.

## M3 — Aprimoramento gráfico
Somente após M2. Produzir alternativas visuais com pequenas variações, aprovar direção artística e criar sprites, rio, terreno, pontes, HUD, efeitos e apresentação originais; manter as mecânicas aprovadas. Áudio próprio quando aplicável à apresentação.
**Aceite:** acabamento visual moderno aprovado, sem regressão de gameplay, desempenho ou controles; revisão independente e APK privada para homologação.

## Estado
| Marco | Situação |
|---|---|
| Preparação — migração do protótipo | CI aprovada; PR #1 aguarda integração |
| M1 — Ajustar controles | Próxima etapa |
| M2 — Fidelidade ao jogo original | Aguardando M1 |
| M3 — Aprimoramento gráfico | Aguardando M2 |

Testes e APK privada são evidências de cada marco, não marcos adicionais. Publicação e integração no combo exigem autorização separada. [Requisitos](docs/specifications/gameplay-requirements.md). O ROADMAP não substitui fila canônica de issues.
