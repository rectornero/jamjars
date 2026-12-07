extends SceneTree
## Naive playtester: walks toward the gate, sometimes wanders, never undoes. 200 tries per room, 200 moves max.
## Prints win rate, panics and freezes, so too-easy or brutal rooms stand out.
##   godot --headless --path . -s tests/bot.gd
const R := preload("res://scripts/rules.gd")
const LV := preload("res://scripts/levels.gd")
const DIRS := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i.ZERO]

func _init() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 7
	for i in LV.ROOMS.size():
		var room: Dictionary = LV.ROOMS[i]
		var wins := 0; var panics := 0; var freezes := 0; var refusals := 0; var best := 9999
		for t in 200:
			var b = R.from_rows(room.rows)
			for k in 200:
				var d: Vector2i
				if rng.randf() < 0.55:
					var to: Vector2i = b.exit_pos - b.hero
					d = Vector2i(signi(to.x), 0) if (absi(to.x) >= absi(to.y) and to.x != 0) or to.y == 0 else Vector2i(0, signi(to.y))
				else:
					d = DIRS[rng.randi() % 5]
				var r: Dictionary = b.step(d)
				for e in r.events:
					if e.type == "panic": panics += 1
					if e.type == "refuse": refusals += 1
				if b.state != "play": break
			if b.state == "won":
				wins += 1; best = mini(best, b.moves)
			elif b.state == "frozen":
				freezes += 1
		print("%2d %-20s par %2d  bot wins %3d%%  best %4s  panics/try %.1f  freezes %3d%%  refusals/try %.1f" % [i + 1, room.name, room.par,
			wins * 100 / 200, str(best) if wins else "-", panics / 200.0, freezes * 100 / 200, refusals / 200.0])
	quit()
