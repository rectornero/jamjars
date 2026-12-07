extends RefCounted
## Callbacks: the game remembers which choice you picked in each scene, and later evenings quote it back.
## Same idea as "Evenings with the crew" (scripts/place/state.gd recall_line), but for the dates: every line is
## written for one real choice (scripts/features/callbacks_data.gd), so it comes back in that person's own voice.
##
##   Callbacks.record(save, id, scene_key, choice_label)   when the player clicks a choice
##   Callbacks.extra_steps(save, id, context) -> Array      steps to put in front of a scene (or after an ending)
##       context: "date:<route step>", "night:<nights so far>", "ending"
##   Callbacks.reset(save)                                  on a new shore leave
##
## Save keys (all prefixed cb_): cb_picks {id: {scene_key: [labels]}}, cb_used {id: [callback keys]}.
## Each callback plays once per shore leave; at most one plays per context call. No clock, no randomness.
## Hook lines for scripts/main.gd: hooks/callbacks.md.

const CD := preload("res://scripts/features/callbacks_data.gd")
const PICKS := "cb_picks"
const USED := "cb_used"
const CONTEXTS := ["date", "night", "ending"]


## The scene key main.gd records under, from its _kind and the person's route step / nights so far.
static func scene_key(kind: String, route_step: int, nights: int) -> String:
	match kind:
		"route":
			return "route:%d" % route_step
		"night":
			return "night:%d" % nights
		"help", "rest":
			return "care:" + kind
	return kind   # "epilogue", "friends", "quiet", "declined"


static func _dict(save: Dictionary, key: String) -> Dictionary:
	if not save.has(key) or not (save[key] is Dictionary):
		save[key] = {}
	return save[key]


## Remember the label the player picked in this scene. A scene with two choice points keeps both.
static func record(save: Dictionary, id: String, scene_key: String, choice_label: String) -> void:
	if id == "" or choice_label == "":
		return
	var all := _dict(save, PICKS)
	var mine: Dictionary = all.get(id, {})
	var labels: Array = mine.get(scene_key, [])
	if not labels.has(choice_label):
		labels.append(choice_label)
	mine[scene_key] = labels
	all[id] = mine


static func picked(save: Dictionary, id: String, scene_key: String, choice_label: String) -> bool:
	var mine: Dictionary = _dict(save, PICKS).get(id, {})
	return (mine.get(scene_key, []) as Array).has(choice_label)


static func used(save: Dictionary, id: String, key: String) -> bool:
	return (_dict(save, USED).get(id, []) as Array).has(key)


static func lines(id: String) -> Array:
	return CD.LINES.get(id, [])


## The callbacks that could play now (picked earlier, not yet played, right place), in data order.
static func ready_for(save: Dictionary, id: String, context: String) -> Array:
	var parts := context.split(":")
	var at := parts[0]
	var n := int(parts[1]) if parts.size() > 1 else 0
	var out: Array = []
	if not CONTEXTS.has(at):
		return out
	for e in lines(id):
		if e.at != at or used(save, id, e.key):
			continue
		if at != "ending" and n < int(e.get("min", 0)):
			continue
		if picked(save, id, e.scene, e.pick):
			out.append(e)
	return out


## Steps to add for this context: at most `most` callbacks (default one), marked as played. [] when nothing fits.
static func extra_steps(save: Dictionary, id: String, context: String, most := 1) -> Array:
	var out: Array = []
	var ready := ready_for(save, id, context)
	var u := _dict(save, USED)
	var done: Array = u.get(id, [])
	for k in min(most, ready.size()):
		var e: Dictionary = ready[k]
		out.append_array((e.steps as Array).duplicate(true))
		done.append(e.key)
	u[id] = done
	return out


## A new shore leave: the routes start over, so do the picks and the callbacks.
static func reset(save: Dictionary) -> void:
	save.erase(PICKS)
	save.erase(USED)
