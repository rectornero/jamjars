extends SceneTree
## Depth A in motion: the pointer sweeps left to right, then the view leans in to the music box.
##   xvfb-run ... -s tests/depth_motion.gd -- [id] [scene]  -> /tmp/shots/motion/f_###.png (stitch with ffmpeg or PIL)
const Hub := preload("res://scripts/warm/hub.gd")
var main
var t := 0.0
var started := -1.0
var n := 0
var id := "aria"
var scene := "life"
const FRAMES := 72

func _initialize() -> void:
	var args: Array = []
	for a in OS.get_cmdline_user_args():
		if not a.begins_with("--"):
			args.append(a)
	if args.size() > 0:
		id = args[0]
	if args.size() > 1:
		scene = args[1]
	DirAccess.make_dir_recursive_absolute("/tmp/shots/motion")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)

func _process(d: float) -> bool:
	t += d
	if started < 0.0 and t > 0.5:
		var s: Dictionary = main.save
		s["name"] = "Robin"
		s["evenings"] = 12
		s["hub_list"] = false
		var day := "%d:%d" % [int(s.get("leaves", 1)), int(s.get("evenings", 0))]
		s["breakfast_day"] = day
		var nk: String = load("res://scripts/features/notes.gd").KEY
		if not (s.get(nk) is Dictionary):
			s[nk] = {}
		s[nk]["day"] = day
		s.hearts[id] = 10
		if not (s.get("hub_scene") is Dictionary):
			s["hub_scene"] = {}
		s.hub_scene[id] = scene
		Hub.depth_mode = "A"
		Hub.depth_pointer = Vector2(-1, -0.2)
		main._pick_place(id)
		started = t
	elif started >= 0.0 and t - started > 1.2:
		var hub = main.warm.hub_page
		var u := float(n) / 40.0
		if n < 40:
			Hub.depth_pointer = Vector2(lerpf(-1.0, 1.0, 0.5 - 0.5 * cos(u * PI)), lerpf(-0.2, 0.25, u))
		elif n == 40:
			Hub.depth_pointer = Vector2.ZERO
			hub._drift = Vector2(1.0, 0.25)
			for o in hub.options:
				if o.kind == "mini":
					hub._on_hover(true, o)
		root.get_viewport().get_texture().get_image().save_png("/tmp/shots/motion/f_%03d.png" % n)
		n += 1
		if n >= FRAMES:
			Hub.depth_mode = "flat"
			Hub.depth_pointer = Vector2.ZERO
			return true
	return false
