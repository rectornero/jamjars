extends SceneTree
## Runs a few talks with typing, voices and tweens on (not shot mode), to catch runtime errors.

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var m = load("res://scripts/place/place_root.gd").new()
	root.add_child(m)
	m.st.wipe()
	m.st = preload("res://scripts/place/state.gd").new()
	m.st.intro_seen = true
	m.st.guide_seen = true
	m.room = "bridge"
	m.show_ship()
	await process_frame
	for who in ["nero", "zephir"]:
		m.start_talk(who)
		for i in 4000:
			await process_frame
			if m._waiting_click and m._talk_text.visible_ratio >= 1.0:
				m._next_step()
			elif not m._waiting_click and m._talk_choices.get_child_count() > 0:
				var c = m._talk_choices.get_child(0)
				if c is HBoxContainer:
					c = c.get_child(0)
				if c is Button:
					if c.text == "Back to the ship":
						c.pressed.emit()
						break
					c.pressed.emit()
	print("LIVE OK: talks ", m.st.talks_done)
	m.st.wipe()
	quit()
