extends SceneTree
## Visual check: 4 portraits at blush 0 / 0.4 / 0.8 / 1.0 plus a heartbeat at 0.8.
## Run: xvfb-run -a godot --path . -s tests/warm_portrait_test.gd  -> /tmp/warm_portrait.png

const Portrait := preload("res://scripts/warm/warm_portrait.gd")
const Heartbeat := preload("res://scripts/warm/heartbeat.gd")

var _time := 0.0
var _done := false
var _beats := 0


func _initialize() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#3a2450")
	bg.size = Vector2(1280, 720)
	root.add_child(bg)
	var ids := ["wilhelm", "martin", "matilda", "aria"]
	var blush := [0.0, 0.4, 0.8, 1.0]
	var mood := "neutral"
	if OS.get_environment("WARM_MOOD") != "":
		mood = OS.get_environment("WARM_MOOD")
	for i in 4:
		var p: Control = Portrait.new()
		root.add_child(p)
		p.size = Vector2(420, 720)
		p.position = Vector2(8 + i * 312, 60)
		p.scale = Vector2(0.75, 0.75)
		p.setup(load("res://assets/figures/%s_%s.png" % [ids[i], mood]), ids[i], false)
		p.set_blush(1.0 if OS.get_environment("WARM_ALL") != "" else blush[i])
		if i == 1:
			p.react("bright")
	var h: Control = Heartbeat.new()
	root.add_child(h)
	h.size = Vector2(110, 110)
	h.position = Vector2(1160, 600)
	h.setup(false)
	h.set_level(0.8)
	h.beat.connect(func(): _beats += 1)


func _process(delta: float) -> bool:
	_time += delta
	if _time > 2.2 and not _done:
		_done = true
		var img := root.get_texture().get_image()
		var out := OS.get_environment("WARM_OUT") if OS.get_environment("WARM_OUT") != "" else "/tmp/warm_portrait.png"
		img.save_png(out)
		print("saved ", out, " beats=", _beats)
		return true
	return false
