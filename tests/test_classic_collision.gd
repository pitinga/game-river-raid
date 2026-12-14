extends SceneTree
const Collision = preload("res://src/domain/classic_collision_latches.gd")
const Raster = preload("res://src/domain/classic_occupancy_projection.gd")
const Rules = preload("res://src/domain/classic_collision_rules.gd")
const Motion = preload("res://src/domain/classic_enemy_motion.gd")
var failures: int = 0

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func row(cells: Array[int]) -> PackedByteArray:
	var result := PackedByteArray()
	result.resize(160)
	for x in cells:
		result[x] = 1
	return result

func _initialize() -> void:
	var empty := row([])
	var player := row([10,12])
	var object := row([11,13])
	check(Collision.scanline(player,empty,object,empty)==0,"overlapping bounds without occupied cells")
	check(Collision.scanline(row([0]),empty,empty,row([0]))==Collision.PLAYER_TERRAIN,"HMOVE columns still collide")
	check(Collision.scanline(row([159]),empty,row([159]),empty)==Collision.PLAYER_OBJECT,"rightmost pixel")
	check(Collision.scanline(row([5]),row([5]),row([5]),row([5]))==31,"all five contacts")
	check(Collision.scanline(empty,row([5]),empty,row([5]))==Collision.MISSILE_TERRAIN,"projectile terrain only")
	# Exhaust all single-cell combinations and test against independent predicates.
	for bits in range(16):
		var p: bool = (bits & 1)!=0
		var m: bool = (bits & 2)!=0
		var o: bool = (bits & 4)!=0
		var t: bool = (bits & 8)!=0
		var expected: int = int(p and t) + 2*int(m and t) + 4*int(p and o) + 8*int(m and o) + 16*int(o and t)
		check(Collision.scanline(row([72]) if p else empty,row([72]) if m else empty,row([72]) if o else empty,row([72]) if t else empty)==expected,"single cell truth table")
	# Independent full-cell oracle for binary fast path and nonbinary fallback.
	for seed in range(128):
		var masks: Array[PackedByteArray] = []
		for layer in range(4):
			var mask := PackedByteArray()
			mask.resize(160)
			for x in range(160):
				var value: int = (seed*31+x*(layer+3)+layer*17)%23
				mask[x] = (1 if seed%2==0 else 2+layer) if value<seed%23 else 0
			masks.append(mask)
		var expected: int = 0
		for x in range(160):
			var p: bool = masks[0][x]!=0
			var m: bool = masks[1][x]!=0
			var o: bool = masks[2][x]!=0
			var t: bool = masks[3][x]!=0
			expected |= int(p and t) + 2*int(m and t) + 4*int(p and o) + 8*int(m and o) + 16*int(o and t)
		check(Collision.scanline(masks[0],masks[1],masks[2],masks[3])==expected,"dense/sparse and nonbinary oracle")
	# Full-frame window reduction must equal the old per-row reduction for
	# arbitrary window boundaries, sparse/dense and nonbinary occupancies.
	for seed in range(32):
		var frame := Raster.Frame.new()
		var masks: Array[PackedByteArray] = []
		for layer in range(4):
			var mask := PackedByteArray()
			mask.resize(25600)
			for cell in range(25600):
				if (cell*(layer+3)+seed*17+layer*31)%257<seed*3:
					mask[cell]=1 if seed%2==0 else 2+layer
			masks.append(mask)
		frame.player=masks[0]
		frame.missile=masks[1]
		frame.object=masks[2]
		frame.terrain=masks[3]
		frame.windows=[Raster.window(0,seed+1,5,4),Raster.window(seed+1,100,3,2),Raster.window(100,160,1,0)]
		var oracle := Collision.Latches.new()
		for w in frame.windows:
			var bits: int = 0
			for y in range(w.first_row,w.end_row):
				var first: int = y*160
				var end: int = first+160
				bits |= Collision.scanline(frame.player.slice(first,end),frame.missile.slice(first,end),frame.object.slice(first,end),frame.terrain.slice(first,end))
			oracle.record_window(bits,w.object_slot,w.terrain_slot)
		var actual := Raster.contacts(frame)
		check(actual!=null and actual.player_slot==oracle.player_slot and actual.missile_slot==oracle.missile_slot and actual.player_terrain==oracle.player_terrain and actual.missile_terrain==oracle.missile_terrain and actual.enemy_terrain==oracle.enemy_terrain,"window reduction equals row reduction")
	var l := Collision.Latches.new()
	var window: int = Collision.scanline(row([10]),row([11]),row([10,11]),empty)
	window |= Collision.scanline(empty,empty,row([12]),row([12]))
	l.record_window(window,5,4)
	check(l.player_slot==5 and l.missile_slot==5 and l.enemy_terrain[4]==1,"explicit hardware latch slot mapping")
	l.record_window(Collision.PLAYER_OBJECT | Collision.MISSILE_TERRAIN,3,3)
	check(l.player_slot==3 and l.missile_slot==5 and l.missile_terrain,"last object contact wins; terrain persists")
	l.record_window(0,2,2)
	check(l.player_slot==3 and l.missile_slot==5,"empty window does not erase prior contacts")
	var fresh := Collision.Latches.new()
	check(fresh.player_slot==-1 and fresh.missile_slot==-1 and not fresh.missile_terrain and fresh.enemy_terrain==PackedByteArray([0,0,0,0,0,0]),"new frame clears latches")
	var shapes := PackedInt32Array([0,Motion.Shape.FUEL,Motion.Shape.BOAT,Motion.Shape.BRIDGE,Motion.Shape.HOUSE,Motion.Shape.EXPLOSION_1])
	var contact := Rules.player_contact(shapes,1,false)
	check(contact.refuel and not contact.crash,"fuel contact")
	contact = Rules.player_contact(shapes,1,true)
	check(contact.refuel and contact.crash and contact.destroyed_slot==-1,"refuel precedes terrain crash")
	contact = Rules.player_contact(shapes,3,true)
	check(contact.crash and not contact.refuel and contact.destroyed_slot==3 and contact.bridge_contact,"bridge crash has priority")
	check(not Rules.player_contact(shapes,5,false).crash,"explosion contact ignored")
	check(Rules.player_contact(shapes,4,false).refuel,"historical high-ID contact branch, including house")
	var hit := Rules.missile_contact(shapes,1,false)
	check(hit.destroyed_slot==1 and hit.family=="fuel" and hit.disable_missile,"fuel destructible")
	hit = Rules.missile_contact(shapes,3,true)
	check(hit.destroyed_slot==3 and hit.family=="bridge" and hit.disable_missile,"object hit with terrain latch")
	hit = Rules.missile_contact(shapes,5,false)
	check(hit.destroyed_slot==-1 and not hit.disable_missile,"explosion hit ignored")
	hit = Rules.missile_contact(shapes,5,true)
	check(hit.destroyed_slot==-1 and hit.disable_missile,"terrain latch disables missile")
	print("M2 classic collision failures: %d" % failures)
	quit(0 if failures == 0 else 1)
