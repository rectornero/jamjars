extends SceneTree
## Screens to PNG: xvfb-run godot --path . -s tests/shots.gd -- --shot   (writes /tmp/od_*.png)
var main
var step := 0
var lo

func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)

func _save(p: String) -> void:
	root.get_viewport().get_texture().get_image().save_png(p)
	print("saved ", p)

func _process(_d: float) -> bool:
	step += 1
	match step:
		5: main._age_gate()
		12: _save("/tmp/od_01_agegate.png"); main.save.name = "Robin"; main._title()
		20: _save("/tmp/od_02_title.png"); main._pick_date()
		28: _save("/tmp/od_03_pick.png"); main._pick_place("matilda")
		36: _save("/tmp/od_04_place.png"); main._start_date("matilda", "shore")
		44: main._advance(); main._advance()
		50: _save("/tmp/od_05_date.png")
		52:
			while not main._waiting_choice and not main._queue.is_empty():
				main._advance()
		58: _save("/tmp/od_06_choice.png")
		60:
			main.save.hearts["aria"] = 20; main.save.step["aria"] = 5
			main.save.tones["aria"] = {"playful": 3}
			main._start_date("aria", "hall")
			while not main._waiting_choice and not main._queue.is_empty():
				main._advance()
		66: _save("/tmp/od_07_finale.png"); main._finale("stay")
		110: _save("/tmp/od_08_closer.png")
		112:
			for c in main.root.get_children():
				if c.has_method("_finish"): c._finish()
		300: _save("/tmp/od_09_lights_a.png")
		480: _save("/tmp/od_10_lights_b.png")
		640: _save("/tmp/od_10_lights_c.png")
		650:
			for c in main.root.get_children():
				if c.has_method("_finish"): c._finish()
		700: _save("/tmp/od_11_after.png")
		702:
			while not main._queue.is_empty():
				main._advance()
			main._advance()
		710: _save("/tmp/od_12_result.png"); main._open_gacha()
		720: _save("/tmp/od_13_gacha.png"); main._shelf()
		728: _save("/tmp/od_14_shelf.png"); main.save.step["matilda"] = 2; main._pick_date()
		730: main._show_note("matilda", 1)
		736: _save("/tmp/od_16_note.png"); main._credits()
		742: _save("/tmp/od_15_credits.png"); main._minigame("wilhelm")
		760: _save("/tmp/od_17_together.png"); return true
	return false
