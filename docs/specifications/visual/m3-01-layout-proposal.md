# M3-01 — Propostas dimensionais da interface

Status: M3-A V2, confirmação de Reset e alternância a qualquer momento aprovados pelo proprietário em 2026-12-14; implementação e validação real pendentes. Base: v0.2.0 / 3a7f496a794177ce3e09db4a6c1a90e7c6250244. Referência P02 da M1 preservada. [Prancha vetorial de propostas](m3-01-layout-proposal.svg) — esquema técnico, não captura do jogo nem arte final.

## Baseline medido no código

src/p02_layout.gd: 1920×1080, painel 1440×1080, laterais 288/192. src/rendering/render_scale.gd e src/controls/game_screen.gd: fator uniforme min(W/1920,H/1080) e centralização; para viewport 2400×1080 sem insets, sobram 240 px por lado. src/controls/control_layout.gd: direcional elipse 264×268, centro neutro (147,570), disparo 138×140 em (1820,570); auxiliares 50×52, centros (1765,101),(1824,101),(1883,101), separação horizontal de 59 px. src/controls/controls_renderer.gd recorta textura P02 integral, incluindo patch para etiqueta de conceito. Imagem parcial fornecida pelo proprietário inspecionada: fragmento amarelo separado e faixa inferior interrompida. Não comprova sozinha a origem de cada pixel; renderização real comparativa permanece pendente. Não republicar a imagem.

## Geometria

Para área segura W×H em paisagem, painel 4:3 com altura H e largura 4H/3, sobra L=W-4H/3. Direcional recebe 60% de L e disparo/auxiliares 40%; normal ou invertido, sem espelhar ícones. Trabalhar em coordenadas de layout relativas à altura 1080, escalar uniformemente para área útil e ajustar arredondamento final sem lacunas. Se área segura não comportar os comandos, projetar fallback com redução uniforme do painel, sem distorção nem sobreposição; não congelar limiares de densidade antes de testes.

| W×H | Direcional | Jogo | Disparo |
|---|---:|---:|---:|
|1920×1080|288|1440|192|
|2340×1080|540|1440|360|
|2400×1080|576|1440|384|
|2520×1080|648|1440|432|

## Propostas A e B (dimensões em px de referência H=1080, sem insets)

- A (aprovada): painel de disparo estreito de 192 px, coluna única com quatro botões auxiliares; centros locais (96,70/174/278/382), hitbox 96×96 e visual 72×72. Em painéis largos de pelo menos 264 px, grade 2×2, hitbox 120×120, visual 84×84, centros horizontais W/2±68, verticais 94/230. Entre 192 e 264 avaliar coluna adaptativa. Prioridade: reduzir erro de toque, manter visual proporcional e espaço para disparo.
- B (alternativa descartada): grade 2×2 em qualquer largura quando viável. No painel 192 px, centros horizontais 48/144 e verticais 76/172, hitbox 84×84 e visual 64×64; 12 px entre áreas. Em painéis largos usar a mesma grade da A. Prioridade: concentrar comandos na parte superior e liberar espaço abaixo.
- Ordem de leitura: pause/play, reset, swap, style. Usar os símbolos definitivos aprovados na seção de iconografia; CLASSIC / REMASTERED é a nomenclatura aprovada. Na M3, Remastered indisponível claramente; não simular troca.
- Disparo B09 mantém forma circular, centro local horizontal do painel, y570, diâmetro visual/hitbox inicial 140 de referência (a calibrar em playtest). Direcional 06 conserva centro visual na altura y570 e diâmetro aproximado 264, captura ampliada independente do desenho. A e B não introduzem mudanças de física.
- Faixas amarelo/laranja/vermelho: um traçado paralelo contínuo por painel de disparo, com terminação no limite externo/inferior. Sem recorte intermediário ou fragmento junto ao disparo. Fundo escuro, identidade P02 preservada. Prancha não define textura/logotipo definitivo.
- Dimensões em pixels não comprovam conforto físico; verificar densidade e área de toque real (buscar alvos de aproximadamente 48 dp quando viável, sem presumir equivalência px/dp). Dimensões da proposta A aprovadas como referência de implementação; conforto físico e calibração permanecem sujeitos a testes. Reset exige confirmação; alternância disponível a qualquer momento após M4.

## Decisões de iconografia (2026-12-14)

- P01: pause/play (duas barras / triângulo), alternando a ação disponível.
- R04: símbolo power para reset da partida, nunca sair/desligar a aplicação. Confirmação explícita obrigatória; cancelar preserva o estado da partida.
- S07: gamepad-2, inversão de painéis.
- M04: TV clássica (CRT) como ícone do destino Classic. Um único botão alterna a ação exibida: estando em Classic, mostra Remastered; estando em Remastered, mostra Classic. Ícone Remastered M33 aprovado: monitor moderno de tela plana com FX no interior, sem promessa de resolução específica. Rótulo curto de destino é proposta, não decisão aprovada. Até M4, Remastered deve aparecer indisponível, sem troca fictícia.

A prancha SVG anterior é uma referência dimensional histórica; seus símbolos de reset/swap/style não são os aprovados. O conjunto de ícones e o arranjo A V2 estão aprovados; acabamento real deve ser comparado à referência na homologação.

## Prancha V2 — acabamento e dimensões para escolha

[Referência vetorial V2](m3-01-control-layout-v2.svg), quatro composições: A/B em 16:9, A/B coincidentes em 20:9, e 20:9 invertida. Consulta visual da P02 real (asset e2c0732) confirmou fundo escuro, aros circulares, direcional côncavo 06, disparo vermelho B09, faixa horizontal à esquerda e diagonal à direita. A V2 mantém essa linguagem visual, sem reutilizar recortes compostos: aros metálicos discretos, superfícies escuras circulares, glifos brancos sem texto adicional, FX cinza enquanto indisponível. Logotipo RETRO é apenas marcador esquemático, não aprovação de mudança de marca. Painel do jogo é placeholder 4:3, não imagem de gameplay; arte do jogo permanece intocada. Faixa diagonal como três polígonos contínuos até a borda inferior/externa, sem fragmentos, não cruza área de disparo.

| Layout | Botão visual | Área de toque | Separação mínima entre hitboxes |
|---|---:|---:|---:|
| A / 16:9 | Ø72 | 96×96 | 8 px vertical |
| B / 16:9 | Ø64 | 84×84 | 12 px |
| A/B / 20:9 | Ø84 | 120×120 | 16 px |

Dimensões no canvas de referência H=1080. Verificação aritmética das quatro composições: retângulos de toque dentro do painel, disjuntos e fora da área de disparo. Não substitui teste de Godot/dispositivo. A aprovada para priorizar ergonomia; B descartada. Reset por confirmação explícita (não fechar app); cancelamento preserva a partida. Troca Classic/Remastered a qualquer momento, inclusive durante a partida, quando ambos estiverem disponíveis após M4; sem reinício, pausa forçada ou alteração do estado. A implementação da referência aprovada está liberada.

## Critérios para fechar M3-01

Escolha da proposta A e referência dimensional V2 aprovadas. Ainda executar captura real do baseline e validação normal/invertida em 16:9 e 20:9 com área segura. Implementar M3-01..06 conforme referência aprovada, sem redesign adicional não autorizado. Não há nova APK, CI, execução Godot ou medição física nesta iteração.

## Refinamento e validação visual posterior à V2

Ver [matriz de homologação visual](m3-visual-validation-matrix.md): pedido de faixas horizontais continuarem atrás da área do jogo, sem ocupar cabeçalho acima dela. Grade 2×2 abaixo das faixas e acima do disparo é candidata para 16:9 e telas largas, não aprovada definitivamente. Capturas reais por Godot, sem uso de IA generativa como evidência dimensional.
