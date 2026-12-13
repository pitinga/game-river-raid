# M2-03 — revisão estrutural 2026-12-13

Base: 3b5425e2e74aec81f7230272f184cc71d1886a88; checkpoint original c67474e07a091770a92158a8c8b64d0b1caa28e0. Escopo: código GDScript do produto e testes/CI respectivos; sem alteração intencional de mecânicas, controles, arte, escala, assets, Android ou treinamento. GodotPrompter component-system, scene-organization, gdscript-patterns, godot-code-review; Trail of Bits audit-context-building/code-improver; Superpowers receiving-code-review, writing-plans, test-driven-development, verification-before-completion consultados. Revisão inline, não revisão externa independente.

| ID | Achado verificável | Tratamento |
|---|---|---|
| CC01 | screen.gd concentrava geometria, hit testing, input, feedback e pintura | Geometria/hit testing puro e renderer de controles separados; screen preserva API e coordena entrada/sessão |
| CC02 | model.step() combinava movimento, tiro, contatos/combustível e checkpoint | Métodos coesos nomeados, mesma ordem e aritmética; remover variável before não utilizada |
| CC03 | HUD/overlay recebiam o modelo inteiro | Recebem somente valores necessários; fixtures usam mesma API |
| CC04 | CI anterior provava execução, não equivalência | Caracterização diferencial contra tag: 2226 snapshots e 18 capturas (6 cenários × 3 tamanhos); comparação exata no mesmo runner |
| CC05 | upload-artifact Node20 depreciado | v7.0.2 fixada por SHA cf430e030ddbb5b0abf93d22962f4752f3646cd9; action.yml declara node24 |
| CC06 | Renderers ainda têm dimensões legadas e cores provisórias; modelo usa dicionários e chaves string | Não alterar arte/hitboxes nesta revisão; calibração e contratos de estados na M2-03/04, extração do gerador de terreno/objetos e tipos de domínio quando necessário em M2-06 |
| CC07 | Input Map, safe-area, layout e ergonomia ainda limitados | M3, sem substituir comportamento aprovado M1 por arquitetura especulativa |

Arquitetura: screen → control_layout/controls_renderer, model e game_renderer. Model não depende de screen/render. GameRenderer compõe módulos; HUD e overlay recebem valores explícitos. Modelo step orquestra fases determinísticas. Sem autoload, ECS, herança profunda, factories ou sistema de eventos prematuro. Manter APIs existentes durante refatoração. Critério: CI anterior mais testes diferenciais e fixtures; não confundir com homologação do jogo original. Testes de caracterização preparados antes da extração no mesmo ciclo; execução red/green separada não realizada, comparação baseline/candidato é gate desta refatoração. Resultados pendentes até CI. Próxima revisão: investigar divergências reais e fechar geometria nativa; não ampliar escopo sem evidência.

## Resultado inicial e investigação

CI 49117990669: todos os testes existentes e cmp dos 2.226 estados passaram; primeira comparação PNG falhou em 1280x720-bridge_open.png. Diferença de arredondamento em Vector2 reproduzida numericamente, causa visual ainda não comprovada. Preservar aritmética do checkpoint em funções centralizadas; comparar RGBA decodificado exatamente, sem tolerância, emitir diagnóstico por imagem e armazenar pares se falhar. Não avançar à fidelidade visual até validar.

## Encerramento da regressão estrutural

CI 49118396138 SUCCESS, 2.226 estados JSON idênticos, 18/18 capturas RGBA idênticas, 14 fixtures; falhas 0 em modelo, controles e escala. A alteração do cálculo e a comparação de pixels decodificados passaram; causa isolada da primeira divergência PNG não pode ser provada retroativamente sem o par original. Node24 sem warning de depreciação; V-Sync virtual não suportado. Gate estrutural aprovado no escopo testado.
