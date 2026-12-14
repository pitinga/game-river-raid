extends RefCounted
## Production composition: render only, never mutate the model.
const Model = preload("res://src/model.gd")
const View = preload("res://src/rendering/view_projection.gd")
const Scale = preload("res://src/rendering/render_scale.gd")
const Terrain = preload("res://src/rendering/terrain_renderer.gd")
const Bridge = preload("res://src/rendering/bridge_renderer.gd")
const Boat = preload("res://src/rendering/boat_renderer.gd")
const Helicopter = preload("res://src/rendering/helicopter_renderer.gd")
const EnemyJet = preload("res://src/rendering/enemy_jet_renderer.gd")
const Fuel = preload("res://src/rendering/fuel_renderer.gd")
const House = preload("res://src/rendering/house_renderer.gd")
const Player = preload("res://src/rendering/player_renderer.gd")
const Loss = preload("res://src/rendering/player_loss_renderer.gd")
const Blast = preload("res://src/rendering/object_blast_renderer.gd")
const Projectile = preload("res://src/rendering/projectile_renderer.gd")
const Hud = preload("res://src/rendering/hud_renderer.gd")
const Overlay = preload("res://src/rendering/overlay_renderer.gd")

static func draw(canvas: CanvasItem, m: Model, font: Font, anchor: float = View.PLAYER_SCREEN_Y, player_phase: Loss.Phase = Loss.Phase.FLIGHT, flash: bool = false, blast_preview: int = -1) -> void:
	Terrain.draw(canvas, m, anchor, flash)
	for key in m.blocks.keys():
		var o: Dictionary = m.blocks[key]
		var p := Scale.world(m.distance, m.object_x(o), float(o.z), anchor)
		var kind: String = o.kind
		if kind == "bridge":
			Bridge.draw(canvas, p, m.destroyed.has(key))
			continue
		if m.destroyed.has(key):
			continue
		match kind:
			"boat": Boat.draw(canvas, p, float(o.side)<0.0)
			"heli": Helicopter.draw(canvas, p, float(o.side)<0.0, floori(float(m.tick)/4.0)%2)
			"jet": EnemyJet.draw(canvas, p)
			"fuel": Fuel.draw(canvas, p, font)
			"house": House.draw(canvas, p)
	if blast_preview>=0:
		Blast.draw(canvas,Scale.logical_to_legacy(Vector2(80,80)),blast_preview==1)
	var player := Scale.world(m.distance, m.x, m.distance, anchor)
	var visible_phase := Loss.Phase.ABSENT if m.ended else player_phase
	match visible_phase:
		Loss.Phase.FLIGHT:
			Player.draw(canvas, player, m.immune <= 0.0 or m.tick % 8 < 4, int(signf(m.vx)))
		Loss.Phase.FRAGMENTS:
			Loss.draw_fragments(canvas,player)
		Loss.Phase.ABSENT:
			pass
	if m.shot_live:
		Projectile.draw(canvas, Scale.world(m.distance, m.shot.x, m.shot.y, anchor))
	Hud.draw(canvas, m.score, m.lives, m.fuel, m.sector, font)
	Overlay.draw(canvas, m.paused, m.ended, font)
