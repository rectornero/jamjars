extends SceneTree
## QA: run against an exported pck/exe: godot --headless --main-pack <file> -s <abs path to this>
func _initialize() -> void:
	print("name=", ProjectSettings.get_setting("application/config/name"), " version=", ProjectSettings.get_setting("application/config/version", "?"))
	var D = load("res://scripts/data.gd")
	var names := []
	for st in D.STAGES: names.append(st.name)
	print("stages=", names)
	var m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await create_timer(2.0).timeout
	print("main ok, children=", m.get_child_count())
	quit()
