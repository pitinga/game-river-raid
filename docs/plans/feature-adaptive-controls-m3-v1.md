---
goal: "Melhorar ergonomia touch, layout adaptativo, acabamento lateral e seleção de apresentação sem alterar a M2 homologada"
version: "1.0"
date_created: "2026-12-14"
last_updated: "2026-12-14"
owner: "Desenvolvedor do projeto"
status: In progress
tags: [M3, controls, touch, responsive, presentation, godot]
---

# M3 — Controles e interface adaptativa

## Introduction

Baseline de produção homologado pelo proprietário em 2026-12-14: 5f0bda291030a7de364cd19024a0426a0cc4c1ea, CI 49329014413 SUCCESS e Copilot NO BLOCKING FINDINGS. Complementa, não substitui, o [plano específico do direcional](feature-directional-controls-m3-v1.md). Escopo solicitado pelo proprietário: tamanho e posição de pausa, reset e demais auxiliares; seletor entre estilo clássico e visual moderno; corrigir interrupção das faixas coloridas observada na captura enviada (fragmento amarelo junto ao disparo e término abrupto de faixas). A imagem não é um arquivo de implementação e não é republicada. Revisão do código atual: controls_renderer.gd recorta dois painéis da imagem P02 completa e encobre a etiqueta de conceito com outro recorte; render_scale.gd e game_screen.gd escalam e centralizam canvas 16:9; control_layout.gd usa centros e elipses fixos, AUX_RADII=(25,26), FIRE_RADII=(69,70), zona morta 24 unidades. O uso de recortes é uma causa provável da descontinuidade, a confirmar com capturas. Nenhum código alterado nesta revisão do plano.

## 1. Requirements & Constraints

- REQ-001: layout adaptativo 4:3 para o painel central integral (campo + HUD), 60/40 do espaço lateral restante, normal e invertido; referência M1 1920x1080 permanece imutável. Em área útil W×H, largura do jogo=4H/3, excedente dividido 60/40 com arredondamento consistente e soma exata. Se área útil estreita não comportar controles, estudar fallback com redução uniforme sem sobreposição; não sacrificar segurança/ergonomia. Considerar recortes, navegação e rotação, sem barras laterais evitáveis.
- REQ-002: separar fundo, decoração, logotipo e elementos de comando em recursos próprios. Faixas amarelo/laranja/vermelho com traçado e inclinação contínuos, terminação deliberada no limite do painel, sem triângulo residual, corte de imagem, costura ou mudança de espessura. Preservar identidade visual até aprovação de novo desenho. Não esticar botão; área de toque e visual compartilham layout.
- REQ-003: direcional conforme DIR-01..DIR-12 do plano específico; gesto relativo com âncora dinâmica por dedo, neutro no toque, captura ampla, prioridade horizontal, reversão sem soltar, multitouch, cancelamento, feedback. M2 usa comandos digitais -1/0/+1; não introduzir entrada analógica ou mudar física. Calibrar zona morta e histerese em testes, sem assumir número definitivo.
- REQ-004: disparo com área confortável, visual e hitbox coerentes, manter disparo enquanto pressionado, não roubar gesto direcional. Ajustar posição, dimensões e feedback conforme protótipos aprovados e playtest; preservar regra de disparo original.
- REQ-005: reorganizar pausa/retomar, reset, inversão e novo seletor; ampliar áreas de toque sem colisão, espaçar para evitar acionamento involuntário, manter símbolos legíveis em inglês e consistência de estado. Pausa alterna ícone pause/play (P01 aprovado); reset usa power (R04 aprovado, reinicia a partida e não fecha a aplicação) e requer confirmação explícita (aprovada em 2026-12-14); cancelar preserva a partida; inversão usa gamepad-2 (S07 aprovado), troca painéis e limpa gesto, sem inverter significado. Adotar M3-A V2 aprovado: coluna única estreita, grade 2×2 larga, dimensões e ícones conforme especificação.
- REQ-006: seletor de apresentação, nomenclatura CLASSIC / REMASTERED aprovada pelo proprietário em 2026-12-14, não seletor de dificuldade nem dois jogos. M3 define posição/ícone, interface e estado somente visual. Botão único mostra o modo de destino, não o modo atual (decisão aprovada): Classic mostra Remastered e Remastered mostra Classic; M04 TV CRT para o destino Classic, ícone M33 (monitor de tela plana com FX) aprovado para o destino Remastered. Até M4: CLASSIC ativo e REMASTERED explicitamente indisponível até M4 implementar e homologar seu renderizador. Não oferecer mudança falsa nem iniciar arte M4. M4 habilita troca de apresentação sem reset/reseed, perda de score, vidas, combustível, posição, progresso ou alteração de tempo/colisão. Preferência local de estilo a persistir quando disponível; fallback CLASSIC. Decisão aprovada em 2026-12-14: alternar a qualquer momento, durante a partida ou pausado, sem pausa forçada ou alteração do estado.
- CON-001: motor clássico, ticks 60 Hz, RNG, ocupação/colisão, movimento, HUD, PCM e regras M2 preservados; replay com mesma sequência digital produz estado idêntico. A arte central moderna, HUD moderno e sons modernos ficam fora da M3.
- CON-002: um layout calculado compartilhado por desenho e hit-testing; evitar coordenadas duplicadas e estado de apresentação no domínio. Manter legado apenas como baseline isolado de QA. Sem novas dependências, alteração de runtime, publicação ou treinamento.
- CON-003: referência M3-A V2, confirmação do reset e alternância a qualquer momento aprovadas; implementar dentro desse escopo. Calibração física e validação visual real permanecem pendentes; não realizar redesign adicional sem aprovação.

## 2. Implementation Steps

| Task | Description | Completed | Date |
|---|---|---|---|
| M3-01 | Em andamento: baseline de código medido e [propostas A/B V2 com ícones aprovados documentadas](../specifications/visual/m3-01-layout-proposal.md); M3-A V2 aprovado; faltam implementação da geometria, captura real e teste de área segura. | No | |
| M3-02 | Criar composição lateral independente, fundo e faixas contínuas por geometria/recursos, eliminar fragmento, emendas e recortes P02 runtime. Preservar desenho aprovado. | No | |
| M3-03 | Implementar gesto relativo e captura ampliada segundo plano DIR; regressão neutro, reversão, eixos, diagonais, propriedade de dedo e limpeza. | No | |
| M3-04 | Propor/calibrar tamanho e posição de disparo, separar hitbox e aparência sem divergência, testar disparo simultâneo com direção e pausa/cancelamento. | No | |
| M3-05 | Implementar/calibrar M3-A V2 e confirmação de reset aprovados; testar toques, símbolos, inversão e zonas seguras. | No | |
| M3-06 | Adicionar seletor de apresentação à interface compartilhada, sem arte M4; CLASSIC disponível, REMASTERED indisponível de modo explícito; definir interface para futuros estilos e invariância de estado. | No | |
| M3-07 | Integrar shell, layout, input e renderer; executar regressões da M2 e testes visuais/funcionais em múltiplas resoluções e estados. | No | |
| M3-08 | Comparar capturas reais à referência visual aprovada, parecer efetivo Copilot, tratar bloqueios, exportar APK privada do SHA aprovado e obter aceite físico. | No | |

Referência dimensional sem insets, com altura 1080: 1920→288+1440+192; 2340→540+1440+360; 2400→576+1440+384; 2520→648+1440+432. Em layout invertido, trocar as duas larguras e os painéis sem espelhar textos ou símbolos. Dimensões M3-A V2 aprovadas como referência de implementação, sujeitas à validação física; não implica aprovação de redesign adicional.

## 3. Alternatives

- ALT-001: recorte de imagem integral P02 (atual) — rejeitado para layout adaptativo; referência preservada.
- ALT-002: recursos de componentes e traçado contínuo de decoração — recomendado; acabamento visual a aprovar.
- ALT-003: CLASSIC / REMASTERED — escolha definitiva do proprietário em 2026-12-14, pela familiaridade da comunidade gamer. Demais alternativas descartadas.
- ALT-004: troca a qualquer momento aprovada; opção somente pausado descartada. Não reiniciar nem pausar forçadamente o jogo.

## 4. Dependencies

- DEP-001: M2 homologada; concluída.
- DEP-002: aprovação M3-A V2 e decisões dos auxiliares; concluída. Validação física e comparação visual real pendentes.
- DEP-003: CI público, Copilot, APK privada e validação Android física após implementação.
- DEP-004: renderizador visual moderno real é M4; só habilitar REMASTERED após disponibilidade e aceite.

## 5. Files

- FILE-001: src/p02_layout.gd e src/rendering/render_scale.gd — preservar contrato P02 histórico; layout responsivo separado ou extensão mínima da composição.
- FILE-002: src/controls/control_layout.gd, controls_renderer.gd e game_screen.gd — layout compartilhado, gesto, hitboxes, estados e seletor. src/classic_screen.gd apenas na fronteira de apresentação se necessário; não mudar motor.
- FILE-003: assets/controls/ — componentes independentes, originais e com proveniência; manter referência histórica fora do runtime.
- FILE-004: tests/test_controls.gd, tests/test_classic_screen.gd, smoke_classic_application.gd, capturas GL e comparação de replay; preservar regressões existentes.
- FILE-005: ROADMAP.md, HANDOFF.md, plano direcional e referência visual a aprovar.

## 6. Testing

- Matriz detalhada: [128 capturas reais de referência e casos complementares](../specifications/visual/m3-visual-validation-matrix.md); preservar regressão M2. Faixas horizontais na mesma altura em ambos os painéis, ocultas atrás do jogo; avaliar grade 2×2 abaixo das faixas e antes do disparo em 16:9 e maiores.
- TEST-001: verificar soma exata das larguras, proporção 4:3, cobertura e áreas seguras em 1920x1080, 2340x1080, 2400x1080, 2520x1080 e escalas menores; normal e invertido; cenário estreito sem sobreposição.
- TEST-002: capturas GL reais em repouso, direção, disparo, ambos, pause/play, reset, swap e seletor; verificar emendas, recortes, fragmentos, inclinação e continuidade da decoração, escala uniforme de símbolos e ausência de pixels do painel sobre jogo.
- TEST-003: todos os TEST-001..TEST-009 do plano direcional; tocar fora do desenho, inverter sem soltar, diagonal deliberada, ruído vertical, saída do painel e três dedos.
- TEST-004: centros/limites/intervalos entre áreas de toque dos auxiliares e disparo; sem disparo/reset/swap acidental, sem comando preso; testar confirmação e cancelamento do reset, inclusive com gestos ativos; limpeza em pause/reset/suspensão/game over/resize/fechamento.
- TEST-005: CLASSIC inicial; REMASTERED indisponível sem simular sucesso; nenhuma mudança de estado/tick/audio por mera seleção. Na M4, executar equivalência por replay dos dois renderizadores sem alterar estado, alternando durante partida e pausa, sem pausa forçada.
- TEST-006: regressão da M2 (state replay/arquitetura, RGB central e HUD no mesmo estado/escala calibrada, áudio, lifecycle e smoke Android Back/desktop); exigir igualdade de estado com comandos idênticos e evidência de que mudanças visuais se limitam aos painéis.
- TEST-007: CI exato SUCCESS, revisão Copilot sem bloqueio e homologação do proprietário em APK privada. Testar conforto real, precisão, disparo simultâneo, auxiliares, troca/inversão e continuidade em telas largas.

## 7. Risks & Assumptions

- RISK-001: adaptação de tela pode alterar projeção central; comparar conteúdo no espaço lógico e viewport calibrado.
- RISK-002: maior área touch pode sobrepor ações; testar regiões disjuntas e propriedade por dedo.
- RISK-003: faixas podem criar novas emendas por recorte/arredondamento; usar geometria única por painel e testar extremos.
- RISK-004: seletor pode ser confundido com funcionalidade pronta; desabilitar/apresentar estado explícito até M4; nenhum placeholder enganoso.
- RISK-005: mudanças no shell podem afetar lifecycle ou estado; preservar contrato de shutdown M2 e testes.
- Rollback: preservar SHA M2 e APK homologada; reverter apenas mudanças M3 se falha; não descartar evidências ou alterar motor.

## 8. Related Specifications / Further Reading

- [Plano direcional M3](feature-directional-controls-m3-v1.md), [P02](design-controls-m1-v1.md), [Roadmap](../../ROADMAP.md).
- Consultadas skills GodotPrompter 2D Essentials, input-handling e engineering-governance create-implementation-plan (adaptador; fonte upstream verificada).
- Decisões M3-A V2, confirmação de reset e alternância a qualquer momento aprovadas; implementação liberada. Nesta revisão documental não houve alteração de código, execução de testes ou build.

## Implementação inicial (2026-12-14)
Candidato M3-01/02/05/06 implementado em shell separado; grade 2×2 sob faixas, fallback uniforme estreito, confirmação de reset e FX indisponível. Teste geométrico e captura 128 PNGs adicionados. CI e capturas ainda NOT RUN; M3-03 e calibração física pendentes.

## Revisão M3-A2 aprovada
Prevalece sobre distribuição fixa e matriz de 128 imagens: [contrato M3-A2](../specifications/visual/m3-visual-validation-matrix.md). Logo à esquerda, diagonais à direita, posição do jogo invariável no swap; apenas os controles mudam de painel, direcional reduzido proporcionalmente se necessário. Interpolação 60/40, 55/45, 52/48, 50/50 nos pontos aprovados. Seis PNGs, cobertura funcional preservada sem gravar estados adicionais. Validação física e CI novo pendentes.

## M3-A3 (aprovada; substitui A2)
[Contrato vigente](../specifications/visual/m3-a3-adaptive-ergonomics.md): centralização universal, controles 440/342/108 experimentais, contorno translúcido e alvos independentes, direção relativa. Cinco capturas reais; regressões M2 e validação de gestos preservadas. CI e APK física pendentes.


## M3-A4 B — Centralizada (aprovada)
- Grade 2×2: auxiliares Ø96, hitboxes 108×108, distância entre centros 120 em ambos os eixos, folga visual fixa 24, fileiras Y350/Y470. Grupo alinhado ao centro do painel de disparo. Direcional Ø420, disparo Ø220, Y740, decoração e jogo inalterados.
- Exceção explícita: painel lateral normalizado inferior a 240 px (16:10 e alguns insets) usa coluna de quatro Ø84, hitbox 96, centros Y242/350/458/566, mesma folga visual de 24 px. Não encolher gradualmente nem sobrepor auxiliares ao jogo. Decisão de implementação para compatibilidade, sujeita à avaliação visual.
- Disparo mantém alcance horizontal anterior e região inferior; limite inicial Y536 em grade e Y624 em coluna, de forma que auxiliares não acionem disparo. Preservar propriedade do gesto e tolerância abaixo/lateral ao botão. Dez capturas reais no mesmo frame, normal/invertido, manifesto com centros, diâmetros e gaps; geometria e gestos verificados. Copilot solicitado no PR #4 após push. Homologação visual e física ainda pendentes.
