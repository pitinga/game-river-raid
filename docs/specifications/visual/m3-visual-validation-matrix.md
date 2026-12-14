# M3 — Matriz de homologação visual real
2026-12-14 — proposta de cobertura de QA, após pedido do proprietário de capturas reais em várias situações. Não constitui evidência de execução nem homologação. Baseline estável v0.2.0.
## Resoluções (landscape, sem insets)
| px | Proporção | Cobertura |
|---|---|---|
|1280×720|16:9|escala menor|
|1600×900|16:9|escala fracionária|
|1920×1080|16:9|referência P02|
|2160×1080|18:9|transição de largura|
|2340×1080|19.5:9|smartphone|
|2400×1080|20:9|smartphone|
|2520×1080|21:9|ultrawide|
|2560×1600|16:10|tablet / fallback estreito|
Testar as oito resoluções em orientação normal e invertida; usar área segura efetiva e incluir cenários sintéticos de insets assimétricos e navegação no Android em testes adicionais. Não confundir pixels com dp. Com área segura W×H, jogo integral (incluindo HUD) 4:3, largura 4H/3, altura H quando viável; distribuir resto 60% direcional e 40% disparo. Em 16:9, 15% / 75% / 10%; demais proporções mudam as frações. Se área estreita inviabilizar toque, avaliar fallback uniforme mantendo 4:3 sem sobreposição, e registrar exceções. Verificar telas físicas para dimensões em dp.
## Estados a capturar em cada resolução e orientação de controles
| ID | Estado |
|---|---|
|S01|partida em repouso (frame fixo reproduzível)|
|S02|direcional pressionado|
|S03|disparo pressionado|
|S04|direcional e disparo simultâneos|
|S05|pausa (ícone Resume)|
|S06|diálogo de confirmação Reset|
|S07|após cancelar Reset (progresso preservado)|
|S08|Classic ativo e FX indisponível até M4; tentativa de seleção não altera estado|
Total base: 8×2×8=128 PNGs reais, mais casos de área segura, início/após Reset confirmado, game over, combustível baixo, ponte, diferentes cenas e bordas de transição de layout. Não multiplicar todos os casos extras sem necessidade. M4 adicionará Remastered ativo, ícone TV Classic e troca em execução/pausa.
## Refinamento das faixas
Pedido explícito do proprietário: três faixas horizontais abaixo de ATARI/RETRO devem continuar na mesma altura no painel oposto, como se passassem atrás da área opaca do jogo, nunca sobre ou acima do jogo, sem reduzir sua altura. Desenhar com coordenada Y comum e recorte pelo painel central; trocar painéis sem alterar direção dos símbolos. Manter faixas diagonais inferiores contínuas sem fragmentos. Avaliar (ainda não homologado) quatro auxiliares em grade 2×2 abaixo das faixas e acima de B09 em 16:9 e telas mais largas. Em painel de 192 px de referência, dois hitboxes de 84 px + intervalo 12 + margens 6×2 =192; visual candidato Ø72. Manter alvos de toque adequados; não declarar conforto baseado só na geometria. Se grade não couber em 16:10 ou com insets, testar fallback adaptativo antes de escolher. M3-A previamente aprovada continua referência, exceto refinamento candidato sujeito a homologação visual/ergonômica. P01/R04/S07/M04/M33 preservados.
## Evidência
Reutilizar tests/capture_classic_screen.gd e workflow .github/workflows/m203-renderer-regression.yml como referência de captura real via Godot GL, Xvfb e software GL. Manter testes históricos M2; adicionar suíte M3 separada com estados determinísticos e PNG sem moldura externa ou redimensionamento pós-captura. Arquivar dimensões efetivas, área segura, modo, orientação, frame, commit, versão Godot e resultados geométricos (manifest JSON); gerar folha de contato HTML ou PNG para inspeção e preservar originais. Checar limites, proporção, ausência de barras evitáveis, alinhamento das faixas, hitboxes disjuntas, símbolos sem espelhamento e regressão do campo/HUD. Capturas offscreen não comprovam ergonomia física, recortes reais ou multitouch do aparelho. Validar por APK privada após CI e revisão.
Baseline M2 já tem 6 capturas reais em 1920×1080, 1280×720 e 2400×1080, normal/invertida (artefato classic-screen-candidate, run 49329014413, ID 16777226057; expiração 2026-12-21). Não confundir com M3. Nenhuma captura M3 gerada nesta revisão: branch ainda contém somente documentação, sem implementação do novo layout. Não usar arte generativa como evidência dimensional.
