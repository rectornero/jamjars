extends RefCounted
## Date outfits. Art lands as res://assets/figures/outfits/<id>/<id>_<outfit>_<mood>.png
## (458x998, moods neutral/bright/flustered/dozing). Nothing shows until files exist.
## Pajama sets ("pajamas-neat", "pajamas-rumpled", "pajamas-robe", "pajamas-cardigan") are
## used only around a night together, and only for verified adult dates (ROMANCE).

const DIR := "res://assets/figures/outfits/%s/"
const ROMANCE := ["wilhelm", "martin", "matilda", "aria", "clem", "delia", "charlotte", "mara"]
const BEFORE := ["pajamas-neat", "pajamas-robe", "pajamas-cardigan"]
const AFTER := ["pajamas-rumpled", "pajamas-robe", "pajamas-neat"]


static func _file(id: String, outfit: String, mood: String) -> String:
	return (DIR % id) + "%s_%s_%s.png" % [id, outfit, mood]


static func has(id: String, outfit: String) -> bool:
	return outfit != "" and ResourceLoader.exists(_file(id, outfit, "neutral"))


## Everyday outfits found on disk (pajama sets left out), sorted.
static func list(id: String) -> Array:
	var out: Array = []
	var d := DirAccess.open(DIR % id)
	if d == null:
		return out
	for f in d.get_files():
		var name := f.trim_suffix(".import").trim_suffix(".remap")
		if not name.ends_with("_neutral.png") or not name.begins_with(id + "_"):
			continue
		var o := name.trim_prefix(id + "_").trim_suffix("_neutral.png")
		if o.begins_with("pajamas") or o in out:
			continue
		out.append(o)
	out.sort()
	return out


## Display names for the art desk's outfit keys; anything else is capitalised.
const NAMES := {"lanternmarket": "Lantern market", "lantern": "Lantern evening", "offduty": "Off duty", "galley": "Galley apron",
	"stargazing": "Stargazing coat", "workshop": "Workshop overalls", "rainy": "Rainy-day coat",
	"deck": "Deck jacket", "cosyknit": "Cosy knit", "festival": "Festival best",
	"cafe": "Café wrap dress", "seaside": "Seaside", "beach": "Beach day", "gown": "Evening gown", "nightout": "Night out",
	"springs": "Hot-spring robe", "boardwalk": "Boardwalk", "docks": "Docks", "training": "Training"}


static func label(outfit: String) -> String:
	return String(NAMES.get(outfit, outfit.replace("-", " ").capitalize()))


## The pajama variant for a night, or "" when none exists or the person isn't a verified adult date.
static func pajama(id: String, after: bool, night_no: int) -> String:
	if not id in ROMANCE:
		return ""
	var pool: Array = AFTER if after else BEFORE
	for i in pool.size():
		var o: String = pool[(night_no + i) % pool.size()]
		if has(id, o):
			return o
	return ""


## Figure path with fallbacks: outfit+mood, outfit neutral, base mood, base neutral.
static func path(id: String, mood: String, outfit: String = "") -> String:
	if has(id, outfit):
		var p := _file(id, outfit, mood)
		return p if ResourceLoader.exists(p) else _file(id, outfit, "neutral")
	var b := "res://assets/figures/%s_%s.png" % [id, mood]
	return b if ResourceLoader.exists(b) else "res://assets/figures/%s_neutral.png" % id
