extends SceneTree
const Screen = preload("res://src/classic_screen.gd")
const Gesture = preload("res://src/controls/relative_direction.gd")
var failures := 0
func check(ok: bool, label: String) -> void:
	if not ok:
		failures+=1
		push_error(label)

func _initialize() -> void:
	call_deferred("run")

func touch(s: Screen, index: int, p: Vector2, down: bool, canceled: bool=false) -> void:
	var e := InputEventScreenTouch.new()
	e.index=index
	e.position=s.offset+p*s.scale_factor
	e.pressed=down
	e.canceled=canceled
	s._input(e)

func drag(s: Screen,index: int,p: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index=index
	e.position=s.offset+p*s.scale_factor
	s._input(e)

func run() -> void:
	check(Gesture.command(Vector2(23,0),"direction")=="direction","enter dead zone")
	check(Gesture.command(Vector2(20,0),"direction:right")=="direction:right","hysteresis")
	check(Gesture.command(Vector2(15,0),"direction:right")=="direction","exit dead zone")
	check(Gesture.command(Vector2(80,30),"direction")=="direction:right","horizontal priority")
	check(Gesture.command(Vector2(60,-60),"direction")=="direction:rightup","deliberate diagonal")
	var viewport := SubViewport.new()
	viewport.size=Vector2i(2400,1080)
	root.add_child(viewport)
	var s := (load(ProjectSettings.get_setting("application/run/main_scene")) as PackedScene).instantiate() as Screen
	viewport.add_child(s)
	s.set_physics_process(false)
	s.set_process_input(false)
	for size in [Vector2i(1920,1080),Vector2i(2400,1080),Vector2i(2560,1600)]:
		viewport.size=size
		await process_frame
		s._layout()
		for swapped in [false,true]:
			s.swapped=swapped
			var hit := s.adaptive.hit_region(true,swapped)
			var p := Vector2(hit.get_center().x,hit.position.y+8.0)
			var fire_hit := s.adaptive.hit_region(false,swapped)
			var q := Vector2(fire_hit.get_center().x,fire_hit.end.y-12.0)
			check(not s.adaptive.visual_rect(true,swapped).has_point(p) or s.action_at(s.offset+p*s.scale_factor)=="direction","direction region")
			check(not s.adaptive.visual_rect(false,swapped).has_point(q),"fire tolerance outside drawing")
			touch(s,0,p,true)
			check(s.direction_owner==0 and not s.active("left") and not s.active("right"),"first touch neutral")
			touch(s,1,q,true)
			check(s.active("fire"),"tolerant fire")
			drag(s,0,p+Vector2(80,20))
			check(s.active("right") and not s.active("up") and not s.active("down"),"horizontal movement")
			touch(s,2,p+Vector2(10,10),true)
			drag(s,2,p-Vector2(200,0))
			check(s.direction_owner==0 and s.active("right"),"third finger cannot steal")
			drag(s,0,p-Vector2(80,0))
			check(s.active("left") and not s.active("right") and s.active("fire"),"reverse without lifting")
			drag(s,0,p)
			check(not s.active("left") and not s.active("right"),"return neutral")
			drag(s,0,s.fire_center())
			check(s.direction_owner==0 and s.fire_owner==1,"drag ownership across game")
			drag(s,1,s.direction_center())
			check(s.active("fire"),"fire retained outside zone")
			touch(s,1,q,false)
			check(not s.active("fire") and s.direction_owner==0,"release fire independently")
			touch(s,0,p,false,true)
			check(s.direction_owner==s.NO_POINTER and not s.active("left") and not s.active("right"),"cancel clears direction")
			touch(s,0,p,true)
			touch(s,1,q,true)
			s.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
			check(s.direction_owner==s.NO_POINTER and s.fire_owner==s.NO_POINTER and s.fingers.is_empty(),"focus cleanup")
			touch(s,0,p,true)
			s.press_action("swap")
			check(s.direction_owner==s.NO_POINTER and s.fingers.is_empty(),"swap cleanup")
			s.press_action("swap")
			touch(s,0,p,true)
			s.press_action("pause")
			check(s.direction_owner==s.NO_POINTER and s.fingers.is_empty(),"pause cleanup")
			s.press_action("pause")
			touch(s,0,p,true)
			s._layout()
			check(s.direction_owner==s.NO_POINTER and s.fingers.is_empty(),"resize cleanup")
			var center := s.adaptive.game_rect(swapped).get_center()
			touch(s,0,center,true)
			check(s.direction_owner==s.NO_POINTER and s.fire_owner==s.NO_POINTER,"central game touch ignored")
	s.press_action("pause")
	await create_timer(0.15).timeout
	viewport.queue_free()
	await create_timer(0.15).timeout
	print("M3 gesture failures: %d" % failures)
	quit(0 if failures==0 else 1)
