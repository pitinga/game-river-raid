extends Node2D
const Model = preload("res://src/model.gd")
const Scale = preload("res://src/rendering/render_scale.gd")
const Render = preload("res://src/rendering/game_renderer.gd")
const CASES := ["player", "player_left", "player_right", "player_fragments", "player_absent", "boat", "helicopter", "enemy_jet", "fuel", "house", "bridge_intact", "bridge_open", "projectile", "terrain", "hud", "overlay_pause", "overlay_end", "composite", "composite_fragments", "composite_absent"]
var fixture_case: String = "player"
var m: Model = Model.new()

func _ready() -> void:
	m.reset()

func select_case(value: String) -> void:
	fixture_case = value
	m.reset()
	m.paused = value == "overlay_pause"
	m.ended = value == "overlay_end"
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
