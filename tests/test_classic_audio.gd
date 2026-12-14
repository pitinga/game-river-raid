extends SceneTree
const Channels = preload("res://src/domain/classic_sound_channels.gd")
const Effects = preload("res://src/domain/classic_effects.gd")
const Synth = preload("res://src/audio/classic_audio_synth.gd")
const Playback = preload("res://src/audio/classic_audio_player.gd")
var failures: int

func check(ok: bool, label: String) -> void:
	if not ok:
		failures+=1
		push_error(label)

func verify_commands() -> void:
	var zero := Vector3i.ZERO
	for speed in range(256):
		for throttle in range(-1,2):
			var flight := Channels.channel_zero(zero,0,0,true,65535,speed,throttle)
			check(flight==Vector3i(8,31-(speed>>4),[4,5,7][throttle+1]),"engine speed/throttle")
	for fuel in range(1024):
		check(Channels.channel_zero(zero,0,0,true,fuel,128,0)==Vector3i(12,31-(fuel>>6),15),"critical fuel pitch")
	check(Channels.channel_zero(zero,0,0,true,16383,128,0)==Vector3i(12,31,15),"low fuel onset")
	check(Channels.channel_zero(zero,0,29,true,1024,128,0)==Vector3i(12,14,15),"low fuel final audible tick")
	check(Channels.channel_zero(zero,0,28,true,1024,128,0)==Vector3i(8,23,5),"low fuel resumes engine")
	check(Channels.channel_zero(zero,0,0,true,16384,128,0)==Vector3i(8,23,5),"threshold excluded")
	for count in range(1,32):
		check(Channels.channel_zero(zero,1,count,false,0,128,0)==Vector3i(8,28,count>>1),"crash envelope")
	for count in range(1,36):
		check(Channels.channel_zero(zero,2,count,false,0,128,0)==Vector3i(8,8,(count>>1)&15),"exhaustion envelope wraps at four-bit volume")
	for count in range(1,9):
		check(Channels.channel_zero(zero,3,count,true,65503,128,0)==Vector3i(4,15,count),"full fuel tone")
		check(Channels.channel_zero(zero,4,count,true,100,128,0)==Vector3i(4,31,count),"refuel tone priority")
	for shot in range(1,16):
		check(Channels.channel_one(zero,0,shot,0)==Vector3i(12,28-shot,8),"shot sweep")
	for blast in range(1,24):
		for random in range(256):
			check(Channels.channel_one(zero,blast,15,random)==Vector3i(8,24+(random%8),4+(blast>>1)),"blast priority and envelope")
	check(Channels.channel_zero(Vector3i(8,17,7),0,0,false,100,128,0)==Vector3i(8,17,0),"muted retained channel0 parameters")
	check(Channels.channel_one(Vector3i(12,27,8),0,0,0)==Vector3i(12,27,0),"muted retained channel1 parameters")
	var fx := Effects.State.new()
	fx.launch()
	fx.destroy(true)
	fx.finish(true,65535,254,1,7)
	check(fx.channel0==Vector3i(8,16,7) and fx.channel1==Vector3i(8,31,15),"commands computed before timers decay")
	var copy := fx.detached()
	copy.channel0=zero
	check(fx.channel0.z==7,"detached channel commands")

func transitions(samples: PackedVector2Array) -> int:
	var n: int = 0
	for i in range(1,samples.size()):
		if samples[i].x!=samples[i-1].x:
			n+=1
	return n

func verify_synthesis() -> void:
	var zero := Vector3i.ZERO
	var synth := Synth.new()
	var silent := synth.render_tick(zero,zero)
	check(silent.size()==800 and silent.count(Vector2.ZERO)==800,"60 Hz silence")
	var voice := Synth.Voice.new()
	var seen: Dictionary = {}
	for i in range(511):
		voice.clock(Vector3i(8,0,15))
		seen[voice.register_bits]=true
	check(seen.size()==511 and voice.register_bits==0x21,"maximal nine-bit noise period")
	var pure_synth := Synth.new()
	var low_synth := Synth.new()
	pure_synth.render_tick(Vector3i(4,15,15),zero)
	low_synth.render_tick(Vector3i(12,15,15),zero)
	var pure := pure_synth.render_tick(Vector3i(4,15,15),zero)
	var low := low_synth.render_tick(Vector3i(12,15,15),zero)
	check(absi(transitions(pure)-32)<=1 and absi(transitions(low)-10)<=1,"steady tone divider and triple divider")
	# Reset, silence and later tone/noise transitions share one register.
	var native := Synth.new()
	var device := Synth.new()
	for i in range(80):
		var c0 := Vector3i(8,27,5) if i>=79 else zero
		var c1 := Vector3i(12,13,8) if i>=79 else zero
		var raw := native.render_reference_tick(c0,c1)
		var mixed := device.render_tick(c0,c1)
		check(raw.size()==512 and mixed.size()==800,"reference and device frame sizes")
		if i<79:
			check(raw.count(128)==512,"native digital silence")
		else:
			check(raw.slice(0,13).count(180)==13 and raw[13]==148 and raw[26]==148 and raw[27]==180,"first shot/engine phase after silent preparation")
		for j in range(800):
			@warning_ignore("integer_division")
			var expected: float = float(raw[j*512/800]-128)*0.9/120.0
			check(is_equal_approx(mixed[j].x,expected),"device frame maps native PCM without clock drift")
	var a := Synth.new()
	var b := Synth.new()
	for i in range(60):
		var c0 := Vector3i(8,16+i%16,7)
		var c1 := Vector3i(12,13+i%15,15)
		var x := a.render_tick(c0,c1)
		var y := b.render_tick(c0,c1)
		check(x==y and x.size()==800,"deterministic phase-continuous synthesis")
		for sample in x:
			check(sample.x==sample.y and is_finite(sample.x) and absf(sample.x)<=0.90001,"mono mix headroom")
	var continued := a.render_tick(Vector3i(8,17,7),zero)
	var reset := Synth.new().render_tick(Vector3i(8,17,7),zero)
	check(continued!=reset,"phase not reset per frame")
	check(not Synth.valid(Vector3i(7,0,1)) and not Synth.valid(Vector3i(8,32,1)) and not Synth.valid(Vector3i(8,0,16)),"reject unsupported/out of range commands")

func _initialize() -> void:
	verify_commands()
	verify_synthesis()
	# A real Godot generator/stream must be creatable. This headless test
	# checks the adapter contract, not device speaker output.
	var adapter := Playback.new()
	root.add_child.call_deferred(adapter)
	await process_frame
	check(not adapter.submit(Vector3i.ZERO,Vector3i.ZERO),"no submissions before start")
	check(adapter.start(),"Godot generator starts")
	check(not adapter.start(),"duplicate start rejected")
	check(adapter.submit(Vector3i(4,15,8),Vector3i.ZERO),"submit generated samples")
	check(not adapter.submit(Vector3i(99,0,0),Vector3i.ZERO),"invalid command rejected")
	await create_timer(0.15).timeout
	adapter.stop()
	adapter.stop()
	check(not adapter.submit(Vector3i.ZERO,Vector3i.ZERO),"stopped adapter rejects submissions")
	adapter.queue_free()
	await create_timer(0.15).timeout
	print("M2 classic audio failures: %d" % failures)
	quit(0 if failures==0 else 1)
