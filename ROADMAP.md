# Roadmap — Planejamento macro

Objetivo: reproduzir fielmente a experiência de jogo do River Raid original com apresentação audiovisual moderna e própria. O protótipo clássico migrado é a única base de implementação.

## M1 — Ajustar controles
**Aprovada com ressalvas pelo desenvolvedor em 2026-12-11.** Escopo exclusivo dos controles: não alterar modelo, mecânicas, velocidade, cenários, sprites ou HUD do jogo nesta etapa. Preservar painel 4:3; distribuir a largura excedente 60% para o direcional e 40% para disparo e controles auxiliares (P02 aprovado). Direcional único, com toque no centro e movimento contínuo do dedo, não quatro botões independentes. [Propostas visuais M1](docs/plans/design-controls-m1-v1.md); P02, direcional 06 e disparo B09 selecionados e implementados. Copilot PASS e homologação do desenvolvedor com ressalvas transferidas para M3. Preservar teclado, pausa e inversão.
**Aceite:** aprovação visual explícita do Copilot comparando P02 com captura real da implementação, seguida de aprovação explícita do desenvolvedor em APK Android privada. Testes técnicos obrigatórios; controles previsíveis, precisos e confortáveis. Sem iniciar o aprimoramento gráfico.

## M2 — Fidelidade integral ao jogo original
Somente após M1. Fonte de verdade: River Raid original de 1982 para Atari 2600, publicado pela Activision; excluir clones, remakes, ports e versões modernizadas. Priorizar execução do original em emulador (Stella), com edição/região/origem verificadas. Coletar e catalogar capturas reais, sequências, áudio e medidas, em acervo local/restrito conforme direitos; não publicar ROM/mídia protegida no Git público. Estudar o [manual e a desassemblagem](docs/specifications/historical-references.md) e confirmar o [benchmark original](docs/specifications/original-gameplay-benchmark.md) por observação real.
**Frentes:** M2-01 fonte/ambiente; M2-02 acervo audiovisual; M2-03 benchmark/matriz de diferenças; M2-04 fidelidade visual clássica; M2-05 fidelidade sonora; M2-06 fidelidade dinâmica e jogabilidade; M2-07 homologação. Recriar recursos e código próprios, preservar controles M1 e decisões explícitas do proprietário. A apresentação moderna permanece M4.
**M2-02 — replay intermediário e treinamento V5.5:** vídeo integral da melhor trajetória V5.4 (18.000 frames, 5 min), com áudio e validação, seguido de V5.5 (216.000 frames, 1h de jogo, 6h de busca em dois jobs sequenciais de 3h, quatro workers). Preservar os resultados de cada segmento no acervo privado.
**M2-02 — curadoria (2026-12-12):** busca encerrada na V6.0.5 por decisão do proprietário; nenhum treinamento adicional. Inventário privado, deduplicação, seleção de estados, amostras sonoras e replay fixo final. Manual e desassemblagem como base para catálogo completo; evidências de emulação confirmam estados e medidas. [Matriz de curadoria e fidelidade](docs/specifications/reference-curation.md).
**M2-02 — replay final N+1 (obrigatório):** após concluir a busca, reproduzir integralmente a melhor trajetória validada, capturando vídeo e áudio original sincronizados em velocidade nominal NTSC, sem cortes, preservando trace, timeline e hashes. Validar a reprodução e arquivar somente no acervo restrito, observados os direitos. Não equivale a provar ótimo global.
**M2-06 — determinismo e replay:** simulação em ticks fixos, estado inicial e semente explícitos, geração determinística do cenário e dos objetos, PRNG controlado quando sustentado pela referência original, gravação e reprodução de comandos por tick. Testar equivalência do estado lógico e hashes periódicos em execuções repetidas e diferentes taxas de renderização; não pressupor igualdade binária entre plataformas.
**M2-HUD-01 — exceção visual aprovada:** manter fundo cinza, cores, tipografia e aparência clássica do medidor central de combustível; deslocar contador de vidas/reservas para a esquerda e pontuação para a direita do medidor; omitir a marca Activision; reduzir a altura da faixa inferior apenas o necessário para ampliar a área útil do cenário. Preservar legibilidade e proporção 4:3 do painel completo, sem distorcer sprites ou alterar mecânicas. Altura exata e espaçamentos a homologar. Tratar como divergência intencional, não falha de fidelidade; 99% é objetivo qualitativo, não medição comprovada.
**Aceite:** aprovação explícita do desenvolvedor nos eixos visual, sonoro e jogabilidade; evidências comparáveis do original e implementação, revisão visual Copilot, testes determinísticos, continuidade, rotas viáveis, APK privada e homologação física. [Plano M2](docs/plans/feature-original-fidelity-m2-v1.md).

## M3 — Segunda rodada de aprimoramento dos controles
Somente após M2, preservando as mecânicas aprovadas. Corrigir ressalvas da homologação física da M1: aproveitamento de telas largas (capturas 2400 × 1080, 20:9, com 240 px de sobra de cada lado); eliminar emendas e recortes de textura, fragmento de faixa amarela junto ao disparo e descontinuidade da decoração inferior; separar fundo, marca, faixas e controles em recursos próprios, sem textura de tela completa em runtime; estudar ergonomia, tamanho, distância e área de toque de todos os comandos, feedback e estados pressionado/invertido. Proposta de layout adaptativo: preservar jogo 4:3 de altura integral e distribuir espaço lateral restante 60/40, respeitando área segura, sem esticar controles. Exemplo 2400 × 1080: 576 + 1440 + 384 px. Proposta sujeita à aprovação do proprietário; referência M1 1920 × 1080 permanece inalterada. Não iniciar redesign sem referência aprovada.
**Direcional — prioridade alta:** área de captura ampla, âncora dinâmica no toque inicial, centro apenas visual, arrasto relativo contínuo com prioridade horizontal, zona morta calibrável, reversão sem soltar, multitouch e limpeza segura de estado. Requisitos e testes: [Plano do direcional M3](docs/plans/feature-directional-controls-m3-v1.md). Sensibilidade proporcional somente se compatível com as mecânicas aprovadas na M2.
**Aceite:** referência visual atualizada aprovada, comparação objetiva e revisão Copilot de capturas reais em 16:9 e 20:9 (repouso, acionamento, inversão, pausa), testes de entrada e homologação física pelo desenvolvedor. Validar também áreas seguras, continuidade do fundo e ausência de recortes indevidos. Não alterar gameplay ou HUD nesta etapa.

## M4 — Aprimoramento gráfico
Somente após M3. Produzir alternativas visuais com pequenas variações, aprovar direção artística e criar sprites, rio, terreno, pontes, HUD, efeitos e apresentação originais; manter as mecânicas aprovadas. Áudio próprio quando aplicável à apresentação.
**Aceite:** acabamento visual moderno aprovado, sem regressão de gameplay, desempenho ou controles; revisão independente e APK privada para homologação.

## Estado
| Marco | Situação |
|---|---|
| Preparação — migração do protótipo | CI aprovada; PR #1 aguarda integração |
| M1 — Ajustar controles | Aprovada com ressalvas; CI, Copilot e APK privada concluídos; ressalvas transferidas para M3 |
| M2 — Fidelidade integral ao jogo original | M2-01 execução Stella e captura inicial PASS; M2-02 replay final e extração PASS; revisão inicial de 37 PNG/15 WAV concluída; evidências complementares e revisão auditiva pendentes; licença de distribuição não verificada |
| M3 — Segunda rodada de aprimoramento dos controles | Aguardando M2 |
| M4 — Aprimoramento gráfico | Aguardando M3 |

Testes e APK privada são evidências de cada marco, não marcos adicionais. Publicação e integração no combo exigem autorização separada. [Requisitos](docs/specifications/gameplay-requirements.md). O ROADMAP não substitui fila canônica de issues.

## Referência única aprovada
A referência lógica e visual única aprovada para M1 é 1920 × 1080 (16:9), com painel de jogo 1440 × 1080 (4:3), direcional 288 × 1080 e disparo/auxiliares 192 × 1080. O escalonamento para dispositivos não altera a referência de projeto. A resolução interna de renderização e a adaptação a outros aspectos não estão definidas por esta decisão.

## M1 — critérios obrigatórios de aprovação

1. **Copilot — aprovação visual:** comparar a imagem de referência aprovada `docs/specifications/visual/P02.png` (e `P02-dimensions.png` para medidas) com uma captura real do jogo em execução, identificada pelo commit e pela resolução de 1920 × 1080. Conferir geometria 4:3 e distribuição P02 (288 + 1440 + 192), aparência dos controles 06 e B09, comandos auxiliares e ausência de molduras/margens na área do jogo. O cenário e o HUD existentes são preservados: não exigir que a arte provisória de gameplay reproduza a ilustração conceitual. Registrar a avaliação efetivamente emitida pelo Copilot, com referência, captura, divergências e veredito explícito. Corrigir divergências impeditivas e repetir a revisão. Não substituir por revisão de outra IA ou CI verde.
2. **Desenvolvedor — aprovação final:** após aprovação do Copilot, disponibilizar APK Android privada da versão avaliada, a captura real e a avaliação visual ao desenvolvedor (proprietário) para homologação dos controles e aprovação explícita. Não presumir aceite.

Os dois gates são cumulativos e sequenciais. Testes automatizados e preservação do gameplay continuam pré-requisitos técnicos, não substitutos das aprovações. Não concluir M1 nem iniciar M2 antes das duas aprovações. Não alterar gameplay nesta etapa.
