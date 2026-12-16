# River Raid — projeto independente

Recriação fiel da experiência do River Raid (Atari 2600, 1982), em Godot/GDScript, com apresentação audiovisual moderna e própria. [game-retro-arcade-mobile](https://github.com/pitinga/game-retro-arcade-mobile) permanece como referência e futuro combo; este é o repositório canônico do jogo.

## Ponto de partida
[Protótipo clássico independente, fonte f2bc012](https://github.com/pitinga/game-retro-arcade-mobile/tree/f2bc01277722504735d34b2a203dd77b42e67063/prototypes/g01-classic), já exportado para homologação privada na origem. Campo 4:3 em paisagem, controles laterais, geração contínua e combate. Sem código dos demais jogos ou da versão anterior. O protótipo histórico foi sucedido pelo motor clássico integrado e homologado na M2 em 2026-12-14.

## Estado atual
- **Nome de exibição:** RIVER RΛID (Λ U+039B); [identidade e propostas de ícone](docs/specifications/visual/app-identity.md).
- **Classic:** M2 homologada pelo proprietário em 2026-12-14. [Checkpoint da APK homologada](https://github.com/pitinga/game-river-raid/tree/checkpoint/m2-classic-20261214), [CI](https://github.com/pitinga/game-river-raid/actions/runs/49329014413) e [parecer Copilot](https://github.com/pitinga/game-river-raid/pull/2#issuecomment-7705461062).
- **M3:** layout adaptativo, controles e interface lateral; preservar mecânicas e HUD.
- **Remastered:** prévia M4-01 do avião, com o mesmo motor e máscaras. FX ativa a prévia e o ícone de TV restaura Classic, inclusive durante a pausa.
- APK de QA exclusivamente privada; nenhuma publicação comercial autorizada.

## Referências originais
- [Manual original HTML](https://atariage.com/manual_html_page.php?SoftwareLabelID=409)
- [Manual PDF — página de download](https://www.oldgames.sk/en/game/river-raid/download/4808)
- [Assembly desassemblado e comentado — revisão imutável](https://github.com/johnidm/asm-atari-2600/blob/6ac91715a4a837987f545c6172489dd6a96849a3/riverraid.asm)
- [Assembly bruto](https://raw.githubusercontent.com/johnidm/asm-atari-2600/6ac91715a4a837987f545c6172489dd6a96849a3/riverraid.asm)
- [Benchmark](docs/specifications/original-gameplay-benchmark.md) · [Proveniência](docs/specifications/historical-references.md)

## Execução
Godot 4.7.2 stable, GDScript, GL Compatibility. Abra project.godot na raiz. Setas controlam voo/aceleração, espaço dispara, P/Esc pausa; touch pelos controles laterais. [Setup e testes](docs/guides/setup.md).

## Navegação
[AGENTS](AGENTS.md) · [HANDOFF](HANDOFF.md) · [ROADMAP](ROADMAP.md) · [docs](docs/README.md) · [src](src/README.md) · [tests](tests/README.md) · [scripts](scripts/README.md) · [CONTRIBUTING](CONTRIBUTING.md) · [SECURITY](SECURITY.md) · [CHANGELOG](CHANGELOG.md).

Sem publicação autorizada. Referências históricas não concedem direitos de redistribuição.

## Evaluation Build
A versão normal não expira. O preset `Android Evaluation` exige stamp UTC gerado imediatamente antes da exportação privada; 30 dias por padrão. Consulte [contrato e limitações](docs/specifications/visual/app-identity.md). Não distribuir APK pública nem versionar stamp datado.
