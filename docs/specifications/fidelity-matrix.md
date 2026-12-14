# M2-03C — matriz de diferenças e critérios de implementação

Data: 2026-12-13. Base de comparação: produto 5b7c38a7d372edbbd74c5245d9b6d344680b9cd6, CI 49122430032 SUCCESS. A alteração autorizada da âncora padrão é 141 → 148,5 nesta iteração. Matriz consolidada para iniciar M2-04 após gate CI e revisão independente do Copilot. Não é homologação de fidelidade. Nenhuma busca, treinamento, importação de código/ROM/arte/áudio original, ou mudança de mecânica.

## Evidência e leitura

- [Calibração dimensional](dimensional-calibration.md): seis frames completos RGB8, registro nativo 160×210, campo 160×160 e escala P02 X9/Y6. Centro visual original estimado 148,5 ±1 linha. HUD provisório 120 px; PAR físico não homologado.
- [Curadoria](reference-curation.md): 72.208 frames das três trajetórias fixas, 66 sequências, 29 recortes, nove perfis/1.449 linhas, PCM/FLAC. Acervo privado no commit 5d98664045195ff0d3cad849664398b882265a66 e catálogo consolidado; IDs abaixo remetem aos índices restritos. Nenhum original em artefatos públicos.
- [Benchmark estático](original-gameplay-benchmark.md), manual e desassemblagem anotada fixada em 6ac91715a4a837987f545c6172489dd6a96849a3. [Requisitos e exceções](gameplay-requirements.md).
- Produto: módulos de src/rendering/ e src/model.gd, fixtures CI 49122430032 artifact 16679891745, movimento artifact 16679652885, simulação artifact 16679278675. Dimensões atuais abaixo são **extensão geométrica das primitivas do código**, não medidas de bounding box rasterizada (espessura, AA, texto e sobreposição podem mudar o resultado); comparar cada fixture real em M2-04. Os alvos são dimensões observadas da referência em clocks/linhas, multiplicadas por X9/Y6. Não usar recorte com contexto como sprite nem copiar sua máscara. 'Parcial' = evidência incompleta, não aprovação.

## Visual — M2-04, ordem de implementação

| ID | Elemento/estado | Referência nativa → P02 | Produto atual / diferença | Critério e teste |
|---|---|---|---|---|
| V01 | Avião reto, esquerda/direita | player-respawn 7×13→63×78; player-left 5×14→45×84; player-right 7×13 contextual | polígono 63×78, sem direção; cor #ffe15b vs amarela observada RGB232,232,74; âncora passa a 148,5 | começar pelo reto; desenho próprio, contorno/âncora/cor e estados em PNG individual; orientar por dados explícitos; não mover hitbox |
| V02 | Avião: perda/ausência/retomada | player-explosion/fuel-exhaustion-effect 7×11→63×66 em fase observada; sequência 5508,5516,5530,5540,5570,5684; 4701,4715,4877 | perde vida e reinicia imediatamente; pisca por imunidade, sem explosão | separar efeito visual e evento de simulação; medir fases e duração em M2-04/06, sem inventar atlas |
| V03 | Navio | ship-reflected/unreflected 16×8→144×48 | polígono 144×48, cabine e cor provisórias; sem orientação | ambas orientações, contorno, paleta, posição, patrulha visual; teste isolado |
| V04 | Helicóptero | helicopter-0/1 refletido/não refletido 8×10→72×60; fases parcialmente isoladas | corpo 64×40, rotor até 72 px + espessura; sem fase/reflexo | confirmar formas distintas e fase pelo acervo; teste por aparência, não produto cartesiano |
| V05 | Jato inimigo | enemy-jet-reflected/unreflected 8×6→72×36 | polígono 72×48; sem orientação | reduzir extensão visual vertical ao alvo, manter hitbox 8×8 até M2-06; orientação explícita |
| V06 | Combustível | fuel 7×24→63×144; recorte/abastecimento/cheio | retângulo 63×108 e letra F; hitbox 7×18; não destrutível | desenhar forma e rótulo próprios; restaurar destruição original (+80 pontos); avaliar diferença visual/hitbox na migração clássica |
| V07 | Casa e árvore | house-and-tree 16×19→144×114, grupo | casa isolada, extensão 92×64; sem árvore | distinguir grupo e objetos isolados; registrar âncora e posição relativa à margem |
| V08 | Projétil | projectile-flight/later 1×8→9×48 | linha branca, centro 24 px de altura + espessura, largura nominal 4 px | cor, tamanho e posição; voo/saída por clip do campo; alcance físico independente da câmera; não ligar duração visual ao contador sonoro |
| V09 | Ponte/estrada | canal 32→288; estrada nominal 13→78; frames951/952/963/974/980/1041 | canal 288, estrada 40 px; intacta/aberta, sem fases/flash | larguras e alinhamento; validar altura visual por máscara antes de assumir 78; manter continuidade; registrar fases |
| V10 | Explosão de objetos | object-blast-stage 16×12→144×72; late12×8→108×48; navio frames90/96/112 | desaparecimento imediato; não há renderer | efeitos próprios compartilhados, sequência/tempo e posição, independentes de dano e score |
| V11 | Rio/terra/ilhas | rio reto72→648; canal32→288; nove perfis; água RGB45,50,184, terra110,156,66 /53,95,24; flash água167,26,26 | rio base72 e canal32, curvas suavizadas, ilha simplificada; paleta e contorno provisórios | confrontar perfis por linha, paleta/transições e clipping; água visível ≠ área navegável; não refazer geração física nesta etapa |
| V12 | HUD | cinza original, medidor central; 37 linhas coloridas; reservas0–4 observadas,5–9 estáticas; score e medidor, atualização por estado | faixa 1440×120 escura; score esquerda, vidas centro, combustível direita, setor extra | exceção M2-HUD-01: cinza, medidor central clássico, vidas esquerda e score direita, sem marca; altura e espaçamentos a homologar; não copiar tipografia protegida |
| V13 | Preparação, pausa e game over | sequência de preparação, game over, retomada; modos alternativos static-only | overlay texto/pause e reset; sem intro original | documentar quais estados são produto; preservar pausa e controles M1; não ampliar escopo multiplayer |
| V14 | Enquadramento/câmera | centro visual estimado 148,5 ±1 | 141→148,5, +45 px FHD | teste GL 6 pares/128 ticks; manter todos os 2226 estados exatos; preservar comparação visual a 141; simulação normal deve usar148,5 |
| V15 | Layout P02 e dispositivos | exceção aprovada 288+1440+192 em 1920×1080 | P02 espelhável; escala uniforme em 16:9; tela larga com espaço extra | manter geometria; adaptação e área segura M3; teste 720p/1080p/20:9 |

## Sonoro — M2-05

| ID | Família | Referência | Estado / teste |
|---|---|---|---|
| S01 | Motor | lento/cruzeiro/rápido, transições; canal0 | áudio ausente; sintetizar motor por velocidade, sem afetar simulação |
| S02 | Disparo | contador 14 frames (~0,233s) | ausente; verificar timbre/envelope/duração e prioridade; não confundir com duração visual |
| S03 | Explosões | objeto/ponte 22 frames (~0,367s); crash e esgotamento distintos observados | ausente; sintetizar efeitos e prioridade dos dois canais, sem inferir isolamento de canais |
| S04 | Combustível | abastecimento/cheio ~480/960 Hz; alerta; esgotamento | ausente; medir e comparar áudio próprio, evento independente do HUD |
| S05 | Silêncio/mistura | silêncio240 frames, 14 recortes selecionados, PCM30720Hz 512 amostras/frame | ausente; medir envelope, espectro, frequência, RMS/pico, duração, latência, escuta e mistura; sem nova música presumida |

## Dinâmica — M2-06 (nenhuma alteração neste ciclo)

| ID | Regra | Original / produto | Critério |
|---|---|---|---|
| G01 | Velocidade | ~30/60/120 linhas/s; produto mesmos alvos, aceleração 90 unidades/s² e passo60Hz | medir rampas e deslocamento original vs produto; não presumir paridade de timing |
| G02 | Lateral | máximo~60 clocks/s; produto60, aceleração180 | verificar rampas, inversão, limites e controles |
| G03 | Geração | blocos32/seção512, seleção de inimigos/fuel e padrões originais; produto RNG independente e curvas suaves | comparar distribuição, progressão, continuidade e viabilidade, sem nova busca/treino |
| G04 | Patrulhas | barco/heli alternância e jato por frame; produto pingpong e jato por tick | medir entrada, orientação, ativação e limites |
| G05 | Colisão | registradores de hardware originais; produto caixas e amostras de margem | aferir independência e justiça; calibrar hitboxes apenas por evidência de gameplay |
| G06 | Combustível | consumo temporal independente da velocidade, permanência no depósito influencia carga; produto -5/s, +48/s | medir taxas, alerta e esgotamento; FUEL indestrutível no protótipo histórico; exceção revogada, restaurar destruição e +80 pontos |
| G07 | Pontuação | 30/60/100/500 e fuel80 original; produto 30/60/100/500; bônus10k, teto5 vs original9 reservas | restaurar pontuação original do fuel, revisar teto/semântica de reservas e pontuação máxima static-only |
| G08 | Retomada | checkpoint depende da ponte; produto setor por distância, perde vida e volta ao início do setor | comparar antes/depois da ponte, reset e ledger; não reiniciar ao passar com sucesso |
| G09 | Disparo | original míssil 6 linhas/frame, modo A/B; produto avanço360/s relativo e range147, único projétil | verificar duração, alcance, colisões e orientação; não atrelar ao enquadramento |
| G10 | Determinismo | acervo de três trajetórias; produto 2226 estados e 120 frames iguais headless/gráfico | ampliar replay e 30/60/120 FPS, sem prometer igualdade entre plataformas ou RNG original |

## Critérios operacionais propostos para M2-04 (não homologados)

Para cada ID visual: selecionar evidência restrita e estado, estabelecer bounding box lógico e âncora, implementar arte própria no módulo individual, capturar fixture de produção isolada e integrada, medir dimensões e paleta, comparar visualmente no mesmo enquadramento e documentar divergências. Meta dimensional exata em unidades lógicas observadas; diferença de rasterização de até 1 px por borda no P02 apenas quando justificada, registro nativo vertical ±1 linha; não aplicar tolerância à equivalência estrutural da mesma versão/âncora, não exigir cópia pixel a pixel da arte original. Aprovação específica de forma, cor, legibilidade, fases e timing pelo proprietário; quando referência parcial, registrar NOT VERIFIED e não fabricar estados. Tolerâncias temporais, físicas e sonoras serão definidas nas etapas respectivas a partir de evidência; nenhum percentual global de fidelidade inventado. Nenhuma alteração de hitbox ou regras para corrigir uma silhueta. Eventos/estados necessários a animações ainda não implementados serão avaliados por contrato explícito e sem efeitos sobre a simulação. M2-04 começa pelo V01, após revisão Copilot e CI.

## Liberação M2-04 — 2026-12-13

Gate aprovado em 3176478: CI 49124919161 SUCCESS e [Copilot NO BLOCKING FINDINGS](https://github.com/pitinga/game-river-raid/pull/2#issuecomment-7674732909); CI posterior 49125760025 também SUCCESS. V01 é o primeiro componente. Critérios de fidelidade e tolerâncias propostos continuam sujeitos à homologação; esta decisão não altera as metas dimensionais nem aprova arte. Clipping integral e verificação completa do rótulo F permanecem no escopo visual.

## V01A — avião reto em implementação

[Contrato e critérios V01A](v01-player-straight.md). Candidato com arte independente em grade lógica 7×13, 45 células, RGB232/232/74, escala compartilhada. Testes com mudança visual localizada, sem alteração de física; CI e avaliação visual pendentes. V01B e V02 ainda não iniciados.

V01A: CI 49126375201 SUCCESS; medidas reais aprovadas tecnicamente, comparação de silhuetas revelou IoU63,6% (35/55 células), diferenças relevantes de forma. Fidelidade visual ainda pendente. Ver [resultado V01A](v01-player-straight.md) e regra de três capturas em AGENTS.md.

V01A revisão 2: desenho próprio com asas mais altas/recortadas, fuselagem estreita e cauda escalonada. Diagnóstico geométrico previsto IoU91,49%, ainda não medido em novas capturas; CI e aceite visual pendentes. Não avançar V01B.

V01A revisão 3: cauda com três pontas separadas, mantendo medidas e área. Novo teste de espaçamento; validação GL e aceite pendentes.

V01A R3: CI 49129816494 SUCCESS; fixture e captura integrada verificadas, ambas máscara alinhada idêntica à amostra reta (2430 pixels de interseção/união, XOR0), cor e dimensão exatas. Aprovação do formato de comparação com fundo comum registrada em AGENTS; aceite visual do componente ainda pendente. Escopo: uma pose reta, não fidelidade global.

V01B: recorte player-right frame30880 reclassificado como reto. Referência direita válida frame5500, 5×14/37 células, espelho da esquerda; [contrato V01B](v01-player-bank.md). Candidato procedural com sinal de vx, sem física; CI/capturas e aceite pendentes. V01A R3 permanece validada e proprietário autorizou prosseguir.

V01B CI 49131098683 SUCCESS, capturas comparadas e proprietário aprovou ('Ok. Prosseguir'). V01 concluído quanto às três poses. V02A candidato: [perda de vida](v02-player-loss.md), referência 96+80 frames e máscara 7×11/12 células. Arte e fases explícitas em preview; gatilho e duração real exigem revisão dinâmica M2-06; CI/avaliação visual pendentes.

V02A: CI 49132521725 SUCCESS, fixture e composição real comparadas com recorte restrito frame5516; 63×66, 648 pixels RGB232/232/74, XOR0; ausência zero. Validação da arte, não da ativação em gameplay. Aceite visual pendente, V02B em M2-06.

V03–V15: [lote visual candidato](m204-visual-batch.md) consolidado a pedido do proprietário. V01 aprovado e V02A verificado; uma CI gráfica para todo o lote. Não confundir previews de efeitos com dinâmica em jogo. Comparações reais pendentes.

## Critério normativo posterior — igualdade lógica (2026-12-13)
Por determinação do proprietário, substituir todas as tolerâncias ou metas de aproximação visual anteriores por zero células RGB/ocupação divergentes em estados correspondentes. Aprovações anteriores não dispensam a nova auditoria. Exceções autorizadas: PAUSE e organização de pontuação/vidas. Não classificar falta de referência, cenário diferente ou preview de evento como igualdade. A CI pública testa regressões; comparação original real executada no ambiente restrito, sem importar mídia original. V11 precisa de geração de geometria compatível com o original (não apenas arredondamento visual); rever fronteiras com M2-06 e manter modelo/renderização desacoplados. A M2-04 não pode ser encerrada com essa divergência.
