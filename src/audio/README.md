# Classic audio (Godot 4.7.2)

The two-channel sound policy is domain-owned and uses only committed game state. No original ROM audio, media, assembly or emulator code ships with the product.

| Channel | Effects |
|---|---|
| 0 | Flight speed/throttle, refuel/full, low/critical fuel, crash and exhaustion |
| 1 | Shot sweep, object/bridge destruction (blast overrides shot) |

Each command is Vector3i(control, divisor, volume). Supported controls 4/8/12, volume 0–15, divisor 0–31. Effects snapshot is detached; commands are calculated before timers decay. Source reference: johnidm/asm-atari-2600 at 6ac91715a4a837987f545c6172489dd6a96849a3, DoSound and VolumeTab; TIA sound concepts in Stella Programmer's Guide. No reference data imported. Synthesis uses 31400Hz nominal oscillator clock, two independent phases, 511-state polynomial, 48kHz output at 800 samples per 60Hz tick. The centered mono mix is duplicated into stereo and leaves 10% headroom.

Host integration: add classic_audio_player.gd as child Node, call start() after tree entry, submit(snapshot.effects.channel0, snapshot.effects.channel1) once per committed tick, stop() when leaving the session. Do not call submit during pause or repeated terminal snapshots; coordinate pause/resume buffer lifecycle with host when integrating. The buffer is bounded; drop counts are observable; audio must never affect gameplay. Not attached to the historical main scene. Exact output device behavior and phase parity are not certified.

Listening fixture (new output file):

```sh
godot --headless --path . --script res://tests/export_classic_audio_demo.gd -- /tmp/classic-audio.wav
```

17.4 seconds: engine/brake/neutral/accelerate 0–3; shots 3.5–5.5; explosion 6–7; refuel 7.5–9; full 9.5–10.5; low fuel 11–13.1; critical 13.6–14.6; crash 15.1–15.9; exhaustion 16.4–17.4. Gaps are synthetic demonstration separators, not added game delays.

Native reference validation: 72,208 frames, 36,970,496 native PCM values in predicted amplitude sets, isolated stable run lengths and noise sequence checked phase-independently. No sample-by-sample waveform equality claim. See HANDOFF.md for the exact scope and limits.

## Integração ciclo 9
`classic_screen.gd` usa o adaptador a cada quadro confirmado. Pausa/suspensão libera buffer e preserva fase; reset reinicia sintetizador. Teste de bus real verifica sinal, pausa e retomada. Encerramento abrupto headless pode emitir aviso ObjectDB; dispositivo Android e fase PCM não certificados. As notas anteriores de não integração são históricas.
