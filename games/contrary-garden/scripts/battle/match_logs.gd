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
	return DirAccess.get_files_at(DIR).size() if DirAccess.dir_exists_absolute(DIR) else 0

static func all_text() -> String:
	if not DirAccess.dir_exists_absolute(DIR):
		return ""
	var files := Array(DirAccess.get_files_at(DIR))
	files.sort()
	var out: PackedStringArray = ["Contrary Garden match logs: %d matches, exported %s" % [files.size(), Time.get_datetime_string_from_system()]]
	for fn in files:
		out.append("\n===== %s =====" % fn)
		out.append(FileAccess.get_file_as_string("%s/%s" % [DIR, fn]))
	return "\n".join(out)

## Returns a short line saying where the logs went.
static func export_all() -> String:
	var n := count()
	if n == 0:
		return "No matches recorded yet."
	var text := all_text()
	DisplayServer.clipboard_set(text)
	var fname := "ContraryGarden-match-logs-%s.txt" % Time.get_datetime_string_from_system().replace(":", "-")
	var dirs: Array = []
	if OS.has_feature("mobile"):
		dirs = [OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS), OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)]
	else:
		dirs = [OS.get_system_dir(OS.SYSTEM_DIR_DESKTOP), OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)]
	for d in dirs:
		if str(d) == "":
			continue
		var path := str(d).path_join(fname)
		var f := FileAccess.open(path, FileAccess.WRITE)
		if f != null:
			f.store_string(text)
			f.close()
			if not OS.has_feature("mobile"):
				OS.shell_open(str(d))
			return "%d matches copied, and saved as %s" % [n, path]
	# always keep one export inside the game folder too
	var g := FileAccess.open("user://" + fname, FileAccess.WRITE)
	if g != null:
		g.store_string(text)
		g.close()
	return "%d matches copied: paste them in the chat." % n
