extends SceneTree
## QA (meta): screenshots at 150% text. XDG_DATA_HOME=/tmp/qa/meta_xdg timeout 60 xvfb-run -a godot --path . -s tests/qa/meta_bigtext.gd
func _initialize() -> void:
	var cfg := ConfigFile.new(); cfg.set_value("jj", "text_scale", 1.25); cfg.save("user://jj_settings.cfg")
	_run.call_deferred()
func _snap(n: String) -> void:
	for i in 5: await process_frame
	root.get_texture().get_image().save_png("/tmp/qa/shots/meta_text125_%s.png" % n)
func _run() -> void:
	var m = load("res://main.tscn").instantiate(); root.add_child(m)
	await _snap("title")
	m._hangar(); await _snap("hangar")
	m._settings_screen(); await _snap("settings")
	m._rescue(); await _snap("rescue")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://jj_settings.cfg"))
	quit()
