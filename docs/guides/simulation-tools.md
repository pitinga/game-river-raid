# Ferramentas locais de simulação e captura

Contrato v1, exclusivamente para QA/desenvolvimento do produto. Godot 4.7.2, sem dependência adicional no APK, sem serviço de rede, sem nova busca de trajetória. A simulação usa a mesma instância do Model que o jogo e os mesmos renderizadores do Screen. Posição visual padrão 148,5 autorizada pelo proprietário; a comparação estrutural fixa 141 explicitamente. view_projection.gd isola a âncora da câmera; Screen.player_screen_y e Session.observe(anchor) permitem variar a apresentação, sem alterar mundo, colisões, projétil ou geração. Referência ~148,5 (±1) aplicada; alterações físicas, se necessárias por evidência independente, somente M2-06. Nenhum acesso a ROM ou mídia histórica.

## Interface

Trace JSON: version=1, seed inteiro 0..2147483647, commands (lista de objetos com ticks inteiros positivos, steer e throttle em [-1,1], fire booleano). Limites: 10.000 comandos, 360.000 frames por execução, 1 MiB de entrada, 3.600 capturas. O total de frames de entrada é independente do tick do modelo após game over. Sem alteração artificial de combustível, posição, pontuação ou inimigos. Reset por nova execução/seed, sem carregar estados arbitrários. O formato em lote é compatível com Python/PowerShell, agentes de visão, OpenCV, FFmpeg e futuros adaptadores Gymnasium; integração interativa step/observe persistente, snapshots/restauração e interface Gymnasium ainda não implementados.

Execução rápida sem gráficos (PowerShell 7 ou Bash; diretório de saída novo):
```powershell
godot --headless --path . --script res://scripts/simulation/run.gd -- tests/fixtures/simulation-demo.json out-sim
```
Execução gráfica real para capturar 30 fps (stride 2; stride 1 para 60 fps; 60 deve ser divisível pelo stride):
```powershell
godot --path . --rendering-method gl_compatibility --audio-driver Dummy --script res://scripts/simulation/run.gd -- tests/fixtures/simulation-demo.json out-video 2
ffmpeg -framerate 30 -i out-video/frames/%06d.png -c:v libx264 -pix_fmt yuv420p out-video/gameplay.mp4
```
Em Linux CI, executar Godot gráfico via Xvfb/software GL. A CI instala FFmpeg via apt se ffmpeg ou ffprobe estiverem ausentes e verifica libx264 antes de executar. A importação inicial do projeto continua necessária. O vídeo é de produto, silencioso até implementação sonora M2-05. Cada frame de vídeo representa o estado ANTES da ação de índice correspondente, começando em zero; final.png é o estado após todas as ações. Para exportação de duração exata, usar total de ticks múltiplo do stride. Observações JSONL contêm estado inicial e estado após cada ação individual: frame, tick, seed, distância, x/y lógico, velocidade, combustível, pontuação, vidas, setor, objetos visíveis, rio/ilhas amostrados a cada 4 linhas, projétil. As coordenadas são observações de produto, não hitboxes completas nem previsão de trajetórias. Manifesto somente ao concluir com sucesso. Logs e imagens podem ser analisados por ferramentas externas autorizadas; não incluir segredos ou material original.

## Validação

Teste unitário compara sessão com Model direto, repetição determinística, rejeição de entrada inválida e reset. CI executa trace headless e gráfico, compara JSONL byte a byte, verifica 121 linhas, 60 quadros PNG e final PNG, codifica MP4 com FFmpeg e verifica quantidade de quadros via ffprobe. Não alegar execução até resultado real. As capturas independentes de cada elemento continuam em tests/capture_render_fixture.gd. Não executar busca/treinamento novo neste ciclo.

## Importação dos comandos originais (QA)
Com Python 3, converter o trace privado ALE 0.12.1 (pares [ação, quadros]) sem modificar a origem:

```powershell
python scripts/simulation/convert_ale_trace.py <input-trace.json> <novo-trace.json> --expected-frames 34733
```

O adaptador valida as 18 ações, preserva segmentos e duração, usa seed clássica 0xA814 por padrão e rejeita sobrescrita. A semente tem significado diferente no modelo provisório. Converter entradas não prova paridade ou alinhamento do primeiro quadro. O limite de 3600 capturas não cobre replay integral; desenvolver comparação em fluxo. Ver [contrato de replay](../specifications/classic-replay-parity.md).
