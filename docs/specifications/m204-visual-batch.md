# M2-04 — lote V03–V15 (candidato)

Autorização: concluir os componentes restantes em um ciclo único e uma CI gráfica, apresentar tudo para aprovação. Base 5608fe57850734f889df18e3b963f41c5458f21b. V01 aprovado, V02A verificado e autorizado prosseguir; ciclo de perda V02B continua M2-06. Consulta ao acervo restrito 5d98664045195ff0d3cad849664398b882265a66 (crop-index.json e recortes reabertos). Arte procedural própria, sem ROM, bitmaps, fontes ou assets originais publicados. Sem novo treino, áudio, mudança física, merge ou release.

| ID | Escopo do candidato / evidência | Limite |
|---|---|---|
| V03 | Navio 16×8, preto/azul #54a0c5/vermelho #a33915, duas orientações; frames84/540 | reflexão por lado do objeto, direção real de patrulha M2-06 |
| V04 | Helicóptero 8×10, duas fases de rotor e reflexos; #000094/#004030/#d2a44a, frames156/380/796/1832 | fase de 4 ticks proposta, timing e patrulha M2-06 |
| V05 | Jato 8×6, tons #7580f0/#75b5ef/#75cceb, frames3000/2024 | direita em jogo, espelho em bancada; dinâmica M2-06 |
| V06 | FUEL 7×24, #d65c5c/#d6d6d6, quatro letras próprias vazadas, frame124 | hitbox 7×18 e indestrutibilidade preservadas, diferença visual intencional |
| V07 | Casa/árvore 16×19, preto/cinza/verde-claro/tronco, frame64 | posicionamento e hitbox existentes preservados |
| V08 | Projétil 1×8, #e8e84a, frames120/128 | alcance e velocidade físicos preservados |
| V09 | Ponte 32 de vão; recortes intacta1684 e aberta1041: 26 linhas visuais de estrada, 4+8+2+8+4, apesar de nominal13 no código; 156px | diferença visual vs hitbox, sem alteração de z ou largura física |
| V10 | Fragmentação de objeto 16×12/12×8, 28/16 células, frames96/112; duas fases em módulo visual e composição | ativação/posição temporal de explosão real M2-06, não ocultar objeto jogável |
| V11 | Água #2d32b8, terra #6e9c42, ilha #355f18, sem contorno artificial; flash #a71a1a em preview; frame963 e perfis existentes | curvas e geração física preservadas; perfis por linha e timing de flash ainda M2-06; variantes de cor por setor não comprovadas |
| V12 | HUD cinza #8e8e8e, medidor central, reservas esquerda, score direita, sem marca e sem setor extra, conforme M2-HUD-01 | altura120px preservada, tipografia própria de fallback, não igual ao Atari; aceite do proprietário |
| V13 | Pausa e GAME OVER com paleta clássica; preparação/ausência preview V02A | não imitar pausa inexistente do original; intro/preparação real e última vida M2-06 |
| V14 | Âncora148.5, sem alteração | seis pares de câmera, 128 ticks, estado exato |
| V15 | P02 288+1440+192, sem alteração | 720p/1080p/20:9, teste exato fora do painel; adaptação M3 |

Clipping: novo helper de retângulos em unidades lógicas, interseção explícita com campo, sem efeitos físicos. Cada módulo mantém sua própria geometria e paleta. V01/V02A preservados. Capturas 54 (inclui variações e estados compostos); 14 comparações isolado/composição; orientação, HUD, água/flash, contorno e dimensões; 56 casos de borda e 7 pares atualizados para nova arte; RED histórico com teste congelado; 2226 snapshots do modelo exatos e 18 telas com diferença permitida somente dentro do painel de jogo. Isso não é equivalência pixel a pixel do interior do painel: mudanças intencionais devem ser avaliadas nos recortes e pela aprovação visual. A CI anterior V01A/V01B continua histórica. A CI nova ainda não executada no momento do commit. Captura real e comparação privada lado a lado obrigatórias, não declarar homologado antes disso. A PR acumulada pode disparar também workflow automático synthetic search contracts; não disparar manualmente nem alterar gates de governança para suprimi-lo.

## Correção CI 49134998098

Falha Git128 no git show de teste histórico ausente no checkout raso; antes dela os gates de arquitetura, estado, controles, escala, simulação, 18 telas e câmera passaram. Recuperação explícita do commit de testes e checagem de existência dos dois arquivos; paletas completas nos testes de borda (incluindo cabine/rotor/cauda/telhado e centro da ponte) para evitar falso negativo. Capturas independentes passam a executar quando contratos/importação aprovados mesmo se outro gate falhar; nenhum gate fica opcional. Sem alteração da arte ou modelo. Nova execução pendente.
