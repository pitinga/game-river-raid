# M2-01 — Fonte original e ambiente de referência

Data: 2026-12-11. Estado: **BLOCKED / NOT VERIFIED** para execução; identificação de referência e procedimento concluídos.

## Identidade esperada (não é uma ROM examinada)
River Raid (USA), Atari 2600, Activision, Carol Shaw, 1982, NTSC. Catálogo interno Stella 7.0: AX-020, AX-020-04. Arquivo bruto de 4096 bytes; CRC32 c3eb7e1e; MD5 393948436d1f4cc3192410bb918f9724; SHA-1 40329780402f8247f294fe884ffc56cc3da0c62d. Calcular SHA-256 da cópia candidata após recebê-la; valor ainda não conhecido. Hashes históricos identificam o dump, não sua procedência ou licença.

Fontes consultadas:
- https://git.libretro.com/libretro-assets/libretro-database/-/blob/v1.9.3/metadat/no-intro/Atari%20-%202600.dat
- https://data.spludlow.co.uk/no-intro/no-intro/Atari%20-%20Atari%202600/River%20Raid%20%28USA%29 (catálogo No-Intro 2026-07-28)
- https://github.com/stella-emu/stella/blob/7.0/src/emucore/DefProps.hxx (blob f5d7de9f7b4da9336617dd603f4c3021e41a4ad2; registro exato do MD5 confirmado)
- https://github.com/openai/atari-py/blob/master/atari_py/ale_interface/md5.txt
- https://atariboxed.com/index.php?go=detail&modul_refnumber=2719

## Ambiente e ferramenta
Stella 7.0, release estável publicada 2024-10-05, confirmada como latest no site e API GitHub em 2026-12-11. Windows x64: pacote oficial Stella-7.0c-windows.zip; Linux: DEB oficial para Ubuntu 22.04, compatibilidade com Debian 13 não demonstrada. Não instalar pacote Ubuntu em Debian sem validar dependências. https://stella-emu.github.io/downloads.html ; https://github.com/stella-emu/stella/releases/tag/7.0 ; https://stella-emu.github.io/docs/

Ambiente inspecionado: Debian 13 x86_64, Xvfb e FFmpeg disponíveis; Stella, xdotool, PowerShell e ALE ausentes. Busca direcionada em /mnt/data não localizou arquivo candidato .a26/.rom ou *river*raid*.bin. Nenhuma ROM fornecida com origem confirmada. Emulador não instalado/executado. Opção de executar no Windows do desenvolvedor com pacote oficial portátil ou em ambiente Linux autorizado compatível. Não transferir ROM para runner público.

## Procedimento de execução após acesso à cópia
1. Confirmar procedência autorizada e direitos de armazenamento/uso. Manter ROM fora do Git e do APK. Cartucho oficial e dump autorizado são alternativas; verificar identidade binária mesmo em relançamento. Não assumir que compra autoriza extração/redistribuição. Fonte comercial oficial identificada: https://atari.com/products/river-raid-2600-standard-edition (não é download de ROM, identidade do relançamento não verificada).
2. Executar `python scripts/verify_original_rom.py "<ROM_LOCAL>"`; exit 0 somente se todos os quatro identificadores coincidirem; exit 1 divergência; exit 2 arquivo ausente/inválido. JSON registra SHA-256 quando tamanho correto. O script não prova origem, não copia nem envia bytes. SHA-256 do script local testado: dba5cca6e2adde6a8a25474a013524b055c288d30f48a763b81c1e6c1874084b.
3. Com Stella 7.0 instalado, consultar `stella -rominfo "<ROM_LOCAL>"`, confirmar nome, modo NTSC e propriedades; registrar saída real e versão do executável. Abrir ROM e validar operação, reset, direção e disparo, sem cheats ou turbo.
4. Para snapshots de referência, usar opções documentadas `-ss1x 1 -sssingle 0 -tv.filter 0 -tv.scanlines 0 -tia.correct_aspect 1 -snapsavedir "<PASTA_RESTRITA>"`; preservar captura TIA 1x sem pós-processamento e representação com aspecto correto separadamente. Configuração de áudio, paleta, região, FPS e estado de emulação devem ser registradas. Comandos não executados.
5. Confirmar reprodução e captura de áudio isolada PCM/WAV (FFmpeg ou mecanismo aprovado disponível). Xvfb sozinho não garante captura sonora. Verificar dispositivo/loopback, níveis e sincronização antes de M2-02.
6. Registrar manifesto com identidade, origem, SHA-256, versão e configuração do emulador, prova de execução e diretório restrito. Só concluir M2-01 após execução real demonstrada.

## Testes efetuados
Script local testado com dados sintéticos: CRC32 conhecido, igualdade de fixture, rejeição de hash diferente, CLI arquivo ausente, tamanho 1, tamanho 4096 incorreto e tamanho 4097: 7/7. Nenhum teste positivo com ROM real; autenticidade do arquivo e execução NOT VERIFIED. Não foram coletadas capturas/áudio, nem iniciado M2-02.
