# M2-02 / M2-03 — Curadoria e matriz de fidelidade

Data: 2026-12-12. A busca por novas trajetórias está encerrada na V6.0.5 por decisão do proprietário. Não iniciar V6.0.6, novo treinamento ou otimização do piloto. A coleta e a curadoria M2-02 estão consolidadas no escopo aprovado. A homologação audiovisual do produto permanece nas etapas M2-04/05/07.

## Fontes e precedência

1. [Manual original de 1982](https://atariage.com/manual_html_page.php?SoftwareLabelID=409): regras e comportamento percebido.
2. [Desassemblagem anotada, revisão imutável](https://github.com/johnidm/asm-atari-2600/blob/6ac91715a4a837987f545c6172489dd6a96849a3/riverraid.asm): implementação do binário, estados e transições, parâmetros e som TIA. Trata-se de engenharia reversa anotada, não do código-fonte autoral de Carol Shaw. Comentários podem conter erros; analisar instruções e validar por execução.
3. Capturas originais NTSC verificadas: evidência visual, sonora e temporal. Não substituir com assets de clones ou renderizações fictícias.

## Matriz inicial de estados

| Grupo | Estados/variações a verificar | Fonte técnica |
|---|---|---|
| Avião jogador | Reto, esquerda, direita, explosão, ausência/reaparecimento | JetStraight, JetMove, JetExplode, gameMode |
| Disparo | Ausência, lançamento, voo, guiado/reto, impacto e saída | Rotina de míssil; seletor A/B |
| Navio | Aparência, orientação, patrulha, explosão | ID_SHIP |
| Helicóptero | Orientação, duas fases, patrulha, explosão | ID_HELI0, ID_HELI1 |
| Jato inimigo | Orientação, movimento, explosão | ID_PLANE |
| Casa | Aparência e passagem pela tela | ID_HOUSE |
| Combustível | Normal, sobreposição, tanque cheio, destruição, recorte na borda | ID_FUEL, rotina de abastecimento |
| Ponte | Intacta, fases de explosão, passagem aberta, flash | ID_BRIDGE, bridgeExplode |
| Efeitos compartilhados | Fases visíveis de explosão, desaparecimento | ID_EXPLOSION0..3 |
| Terreno | Reto, curvas, ilhas, canais, baías, larguras, transições de cor | Geração de blocos/seções |
| HUD | Dígitos, reservas, medidor, limites e estado máximo | Rotinas de score e fuel |
| Jogo | Preparação, ativo, perda de vida, retomada, fim, alternância de jogador | gameMode e manual |

Variações lógicas não implicam imagens distintas. Os rótulos A/B em gráficos do objeto não provam fases de animação. Uma imagem por aparência efetivamente distinta e uma sequência curta por transição temporal; reutilizar IDs de evidência quando o mesmo efeito é compartilhado. Não forçar produto cartesiano de estados. Estados raros documentados sem captura recebem static-only/missing, nunca evidência inventada.

## Geração de som: síntese, não apenas biblioteca de WAV

A rotina DoSound usa dois canais TIA com controle de forma/timbre, frequência e volume (AUDC, AUDF, AUDV). O canal 0 implementa ruído do motor variável com velocidade/comando, alerta de combustível e eventos de colisão/abastecimento. O canal 1 gera disparo e explosão; a explosão tem prioridade sobre disparo. O contador de explosão é acionado também por objetos que não são pontes: não presumir um som diferente para cada inimigo. Os registradores de estado sound0Id/sound0Cnt, bridgeSound e missileSound permitem marcar janelas de captura sem alterar RAM. O manual confirma alerta abaixo de um quarto, som de abastecimento e mudança de tom com tanque cheio. Identificar a emissão real e a mistura antes de classificar o recorte.

| Família | Amostras e medições |
|---|---|
| Motor | Lento, cruzeiro, rápido, aceleração e desaceleração; frequência, volume, envelope, transição |
| Disparo | Janela de disparo, duração, frequência e sobreposição |
| Explosões | Jogador, objeto, ponte; identificar gerador compartilhado, ruído, envelope e prioridade |
| Combustível | Abastecendo, cheio, alerta baixo, alerta crítico, esgotamento se distinto |
| Silêncio/mistura | Estado sem som, sobreposição de canais, prioridade; não inventar música ou efeito de game over |

Capturar PCM/WAV sem normalização, preservando master lossless. O replay V5.4 produziu 512 amostras por frame nominal a 60Hz (30720 Hz, mono unsigned 8-bit); confirmar no replay final. Recortes por índice de frame e amostra, duração efetiva e contexto; medir frequência dominante quando tonal, espectro de ruído, RMS/pico, envelope, cadência e latência de gatilho. Não usar áudio AAC como fonte quantitativa quando o PCM/FLAC estiver disponível. Se não houver acesso separado aos canais na API, registrar a mistura original, não prometer separação perfeita. A síntese em Godot será própria, inspirada nas características medidas, não reprodução literal do código ou gravações originais.

## Regras verificadas no manual/código a levar à matriz

- Pontuação original: navio 30, helicóptero 60, combustível 80, jato 100, ponte 500; bônus de reserva a cada 10 mil, limite de nove reservas. O máximo de um milhão tem representação especial e término no código; não tratar como fase final geográfica.
- Consumo independente da velocidade; menor velocidade sobre o depósito prolonga abastecimento. A rotina e os dados já medidos refinam as taxas.
- Colisão e esgotamento causam perda de avião; posição de retomada depende da destruição da ponte.
- A dificuldade física da rota não é requisito de piloto automático do produto. Usar medições de movimento, geração de terreno, objetos, densidade e combustível para testes determinísticos de jogabilidade.
- Preservar HUD modificado, P02 e controles M1. A exceção histórica de FUEL indestrutível foi revogada pelo proprietário em 2026-12-13; usar a lógica original. Modos de dificuldade de míssil e dois jogadores são referências, não ampliação automática de escopo.

## Acervo e aceite

Inventário privado inicial: 7.649 PNG, 1.937 blobs distintos e 5.712 ocorrências redundantes. Identidade binária não é similaridade visual. Cinco contextos revisados e matriz inicial armazenados em acervo restrito, sem mídia original no Git público. Cada amostra deve ter ID, origem imutável, SHA-256, região, configuração, frame/intervalo, estado e justificativa; conservar PNG nativo e recorte sem perdas, representação corrigida de aspecto separada. Deduplicar por hash e por estado/formato visual após análise, sem apagar originais. Evidência overlay não é referência primária de sprite.

Replay final N+1: priorizar maior distância validada (V6.0.2, posição39252,34733 frames,35400 pontos), sem novos comandos de busca; vídeo integral original sincronizado, trace e hashes privados. Não é alegação de ótimo global. V6.0.5 teve pontuação observada35410 mas não nova solução homologada. Replay integral, extração e validação técnica concluídos na execução 49039460783; complementação e revisão consolidadas nas execuções 49055257974 e 49060134911.

M2-03 produzirá especificação independente com regra, estado, fonte, evidência visual/sonora, medida, tolerância aprovada, divergência intencional e teste. Não considerar fidelidade aprovada só por cobertura de código. Não publicar ROM, desassemblagem, mídia original ou branding; licença de distribuição não confirmada. Revogar transporte temporário ao fim das operações privadas.

## Revisão inicial — resultados de 2026-12-12

Replay fixo final verificado (34.733 frames, 60 Hz nominais, 35.400 pontos); três trajetórias reproduzidas, 72.208 frames no total. Acervo restrito: 39 rótulos visuais em 37 PNG distintos e 15 WAV. Todos os PNG foram inspecionados; todas as amostras WAV conferem em formato, quantidade de amostras, RMS e pico com o índice original. Cobertura de 100% refere-se ao pacote de navegação, não a toda a curadoria ou ao jogo.

- Evidência visual: objetos principais, orientações, estados de voo, ponte, abastecimento, preparação/fim, ilha, estreitamento e flash de cor. Ainda incompletos: sequência de explosão do jogador e reaparecimento, disparo/impacto, fases de explosão e abertura da ponte, combustível destruído/recortado, catálogo de terreno e recortes de sprites, HUD nos extremos e reservas 5–9. Estados raros sem prova permanecem static-only/missing.
- Evidência sonora: análise dos intervalos centrais dos WAV, PCM mono unsigned 8-bit a 30720 Hz, 512 amostras/frame. FFT de 2048 amostras com Hann e salto de 1024 (resolução 15 Hz). Picos tonais de abastecimento e tanque cheio em aproximadamente 480 e 960 Hz; trecho silencioso de 142 frames com todas as amostras no centro PCM. Motor lento/cruzeiro/aceleração/frenagem e alerta têm mistura de eventos; não confundir com canais isolados. Revisão auditiva ainda pendente.
- Próximo ciclo: selecionar evidências complementares do acervo já existente; replay fixo apenas se necessário para recuperar imagens nativas sem perdas. Nenhuma nova busca, treinamento, alteração de RAM ou trajetória. Não ampliar escopo para multiplayer ou modo A/B sem autorização. As exceções FUEL/HUD/P02 continuam vigentes.

A matriz de revisão individual e as medições detalhadas foram arquivadas em ambiente privado. O registro acima descreve o estado da primeira revisão e foi sucedido pelo fechamento abaixo.


## Consolidação M2-02 — 2026-12-13

**Status: coleta e curadoria concluídas; M2-03 liberada.** O proprietário solicitou consolidar o acervo sem exigir escuta humana nesta fase. A comparação auditiva com a implementação própria fica na M2-05, sem dispensar a aprovação sonora final.

- Evidência: 72.208 frames verificados nas três trajetórias fixas; 37 PNG iniciais (39 rótulos), 519 PNG únicos dentro do lote complementar (66 sequências), 15 WAV iniciais e 14 suplementares, três mestres FLAC, vídeo integral e 29 recortes PNG sem perdas. Contagens por lote, não total de mídias únicas globais.
- Todos os 29 recortes foram inspecionados. São referências com contexto, não sprites transparentes de produção; recortes com partículas adjacentes ou fases de helicóptero não isoladas foram marcados como parciais.
- Nove perfis de terreno, 1.449 linhas, consistência de intervalos, contagens, larguras externas e estatísticas verificada sem divergências. Largura de água visível não equivale à largura navegável ou de colisão.
- Som: priorizar os 14 intervalos sem eventos concorrentes registrados; conservar amostras iniciais e sobreposição. Disparo sonoro 14 frames; explosões de objeto e ponte 22 frames cada; silêncio de 240 frames; picos tonais de abastecimento/cheio aproximadamente 480/960 Hz. Não declarar canais isolados. O projétil permanece visível após o fim de seu contador sonoro.
- Limites: reservas 0–4 e combustível lógico 31–65535 observados. Reservas 5–9, pontuação máxima especial e modos alternativos são referências estáticas; atlas completo de dígitos/fases, expiração exata do projétil e geometria navegável não estão homologados. Não fabricar evidência nem iniciar novas buscas para preencher lacunas.
- Catálogo detalhado, índices e hashes preservados no acervo restrito; nenhum asset original no produto. Licença de distribuição não verificada. Desativação do transporte temporário e reparo histórico do acervo permanecem pendências administrativas, sem alteração de credenciais nesta iteração.

M2-03 deve confrontar o protótipo com essas referências, registrar medidas, critérios/tolerâncias, divergências e testes por dimensão, distinguindo observação, análise estática e hipótese. HUD modificado e controles P02/M1 permanecem decisões vigentes; FUEL indestrutível era decisão histórica, revogada em 2026-12-13. Nenhuma implementação M2-04/05/06 foi iniciada por esta consolidação.
