# Identidade de instalação e distribuição de avaliação

## ID-01 — nome de exibição
Nome aprovado: **RIVER RΛID**. O caractere Λ é U+039B (Lambda grego maiúsculo), não A ASCII.
Decisão original: [DISPLAY-NAMES.md, 24/11/2026; reafirmação 07/12/2026](https://github.com/pitinga/game-retro-arcade-mobile/blob/d22a2d4efb93f2d0ec3ad8d8f814609c3021b492/docs/DISPLAY-NAMES.md).
Configurar `application/config/name` em project.godot e `package/name` no preset Android. Manter package ID, versão, engine, gameplay, arte do jogo, controles, saves e assinatura inalterados.
A semelhança com a marca original continua sujeita a revisão jurídica; autorização de distribuição comercial não presumida.

## ID-02 — propostas de ícone (seleção concluída)
Propostas independentes; não são ícones finais nem assets de produção. Sem tipografia dentro do ícone, sem logos de terceiros, sem reprodução da capa original. Avião amarelo próprio e rio azul com margens verdes como elementos comuns. Silhueta reconhecível a 48px, centro protegido para recortes de launcher circular/arredondado, contraste alto.

| ID | Direção visual |
|---|---|
| I01 | Pixel art clássica, avião visto de cima e rio sinuoso. |
| I02 | Arcade neon, rio azul elétrico e contorno dourado. |
| I03 | Emblema vetorial minimalista, avião dourado sobre rio azul. |
| I04 | Diorama 3D estilizado com margens em relevo e avião amarelo. |
| I05 | Ilustração retrô de pôster, curvas de rio e silhueta de avião. |
| I06 | Pixel art moderna com luz e sombras, ponte discreta ao fundo. |
| I07 | Insígnia aeronáutica circular, rio e avião centralizados. |
| I08 | Vetorial geométrico, rio em zigue-zague e avião triangular. |
| I09 | Vista aérea estilizada com composição dinâmica e reflexos d'água. |
| I10 | Arcade premium, avião dourado em perspectiva sobre rio e cânion verde. |

Após escolha explícita (ID-03), criar assets Android adaptativos, ícone legado e monocromático; verificar no launcher real. Preservar M3-A5; não iniciar M4 neste ciclo. Referências de disciplina: GodotPrompter mobile/responsive, Awesome Gamedev game-ui-ux, catálogo Awesome AI-Built Games (Space Defenders / ClaudeSpace, apenas referências de gênero, sem reutilização de arte).

## ID-03 — escolha I24
Proprietário selecionou explicitamente I24 na prancha corrigida I21–I30. Arte quadrada 1024×1024 RGB PNG, sem numeração incorporada, cantos não recortados. Avião amarelo com asas em seta e faixas vermelhas, rio azul sinuoso, ponte de três pilares, barco vermelho e helicóptero. Preservar exatamente esta arte como fonte; não regenerar ou substituir por outra opção com o mesmo código. SHA-256 do original: `cd06d64b0d3ef6d19cd743dc871ab5e039b97873c367a0fa91e756e7e9cd12df` (1.395.323 bytes). Git blob esperado `d60cc46d50898133c70adc01a14331c56535aa77`. Original e derivados transferidos via GitHubBinaryTransfer, com reconstrução SHA-256 e Git blob ID conferidos. Configuração de launcher candidata: [assets/branding](../../../assets/branding/README.md), original 1024×1024, camadas adaptativas 432×432 com composição central protegida e silhueta monocromática opcional. Read-back imutável antes de publicar o ref; exportação e validação do launcher real pendentes.

## Próximas etapas
- ID-03: configuração implementada; CI 49449477791/49449477794 PASS, exportação e verificação física do launcher pendentes.
- ID-04/05: implementação e testes candidatos, ver contrato abaixo.
- ID-06: revisão independente de segurança.
- ID-07: APK privada para avaliadores, após gates. Nenhuma publicação em loja ou liberação comercial.

## ID-04/05 — Evaluation Build offline (contrato)
- Android normal (`Android`, sem feature evaluation) permanece irrestrito com stamp RELEASE zerado. Preset `Android Evaluation` acrescenta feature evaluation, mesmo package ID, nome e ícone; sem permissões novas. A feature sem stamp válido bloqueia; stamp EVALUATION é exigido mesmo se a feature for omitida. Nenhuma alteração ao motor/HUD/áudio original.
- Gerar imediatamente antes de import/export, em checkout descartável privado: `python3 scripts/prepare_evaluation_build.py --build-type EVALUATION --evaluation-days 30`. UTC em segundos, expiração = build + 30×86400, prazo desde build e não instalação; sem relógio de teste no CLI. O preset deve ser `Android Evaluation`; para RELEASE executar `--build-type RELEASE` e usar `Android`. Não versionar stamp datado. ID-07 deve integrar o comando no workflow privado e validar o artefato real.
- Gate: checar antes de iniciar motor/áudio, a cada 1 segundo mesmo pausado, ao perder/retomar foco, background/resume e shutdown. Limite exato inclusivo. Tempo efetivo máximo de UTC, high-water e relógio monotônico durante sessão. Tolerância de 5 segundos a pequenos ajustes; retrocesso maior ou relógio congelado bloqueia. Último valor válido em user://evaluation-clock-v1, persistência atômica (tmp + rename + readback) a cada 5 segundos e nos eventos de ciclo de vida; expiração persistida imediatamente. Dados inválidos, falha de armazenamento ou stamp inválido bloqueiam; sem rede. Aviso em inglês, parar input/simulação/áudio, reset não desbloqueia, Back/close mantém encerramento normal.
- Limites: proteção de avaliação informal, não DRM. Apagar/restaurar dados, modificar APK ou iniciar offline com data falsa dentro da janela pode contornar; desligamento abrupto pode perder até 5 segundos de checkpoint. Relógio muito adiantado pode consumir o prazo; erro de relógio corrigido pode permitir relançamento antes da expiração, mas não desfaz high-water de expiração persistido. Não exigir Internet nem coletar identificadores.
- ID-05: testes de stamp/presets em Python, política/armazenamento e screen real em GDScript com relógio injetado somente pelo teste; limites, instalação tardia, retrocesso em sessão/relaunch, congelamento, falhas de dados, RELEASE, falha fechada, input/reset/resume, áudio. CI candidato pendente; teste em Android real e auditoria ID-06/07 pendentes. Tolerância de 5 segundos, intervalo de persistência e preset separado são escolhas de implementação, não exigências explicitamente aprovadas.

### ID-06 — revisão e correção LOW
[Revisão independente c1b689a](https://github.com/pitinga/game-river-raid/pull/4#issuecomment-7721983336): sem bloqueios; ambos CI PASS, 45 verificações. Mensagem passa a usar duração efetiva validada (30 por padrão, outros valores configuráveis); sete assertions adicionais. Revalidação do candidato e re-review antes de ID-07. Não muda a política de expiração.
