extends RefCounted
## Safe saves (1.0 review P1, 10 Dec): never write a save in place.
## write_json: write <path>.tmp, check it reads back, move the old save to <path>.bak, rename .tmp into place.
## read_json: the save, or the .bak when the save is missing or broken (a kill mid-write can't lose progress).

const VERSION := 1   # bump when the save layout changes, and migrate in the caller's load


static func write_json(path: String, data: Dictionary) -> bool:
	var tmp := path + ".tmp"
	var text := JSON.stringify(data, "\t")
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(text)
	f.flush()
	f.close()
	var back = JSON.parse_string(FileAccess.get_file_as_string(tmp))
	if not (back is Dictionary):
		return false
	var abs_path := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(abs_path + ".bak")
		DirAccess.rename_absolute(abs_path, abs_path + ".bak")
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), abs_path) == OK


static func read_json(path: String) -> Variant:
	for p in [path, path + ".bak", path + ".tmp"]:
		if FileAccess.file_exists(p):
			var d = JSON.parse_string(FileAccess.get_file_as_string(p))
			if d is Dictionary:
				return d
	return null


## A new game: the save and its .bak and .tmp all go, so nothing old comes back from the backup.
static func wipe(path: String) -> void:
	for p in [path, path + ".bak", path + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
