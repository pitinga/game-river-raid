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
- ID-03: configuração candidata implementada; CI, exportação e verificação física do launcher pendentes.
- ID-04: implementação Evaluation Build, prazo de 30 dias UTC desde build, offline, com limitações de relógio local.
- ID-05: testes de validade.
- ID-06: revisão independente de segurança.
- ID-07: APK privada para avaliadores, após gates. Nenhuma publicação em loja ou liberação comercial.
