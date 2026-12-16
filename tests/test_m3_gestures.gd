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
	# A6: 20% larger relative thresholds; independent expected boundary values.
	check(Gesture.command(Vector2(76.7,0),"direction")=="direction","horizontal just below A6 entry")
	check(Gesture.command(Vector2(76.9,0),"direction")=="direction:right","horizontal above A6 entry")
	check(Gesture.command(Vector2(48,0),"direction:right")=="direction:right","horizontal exit inclusive")
	check(Gesture.command(Vector2(47.9,0),"direction:right")=="direction","horizontal below A6 exit")
	check(Gesture.command(Vector2(0,95.9),"direction")=="direction","vertical just below A6 entry")
	check(Gesture.command(Vector2(0,96),"direction")=="direction:down","vertical entry inclusive")
	check(Gesture.command(Vector2(0,-96),"direction")=="direction:up","up entry inclusive")
	check(Gesture.command(Vector2(0,-57.7),"direction:up")=="direction:up","vertical hysteresis")
	check(Gesture.command(Vector2(0,-57.5),"direction:up")=="direction","vertical below A6 exit")
	check(Gesture.command(Vector2(80,30),"direction")=="direction:right","horizontal priority")
	check(Gesture.command(Vector2(120,-96),"direction")=="direction:right","reject incidental diagonal above both thresholds")
	check(Gesture.command(Vector2(100,-100),"direction")=="direction:rightup","deliberate diagonal")
	check(Gesture.command(Vector2(100,-80),"direction:rightup")=="direction:rightup","diagonal hysteresis")
	check(Gesture.command(Vector2(100,-70),"direction:rightup")=="direction:right","diagonal exit")
	check(Gesture.command(Vector2(-76.9,0),"direction:right")=="direction:left","deliberate reversal")
	check(Gesture.command(Vector2(-76.7,0),"direction:right")=="direction","no early reversal")
	check(Gesture.command(Vector2.ZERO,"direction:right")=="direction","neutral release")
	# Direct-arrow mode is deliberately unchanged.
	check(not Gesture.direct_start(Vector2(103,0)),"direct arrow below start radius")
	check(Gesture.direct_start(Vector2(104,0)),"direct arrow start unchanged")
	check(Gesture.direct_start(Vector2(234,0)),"direct arrow outer edge")
	check(not Gesture.direct_start(Vector2(235,0)),"direct arrow beyond outer edge")
	check(Gesture.direct_command(Vector2(76,0),"direction:right")=="direction:right","direct exit unchanged")
	check(Gesture.direct_command(Vector2(75,0),"direction:right")=="direction","direct exit below radius")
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
			var center_d := s.direction_center()
			# Immediate cardinal presses, including mouse, do not require a drag.
			for entry in [[Vector2(140,0),"right"],[Vector2(-140,0),"left"],[Vector2(0,-140),"up"],[Vector2(0,140),"down"]]:
				var point: Vector2 = center_d+entry[0]
				touch(s,0,point,true)
				check(s.active(entry[1]) and s.direction_owner==0,"arrow tap immediate")
				drag(s,0,point+Vector2(2,3))
				check(s.active(entry[1]),"arrow tolerates jitter")
				drag(s,0,center_d)
				check(not s.active("right") and not s.active("left") and not s.active("up") and not s.active("down"),"arrow drag to center neutral")
				touch(s,0,point,false)
				check(s.direction_owner==s.NO_POINTER,"arrow release")
			var mouse := InputEventMouseButton.new()
			mouse.button_index=MOUSE_BUTTON_LEFT
			mouse.position=s.offset+(center_d+Vector2(140,0))*s.scale_factor
			mouse.pressed=true
			s._input(mouse)
			check(s.active("right") and s.direction_owner==s.MOUSE_POINTER,"mouse arrow immediate")
			mouse.pressed=false
			s._input(mouse)
			check(not s.active("right"),"mouse arrow released")
			touch(s,0,center_d,true)
			drag(s,0,center_d+Vector2(32,20))
			check(not s.active("right") and not s.active("down"),"center jitter ignored")
			drag(s,0,center_d+Vector2(76,0))
			check(not s.active("right"),"center ignores former horizontal entry")
			drag(s,0,center_d+Vector2(78,0))
			check(s.active("right"),"center deliberate movement")
			drag(s,0,center_d+Vector2(49,0))
			check(s.active("right"),"center hysteresis")
			drag(s,0,center_d+Vector2(47,0))
			check(not s.active("right"),"center stops inside exit threshold")
			drag(s,0,center_d+Vector2(0,-95))
			check(not s.active("up"),"center ignores former vertical entry")
			drag(s,0,center_d+Vector2(0,-98))
			check(s.active("up"),"center vertical deliberate movement")
			drag(s,0,center_d+Vector2(0,-59))
			check(s.active("up"),"center vertical hysteresis")
			drag(s,0,center_d+Vector2(0,-57))
			check(not s.active("up"),"center vertical stops inside exit threshold")
			touch(s,0,center_d,false)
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
