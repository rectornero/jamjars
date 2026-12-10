extends Control
## Transition "sweep": a soft band of night sky with sparkles crosses the screen left to right;
## the old screen (shot) is cut away behind it. p goes 0 -> 1.

var shot: TextureRect
var p := 0.0:
	set(v):
		p = v
		_apply()
		queue_redraw()
var _stars := []


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 90:
		_stars.append(Vector3(rng.randf_range(-200, 200), rng.randf(), rng.randf_range(1.0, 3.2)))


func _cx() -> float:
	return -320.0 + (size.x + 640.0) * p


func _apply() -> void:
	if shot == null:
		return
	if _full == null:
		_full = shot.texture
		_atlas = AtlasTexture.new()
		_atlas.atlas = _full
		shot.texture = _atlas
	var x0 := clampf(_cx(), 0.0, size.x)   # the old screen stays only right of the band
	var k := _tw() / maxf(size.x, 1.0)
	_atlas.region = Rect2(x0 * k, 0, maxf(_tw() - x0 * k, 1.0), _th())
	shot.set_anchors_preset(Control.PRESET_FULL_RECT)
	shot.offset_left = x0
	shot.visible = x0 < size.x - 1.0


var _full: Texture2D
var _atlas: AtlasTexture


func _tw() -> float:
	return float((_full if _full else shot.texture).get_width())


func _th() -> float:
	return float((_full if _full else shot.texture).get_height())


func _draw() -> void:
	var cx := _cx()
	var night := Color("#22152f")
	for i in 52:   # the band: dark in the middle, soft at both sides
		var x := cx - 260.0 + i * 10.0
		var a := clampf(1.0 - absf(x + 5.0 - cx) / 260.0, 0.0, 1.0)
		draw_rect(Rect2(x, 0, 10.5, size.y), Color(night, a * a * 0.95))
	for s in _stars:
		var x: float = cx + s.x
		var a := clampf(1.0 - absf(x - cx) / 220.0, 0.0, 1.0)
		if a > 0.12:
			draw_circle(Vector2(x, s.y * size.y), s.z, Color(1.0, 0.93, 0.82, a))
