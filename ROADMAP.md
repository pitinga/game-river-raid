# Roadmap — Planejamento macro

Objetivo: reproduzir fielmente a experiência de jogo do River Raid original com apresentação audiovisual moderna e própria. O protótipo clássico migrado é a única base de implementação.

## M1 — Ajustar controles
**Prioridade atual.** Escopo exclusivo dos controles: não alterar modelo, mecânicas, velocidade, cenários, sprites ou HUD do jogo nesta etapa. Preservar painel 4:3; distribuir a largura excedente 60% para o direcional e 40% para disparo e controles auxiliares (P02 aprovado). Direcional único, com toque no centro e movimento contínuo do dedo, não quatro botões independentes. [Propostas visuais M1](docs/plans/design-controls-m1-v1.md); P02, direcional 06 e disparo B09 selecionados; implementação candidata em validação. A lateral esquerda para direção é hipótese visual inicial; preservar teclado e funcionalidade de pausa, com posição de pausa ainda a decidir.
**Aceite:** aprovação visual explícita do Copilot comparando P02 com captura real da implementação, seguida de aprovação explícita do desenvolvedor em APK Android privada. Testes técnicos obrigatórios; controles previsíveis, precisos e confortáveis. Sem iniciar o aprimoramento gráfico.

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
| M1 — Ajustar controles | Refinamento medido dos controles; CI da nova versão, nova revisão formal Copilot, APK privada e aprovação desenvolvedor pendentes |
| M2 — Fidelidade ao jogo original | Aguardando M1 |
| M3 — Aprimoramento gráfico | Aguardando M2 |

Testes e APK privada são evidências de cada marco, não marcos adicionais. Publicação e integração no combo exigem autorização separada. [Requisitos](docs/specifications/gameplay-requirements.md). O ROADMAP não substitui fila canônica de issues.

## Referência única aprovada
A referência lógica e visual única aprovada para M1 é 1920 × 1080 (16:9), com painel de jogo 1440 × 1080 (4:3), direcional 288 × 1080 e disparo/auxiliares 192 × 1080. O escalonamento para dispositivos não altera a referência de projeto. A resolução interna de renderização e a adaptação a outros aspectos não estão definidas por esta decisão.

## M1 — critérios obrigatórios de aprovação

1. **Copilot — aprovação visual:** comparar a imagem de referência aprovada `docs/specifications/visual/P02.png` (e `P02-dimensions.png` para medidas) com uma captura real do jogo em execução, identificada pelo commit e pela resolução de 1920 × 1080. Conferir geometria 4:3 e distribuição P02 (288 + 1440 + 192), aparência dos controles 06 e B09, comandos auxiliares e ausência de molduras/margens na área do jogo. O cenário e o HUD existentes são preservados: não exigir que a arte provisória de gameplay reproduza a ilustração conceitual. Registrar a avaliação efetivamente emitida pelo Copilot, com referência, captura, divergências e veredito explícito. Corrigir divergências impeditivas e repetir a revisão. Não substituir por revisão de outra IA ou CI verde.
2. **Desenvolvedor — aprovação final:** após aprovação do Copilot, disponibilizar APK Android privada da versão avaliada, a captura real e a avaliação visual ao desenvolvedor (proprietário) para homologação dos controles e aprovação explícita. Não presumir aceite.

Os dois gates são cumulativos e sequenciais. Testes automatizados e preservação do gameplay continuam pré-requisitos técnicos, não substitutos das aprovações. Não concluir M1 nem iniciar M2 antes das duas aprovações. Não alterar gameplay nesta etapa.
