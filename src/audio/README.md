# Classic audio (Godot 4.7.2)

The two-channel sound policy is domain-owned and uses only committed game state. No original ROM audio, media, assembly or emulator code ships with the product.

| Channel | Effects |
|---|---|
| 0 | Flight speed/throttle, refuel/full, low/critical fuel, crash and exhaustion |
| 1 | Shot sweep, object/bridge destruction (blast overrides shot) |

Each command is Vector3i(control, divisor, volume). Supported controls 4/8/12, volume 0–15, divisor 0–31. Effects snapshot is detached; commands are calculated before timers decay. Source reference: johnidm/asm-atari-2600 at 6ac91715a4a837987f545c6172489dd6a96849a3, DoSound and VolumeTab; TIA sound concepts in Stella Programmer's Guide. No reference data imported. Synthesis preserves two independent nine-bit registers, each with a four-bit output stage shared across tone/noise modes and a five-bit feedback stage. The digital reference grid is 512 unsigned eight-bit mono samples per tick, silence 128. The nominal ALE/TIA settings are 31,400 Hz; the effective reference stream at the game's 60 Hz is 30,720 samples/s. Each frame maps to 800 samples at 48 kHz by zero-order hold and fixed amplitude scaling to 0.9 headroom, duplicated into stereo. This preserves reference sample order and game timing, not analog output or exact nominal hardware pitch.

Host integration: add classic_audio_player.gd as child Node, call start() after tree entry, submit(snapshot.effects.channel0, snapshot.effects.channel1) once per committed tick, stop() when leaving the session. Do not call submit during pause or repeated terminal snapshots; coordinate pause/resume buffer lifecycle with host when integrating. The buffer is bounded; drop counts are observable; audio must never affect gameplay. The classic main scene uses the adapter; the historical prototype does not. Exact device behavior is not certified.

Listening fixture (new output file):

```sh
godot --headless --path . --script res://tests/export_classic_audio_demo.gd -- /tmp/classic-audio.wav
```

17.4 seconds: engine/brake/neutral/accelerate 0–3; shots 3.5–5.5; explosion 6–7; refuel 7.5–9; full 9.5–10.5; low fuel 11–13.1; critical 13.6–14.6; crash 15.1–15.9; exhaustion 16.4–17.4. Gaps are synthetic demonstration separators, not added game delays.

Native reference validation (cycle 11): all 72,208 frames, 36,970,496 unsigned eight-bit PCM samples match byte-for-byte before device conversion. Verified archived PCM hashes and candidate state trace hashes; no reference media imported. Use `godot --headless --path . --script res://tests/export_classic_audio_pcm.gd -- candidate.jsonl new-candidate.pcm expected-frame-count` and compare with the independently captured private native PCM (`cmp`, exact length and SHA-256). This is exact ALE digital observation parity, not a certification of analog audio or the Android mixer.

## Integração ciclo 9
`classic_screen.gd` usa o adaptador a cada quadro confirmado. Pausa/suspensão libera buffer e preserva fase; reset reinicia sintetizador. Teste de bus real verifica sinal, pausa e retomada. Encerramento normal controlado e parada do player em `tree_exiting` antes da pausa interna: regressão de ordenação RED/GREEN e 20 execuções de estresse sem avisos. O desligamento forçado ainda reproduz aviso do Godot, inclusive em projeto mínimo sem código do jogo (issues https://github.com/godotengine/godot/issues/76745 e https://github.com/godotengine/godot/issues/125785); não ocultar avisos. PCM digital aprovado no ciclo 11; saída Android e analógica não certificadas.
