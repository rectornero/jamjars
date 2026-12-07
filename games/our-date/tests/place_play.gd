extends SceneTree
## Clicks through the real screens: godot --headless --path . -s tests/place_play.gd
## Plays 20 evenings by pressing the same buttons a player would. Fails loudly on script errors.

func _initialize() -> void:
	_run.call_deferred()


func _buttons(n: Node, out: Array) -> void:
	for c in n.get_children():
		if c is Button and c.visible and not c.disabled:
			out.append(c)
		_buttons(c, out)


func _run() -> void:
	var m = load("res://scripts/place/place_root.gd").new()
	m.shot_mode = true
	root.add_child(m)
	m.st.wipe()
	m.st = preload("res://scripts/place/state.gd").new()
	m.st.intro_seen = true
	m.st.guide_seen = true
	m.show_ship()
	var talks := 0
	var duos := 0
	for ev in 20:
		# every other evening, sit with a pair first if one has a scene waiting
		if ev % 2 == 1:
			for r in preload("res://scripts/place/data.gd").ROOM_ORDER:
				if m.st.duo_key(r) != "" and m.st.sits_left > 0:
					m.room = r
					m.show_ship()
					await process_frame
					var hb := []
					_buttons(m.layer_ui, hb)
					for b in hb:
						if b.text.begins_with("Sit with "):
							b.pressed.emit()
							duos += 1
							var g2 := 0
							while g2 < 30 and m._waiting_click:
								g2 += 1
								m._talk_text.visible_ratio = 1.0
								m._next_step()
								await process_frame
							break
					break
		for seat in 3:
			if m.st.sits_left <= 0:
				break
			var who := ""
			for r in preload("res://scripts/place/data.gd").ROOM_ORDER:
				for id in m.st.people_in(r):
					if not m.st.sat_with.has(id) and who == "":
						who = id; m.room = r
			if who == "":
				break
			m.show_ship()
			await process_frame
			m.start_talk(who)
			var guard := 0
			while guard < 60:
				guard += 1
				await process_frame
				if m._waiting_click:
					m._talk_text.visible_ratio = 1.0
					m._next_step()
					continue
				var bs := []
				_buttons(m._talk_choices, bs)
				if bs.is_empty():
					break
				var b: Button = bs[(ev + seat) % bs.size()]
				if b.text == "Back to the ship":
					b.pressed.emit()
					break
				b.pressed.emit()
			talks += 1
		m.show_evening_end()
		await process_frame
	var lit := 0
	for id in m.st.talks_done:
		lit += m.st.talks_done[id]
	print("PLAY OK: duos %d, evenings %d, talks %d, stories+visits %d, keepsakes %d, barley %d, answers %d" % [duos, m.st.evening - 1, talks, lit, m.st.keepsakes.size(), m.gacha.balance("barley"), m.st.answers.size()])
	m.show_gacha(func(): pass)
	await process_frame
	m.st.wipe()
	quit()
