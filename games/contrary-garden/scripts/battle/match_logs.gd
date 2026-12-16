extends RefCounted
## Match logs (Nero 14:57 + 15:14 "automatically saves all the logs, and I can export them, all together").
## Every match is saved (after each round, so a quit match keeps its log) as user://match_logs/<start>_<rival>.txt.
## Export joins them all into one text: copied to the clipboard and written as one file
## (PC: on the Desktop, and the folder opens; phone: Documents if allowed, else the clipboard only).
const DIR := "user://match_logs"

static func save(name: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	var f := FileAccess.open("%s/%s.txt" % [DIR, name], FileAccess.WRITE)
	if f != null:
		f.store_string(text)
		f.close()

static func count() -> int:
	return _files().size()

const MARKS := "user://match_logs_exported.json"   # file name -> modified time when it was exported

static func _files() -> Array:
	if not DirAccess.dir_exists_absolute(DIR):
		return []
	var files := Array(DirAccess.get_files_at(DIR)).filter(func(f): return str(f).ends_with(".txt"))
	files.sort()
	return files

static func _marks() -> Dictionary:
	if not FileAccess.file_exists(MARKS):
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(MARKS))
	return d if d is Dictionary else {}

static func _mt(fn: String) -> int:
	return int(FileAccess.get_modified_time("%s/%s" % [DIR, fn]))

## Logs not exported yet (or changed since: a match that went on after an export).
static func pending() -> Array:
	var mk := _marks()
	return _files().filter(func(fn): return int(mk.get(fn, -1)) != _mt(fn))

static func all_text(only: Array = []) -> String:
	var files := only if not only.is_empty() else _files()
	if files.is_empty():
		return ""
	var out: PackedStringArray = ["Contrary Garden match logs: %d matches, exported %s" % [files.size(), Time.get_datetime_string_from_system()]]
	for fn in files:
		out.append("\n===== %s =====" % fn)
		out.append(FileAccess.get_file_as_string("%s/%s" % [DIR, fn]))
	return "\n".join(out)

## Deletes the logs that were already exported (unchanged since). Returns how many went.
static func clear_exported() -> int:
	var mk := _marks()
	var n := 0
	for fn in _files():
		if int(mk.get(fn, -1)) == _mt(fn):
			DirAccess.remove_absolute("%s/%s" % [DIR, fn])
			mk.erase(fn)
			n += 1
	var f := FileAccess.open(MARKS, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(mk))
	return n

## Nero 15:51: export only the new ones by default (all = true exports everything).
## Copies to the clipboard; PC opens a real Save dialog (no Explorer window); phone writes to
## Documents/Downloads. Returns a short line for the toast.
static func export_all(all := false) -> String:
	var files := _files() if all else pending()
	if files.is_empty():
		return "No new matches since your last export." if count() > 0 else "No matches recorded yet."
	var text := all_text(files)
	DisplayServer.clipboard_set(text)
	var mk := _marks()
	for fn in files:
		mk[fn] = _mt(fn)
	var mf := FileAccess.open(MARKS, FileAccess.WRITE)
	if mf != null:
		mf.store_string(JSON.stringify(mk))
		mf.close()
	var n := files.size()
	var fname := "ContraryGarden-match-logs-%s.txt" % Time.get_datetime_string_from_system().replace(":", "-")
	if not OS.has_feature("mobile") and DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE):
		var cb := func(ok: bool, paths: PackedStringArray, _fi: int) -> void:
			if ok and paths.size() > 0:
				var g := FileAccess.open(paths[0], FileAccess.WRITE)
				if g != null:
					g.store_string(text)
					g.close()
		DisplayServer.file_dialog_show("Save match logs", OS.get_system_dir(OS.SYSTEM_DIR_DESKTOP), fname, false, DisplayServer.FILE_DIALOG_MODE_SAVE_FILE, PackedStringArray(["*.txt ; Text file"]), cb)
		return "%d matches copied: paste them in the chat, or pick where to save the file." % n
	var dirs: Array = [OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS), OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)]
	if not OS.has_feature("mobile"):
		dirs = [OS.get_system_dir(OS.SYSTEM_DIR_DESKTOP), OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)]
	for d in dirs:
		if str(d) == "":
			continue
		var path := str(d).path_join(fname)
		var f := FileAccess.open(path, FileAccess.WRITE)
		if f != null:
			f.store_string(text)
			f.close()
			return "%d matches copied, and saved as %s" % [n, path]
	var g2 := FileAccess.open("user://" + fname, FileAccess.WRITE)
	if g2 != null:
		g2.store_string(text)
		g2.close()
	return "%d matches copied: paste them in the chat." % n
