extends SceneTree
## Our Date embeds "Evenings with the crew": checks the place_root contract.
## godot --headless --path . -s tests/place_exit_test.gd

var fired := false

func _initialize() -> void:
	_run.call_deferred()


func _find(n: Node, text: String) -> Button:
	for c in n.get_children():
		if c is Button and c.text == text:
			return c
		var f := _find(c, text)
		if f:
			return f
	return null


func _run() -> void:
	var host := Control.new()
	root.add_child(host)
	var m: Control = load("res://scripts/place/place_root.gd").new()
	m.shot_mode = true
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	host.add_child(m)
	await process_frame
	assert(m.has_signal("exit"))
	assert(m.st.SAVE_PATH == "user://our_place.json")
	m.exit.connect(func(): fired = true; m.queue_free())
	var b := _find(m, "Back to the title")
	if b == null:
		push_error("no Back to the title button")
		quit(1); return
	b.emit_signal("pressed")
	await process_frame
	await process_frame
	if not fired or is_instance_valid(m):
		push_error("exit did not fire or node not freed")
		quit(1); return
	print("PLACE EXIT OK")
	quit(0)
