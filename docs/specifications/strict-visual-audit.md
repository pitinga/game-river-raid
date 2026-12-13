# M2-04 — Auditoria estrita de fidelidade visual

Decisão do proprietário 2026-12-13: igualdade de ocupação e RGB de cada célula lógica. Únicas exceções da arte: pausa e organização de vidas/pontuação. Exceção técnica de captura aprovada posteriormente: blanking HMOVE, conforme regra abaixo. O layout externo P02 é avaliado separadamente. Não declarar fidelidade de um cenário diferente, não adaptar a referência à imagem candidata e não substituir original por captura de outra revisão do Godot.

## Execução privada

`scripts/verify_visual_fidelity.py` usa Python 3 e Pillow no ambiente de auditoria, sem dependência nova do produto. Recebe o ZIP real de fixtures, SHA256 do ZIP, commit candidato, manifesto privado e os recortes originais privados. Executar:

```sh
python scripts/verify_visual_fidelity.py --manifest <private-manifest.json> --reference-root <private-reference-directory> --artifact <downloaded-fixtures.zip> --report <private-report.json>
```

Manifesto: objeto com source_commit, artifact_sha256 e cases (lista). Cada caso tem id (lista REQUIRED do script), matched_state (true somente após confirmar pose, estado, orientação, alinhamento e proveniência), reference (file relativo à raiz, sha256, crop opcional [left,top,right,bottom] em pixels nativos), product (fixture sem extensão, crop opcional em pixels do painel). Para sprites, usar background com lista de RGB do fundo efetivamente medido ou keep com paleta verificada do objeto; trim apenas em sprites isolados sem comparar posição; jamais usar máscara de fundo para ocultar divergência do terreno, HUD ou quadro completo. Coordenadas e referências ficam no manifesto privado. Produto é desamostrado X9/Y6 apenas se a reconstrução nearest-neighbor reproduzir todos os pixels de entrada. Sem tolerância. Ausência de caso, referência, fixture, estado correspondente ou integridade => NOT_VERIFIED ou erro; processo sai com código não zero. O manifesto deve ser revisto independentemente antes do aceite. A comparação isolada precisa ser complementada pelos testes integrados, de âncora, clipping, estados e layout da CI; não usar este utilitário como prova de timing ou geração de terreno.

## Resultado R4

Artefato 16690066760, commit bac25de, SHA256 a07b51b1c8616e1fccf373c483a8cc86b01294b532286fb6a849f56d7f952c1b, validado. Acervo pinado 5d986640; para direita do avião usar frame5500 do suplemento fbae6e84, não o recorte player-right incorretamente rotulado; reto player-respawn frame5684. 17 poses de sprites: 15 PASS, 2 FAIL (navios, 2 células em cada orientação). Ponte isolada intacta e aberta, crop central 144x26: PASS ambos. Gate agregado: FAIL (17 PASS, 2 FAIL, 14 NOT_VERIFIED); não é percentual de fidelidade global. R5 corrige navios e medidor, CI pendente. Terreno exige revisar a geração de geometria original; arredondar o modelo existente não é suficiente. Casos completos de preparação, fim, medidor em diferentes níveis, âncora e campo ainda requerem evidência estrita correspondente.

Nenhum original, manifesto privado com material restrito ou comparação contendo mídia original pode ser publicado no Git/CI público. Não copiar bitmap para o produto. Preservar gates históricos.

## R5 / R6

R5 artifact 16690389874 verified: 21 PASS, 12 NOT_VERIFIED, aggregate FAIL. All 17 isolated sprite poses and two isolated bridge states, absence mask and matched high gauge: zero differing cells. R6 corrects gauge marking priority after measuring the original quartile frames (fuel raw 16287/32671/49055/65503). Four exact gauge positions are checked in the private audit using production captures; R6 capture validation pending. Geometry/timing/full-field and remaining states cannot pass by approximation.

## Exceção técnica autorizada — blanking HMOVE
Exceção técnica aprovada pelo proprietário em 2026-12-13 — blanking horizontal HMOVE do TIA: não reproduzir a faixa preta de oito pixels à esquerda quando comprovadamente causada pelo hardware. Manter a matriz lógica de 160 × 160 e as coordenadas originais; não recortar, deslocar ou redimensionar o campo. Na auditoria visual, desconsiderar somente células x=0..7 nas linhas/quadros em que a referência independente comprovar o blanking; não inferir a exclusão apenas pela cor preta ou pela divergência do candidato. Registrar a proveniência, as linhas/quadros afetados e as contagens de células excluídas e efetivamente comparadas. Sem comprovação, não excluir células; evidência insuficiente permanece NOT_VERIFIED. Exigir zero diferenças RGB nas demais células. A exceção é exclusivamente visual: não afeta geometria, colisões, estados, entradas, dinâmica ou posicionamento. Nenhuma outra máscara ou tolerância é autorizada.
Não utilizar as opções genéricas de máscara das fixtures isoladas para aplicar esta exceção ao replay. A implementação e seus testes ainda estão pendentes.
