extends SceneTree
## Depth B in motion: she speaks (the room softens), goes quiet (it clears), you point at the music box (soft again).
##   xvfb-run ... -s tests/lens_motion.gd -- [id] [scene]  -> /tmp/shots/lens/f_###.png (stitch with ffmpeg or PIL)
const Hub := preload("res://scripts/warm/hub.gd")
var main
var t := 0.0
var started := -1.0
var n := 0
var id := "aria"
var scene := "life"
const FRAMES := 150

func _initialize() -> void:
	var args: Array = []
	for a in OS.get_cmdline_user_args():
		if not a.begins_with("--"):
			args.append(a)
	if args.size() > 0:
		id = args[0]
	if args.size() > 1:
		scene = args[1]
	DirAccess.make_dir_recursive_absolute("/tmp/shots/lens")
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
		Hub.depth_mode = "B"
		main._pick_place(id)
		started = t
	elif started >= 0.0 and t - started > 1.2:
		var hub = main.warm.hub_page
		if n == 0:
			hub._say("Last guest's gone. Well. Second-to-last.", "", 1.6)
		elif n == 70:
			hub.card.fade()
		elif n == 100:
			for o in hub.options:
				if o.kind == "mini":
					hub._on_hover(true, o)
		root.get_viewport().get_texture().get_image().save_png("/tmp/shots/lens/f_%03d.png" % n)
		n += 1
		if n >= FRAMES:
			Hub.depth_mode = "flat"
			return true
	return false
