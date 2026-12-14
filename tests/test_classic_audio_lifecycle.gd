extends SceneTree
## Stress the adapter lifecycle without relying on forced process teardown.
const Audio = preload("res://src/audio/classic_audio_player.gd")
var failures: int

func check(ok: bool, label: String) -> void:
	if not ok:
		failures+=1
		push_error(label)

func verify_child_exit(player: AudioStreamPlayer) -> void:
	check(not player.playing and not player.has_stream_playback(),"playback stopped before child EXIT_TREE")

func observe_exit(audio: Node) -> void:
	var player := audio.get_child(0) as AudioStreamPlayer
	check(player!=null,"adapter has one player")
	if player!=null:
		player.tree_exiting.connect(verify_child_exit.bind(player))

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var tone := Vector3i(4,15,8)
	var audio := Audio.new()
	root.add_child(audio)
	check(audio.start(),"initial start")
	observe_exit(audio)
	for i in range(100):
		check(audio.restart(),"rapid restart")
		check(audio.generated_ticks==0,"new game resets clock")
		check(audio.submit(tone,Vector3i.ZERO),"new playback accepts sound")
		audio.suspend()
		check(audio.resume(),"rapid resume")
		if i%10==0:
			await process_frame
	# Explicit removal while active exercises the child exit ordering.
	root.remove_child(audio)
	audio.free()
	for i in range(25):
		var adapter := Audio.new()
		root.add_child(adapter)
		check(adapter.start() and adapter.submit(tone,Vector3i.ZERO),"fresh adapter")
		observe_exit(adapter)
		adapter.queue_free()
		await process_frame
	await create_timer(0.25).timeout
	print("M2 classic audio lifecycle failures: %d" % failures)
	quit(0 if failures==0 else 1)
