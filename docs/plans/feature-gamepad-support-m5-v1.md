---
goal: "M5 — Suporte a joystick físico Bluetooth/USB"
version: "1.0"
date_created: "2026-12-15"
last_updated: "2026-12-15"
owner: "pitinga"
status: Planned
tags: [feature, M5, gamepad, android, controls]
---

# M5 — Suporte a joystick físico

Plano registrado a pedido do proprietário em 2026-12-15. Somente planejamento; não iniciar implementação sem autorização após M4. A versão atualmente em avaliação possui entrada touchscreen, teclado e mouse; não mapeia gamepads explicitamente.

## 1. Requisitos e restrições
- **REQ-001**: utilizar suporte nativo a gamepads do Android/Godot e InputMap; aceitar controles Bluetooth e USB reconhecidos pelo sistema, sem drivers ou bibliotecas adicionais.
- **REQ-002**: manter comandos digitais -1/0/+1 de direção e aceleração e disparo booleano. Analógico esquerdo com zona morta atua como direcional digital; preservar comportamento Atari.
- **REQ-003**: alternância automática entre touchscreen e joystick; ocultar controles virtuais no modo joystick, manter painel 4:3 sem alteração de HUD/física; indicador discreto de conexão. Interface visual final sujeita à aprovação do proprietário.
- **REQ-004**: desconexão durante partida pausa, limpa entradas mantidas e restaura touchscreen; reconexão não retoma automaticamente a partida.
- **CON-001**: preservar modos Classic/Remastered, controles existentes, confirmação de reset e bloqueio EVALUATION/RELEASE. Sem alteração de motor, velocidade, renderização do jogo ou dependências.
- **SEC-001**: nenhum acesso à rede ou permissão Bluetooth específica do aplicativo para conectar/parear por conta própria; usar dispositivos já reconhecidos pelo sistema. Nenhuma publicação ou build público.

### Mapeamento proposto

| Ação | Controle físico |
|---|---|
| Mover avião | Analógico esquerdo ou D-pad, horizontal |
| Acelerar | Direcional para cima |
| Desacelerar | Direcional para baixo |
| Disparar | A (Xbox) / X (PlayStation) |
| Disparar alternativo | RT / R2 |
| Pausar | Start / Options |
| Confirmar | A / X |
| Cancelar | B / Círculo |

Confirmar/cancelar são contextuais aos menus e diálogos existentes; não disparar ou reiniciar inadvertidamente nesses estados. Compatibilidade real com controles genéricos não presumida.

## 2. Etapas
| ID | Atividade | Complexidade | Aceite | Status |
|---|---|---|---|---|
| JOY-01 | Detecção automática do controle | Baixa | Conexão inicial e hotplug identificados pelo Godot; dispositivo reconhecido | Planejado |
| JOY-02 | Mapeamento de botões e direcionais | Baixa | Ações propostas, sem alteração do motor; menus contextuais | Planejado |
| JOY-03 | Ajuste da zona morta do analógico | Baixa | Centro neutro, sem drift, comandos digitais e diagonais coerentes | Planejado |
| JOY-04 | Alternância automática da interface | Média | Controles virtuais ocultos no modo joystick; 4:3 e área segura preservados; touchscreen disponível sem joystick | Planejado |
| JOY-05 | Desconexão e reconexão | Baixa | Pausa segura, limpeza de estado, retorno do touchscreen; reconexão sem retomada involuntária | Planejado |
| JOY-06 | Testes automatizados e físicos | Média | CI, revisão independente e APK privada; homologação Android com controle físico | Planejado |

## 3. Alternativas
- **ALT-001**: drivers/plugins externos — evitar; suporte nativo é preferido.
- **ALT-002**: movimento proporcional pelo analógico — não adotar; preservação dos comandos originais digitais.
- **ALT-003**: manter controles virtuais sempre visíveis — alternativa caso a proposta automática não seja aprovada na revisão visual.

## 4. Dependências
- **DEP-001**: M3 e M4 concluídas/homologadas; autorização específica para iniciar M5.
- **DEP-002**: compatibilidade da versão Godot/Android usada na M5; consultar documentação oficial de InputMap e eventos de gamepad no início.
- **DEP-003**: pelo menos um controle físico reconhecido no Android para teste; idealmente Xbox, PlayStation e genérico, Bluetooth/USB conforme disponíveis.

## 5. Arquivos previstos (confirmar no HEAD da M5)
- **FILE-001**: project.godot — ações InputMap.
- **FILE-002**: src/controls/ — adaptador de gamepad e integração com shell de entrada/layout existente; não alterar domínio.
- **FILE-003**: tests/ — casos de mapeamento, zona morta, hotplug, mudança de modo e regressão.
- **FILE-004**: docs/specifications/visual/ — contrato de interface quando aprovado.

## 6. Testes e aceite
- **TEST-001**: comandos equivalentes de toque, teclado e joystick produzem as mesmas entradas digitais por tick e o mesmo estado lógico.
- **TEST-002**: zonas mortas, eixos, diagonais, gatilhos e botões; ausência de entradas presas ou duplicadas.
- **TEST-003**: conexão antes/depois de iniciar, desconexão durante disparo/movimento, pausa, reconexão, confirmação/cancelamento, múltiplos dispositivos e perda de foco.
- **TEST-004**: capturas reais nos modos touchscreen/joystick, 16:9 e 20:9, área segura, painel 4:3, estilos Classic/Remastered.
- **TEST-005**: proteção EVALUATION não pode ser contornada pelo gamepad; RELEASE permanece irrestrita.
- **TEST-006**: revisão Copilot no SHA exato, regressões existentes e APK privada para homologação física do proprietário. Eventos sintéticos não substituem teste real.

## 7. Riscos e premissas
- **RISK-001**: mapeamentos genéricos variam por modelo/firmware; validar dispositivos reais e documentar compatibilidade, sem prometer universalidade.
- **RISK-002**: drift, ruído e conflito de entradas simultâneas; calibrar zona morta e definir arbitragem no início da implementação.
- **RISK-003**: hotplug/foco pode deixar comando mantido; limpar estado e pausar com testes negativos.
- **RISK-004**: mudança de interface pode afetar ergonomia; aprovar proposta visual antes de alterar e manter rollback pelo baseline homologado.
- **ASSUMPTION-001**: proposta registrada, parâmetros exatos de zona morta, seleção entre múltiplos controles e visual definitivo ainda não decididos.

## 8. Referências
- [Plano M3](feature-adaptive-controls-m3-v1.md)
- [Roadmap](../../ROADMAP.md)
- [Identidade e avaliação](../specifications/visual/app-identity.md)
- [Godot — controllers, gamepads and joysticks](https://docs.godotengine.org/en/stable/tutorials/inputs/controllers_gamepads_joysticks.html)

Nenhuma tarefa JOY foi implementada ou testada nesta etapa. Não antecipar M5.
