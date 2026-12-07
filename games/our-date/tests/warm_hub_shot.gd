extends SceneTree
## Pictures of the character-centred evening page, one room at a time, without the rest of the game:
##   xvfb-run -a godot --path . -s tests/warm_hub_shot.gd -- --shot [clem delia charlotte mara]
## Writes /tmp/hub_<id>_a.png (the night not ready yet) and /tmp/hub_<id>_b.png (ready, pointer on it).

const Hub := preload("res://scripts/warm/hub.gd")
const Stub := preload("res://tests/warm_hub_stub.gd")

var ids: Array = []
var i := 0
var phase := 0
var t := 0.0
var mark := 0.0
var hub: Control
var holder: Control


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if Hub.ROOMS.has(a):
			ids.append(a)
	if ids.is_empty():
		ids = Hub.ROOMS.keys()
	holder = Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(holder)
	_show(false)


func _show(open: bool) -> void:
	for c in holder.get_children():
		c.queue_free()
	hub = Hub.new()
	hub.setup(Stub.ctx(ids[i], open), Stub.fonts(), false, 1.0, false)
	holder.add_child(hub)
	mark = t


func _process(d: float) -> bool:
	t += d
	if phase == 0 and t - mark > 1.0:
		_save("a")
		_show(true)
		phase = 1
	elif phase == 1 and t - mark > 0.4:
		for o in hub.options:
			if o.kind == "night":
				Input.warp_mouse(o.position + o.size * 0.5)
		phase = 2
		mark = t
	elif phase == 2 and t - mark > 1.0:
		_save("b")
		i += 1
		if i >= ids.size():
			return true
		phase = 0
		Input.warp_mouse(Vector2(640, 30))
		_show(false)
	return false


func _save(tag: String) -> void:
	var p := "/tmp/hub_%s_%s.png" % [ids[i], tag]
	root.get_viewport().get_texture().get_image().save_png(p)
	print("saved ", p)
