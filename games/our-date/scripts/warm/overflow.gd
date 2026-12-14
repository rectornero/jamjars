extends ColorRect
## When her feelings overflow, the world behind her goes soft (Nero 14 Dec 12:50 UTC: "Lens can be used when
## emotions overflow"; as a constant effect he did not like it). Sits between the place and her figure.
##   pulse(hold)  soft for `hold` seconds, then clears;  hold_on() / let_go()  soft until let go.
## Used: the evening page when she catches you looking and when you point at an open night door; dates on a
## line with {"overflow": true} in its meta and while the last-night question waits for your answer.

const LENS := preload("res://scripts/warm/lens.gdshader")

var reduced := false
var amount := 0.0
var _want := 0.0
var _until := -1.0
var _t := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var mat := ShaderMaterial.new()
	mat.shader = LENS
	material = mat
	visible = false


func pulse(hold := 2.6) -> void:
	_want = 1.0
	_until = _t + hold


func hold_on() -> void:
	_want = 1.0
	_until = -1.0


func let_go() -> void:
	_want = 0.0
	_until = -1.0


func _process(delta: float) -> void:
	_t += delta
	if _until >= 0.0 and _t > _until:
		let_go()
	amount = _want if reduced else move_toward(amount, _want, delta * (4.0 if _want > amount else 1.6))
	visible = amount > 0.01
	(material as ShaderMaterial).set_shader_parameter("amount", amount)
