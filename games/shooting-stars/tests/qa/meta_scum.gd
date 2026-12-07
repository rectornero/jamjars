extends SceneTree
## QA (meta): save-scum and Open the hangar through main.tscn. XDG_DATA_HOME=/tmp/qa/meta_xdg timeout 60 godot --headless --path . -s tests/qa/meta_scum.gd
const D := preload("res://scripts/data.gd")
const SAVE := "user://shooting_stars_save.json"
func _initialize() -> void:
	if FileAccess.file_exists(SAVE): DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	_run.call_deferred()
func _run() -> void:
	var m = load("res://main.tscn").instantiate(); root.add_child(m)
	for i in 3: await process_frame
	print("fresh: save on disk before any action: %s; seed in memory %s" % [FileAccess.file_exists(SAVE), str(m.save.get("seed"))])
	m._rescue(); await process_frame
	var panel = m.root.get_child(m.root.get_child_count() - 1)
	var lum0: int = m.gacha.balance("lumens")
	panel._do_pull("lumens", 1)
	var sv = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	print("after 1 lumens pull: disk rng_state==mem %s, disk seed==mem %s, owned on disk %d, lumens %d->%d" % [str(sv.gacha.rng_state) == str(m.gacha.rng.state), str(int(sv.seed)) == str(m.save.seed), sv.gacha.owned.size(), lum0, m.gacha.balance("lumens")])
	var next_mem: Array = m.gacha.pull("rescue", "lumens", 1)  # what the next pull is
	# simulate quitting before that pull reached disk: reload from the pre-pull disk save
	var m2 = load("res://main.tscn").instantiate()
	m2.gacha = null
	m.queue_free(); await process_frame
	FileAccess.open(SAVE, FileAccess.WRITE).store_string(JSON.stringify(sv))
	root.add_child(m2); for i in 2: await process_frame
	var again: Array = m2.gacha.pull("rescue", "lumens", 1)
	print("reload: same next result after reload: %s (%s vs %s)" % [next_mem[0].id == again[0].id, next_mem[0].id, again[0].id])
	# Open the hangar
	m2.gacha.unlock_all(true)
	var stages_open := true
	for i in D.STAGES.size(): if not m2._stage_open(i): stages_open = false
	var gear_all := true
	for g in D.GEAR: if not m2._owns_gear(g): gear_all = false
	var ships_all := true
	for s in D.SHIPS: if not m2._owns_ship(s): ships_all = false
	print("open hangar: stages %s gear %s ships %s" % [stages_open, gear_all, ships_all])
	m2.sel.ship = "jackpot"; m2.sel.gear = ["heart_lantern", "gold_contract"]
	m2.gacha.unlock_all(false); m2._hangar(); await process_frame
	print("hangar closed again: ship reset to %s, gear %s" % [m2.sel.ship, str(m2.sel.gear)])
	quit()
