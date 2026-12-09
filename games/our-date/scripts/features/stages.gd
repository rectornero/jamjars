extends RefCounted
## Relationship stages (Nero, 9 Dec 2026): what they say to you changes as you go from getting to know them,
## to dating, to being together after your first night. Words: talks_data.gd, generated from data/talks.json
## (edit on the "Our Place Talks" page, then run tools/import_talks.py).
##
##   stage(save, id) -> "strangers" | "dating" | "lovers"
##       strangers: the first-kiss milestone has not happened yet
##       dating:    after the first kiss, before your first night together
##       lovers:    after your first night together (N.nights >= 1)
##   steps(save, id, kind) -> Array    kind "greet", "talk" or "goodnight"; [] when there is nothing to say
##       greet and goodnight cycle through their stage's lines. A talk plays once each; when a stage's talks
##       are used up it returns [] (no repeats). Seen ids are kept in save.talks_seen[id].
##   preview(id, stage, kind) -> Array  all talks of one kind, for tests and a future replay shelf
##
## Wiring (build thread's call, main.gd): greet after the place line in _start_date, talk before the evening's
## scene, goodnight after it. Talks give no hearts and change no needs, like keepsakes: they are for knowing them.

const TD := preload("res://scripts/features/talks_data.gd")
const Ms := preload("res://scripts/features/milestones.gd")
const N := preload("res://scripts/needs.gd")
const Album := preload("res://scripts/features/album.gd")   # stage pictures (talks with a cg)


static func stage(save: Dictionary, id: String) -> String:
	if N.nights(save, id) >= 1:
		return "lovers"
	if Ms.done(save, id).has("kiss"):
		return "dating"
	return "strangers"


static func preview(id: String, st: String, kind: String) -> Array:
	return ((TD.TALKS.get(id, {}) as Dictionary).get(st, {}) as Dictionary).get(kind, [])


static func steps(save: Dictionary, id: String, kind: String) -> Array:
	var pool := preview(id, stage(save, id), kind)
	if pool.is_empty():
		return []
	var seen_all: Dictionary = save.get("talks_seen", {})
	var seen: Array = seen_all.get(id, [])
	var pick: Dictionary = {}
	for t in pool:
		if not seen.has(t.id):
			pick = t
			break
	if pick.is_empty():
		if kind == "talk":
			return []
		# greet / goodnight: start the cycle again from the one seen longest ago
		var oldest := 1 << 30
		for t in pool:
			var at := seen.find(t.id)
			if at < oldest:
				oldest = at
				pick = t
		seen.erase(pick.id)
	seen.append(pick.id)
	seen_all[id] = seen
	save["talks_seen"] = seen_all
	# a stage picture: some talks put a moment in the album the first time they play (assets/album/<id>_<key>.png)
	if pick.has("cg"):
		Album.add(save, id, str(pick.cg.key), str(pick.cg.caption))
	return (pick.steps as Array).duplicate(true)
