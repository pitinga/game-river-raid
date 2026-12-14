# M2-03A — contrato dimensional do campo P02 (2026-12-13)

Estado: calibração da escala lógica de produção definida; execução CI pendente. Não é homologação física de CRT, nem aprovação de arte ou altura final do HUD.

## Evidência primária

Seis PNGs completos RGB8, 160×210, decodificados sem redimensionar a partir do acervo restrito no commit 5d98664045195ff0d3cad849664398b882265a66: hud-fuel-2, bridge, player-left, player-right (extração inicial); player-respawn frame5684 e bridge-open frame1041 (lote complementar). Todos apresentam os mesmos intervalos half-open:

| Região | x | y | Dimensão |
|---|---|---|---|
| Captura | [0,160) | [0,210) | 160×210 |
| Margem superior | [0,160) | [0,2) | 160×2 |
| Cenário colorido | [8,160) | [2,163) | 152×161 |
| Separação preta | [0,160) | [163,164) | 160×1 |
| HUD colorido | [8,160) | [164,201) | 152×37 |
| Margem inferior | [0,160) | [201,210) | 160×9 |

Desassemblagem anotada fixada em 6ac91715a4a837987f545c6172489dd6a96849a3, linhas 24–31, 99–112, 507–515, 783–787: kernel 160 linhas, bloco 32 linhas, 16 blocos por seção, âncora vertical JET_Y=19 e altura nominal ROAD_HEIGHT=13. Linhas 2815–2852 corroboram dimensões visíveis de avião reto 7×13 e inclinado 5×14; medidas de objetos derivam dos PNGs e do catálogo, não de cópia do Assembly. A linha colorida extra é separada do espaço lógico; não há trace de ciclos para afirmar com certeza qual é a linha de transição. Convenção de registro y=3 para 160 linhas [3,163); deslocamento sistemático possível de uma linha, que não muda as dimensões das silhuetas. O recorte anterior x[8,152) era apenas região de análise, não a abertura; margem preta esquerda não autoriza redefinir W=152. Nenhum novo replay, ROM ou arquivo original publicado.

## Decisão dimensional operacional

Preservar os 160 clocks horizontais e 160 scanlines lógicas do modelo. P02 em 1920×1080: painel 1440×1080, campo 1440×960, HUD 1440×120. Conversão por eixo X=1440/160=9 e Y=960/160=6. Coordenadas de referência (x,y) → (x,y−3) → (9x,6(y−3)) no campo, antes do offset P02. Dimensão (w,h) → (9w,6h). Conversão sem arredondamento até a rasterização final, caixas half-open. Escalar uniformemente toda a composição pela menor razão viewport/canvas; M3 trata expansão lateral/área segura. Tamanho lógico e colisão independentes de estilo e dispositivo.

Esta é a política de proporção relativa ao CAMPO, com HUD reduzido M2-HUD-01, não um ajuste isotrópico de pixels quadrados: a razão dos fatores é 1,5. Mapear todo o raster 160×210 para 1440×1080 daria X=9, Y=36/7≈5,142857 e razão 1,75, mas não é uma medição do PAR físico do CRT. Não é possível preservar simultaneamente aquela transformação integral, 160 linhas de campo e HUD de 120 px. A política P02 mantém proporções relativas ao cenário e a exceção aprovada, evitando fatores individuais por objeto. Não declarar proporção física original validada; a aparência no dispositivo e a altura final do HUD permanecem sujeitas à homologação M2-04/07. Se a altura do HUD for alterada, recalcular o contrato global, nunca ajustar sprites isoladamente.

## De/para de referência

| Elemento | Clocks × linhas | P02 1080p | 720p | 1440p | Evidência |
|---|---:|---:|---:|---:|---|
| Avião reto | 7×13 | 63×78 | 42×52 | 84×104 | captura limpa + estática |
| Avião inclinado | 5×14 | 45×84 | 30×56 | 60×112 | máscara amarela e estática; orientação/fase a confirmar |
| Navio | 16×8 | 144×48 | 96×32 | 192×64 | 2 orientações |
| Helicóptero | 8×10 | 72×60 | 48×40 | 96×80 | 4 amostras |
| Jato inimigo | 8×6 | 72×36 | 48×24 | 96×48 | 2 orientações |
| Combustível | 7×24 | 63×144 | 42×96 | 84×192 | captura |
| Casa e árvore | 16×19 | 144×114 | 96×76 | 192×152 | grupo, não casa isolada |
| Projétil | 1×8 | 9×48 | 6×32 | 12×64 | 2 amostras |
| Explosão jogador/fuel exhaustion | 7×11 | 63×66 | 42×44 | 84×88 | fase observada |
| Explosão objeto inicial | 16×12 | 144×72 | 96×48 | 192×96 | fase observada |
| Explosão objeto tardia | 12×8 | 108×48 | 72×32 | 144×64 | fase observada |
| Rio reto (largura) | 72 | 648 | 432 | 864 | estática e captura |
| Canal ponte (largura) | 32 | 288 | 192 | 384 | nominal e captura |
| Estrada (altura nominal) | 13 linhas | 78 | 52 | 104 | estática; máscara visual por fase pendente |
| HUD produto | — | 1440×120 | 960×80 | 1920×160 | P02, divergência intencional |

As medidas de silhueta são objetivos, não dimensões já desenhadas. O protótipo ancora o jogador em y=141, enquanto a caixa limpa da captura [145,158) tem centro y=151,5 (148,5 no registro lógico); diferença de âncora visual 7,5 linhas, sujeita ao registro ±1. A referência JET_Y=19 não é centro da silhueta. Não corrigir a física ou mover apenas o desenho sem validar colisão. Registrar na matriz M2-03C/M2-06. Também não equiparar largura visual da água à colisão nem inferir espessura visual da ponte apenas pela constante de estrada. Restantes: dígitos, HUD redesenhado, fases e âncoras específicas são itens de matriz e M2-04, não bloqueiam conversão dimensional.

## Contratos e validação

render_scale.gd é a única fonte de transformação; funções novas de referência e escala uniforme de dispositivo, sem alterar a aritmética produtiva previamente validada. tests/test_render_scale.gd verifica extents, registro e tamanhos representativos; CI diferencial continua exigindo zero mudanças nos 2.226 estados e 18 imagens de produto enquanto não houver mudança artística intencional. A estrutura anterior passou 49118396138 (18/18 pixels idênticos, 14 fixtures, zero falhas de modelo/controles/escala; V-Sync virtual warning). Não executar busca nem refazer acervo. Próximo: matriz M2-03C, comparação dimensional dos desenhos existentes, critérios e trabalho isolado no avião em M2-04.

## Independência da câmera — correção de arquitetura

O modelo não conhece mais a altura/âncora do viewport. view_projection.gd contém a projeção pura e Screen fornece a âncora a todos os renderizadores, incluindo terreno, objetos e projétil. O limite do projétil (147 unidades à frente) e buffer de geração (224 unidades à frente) preservam as regras anteriores como constantes de mundo, não derivadas da câmera. A posição visual padrão 141 é mantida para comparar com checkpoint; avaliar 148,5 (±1) em M2-04 como mudança estritamente visual. A hipótese de alterar colisões para deslocar a câmera foi rejeitada pelo proprietário. Testes exigem projeção alternativa sem mudança da simulação; alteração de física somente se sustentada por benchmark independente.

## Âncora aprovada — 2026-12-13

Proprietário autorizou 148,5 como padrão visual (891 px a partir do topo do campo, +45 px FHD). CI 49122430032 passou seis pares, 128 ticks, máscaras idênticas, estado e HUD invariantes, com imunidade apenas de bancada. Modelo permanece byte a byte; a comparação histórica de 18 imagens usa explicitamente 141 em ambas as versões, novo teste confirma o padrão 148,5. Registro original permanece ±1 linha; nenhuma alteração de física. Ver [matriz consolidada](fidelity-matrix.md).
