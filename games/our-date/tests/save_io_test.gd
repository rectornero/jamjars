extends SceneTree
## Safe saves: a broken save falls back to the .bak; a wipe clears both.
const SaveIO := preload("res://scripts/save_io.gd")

func _initialize() -> void:
	var p := "user://zz_save_io_test.json"
	SaveIO.wipe(p)
	assert(SaveIO.read_json(p) == null)
	assert(SaveIO.write_json(p, {"n": 1}))
	assert(SaveIO.write_json(p, {"n": 2}))
	assert(int(SaveIO.read_json(p).n) == 2)
	assert(FileAccess.file_exists(p + ".bak"))
	assert(not FileAccess.file_exists(p + ".tmp"))
	var f := FileAccess.open(p, FileAccess.WRITE)   # a save cut off mid-write
	f.store_string("{\"n\": 3, \"half")
	f.close()
	assert(int(SaveIO.read_json(p).n) == 1, "falls back to the backup")
	SaveIO.wipe(p)
	assert(SaveIO.read_json(p) == null)
	print("save_io_test: PASS")
	quit()
