# M2-01 — Fonte original e ambiente de referência

Data: 2026-12-11. Estado: identidade binária **PASS**, aquisição/arquivo restrito concluídos; execução do emulador **NOT RUN**; licença de distribuição **NOT VERIFIED**.

## Identidade da ROM examinada
River Raid (USA), Atari 2600, Activision, Carol Shaw, 1982, NTSC. Catálogo interno Stella 7.0: AX-020, AX-020-04. Arquivo bruto de 4096 bytes; CRC32 c3eb7e1e; MD5 393948436d1f4cc3192410bb918f9724; SHA-1 40329780402f8247f294fe884ffc56cc3da0c62d. SHA-256 calculado a partir dos bytes reais: 4c6842b8af64fc75e599b773821b3e6bee8e5028f5d63414821b0d63f0b2dfe9. Hashes históricos identificam o dump, não sua procedência ou licença.

Fontes consultadas:
- https://git.libretro.com/libretro-assets/libretro-database/-/blob/v1.9.3/metadat/no-intro/Atari%20-%202600.dat
- https://data.spludlow.co.uk/no-intro/no-intro/Atari%20-%20Atari%202600/River%20Raid%20%28USA%29 (catálogo No-Intro 2026-07-28)
- https://github.com/stella-emu/stella/blob/7.0/src/emucore/DefProps.hxx (blob f5d7de9f7b4da9336617dd603f4c3021e41a4ad2; registro exato do MD5 confirmado)
- https://github.com/openai/atari-py/blob/master/atari_py/ale_interface/md5.txt
- https://atariboxed.com/index.php?go=detail&modul_refnumber=2719

## Ambiente e ferramenta
Stella 7.0, release estável publicada 2024-10-05, confirmada como latest no site e API GitHub em 2026-12-11. Windows x64: pacote oficial Stella-7.0c-windows.zip; Linux: DEB oficial para Ubuntu 22.04, compatibilidade com Debian 13 não demonstrada. Não instalar pacote Ubuntu em Debian sem validar dependências. https://stella-emu.github.io/downloads.html ; https://github.com/stella-emu/stella/releases/tag/7.0 ; https://stella-emu.github.io/docs/

Ambiente inspecionado: Debian 13 x86_64, Xvfb e FFmpeg disponíveis; Stella, xdotool, PowerShell e ALE ausentes. Na primeira inspeção não havia ROM candidata; posteriormente foi adquirida e validada em ambiente restrito. Emulador não instalado/executado. Opção de executar no Windows do desenvolvedor com pacote oficial portátil ou em ambiente Linux autorizado compatível. Não transferir ROM para runner público.

## Procedimento de execução após acesso à cópia
1. Confirmar procedência autorizada e direitos de armazenamento/uso. Manter ROM fora do Git público e do APK; arquivo histórico restrito autorizado pelo proprietário. Cartucho oficial e dump autorizado são alternativas; verificar identidade binária mesmo em relançamento. Não assumir que compra autoriza extração/redistribuição. Fonte comercial oficial identificada: https://atari.com/products/river-raid-2600-standard-edition (não é download de ROM, identidade do relançamento não verificada).
2. Executar `python scripts/verify_original_rom.py "<ROM_LOCAL>"`; exit 0 somente se todos os quatro identificadores coincidirem; exit 1 divergência; exit 2 arquivo ausente/inválido. JSON registra SHA-256 quando tamanho correto. O script não prova origem, não copia nem envia bytes. SHA-256 do script local testado: dba5cca6e2adde6a8a25474a013524b055c288d30f48a763b81c1e6c1874084b.
3. Com Stella 7.0 instalado, consultar `stella -rominfo "<ROM_LOCAL>"`, confirmar nome, modo NTSC e propriedades; registrar saída real e versão do executável. Abrir ROM e validar operação, reset, direção e disparo, sem cheats ou turbo.
4. Para snapshots de referência, usar opções documentadas `-ss1x 1 -sssingle 0 -tv.filter 0 -tv.scanlines 0 -tia.correct_aspect 1 -snapsavedir "<PASTA_RESTRITA>"`; preservar captura TIA 1x sem pós-processamento e representação com aspecto correto separadamente. Configuração de áudio, paleta, região, FPS e estado de emulação devem ser registradas. Comandos não executados.
5. Confirmar reprodução e captura de áudio isolada PCM/WAV (FFmpeg ou mecanismo aprovado disponível). Xvfb sozinho não garante captura sonora. Verificar dispositivo/loopback, níveis e sincronização antes de M2-02.
6. Registrar manifesto com identidade, origem, SHA-256, versão e configuração do emulador, prova de execução e diretório restrito. Só concluir M2-01 após execução real demonstrada.

## Testes efetuados
Script local testado com dados sintéticos: CRC32 conhecido, igualdade de fixture, rejeição de hash diferente, CLI arquivo ausente, tamanho 1, tamanho 4096 incorreto e tamanho 4097: 7/7. Posteriormente, os bytes da ROM real foram verificados por CI privada e novamente no ambiente local: 4096 bytes, CRC32, MD5, SHA-1 e SHA-256 coincidentes. Execução do emulador NOT RUN. O script original não foi reexecutado nesta iteração. Não foram coletadas capturas/áudio, nem iniciado M2-02.

## Aquisição — 2026-12-11
ROM USA/NTSC adquirida da Atarimania (catálogo AX-020), com todos os identificadores confirmados; integridade do artefato e do blob rechecadas. Arquivo, manifesto, procedência e checksum arquivados somente em acervo restrito autorizado pelo proprietário. Licença de distribuição não verificada; nenhuma mídia original no repositório público ou APK. Próximo passo: executar Stella 7.0 e preparar captura audiovisual.

## Execução e coleta inicial — 2026-12-11
Stella 7.0, Ubuntu 22.04, Display Format NTSC*, MD5 exato, 5 PNGs distintos 320x228; áudio PCM S16LE estéreo 48kHz 8,992125 s, pico 21801; checksums passaram. Acervo restrito permanente, 17 arquivos e ZIP original. Prova de execução PASS; captura sincronizada calibrada e travessias ainda não verificadas. Próxima coleta: disparo desde antes do reset, 1x com áudio FLAC de PCM verificado, exploração ALE separada. Sem publicação ou alterações da ROM.
