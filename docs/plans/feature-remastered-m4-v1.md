---
goal: "M4 — Apresentação gráfica Remastered modular e alternável com Classic"
version: "1.0"
date_created: "2026-12-16"
last_updated: "2026-12-16"
owner: "pitinga"
status: Planned
tags: [feature, M4, remastered, godot, android]
---

# M4 — Aprimoramento gráfico

**Entrega esperada.** O jogador pode trocar entre Classic e Remastered durante a mesma partida, inclusive em pausa. Cada elemento Remastered tem arte própria, um módulo independente e um aceite visual registrado. Classic continua disponível por inteiro.

**Primeira decisão.** Escolher a direção visual do avião em uma prancha de propostas. A ordem dos demais componentes e os critérios de desempenho abaixo são propostas para revisão. Esta versão registra apenas o planejamento.

## 1. Requisitos e restrições

- **REQ-001** — Apresentar um componente por vez. Obter aprovação explícita do proprietário para a proposta antes de programar ou integrar arte. Depois, obter aceite da captura real antes de passar ao próximo componente.
- **REQ-002** — Manter Classic como apresentação inicial. A seleção vale para a sessão. Trocar de estilo preserva partida, pausa, comandos mantidos, pontuação, combustível, vidas, áudio e quadro exibido. Nenhum toque no seletor pode acionar outra função.
- **REQ-003** — Preservar painel 4:3, área segura, controles adaptativos M3-A6, HUD funcional, tutorial e alertas. Manter todas as dimensões, âncoras, áreas de contato, recortes e prioridades de desenho. Nenhuma alteração da simulação de 60 Hz.
- **PAT-001** — Cada módulo recebe somente dados visuais do quadro exibido e pode ser testado sozinho. Compartilhar escala, paleta e recorte. A cena coordena a composição. Desenhar não pode alterar o domínio, avançar relógios ou consumir números aleatórios da partida.
- **CON-001** — A M4 cobre apresentação gráfica. Preservar áudio e temporização atuais. Eventual proposta sonora própria requer decisão separada. Joystick pertence à [M5](feature-gamepad-support-m5-v1.md). Sem mudança de engine, controles, expiração, distribuição ou loja.
- **SEC-001** — Criar arte original e registrar autoria, origem e licença. Manter referências de terceiros e comparações restritas fora do Git e do CI públicos. Usar apenas capturas do produto nos artefatos públicos de QA. APK de avaliação exclusivamente privada.

## 2. Etapas e decisões

### Fase 1 — Direção visual e primeiro componente

**GOAL-001** — Aprovar a aparência do avião e demonstrar a troca de estilo numa partida real antes de ampliar o conjunto.

| ID | Entrega | Critério de saída | Estado |
|---|---|---|---|
| M4-01A | Prancha do avião do jogador | Proprietário escolhe uma variante ou pede revisão. Registrar versão, paleta, contraste e detalhes aprovados. | Próxima proposta |
| M4-01B | Seletor e módulo do avião | Após 01A, testar três poses, bordas, sobreposição, desaparecimento e troca em voo e pausa. Aceitar o avião integrado com os demais elementos em Classic. | Aguarda 01A |

**Prancha proposta para 01A.** Três alternativas originais identificadas como A, B e C. Usar a mesma escala, orientação e fundo para comparar acabamento, contraste e leitura. Exibir cada alternativa em voo reto e nas duas inclinações, em tamanho de jogo e ampliada, com uma composição de contexto. Separar claramente ilustração conceitual de captura real. A proposta escolhida orientará luz, nível de detalhe e cores dos demais elementos.

A [prévia Sunbird da PR #5](https://github.com/pitinga/game-river-raid/pull/5) é um estudo anterior, sem aprovação artística. Pode entrar na comparação como uma opção. Nenhum código ou recurso dessa branch integra a base do plano. Se houver escolha pelo estudo, revisar a solução sobre a base pós-M3 antes de reutilizar qualquer parte.

### Fase 2 — Objetos, cenário e interface

**GOAL-002** — Permitir substituir ou retirar cada componente isoladamente. Todos os itens abaixo estão planejados. Executar na ordem proposta, começando após o aceite de 01B. Cada linha depende do aceite da anterior.

| ID | Componente | Evidência específica de aceite |
|---|---|---|
| M4-02 | Depósito de combustível | Reconhecível em movimento. Conferir estado intacto, abastecimento e remoção, com leitura do indicador e alertas preservados. |
| M4-03 | Embarcação | Conferir orientações, escalas disponíveis e recorte na entrada e saída do campo. |
| M4-04 | Helicóptero | Conferir as duas direções e fases do rotor sem deslocamento do corpo. |
| M4-05 | Jato adversário | Distinguir do avião do jogador nas duas direções, inclusive em cruzamentos e nas bordas. |
| M4-06 | Casas | Verificar ancoragem em terra, variantes de largura e recorte durante a rolagem. |
| M4-07 | Ponte e estrada | Conferir alinhamento com as margens e transição entre ponte íntegra e passagem aberta. |
| M4-08 | Rio | Testar movimento contínuo, ausência de emendas e contraste de todos os elementos anteriores sobre a nova água. |
| M4-09 | Terreno, margens e ilhas | Separar desenho de margem e preenchimento. Conferir curvas, canais estreitos, ilhas e união entre seções, sem deslocar limites visíveis. |
| M4-10 | Efeitos visuais | Revisar separadamente projeção do disparo, impactos, efeito da ponte e perda do avião. Cada efeito usa a fase existente e termina sem resíduos. |
| M4-11 | HUD e mensagens | Revisar separadamente medidor, pontuação, vidas e sobreposições. Validar 32 níveis de combustível, alerta baixo, pausa, fim de partida e reinício. Manter a área de jogo livre de avisos adicionais. |

A sequência prioriza a leitura dos objetos sobre um fundo conhecido. Ao trocar rio e terreno, repetir as comparações com o conjunto já aceito. Nos itens compostos, aplicar o ciclo de aprovação a cada subcomponente.

### Fase 3 — Validação conjunta e homologação

**GOAL-003** — Entregar uma versão identificada, revisada e aprovada em Android.

| ID | Entrega | Critério de saída | Estado |
|---|---|---|---|
| M4-12 | Regressão integrada após M4-11 | Executar a matriz da seção 6 nos dois estilos. Resolver divergências e registrar o parecer independente do Copilot sobre o SHA candidato, sem bloqueios. | Planejado |
| M4-13 | Homologação após M4-12 | Verificar APK privada autorizada, versão, SHA e integridade. Registrar aparelho, resultado dos testes físicos, ressalvas e decisão explícita do proprietário. | Planejado |

**Ciclo de cada componente**

1. Registrar estado de referência, dimensões, poses, sobreposições e restrições. Apresentar alternativas com pequenas variações.
2. Registrar escolha explícita e revisão da proposta. Se houver ajustes, reapresentar antes de programar.
3. Caracterizar Classic. Implementar apenas o módulo aprovado, o teste isolado e a integração mínima. Componentes pendentes continuam em Classic.
4. Comparar a referência, o módulo isolado no Godot e a cena real no mesmo quadro e escala. Identificar SHA, resolução, estado, diferenças e limitações. Manter restrita qualquer evidência com material protegido.
5. Registrar aceite ou correção no histórico do projeto. Na ausência de evidência, marcar **não verificado**. Antes de avançar, atualizar este plano e o [HANDOFF](../../HANDOFF.md).

## 3. Alternativas de composição

- **ALT-001 — Recomendada.** Preservar o caminho Classic completo e compor Remastered por elemento, com os dados visuais da mesma partida. Aplicar cada substituição apenas na região visível de sua camada. Usar a versão Classic do elemento enquanto não houver módulo aprovado.
- **ALT-002 — Descartada.** Uma textura da tela inteira impede revisão independente e dificulta adaptação a outras proporções. Uma segunda simulação criaria risco de divergência ao alternar.

## 4. Dependências e ponto de partida

- **DEP-001** — [PR #4](https://github.com/pitinga/game-river-raid/pull/4) integrada em [develop, df94d4b](https://github.com/pitinga/game-river-raid/commit/df94d4b9dc867cb2102702bb8eb26d45867e4b3b). A homologação física de A6 continua pendente. Registrar esse resultado separadamente antes de atribuir eventuais diferenças de controle à M4.
- **DEP-002** — A base já reconhece a ação `style`, ainda inativa. Habilitá-la somente em M4-01B. Validar que alternar em pausa redesenha o quadro exibido sem executar uma atualização da simulação.
- **DEP-003** — Trabalhar em `feature/m4-remastered` sobre a base integrada. Agrupar verificações de CI por ciclo. Merge, publicação e início da M5 exigem decisões separadas.

## 5. Arquivos e responsabilidades

| ID | Caminho | Responsabilidade prevista |
|---|---|---|
| FILE-001 | `src/classic_screen.gd` | Usar o quadro capturado em `present()` para compor o campo. Preservar a fase atual de cada valor do HUD. |
| FILE-002 | `src/rendering/classic_field_raster.gd` | Manter a renderização Classic como referência intacta. Respeitar a ordem de fundo, terreno, objetos, jogador e disparo. |
| FILE-003 | `src/rendering/remastered/` e `assets/remastered/` | Diretórios propostos para módulos e recursos próprios por componente. Criar conforme a aprovação de cada item. |
| FILE-004 | `src/controls/adaptive_game_screen.gd` e `src/controls/adaptive_renderer.gd` | Conectar o seletor e indicar a ação disponível sem alterar gestos ou geometria. |
| FILE-005 | `tests/` e `docs/specifications/visual/` | Guardar casos de teste e contratos visuais aprovados. Identificar evidências pelo componente e revisão. |

## 6. Matriz de verificação

Executar nas futuras revisões de implementação. Registrar o mesmo ambiente, roteiro de entradas, revisão e configurações para referência e candidato.

| ID | Verificação | Resultado exigido |
|---|---|---|
| TEST-001 | Repetir o mesmo roteiro em Classic, Remastered e alternando durante a partida. | Zero diferenças de estado por quadro, incluindo contatos, posições, vidas, combustível, pontuação e eventos de áudio. |
| TEST-002 | Congelar o mesmo quadro e comparar Classic inicial, Remastered e retorno a Classic. Incluir pausa, bordas, sobreposições e teste negativo com um pixel indevido. | Retorno idêntico byte a byte. No modo melhorado, só podem mudar as regiões aprovadas e o indicador do seletor. O teste negativo precisa detectar o erro. |
| TEST-003 | Comparar módulos isolados com a composição real. Verificar máscaras e ordem de desenho independentemente do módulo testado. | Zero deslocamento ou mudança na ocupação lógica. Nenhum elemento de fundo encobre o primeiro plano. Arte Remastered corresponde à proposta aprovada. |
| TEST-004 | Aplicar as oito resoluções da [matriz M3](../specifications/visual/m3-visual-validation-matrix.md), com controles normais e invertidos, áreas seguras e recortes. | Painel 4:3 e layout A6 preservados, sem cortes novos. Testar toque simultâneo, pausa, confirmação de reset, suspensão e retorno. |
| TEST-005 | No mesmo Android, alternar a ordem dos testes. Após aquecimento, medir três execuções de 60 s por estilo com o mesmo roteiro. Registrar p95 de tempo de quadro, memória e travamentos. | Em tela de 60 Hz, propõe-se p95 de até 16,7 ms, sem travamentos ou crescimento contínuo de memória. Se a base já exceder a meta, documentar a diferença e revisar o limite antes do aceite. |
| TEST-006 | Fazer revisão independente e ensaio físico com APK privada do candidato. | CI aprovado, parecer sem bloqueios, leitura em movimento e controles confirmados no aparelho, com aceite explícito do proprietário. |

Comandos existentes para iniciar a verificação no ambiente configurado do projeto. Para a captura GL, usar um caminho de saída novo a cada execução.

```bash
godot --headless --path . --editor --import --quit
python3 tests/test_architecture_boundaries.py
godot --headless --path . --script res://tests/test_classic_screen.gd
godot --headless --path . --script res://tests/test_m3_gestures.gd
godot --path . --rendering-method gl_compatibility --script res://tests/capture_classic_screen.gd -- /tmp/m4-classic-01
```

Esses comandos verificam a base. A comparação entre estilos, o isolamento de cada módulo e as medições em Android precisam de evidências adicionais durante a implementação.

## 7. Riscos e reversão

- **RISK-001** — Uma pintura sobre o campo pronto pode encobrir objetos. Quando houver sobreposição, compor por ordem de visibilidade e validar a máscara do primeiro plano. Se falhar, retirar o módulo e retestar a apresentação anterior.
- **RISK-002** — Usar o estado do próximo quadro pode deslocar a arte ao pausar. Comparar o quadro de exibição antes e depois de alternar e bloquear o avanço se houver diferença.
- **RISK-003** — Uma falha no seletor ou perda de desempenho pode afetar a sessão inteira. Restaurar Classic como único caminho ativo, manter a partida e repetir a regressão da base. Corrigir na branch de trabalho sem reescrever o histórico.

## 8. Referências do projeto

[Roadmap](../../ROADMAP.md) · [Calibração dimensional](../specifications/dimensional-calibration.md) · [Plano dos controles M3](feature-adaptive-controls-m3-v1.md) · [Matriz visual](../specifications/visual/m3-visual-validation-matrix.md) · [Governança](../../AGENTS.md)
