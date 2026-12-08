extends RefCounted
## Milestones: per date, a first kiss, a first small tiff with its make-up, and a ten-evening anniversary.
## Words: milestones_data.gd. Wiring: DECISIONS.md, v1.4. Counts in-game evenings only (save.evenings).
##
##   check(save, id, activity) -> {"key", "title", "steps"} or {}   call once per evening when the steps are built;
##                                 a hit is recorded at once (ms_done)
##   settle(save)                 the evening ended (after save.evenings counts it): the album gets the moment
##   rollback(save)               "Leave the date": the milestone comes back next time, the album never saw it
##   list(save, id) -> String     one line for the log / shelf ("" if none yet)
##   steps(id, key) -> Array      the scene again, for an album replay
##
## Triggers (one milestone per evening, never on a calendar-beat evening or a finale, never after a friends ending):
##   kiss   a date evening (activity "date") with KISS_HEARTS or more hearts
##   tiff   any date, help or rest evening TIFF_AFTER or more evenings after the kiss
##   anniv  any date, help or rest evening ANNIV_EVENINGS or more after your first date with them (after the kiss)
## Save keys: ms_done {id: {key: evening}}, ms_first {id: evening}, ms_live, ms_leave (a new shore leave starts them
## over, like hearts), ms_ever (["id:key"], kept across leaves, like found endings).
##
## Album hook: if res://scripts/features/album.gd exists and has a static add(save, id, key, title, evening), or an
## autoload named Album has add(...), it is called once per milestone, when the evening has been played (settle(),
## or at the latest the next check() or list()). Keys: first_kiss, first_tiff, anniversary (MD.ALBUM_KEYS).

const MD := preload("res://scripts/features/milestones_data.gd")
const Cal := preload("res://scripts/features/calendar.gd")
const D := preload("res://scripts/data.gd")

const KISS_HEARTS := 6
const TIFF_AFTER := 3
const ANNIV_EVENINGS := 10
const ACTIVE := ["date", "help", "rest"]

static var album_path := "res://scripts/features/album.gd"


static func _sync(save: Dictionary) -> void:
	var lv := int(save.get("leaves", 1))
	if int(save.get("ms_leave", -1)) != lv:
		save["ms_leave"] = lv
		save["ms_done"] = {}
		save["ms_first"] = {}
		save["ms_live"] = {}


static func check(save: Dictionary, id: String, activity: String) -> Dictionary:
	if not MD.SCENES.has(id):
		return {}
	_sync(save)
	settle(save)
	var ev := int(save.get("evenings", 0)) + 1
	var first: Dictionary = save.ms_first
	if activity == "date" and not first.has(id):
		first[id] = ev
	save["ms_live"] = {}
	if not ACTIVE.has(activity):
		return {}
	if String((save.get("ended", {}) as Dictionary).get(id, "")) == "friends":
		return {}
	var cal_live: Dictionary = save.get("cal_live", {})
	if not Cal.beat(save).is_empty() or int(cal_live.get("evening", -1)) == ev:
		return {}   # tonight belongs to the calendar (before or after Calendar.wrap); the milestone waits a night
	if activity == "date" and _finale_next(save, id):
		return {}
	var done: Dictionary = (save.ms_done as Dictionary).get(id, {})
	var key := ""
	if not done.has("kiss"):
		if activity == "date" and int((save.get("hearts", {}) as Dictionary).get(id, 0)) >= KISS_HEARTS:
			key = "kiss"
	elif not done.has("tiff"):
		if ev >= int(done.kiss) + TIFF_AFTER:
			key = "tiff"
	elif not done.has("anniv"):
		if first.has(id) and ev >= int(first[id]) + ANNIV_EVENINGS:
			key = "anniv"
	if key == "":
		return {}
	done[key] = ev
	save.ms_done[id] = done
	save["ms_live"] = {"id": id, "key": key, "evening": ev}
	var ever: Array = save.get("ms_ever", [])
	if not ever.has(id + ":" + key):
		ever.append(id + ":" + key)
	save["ms_ever"] = ever
	return {"key": key, "title": String(MD.SCENES[id][key].title), "steps": steps(id, key)}


static func _finale_next(save: Dictionary, id: String) -> bool:
	var r: Array = D.route(id)
	var st := int((save.get("step", {}) as Dictionary).get(id, 0))
	return st < r.size() and bool(r[st].get("finale", false))


static func rollback(save: Dictionary) -> void:
	var live: Dictionary = save.get("ms_live", {})
	if live.is_empty() or int(live.get("evening", -1)) != int(save.get("evenings", 0)) + 1:
		return
	var done: Dictionary = (save.get("ms_done", {}) as Dictionary).get(live.id, {})
	done.erase(live.key)
	save["ms_live"] = {}


## Call after _end_date has counted the evening. Hands a played milestone to the album (once).
static func settle(save: Dictionary) -> void:
	var live: Dictionary = save.get("ms_live", {})
	if live.is_empty() or int(live.get("evening", 0)) > int(save.get("evenings", 0)):
		return   # nothing pending, or tonight is still being played
	save["ms_live"] = {}
	var id := String(live.id)
	var k := String(live.key)
	var who: String = D.CAST[id].name if D.CAST.has(id) else id
	_album_call("add", [save, id, String(MD.ALBUM_KEYS[k]), String(MD.ALBUM_TITLES[k]) % who, int(live.evening)])


static func steps(id: String, key: String) -> Array:
	if not MD.SCENES.has(id) or not MD.SCENES[id].has(key):
		return []
	return (MD.SCENES[id][key].steps as Array).duplicate(true)


static func done(save: Dictionary, id: String) -> Dictionary:
	_sync(save)
	return (save.ms_done as Dictionary).get(id, {})


static func list(save: Dictionary, id: String) -> String:
	settle(save)
	var d := done(save, id)
	var parts: Array = []
	for k in MD.KEYS:
		if d.has(k):
			parts.append("%s: %s (evening %d)" % [MD.KIND_NAMES[k], MD.SCENES[id][k].title, int(d[k])])
	return ("Milestones · " + " · ".join(parts)) if not parts.is_empty() else ""


static func _album_call(method: String, args: Array) -> void:
	if album_path != "" and ResourceLoader.exists(album_path):
		var A = load(album_path)
		if A is Script:
			for m in (A as Script).get_script_method_list():
				if String(m.name) == method and (int(m.flags) & METHOD_FLAG_STATIC):
					A.callv(method, args)
					return
	var tree := Engine.get_main_loop() as SceneTree
	if tree and tree.root:
		var node := tree.root.get_node_or_null("Album")
		if node and node.has_method(method):
			node.callv(method, args)
