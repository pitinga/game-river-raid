extends SceneTree
## Product-only listening fixture. Synthetic event sequence, not an original
## replay or reference recording. Export uses the same Godot synthesizer as
## the playback adapter; no sampled assets, emulator or media imports.
const Effects = preload("res://src/domain/classic_effects.gd")
const Synth = preload("res://src/audio/classic_audio_synth.gd")
const GAP_TICKS: int = 30
var pcm := PackedByteArray()
var synth := Synth.new()

func append_tick(c0: Vector3i, c1: Vector3i) -> void:
	var samples := synth.render_tick(c0,c1)
	var offset: int = pcm.size()
	pcm.resize(offset+samples.size()*2)
	for i in range(samples.size()):
		pcm.encode_s16(offset+i*2,roundi(samples[i].x*32767.0))

func gap() -> void:
	for i in range(GAP_TICKS):
		append_tick(Vector3i.ZERO,Vector3i.ZERO)

func scenario(kind: String, ticks: int) -> void:
	var fx := Effects.State.new()
	var noise_seed: int = 196
	for t in range(ticks):
		var active: bool = kind not in ["crash","exhaustion"]
		var fuel: int = 65535
		var speed: int = 128
		var throttle: int = 0
		match kind:
			"engine":
				throttle=-1 if t<60 else (0 if t<120 else 1)
				speed=64 if t<60 else (128 if t<120 else mini(254,128+(t-120)*2))
			"shot":
				if t%30==0:
					fx.launch()
			"blast":
				if t==0:
					fx.destroy(true)
			"refuel":
				if t<60:
					fx.refuel(false)
			"full":
				if t<30:
					fx.refuel(true)
			"low": fuel=12000
			"critical": fuel=maxi(0,1023-t*16)
			"crash":
				if t==0:
					fx.loss(false)
			"exhaustion":
				fuel=0
				if t==0:
					fx.loss(true)
		# Deterministic, authored fixture RNG, not the gameplay RNG.
		noise_seed=(noise_seed*17+11)&255
		fx.begin_display()
		fx.finish(active,fuel,speed,throttle,noise_seed)
		append_tick(fx.channel0,fx.channel1)

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 or not args[0].ends_with(".wav") or FileAccess.file_exists(args[0]):
		push_error("Specify one new .wav output path")
		quit(1)
		return
	var cases: Array = [["engine",180],["shot",120],["blast",60],["refuel",90],["full",60],["low",126],["critical",60],["crash",48],["exhaustion",60]]
	for i in range(cases.size()):
		if i>0:
			gap()
		scenario(cases[i][0],cases[i][1])
	var wav := AudioStreamWAV.new()
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate=Synth.SAMPLE_RATE
	wav.stereo=false
	wav.data=pcm
	var result := wav.save_to_wav(args[0])
	print("Classic audio demo: %d samples at %d Hz; export status %d" % [pcm.size()>>1,Synth.SAMPLE_RATE,result])
	quit(0 if result==OK else 1)
