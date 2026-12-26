# P02 — approved control layout

Reference: 1920 × 1080 px (16:9). Game including HUD: 1440 × 1080 px (4:3), x=[288,1728), y=[0,1080). Left 288 px (60% of remaining width), right 192 px (40%). Sole logical and visual reference: 1920 × 1080. No game frame or top/bottom margins.

![Dimensioned layout](P02-layout.svg)

## Raster references
The approved raster and annotated copy are archived in this folder. Git blob identifiers match the original local files.

| File | Dimensions | SHA-256 |
|---|---|---|
| [P02.png](P02.png) | 1920 × 1080 | a37e760be4f5b0147dda04673ccbe708ca43afc673f0d3c066d5acca90a389c6 |
| [P02-dimensions.png](P02-dimensions.png) | 1920 × 1230 (150px annotation header, original image unchanged below) | 9ce63a23acddccc11e31d6ad09942875113b45c07e0cc957b5e253e7db7cfdfd |

No game code or assets changed.

## Referência única aprovada
A referência lógica e visual única aprovada para M1 é 1920 × 1080 (16:9), com painel de jogo 1440 × 1080 (4:3), direcional 288 × 1080 e disparo/auxiliares 192 × 1080. O escalonamento para dispositivos não altera a referência de projeto. A resolução interna de renderização e a adaptação a outros aspectos não estão definidas por esta decisão.


## M4-01 — Referência visual aprovada do avião

[A03-06-C09 — referência artística](A03-06-C09-Referencia-Visual-Aviao.png), selecionada em 2026-12-25. Aeronave original em 2.5D, inspirada no F-14 Tomcat, pintura cinza militar. PNG conceitual de 510 × 311 px, 164569 bytes, SHA-256 `bd64a03cabc7168960b4d6046962f5a860a72a18a338ff5b687df7473efbed4c`. Não é sprite de produção. Preservar geometria física, âncora e máscara existentes (H1080: 63 × 78 px reto; 45 × 84 px inclinado). Poses, calibração e homologação integrada pendentes; nenhuma alteração de runtime.

### Opção C — aprovada em 2026-12-26

O atlas de execução [A03-06-C09](../../../assets/remastered/a03-06-c09.png) utiliza alpha próprio e não recorta a arte pela máscara física. Mantidos registro, escala e colisões existentes. A prévia CPU e os testes locais não substituem captura GL e homologação visual integrada, ainda pendentes.
