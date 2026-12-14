extends Node2D
const Model = preload("res://src/model.gd")
const Scale = preload("res://src/rendering/render_scale.gd")
const Render = preload("res://src/rendering/game_renderer.gd")
const CASES := ["player", "player_left", "player_right", "player_fragments", "player_absent", "boat", "helicopter", "enemy_jet", "fuel", "house", "bridge_intact", "bridge_open", "projectile", "terrain", "hud", "overlay_pause", "overlay_end", "composite", "composite_fragments", "composite_absent", "boat_reflected", "helicopter_reflected", "helicopter_phase1", "helicopter_phase1_reflected", "enemy_jet_reflected", "blast_early", "blast_late", "terrain_flash", "terrain_island", "hud_low", "hud_empty", "hud_full", "composite_empty", "composite_boat", "composite_boat_reflected", "composite_heli", "composite_heli_reflected", "composite_heli_phase1", "composite_heli_phase1_reflected", "composite_jet", "composite_fuel", "composite_house", "composite_bridge", "composite_bridge_open", "composite_projectile", "composite_blast_early", "composite_blast_late", "composite_flash", "composite_island", "composite_pause", "composite_end", "composite_hud_low", "composite_hud_empty", "composite_hud_full", "composite_bridge_context", "composite_bridge_context_open", "composite_bridge_context_flash", "hud_reference", "composite_hud_reference", "hud_reference_low", "hud_reference_mid", "hud_reference_full", "composite_hud_reference_low", "composite_hud_reference_mid", "composite_hud_reference_full"]
var fixture_case: String = "player"
var m: Model = Model.new()

func _ready() -> void:
	m.reset()

func select_case(value: String) -> void:
	fixture_case = value
	m.reset()
	m.paused = value == "overlay_pause"
	m.ended = value in ["overlay_end","composite_end"]
	if m.ended:
		m.lives = 0
		m.score = 26170
	m.paused = value in ["overlay_pause","composite_pause"]
	if value in ["hud_reference","composite_hud_reference","hud_reference_low","composite_hud_reference_low","hud_reference_mid","composite_hud_reference_mid","hud_reference_full","composite_hud_reference_full"]:
		var raw_fuel := 49055
		if value.ends_with("_low"):
			raw_fuel=16287
		elif value.ends_with("_mid"):
			raw_fuel=32671
		elif value.ends_with("_full"):
			raw_fuel=65503
		m.fuel=100.0*float(raw_fuel)/65535.0
		m.score=770
		m.lives=3
	elif value in ["hud_low","composite_hud_low"]:
		m.fuel=15.0
		m.score=4520
		m.lives=2
	elif value in ["hud_empty","composite_hud_empty"]:
		m.fuel=0.0
		m.score=4520
		m.lives=1
	elif value in ["hud_full","composite_hud_full"]:
		m.fuel=100.0
		m.score=4910
		m.lives=3
	if value in ["terrain_island","composite_island"]:
		m.distance=4.0*Model.SECTION-256.0+80.0-Render.View.PLAYER_SCREEN_Y
		m.ensure_buffer()
	if value.begins_with("composite_bridge_context"):
		var bridge_z := 2.0*Model.SECTION-Model.BLOCK*0.5
		m.distance=bridge_z+80.0-Render.View.PLAYER_SCREEN_Y
		m.blocks.clear()
		m.destroyed.clear()
		m.blocks[31]={"id":31,"kind":"bridge","z":bridge_z,"x":80.0,"side":1.0,"phase":0.0,"level":2}
		if value!="composite_bridge_context":
			m.destroyed[31]=true
		queue_redraw()
		return
	if value.begins_with("composite_") and value not in ["composite_fragments","composite_absent","composite_pause","composite_end","composite_island","composite_hud_low","composite_hud_empty","composite_hud_full","composite_hud_reference","composite_hud_reference_low","composite_hud_reference_mid","composite_hud_reference_full"]:
		m.blocks.clear()
		m.destroyed.clear()
		var kind := ""
		match value:
			"composite_boat","composite_boat_reflected": kind="boat"
			"composite_heli","composite_heli_reflected","composite_heli_phase1","composite_heli_phase1_reflected": kind="heli"
			"composite_jet": kind="jet"
			"composite_fuel": kind="fuel"
			"composite_house": kind="house"
			"composite_bridge","composite_bridge_open": kind="bridge"
		var z := m.distance+Render.View.PLAYER_SCREEN_Y-80.0
		if kind!="":
			m.blocks[0]={"id":0,"kind":kind,"z":z,"x":80.0,"side":-1.0 if value.ends_with("reflected") else 1.0,"phase":0.0,"level":1}
		if value=="composite_bridge_open":
			m.destroyed[0]=true
		if value.contains("phase1"):
			m.tick=4
		if value=="composite_projectile":
			m.shot_live=true
			m.shot=Vector2(80,z)
	queue_redraw()

func _draw() -> void:
	draw_set_transform(-Scale.LEGACY_ORIGIN * Scale.LEGACY_FACTOR, 0.0, Vector2.ONE * Scale.LEGACY_FACTOR)
	draw_rect(Rect2(Scale.LEGACY_ORIGIN, Scale.PANEL / Scale.LEGACY_FACTOR), Color("#101820"))
	var p := Scale.logical_to_legacy(Vector2(80,80))
	var font := ThemeDB.fallback_font
	match fixture_case:
		"player": Render.Player.draw(self,p,true)
		"player_left": Render.Player.draw(self,p,true,-1)
		"player_right": Render.Player.draw(self,p,true,1)
		"player_fragments": Render.Loss.draw_fragments(self,p)
		"player_absent": pass
		"boat": Render.Boat.draw(self,p)
		"helicopter": Render.Helicopter.draw(self,p)
		"enemy_jet": Render.EnemyJet.draw(self,p)
		"fuel": Render.Fuel.draw(self,p,font)
		"house": Render.House.draw(self,p)
		"bridge_intact": Render.Bridge.draw(self,p,false)
		"bridge_open": Render.Bridge.draw(self,p,true)
		"projectile": Render.Projectile.draw(self,p)
		"terrain": Render.Terrain.draw(self,m)
		"hud": Render.Hud.draw(self,m.score,m.lives,m.fuel,m.sector,font)
		"overlay_pause", "overlay_end": Render.Overlay.draw(self,m.paused,m.ended,font)
		"composite": Render.draw(self,m,font)
		"composite_fragments": Render.draw(self,m,font,Render.View.PLAYER_SCREEN_Y,Render.Loss.Phase.FRAGMENTS)
		"composite_absent": Render.draw(self,m,font,Render.View.PLAYER_SCREEN_Y,Render.Loss.Phase.ABSENT)
		"boat_reflected": Render.Boat.draw(self,p,true)
		"helicopter_reflected": Render.Helicopter.draw(self,p,true)
		"helicopter_phase1": Render.Helicopter.draw(self,p,false,1)
		"helicopter_phase1_reflected": Render.Helicopter.draw(self,p,true,1)
		"enemy_jet_reflected": Render.EnemyJet.draw(self,p,true)
		"blast_early": Render.Blast.draw(self,p)
		"blast_late": Render.Blast.draw(self,p,true)
		"terrain_flash": Render.Terrain.draw(self,m,Render.View.PLAYER_SCREEN_Y,true)
		"terrain_island": Render.Terrain.draw(self,m)
		"hud_low","hud_empty","hud_full","hud_reference","hud_reference_low","hud_reference_mid","hud_reference_full": Render.Hud.draw(self,m.score,m.lives,m.fuel,m.sector,font)
		"composite_blast_early","composite_blast_late": Render.draw(self,m,font,Render.View.PLAYER_SCREEN_Y,Render.Loss.Phase.FLIGHT,false,1 if fixture_case=="composite_blast_late" else 0)
		"composite_flash","composite_bridge_context_flash": Render.draw(self,m,font,Render.View.PLAYER_SCREEN_Y,Render.Loss.Phase.FLIGHT,true)
		_: Render.draw(self,m,font)
