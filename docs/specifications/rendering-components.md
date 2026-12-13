# M2 — arquitetura de renderização e calibração dimensional

Data: 2026-12-13. Diretriz do proprietário: componentes visuais independentes, testáveis isoladamente, com possibilidade futura de modos Retrô e Melhorado; calibrar a relação de pixels do original e da apresentação moderna antes de alterar qualquer arte. A arquitetura abaixo é proposta de implementação; nenhuma mudança de código ou tamanho final homologado nesta decisão.

## Auditoria da base

Branch feature/ci-public-first, baseline 5b82e3612de982edd2b075e8d35fdba0b09f345c (M2-02 consolidada). src/model.gd contém simulação RefCounted em unidades lógicas (W=160, VIEW_H=160, PLAYER_Y=141, PLAYER_HALF=(3.5,6.5)); src/screen.gd concentra entrada, layout e composição. draw_game() (linha 173) contém desenho de rio/terreno, ponte, navio, helicóptero, jato inimigo, combustível, casa, avião, míssil, HUD e overlays. match kind separa blocos, não módulos reutilizáveis. A cena screen.tscn tem apenas Node2D principal. tests/test_model.gd testa o modelo, não renderização isolada. Nenhum renderer por elemento hoje. O avião é um único polígono, sem variantes visuais de direção; não há sequência de explosão renderizada. Medidas atuais não são prova de fidelidade. Consultadas skills GodotPrompter component-system e 2d-essentials (composição, CanvasItem, ordem de desenho, transformação e desenho customizado).

## M2-03A — de/para dimensional primeiro

Separar três espaços: (1) captura nativa NTSC ALE RGB 160×210, incluindo HUD e margens; clocks horizontais e scanlines verticais não são pixels quadrados; (2) espaço lógico do campo (baseline atual 160×160, a calibrar contra região ativa original); (3) painel P02 de 1440×1080 em tela 1920×1080, com controles 288/192. A referência original 4:3 não é razão 160/210. Identificar área útil, HUD e bordas reais, pixel aspect ratio e âncora de cada elemento; documentar transformação única por região e regras de arredondamento. Não assumir que o recorte usado para análise de cor (x8..151, y2..162) é a abertura exata.

Exemplo matemático, não aprovação dimensional: transformação da captura inteira 160×210 para 1440×1080 tem fatores 9 e 1080/210 ≈ 5,142857. A implementação atual usa FIELD 720×480, HUD 720×60, transformados a 2×; campo 1440×960, HUD 120, escala lógica 9×6. Caso se preserve a área de campo atual, 7×13 unidades viram 63×78 pixels; no enquadramento integral bruto, virariam 63×66,86. Não aplicar simultaneamente os dois mapeamentos. A exceção M2-HUD-01 reduz altura do HUD e altera proporcionalidade vertical global; fidelidade ao campo e fidelidade ao painel inteiro precisam ser distinguidas. O de/para definitivo depende da medição da abertura original e da decisão sobre a altura do HUD, não de escala escolhida por sprite. Não mudar hitbox, velocidade, posição ou tamanho lógico ao trocar estilo.

Para cada componente, registrar ID de evidência, bounding box visível (não tamanho do recorte), dimensão em clocks/linhas, posição/âncora, proporção do campo, escala de apresentação, dimensão em P02, dimensão em outros tamanhos de tela, hitbox separada, estado/direção e tolerância a aprovar. Exemplos provisórios no campo 1440×960: avião reto 7×13 → 63×78 (4,375% da largura e 8,125% da altura do campo); míssil observado 1×8 → 9×48; navio observado 16×8 → 144×48; canal de ponte 32 clocks → 288 px; rio reto 72 clocks → 648 px. Não confundir caixa de recorte de contexto com silhueta real; confirmar estados e unidades antes de fechar tabela. Comparar em 160×210 nativo corrigido e painel final equivalente, não comparar diretamente um pixel nativo a um pixel moderno.

## M2-03B — composição visual

Proposta simples: manter model.gd como fonte única de estado; extrair renderizadores pequenos por família em src/rendering/ (player, boat, helicopter, enemy_jet, fuel, house, bridge, projectile, terrain, explosion/effects, hud, overlay), uma transformação compartilhada e um compositor de camadas. Evitar criar hierarquia de entidades ou duplicar simulação; implementação por scripts pequenos/CanvasItem ou funções puras que desenham no canvas, escolhida após validar no Godot. screen.gd retém entrada/layout e chama o compositor. Interfaces recebem estado visual explícito (posição lógica, orientação, fase/tick, visibilidade, estado de evento, estilo), sem mutar modelo. Renderização e estado de colisão independentes; eventos/transições ausentes no modelo viram gaps da matriz, não inventar física dentro do renderer. Draw order explícita, clipping, sem coordenadas absolutas de tela espalhadas. Refatoração inicial sem mudança visual intencional; baseline comparativo e testes existentes preservados.

Estilo Retrô: recursos próprios de baixa resolução/arestas nítidas e transformação calibrada; Melhorado: recursos próprios de maior detalhe na mesma caixa lógica, âncora e contrato de estado. Ambos usam modelo, escala, hitboxes, temporização, pontuação e entradas compartilhados. Não duplicar jogo; arquitetura preparada agora, arte moderna só na M4. Não importar PNG original ou código Assembly no produto, usar manual, desassemblagem anotada e medidas/capturas privadas como referências.

## M2-03C — bancada de renderização

Criar cena de teste independente do jogo, com fixtures determinísticas por elemento, orientação e fase; reutilizar exatamente os renderizadores de produção, não duplicar desenho para teste. Renderizar em tamanho nativo de referência e em painel P02 (e dimensões de tela alternativas), capturar PNG e métricas JSON/relatório: dimensões, âncora, cor, contorno/máscara, pixels divergentes, clipping, proporção, fase e timing. Comparar imagens após alinhamento, correção de aspecto e exclusão de contexto não correspondente; cores/silhueta por estado, diferença pixel a pixel somente em grade equivalente e nos limites permitidos. Nenhum material original em Git público, artifacts/logs públicos; comparação restrita com catálogo M2-02. Teste de invariância: replay idêntico nos dois estilos e no renderer desligado produz mesmo estado lógico; trocar resolução não muda gameplay. Testes de imagem executados com ambiente gráfico/offscreen comprovado; headless dummy renderer não presumido capaz de gerar pixels. Cada componente tem contrato e aceite isolado antes da integração.

Sequência: medir/calibrar de/para e inventariar medidas → extrair módulos sem alteração de mecânicas → criar bancada/fixtures → fechar matriz de diferenças por componente → M2-04 fidelidade retrô (avião primeiro, depois demais elementos) → M2-05 som e M2-06 dinâmica → M2-07 homologação. M4 implementa o estilo Melhorado, mantendo Retrô. FUEL indestrutível, HUD modificado, P02/M1 preservados. Nenhum novo replay de busca/treinamento. Tolerâncias e geometria definitiva pendentes de validação, nenhuma implementação iniciada.


## M2-03A — primeira tabela dimensional medida (2026-12-13)

Decodificação direta dos PNGs RGB8 do acervo consolidado, revisão privada 5d98664045195ff0d3cad849664398b882265a66. A caixa visível exclui as três cores de fundo de água/terra; para avião e partículas do jogador, máscara amarela RGB 232,232,74. Caixas half-open nos recortes. A transformação operacional P02 mantém campo lógico 160×160, campo apresentado 1440×960 e HUD 120: X=9, Y=6. Coordenadas lógicas e hitboxes permanecem invariáveis na refatoração. Dimensões calculadas são metas de referência sob essa geometria, não aceite final do aspecto original. A captura inteira 160×210 inclui margens; não assumir que o HUD original ocupa exatamente 50 linhas nem que os 144 pixels coloridos representam a totalidade dos clocks horizontais. Abertura e aspecto exatos ainda devem ser confrontados com a implementação original.

| Referência (ID de recorte) | Caixa visível nativa | Pixels de primeiro plano | P02 campo 1440×960 (X9/Y6) | Observação |
|---|---:|---:|---:|---|
| player-respawn | 7×13 | 45 | 63×78 | reto, referência limpa |
| player-left | 5×14 | 37 | 45×84 | máscara amarela contextual; confirmar fase |
| player-right | 7×13 | 45 | 63×78 | máscara amarela contextual; confirmar orientação |
| ship-reflected / ship-unreflected | 16×8 | 68 | 144×48 | ambas |
| helicopter-0/1, reflected/unreflected | 8×10 | 40 | 72×60 | quatro amostras; fase não provada pela caixa |
| enemy-jet-reflected/unreflected | 8×6 | 23 | 72×36 | ambas |
| fuel | 7×24 | 132 | 63×144 | divergência do protótipo (7×18 visual/lógico); tratar na matriz, sem mudar colisão agora |
| house-and-tree | 16×19 | 122 | 144×114 | conjunto, não casa isolada |
| projectile-flight / projectile-later | 1×8 | 8 | 9×48 | ambos |
| player-explosion / fuel-exhaustion-effect | 7×11 | 12 | 63×66 | fase observada, não atlas completo |
| object-blast-stage | 16×12 | 28 | 144×72 | fase observada |
| object-blast-late | 12×8 | 16 | 108×48 | fase observada |

Referências estáticas: rio reto 72 clocks → 648 px; passagem de ponte 32 clocks → 288 px. Largura visual de água nos perfis não é automaticamente largura de colisão. Medidas de HUD, bordas, fases restantes e geometria absoluta do terreno ainda abertas. O protótipo já usa escalas 9×6; isso não implica que os desenhos provisórios correspondam às dimensões acima.

## M2-03B — primeira implementação

Checkpoint: `checkpoint/m2-02-before-rendering-20261213` em c67474e07a091770a92158a8c8b64d0b1caa28e0. RenderScale centraliza a transformação existente. Renderizadores por elemento e compositor preservam as primitivas, ordem e dimensões provisórias; model.gd não alterado. A bancada renderiza os mesmos módulos de produção em painel isolado, com fixtures determinísticas e captura PNG/métricas de produto. Não há renderizador de explosão real nem estilo Melhorado ainda; ambos dependem das etapas posteriores. Testes de escala e bancada são contratos da infraestrutura, não uma homologação de fidelidade. A comparação pixel a pixel com a versão pré-refatoração e referências originais permanece pendente.

## M2-03A — calibração consolidada (2026-12-13)

Ver [contrato dimensional](dimensional-calibration.md). Seis frames completos conferidos, kernel 160 linhas confirmado; abertura colorida x[8,160), y[2,163), HUD y[164,201). Manter campo lógico 160×160, P02 1440×960 + HUD 120, transformação compartilhada 9×6. Registro y=3 convencional, incerteza de uma linha não altera tamanhos. Proporções de campo, não PAR físico de CRT; altura definitiva do HUD a homologar na M2-04/07. Nenhum tamanho de sprite ou física alterado. CI estrutural 49118396138 passou 2.226 estados, 18 imagens exatas e 14 fixtures. Novo contrato dimensional pendente de CI.

## M2-03C — matriz consolidada

[Matriz de diferenças](fidelity-matrix.md) confronta referência, código atual, lacunas, exceções e critérios de validação visual/sonora/dinâmica. Posição 148,5 autorizada; CI anterior 49122430032 passou. A entrada em M2-04 depende da CI do novo padrão e revisão Copilot (arquitetura/Clean Code).
