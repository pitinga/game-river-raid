---
goal: "Reconstruir com fidelidade visual, sonora e dinâmica a experiência original do River Raid para Atari 2600"
version: "1.0"
date_created: "2026-12-11"
last_updated: "2026-12-13"
owner: "Desenvolvedor do projeto"
status: In progress
tags: [M2, fidelity, Atari2600, reference, audio, gameplay]
---

# M2 — Fidelidade integral ao River Raid original

## Introduction

M1 aprovada com ressalvas. M2 estabelece a versão clássica fiel ao River Raid de 1982 para Atari 2600, publicado pela Activision. Não usar River Raid II, ports para outras plataformas, remakes, clones, fan games, versões modernizadas ou imagens geradas por IA como evidência do original. M3 continua destinada aos controles; M4 à apresentação audiovisual moderna. A fidelidade visual e sonora clássica agora é requisito da M2, não apenas arte provisória.

Baseline de planejamento: 6c254b3eacf66002697f086c9f94f53ffb355350. Fontes históricas e estimativas já existem; ainda não há telemetria coletada em emulador. A decisão histórica FUEL indestrutível foi explicitamente revogada em 2026-12-13. Restaurar a lógica original; documentar outras divergências intencionais vigentes.

## 1. Requirements & Constraints

- REQ-001: estabelecer fonte primária única: edição original Atari 2600, preferencialmente NTSC, sem hacks. Registrar região, edição, identificação do cartucho, tamanho e hashes da ROM obtida licitamente, origem, versão do emulador e configuração. Nome do arquivo sozinho não prova autenticidade. Conferir identidade contra base de ROMs do emulador e referências históricas, registrar eventual ambiguidade. NTSC é baseline proposto, não escolha irreversível.
- REQ-002: capturar imagens PNG sem filtros/zoom para medição e capturas em proporção de exibição correta para comparação visual; capturar sequências temporais e estados, vídeo quando útil, áudio PCM sem perdas (captura WAV, arquivo FLAC com validação bit a bit do PCM decodificado). Preservar configuração original e tempo normal, sem cheats/turbo na amostra de referência. Repetir cenários mediante estados/entradas registrados.
- REQ-003: catálogo de evidências com IDs, origem, versão, hash, data, configuração, quadro/tempo, entradas, evento e observações. Identificar cada item como original verificado, original não verificado, referência secundária ou implementação própria. Somente original verificado alimenta critérios quantitativos; não misturar plataformas/regiões.
- REQ-004: fidelidade visual clássica — proporções, cores, escala, sprites/silhuetas, terreno, rio, ilhas, margens, pontes, obstáculos, objetos, HUD, animações, estados e transições. Produzir recursos próprios a partir de especificações/medições; preservar layout de controles M1. Tratar pixel aspect ratio do TIA corretamente, sem distorcer conteúdo para encaixar no 4:3 aprovado.
- REQ-005: fidelidade sonora clássica — estudar e registrar efeitos realmente presentes (voo/motor, variação de velocidade, disparo, destruição, colisão, reabastecimento, alerta de combustível, ponte/vida/fim de jogo, conforme observado). Não assumir que todo evento possui som distinto. Medir duração, espectro/frequência, envelope, ritmo, repetição, sobreposição, gatilho e sincronização. Recriar áudio próprio, preferencialmente síntese inspirada nas características do TIA, não importar gravações como assets de produção.
- REQ-006: fidelidade dinâmica e jogabilidade — velocidades e aceleração, resposta lateral, scroll, escala, ritmo e continuidade, largura do canal, ilhas/curvas/pontes, comportamento e densidade de inimigos, disparo, colisões, combustível, pontuação, vidas, checkpoints, dificuldade/progressão. Confrontar estimativas existentes com medições de jogo real; registrar tolerâncias acordadas e divergências intencionais.
- REQ-007: medir jogo original e implementação com condições equivalentes, preservar reprodutibilidade; testes determinísticos e regressões de entrada, desempenho e Android. Revisão visual independente e avaliação sonora/dinâmica com evidência adequada; Copilot não substitui escuta ou playtest físico.
- SEC-001: ROM, dumps, código, capturas e áudio originais não devem ser publicados no repositório público nem incorporados ao APK. Arquivo de estudo separado, local/restrito conforme direitos aplicáveis e autorização do proprietário. No repositório público, apenas manifesto de proveniência permitido, referências, medidas próprias e recursos originais. Não pressupor licença de redistribuição por acesso a emulador ou ROM. Não buscar ROM em fontes não autorizadas. Sem pagamentos, novas credenciais ou exposição pública.
- CON-001: não copiar código Assembly nem assets originais; estudar comportamento documentado e implementar independentemente. Não alterar controles na M2 salvo correção indispensável autorizada; M3 trata ergonomia.
- CON-002: não iniciar M3/M4 antes de aprovação M2. M4 moderniza a apresentação mantendo comportamento aprovado.

## 2. Implementation Steps

| Task | Description | Completed | Date |
|---|---|---|---|
| M2-01 | Validar fonte e ambiente de emulação original. Conferir identidade da edição, origem autorizada, região e hashes; registrar versão/configuração. Sem ROM validada, captura própria fica NOT VERIFIED. | No | |
| M2-02 | Construir acervo audiovisual de referência. Capturar PNGs, quadros consecutivos, vídeo e áudio por evento e cenários de jogo. Gerar manifesto, índices e hashes; separar evidência restrita de documentação pública. | Yes | 2026-12-13 |
| M2-03 | Benchmark e matriz de diferenças. Confrontar manual, análise estática prévia, captura real e protótipo. Medir visual, som e dinâmica; definir tolerâncias e exceções aprovadas. | No | |
| M2-04 | Fidelidade visual clássica. Produzir sprites, cores, geometria, HUD, estados e animações próprios compatíveis com o original; comparar captura real com original em estados equivalentes. | No | |
| M2-05 | Fidelidade sonora clássica. Recriar efeitos e gatilhos, comparar forma de onda/espectro e duração/envelope, ouvir no dispositivo; testar mistura e sincronização. | No | |
| M2-06 | Fidelidade dinâmica e jogabilidade. Implementar ajustes baseados em medições; testar progressão, comportamento, colisões, combustível, pontuação, vidas, checkpoints, continuidade e estabilidade. | No | |
| M2-07 | Homologação integrada: CI, capturas, áudio, replay comparável, análise de divergências, revisão visual Copilot e APK privada do mesmo commit. Aprovação explícita do proprietário visual/sonora/dinâmica antes de M3. | No | |

### Encerramento da busca e curadoria — 2026-12-12

A busca por trajetórias encerrou na V6.0.5. Coleta suficiente segundo o proprietário; completar curadoria e replay final sem busca adicional. Usar manual e desassemblagem para mapear estados, fases e geração sonora, com capturas reais como comprovação. Ver [matriz de curadoria](../specifications/reference-curation.md). Não confundir a conclusão da coleta M2-02 com aprovação M2. Preservar requisitos e exceções existentes.

### Protocolo de coleta

Ferramenta preferencial: Stella (https://stella-emu.github.io/), versão estável suportada a verificar no momento da execução e fixar. Guia oficial https://stella-emu.github.io/docs/ confirma snapshots PNG, captura de quadros consecutivos, estados, Time Machine, identificação ROM e emulação TIA de áudio. Para vídeo/áudio usar captura externa sem perdas quando necessário; não presumir export WAV nativo. Ex.: captura de janela e saída de áudio isolada; ferramenta e ambiente a validar, sem instalar sem autorização. Windows ou Linux conforme ambiente disponível.

Capturas planejadas:
- Início, HUD, primeira área, voo reto, curva, ilhas, pontes e transições.
- Cada tipo de objeto realmente observado, diferentes orientações, animação e eventos de destruição/refuel.
- Sequências de movimento lateral, aceleração/cruzeiro/frenagem, disparo e colisão, morte, reinício/checkpoint, dificuldade inicial/intermediária/avançada.
- Sons isolados quando possível e trechos completos sincronizados; confirmar cada som presente antes de catalogar.
- Amostra repetível com tempo/quadros, estado inicial, entrada e eventos; ampliar cobertura conforme progressão e evidência.

Formato de acervo proposto: sessão identificada com manifest.json, checksums SHA-256, imagens PNG, sequências/video, audio WAV, input traces e medidas. Armazenamento restrito aprovado pelo proprietário; nunca colocar ROM ou mídia protegida no repo público. Preservar arquivos brutos; recortes analíticos separados. Captura secundária de hardware original ou gameplay identificado só como complemento, com proveniência; nada de clones ou screenshots aleatórios.

## 3. Alternatives

- ALT-001: emulação própria com ROM licitamente obtida — preferida pela reprodutibilidade.
- ALT-002: captura própria de cartucho e console originais — válida, documentar hardware e diferenças de saída analógica.
- ALT-003: material histórico de terceiros cuja edição esteja verificada — complemento quando captura própria não disponível; não considerar equivalente a telemetria controlada.
- ALT-004: clones, ports, remakes e versões recentes — excluídos como fonte de verdade.

## 4. Dependencies

- DEP-001: M1 aprovada com ressalvas; congelar referência de controles.
- DEP-002: ROM USA/NTSC adquirida e identidade binária validada; arquivo arquivado em acervo restrito por solicitação do proprietário. Licença de distribuição não verificada. Ambiente de execução ainda pendente.
- DEP-003: direitos e local de armazenamento das evidências definidos antes de transferir mídia.
- DEP-004: manual e benchmark histórico disponíveis; pipeline privado e aprovação do desenvolvedor para homologação.

## 5. Files

- FILE-001: docs/specifications/historical-references.md e original-gameplay-benchmark.md: evidência, revisões e medidas independentes.
- FILE-002: docs/specifications/gameplay-requirements.md: requisitos e divergências aprovadas.
- FILE-003: src, assets, tests: mudanças próprias conforme matriz de diferenças aprovada; sem mídia original.
- FILE-004: ROADMAP.md, HANDOFF.md e este plano: estado, decisões, resultados.
- FILE-005: acervo restrito fora do Git público; localização registrada no planejamento privado.

## 6. Testing

- TEST-001: identidade e origem da edição verificadas; hashes, região e versão do emulador registrados; excluir material não identificado.
- TEST-002: cobertura de catálogo por cenário; imagens/audio/inputs sincronizados e reproduzíveis; checksum verificável.
- TEST-003: geometria e silhuetas, cores, HUD, estados, animações comparados com captura original e tolerâncias aprovadas.
- TEST-004: efeitos, duração, espectro, variação, mistura, gatilhos e sincronização; comparação auditiva pelo desenvolvedor.
- TEST-005: replay equivalente de velocidades, resposta, encontros, tiros, colisão, combustível, pontuação, vidas e progressão; diferenças medidas, nenhuma regressão nas decisões aprovadas.
- TEST-006: determinismo/continuidade de streaming, estabilidade e regressão do modelo a diferentes FPS, entrada e CI.
- TEST-007: revisão independente de capturas reais, APK privada da versão avaliada, playtest físico e aprovação explícita do proprietário nos três eixos.

## 7. Risks & Assumptions

- RISK-001: ROM errada/hack/PAL confunde medições; autenticar e não misturar regiões.
- RISK-002: pixel aspect, filtros CRT e latência distorcem comparações; conservar capture nativa e representação corrigida separadas.
- RISK-003: captura sonora externa mistura ou altera nível/tempo; isolar áudio e manter PCM, documentar configuração.
- RISK-004: reprodução literal de conteúdo protegido; reimplementação independente e validação de direitos antes de distribuição.
- RISK-005: diferenças por decisões do proprietário (a exceção histórica FUEL indestrutível foi revogada em 2026-12-13); registrar e preservar até decisão explícita.
- ASSUMPTION-001: baseline NTSC proposto por benchmark prévio, confirmação na coleta.
- Rollback: commits atômicos após baseline M1, preservar testes e evidências de comparação, reverter componente regressivo.

## 8. Related Specifications / Further Reading

- docs/specifications/historical-references.md
- docs/specifications/original-gameplay-benchmark.md (estimativas estáticas, não resultados de emulação)
- docs/specifications/gameplay-requirements.md
- https://stella-emu.github.io/docs/ (guia de emulação e captura)
- https://stella-emu.github.io/docs/debugger.html (depuração, avanço e estados)
- ROADMAP.md; M3/M4 preservadas.

Estado: M2-01 execução real Stella 7.0 NTSC e captura inicial aprovadas tecnicamente (5 PNGs 320x228 e PCM 8,992125 s), acervo inicial permanentemente arquivado. M2-02 coleta ampliada iniciada; revisão de progressão, travessias e sincronização audiovisual ainda pendentes. Licença de distribuição NOT VERIFIED. Nenhum código do jogo alterado.

## Decisões e coleta ampliada — 2026-12-11
**M2-HUD-01 — exceção visual aprovada:** manter fundo cinza, cores, tipografia e aparência clássica do medidor central de combustível; deslocar contador de vidas/reservas para a esquerda e pontuação para a direita do medidor; omitir a marca Activision; reduzir a altura da faixa inferior apenas o necessário para ampliar a área útil do cenário. Preservar legibilidade e proporção 4:3 do painel completo, sem distorcer sprites ou alterar mecânicas. Altura exata e espaçamentos a homologar. Tratar como divergência intencional, não falha de fidelidade; 99% é objetivo qualitativo, não medição comprovada.

Captura a 1x com disparo mantido desde antes do reset para superar o navio inicial; 60 segundos como meta de coleta, não garantia de sobrevivência. Armazenar novos áudios em FLAC após comprovar igualdade PCM com WAV; manter canais até medir igualdade. Preservar WAV e ZIP históricos. Exploração acelerada por ALE 0.12.1 com ROM autenticada, entradas legais, seed e frame skip 1, sem cheats ou alterações de RAM/ROM; eventos de 500 pontos são candidatos a destruição de ponte, validar travessia por sequência visual e vida preservada. Limites iniciais 18.000 quadros/360 s de relógio; estado e replay, quando tecnicamente suportados. Captura 1x separada para áudio/tempo; não misturar cores/geometria de emuladores. Armazenamento restrito com manifesto e checksums. Execução ampliada acionada, resultado pendente.

## Fechamento da coleta M2-02 — 2026-12-13

Acervo consolidado por solicitação do proprietário. Todas as 29 regiões de referência revisadas; nove perfis de terreno e 1.449 linhas conferidos; 72.208 frames em três replays fixos verificados. Estados não observados e referências parciais registrados no catálogo restrito. Escuta comparativa transferida para M2-05, preservando TEST-004 e aprovação sonora final. M2-03 liberada, sem início automático de implementação visual/sonora/dinâmica. Licença de distribuição não verificada; desativação do transporte temporário permanece pendência administrativa. Ver [especificação consolidada](../specifications/reference-curation.md).

## Decisão posterior — equivalência integral por replay
O [contrato de replay clássico](../specifications/classic-replay-parity.md) é obrigatório e prevalece sobre tolerâncias de aproximação. Mesmas entradas e estado inicial, comparação por quadro e zero diferenças nos estados canônicos e pixels comparáveis. REQ-006/TEST-005 abrangem toda a lógica original, inclusive inimigos e sua movimentação. A exceção dinâmica antiga de FUEL foi revogada: restaurar o comportamento original no motor clássico, sem modo alternativo. M2-04 e M2-06 devem ser integradas quanto às dependências de dinâmica. Não iniciar M3/M4 sem homologação completa.

Decisão do proprietário em 2026-12-13: revogada a exceção de FUEL indestrutível. Ela existia porque o disparo era contínuo; com botão de disparo independente, o combustível deve seguir integralmente a lógica original, inclusive destruição por tiro, +80 pontos, efeitos e temporização, e impossibilidade de abastecer em depósito destruído. Não criar modo alternativo. A implementação será incorporada à migração do motor clássico e validada por replay; o protótipo histórico ainda não foi alterado nesta revisão.
