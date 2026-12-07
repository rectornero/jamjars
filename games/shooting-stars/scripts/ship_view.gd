extends Control
## Draws one ship (code art, or the Contrary's painting) centred in this control, gently bobbing.

const Art := preload("res://scripts/ship_art.gd")

var ship_id := "contrary"
var k := 1.0
var still := false
var dim := false
var t := 0.0
var contrary_tex: Texture2D


func _ready() -> void:
	contrary_tex = load("res://assets/ships/contrary.png")
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(dt: float) -> void:
	if not still:
		t += dt
		queue_redraw()


func _draw() -> void:
	var c := size / 2.0 + Vector2(0, sin(t * 1.6) * 4.0)
	if ship_id == "contrary":
		var sz := contrary_tex.get_size() * (k * 0.5)
		draw_texture_rect(contrary_tex, Rect2(c - sz / 2.0, sz), false, Color(0.25, 0.25, 0.3, 0.9) if dim else Color.WHITE)
	else:
		Art.draw(self, ship_id, c + Vector2(10, 0) * k, k, t)
		if dim:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.07, 0.05, 0.12, 0.75))
