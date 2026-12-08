extends RefCounted
## Shore leave (Nero, 7 Dec 22:38 UTC): a seaside date and a hot springs date for each person, in places of their own.
## Each seaside spot is that person's own corner of Halcyon Shore (the shared Halcyon Shore stays as it is); the springs
## are in the hills above it, one pool each. A date there is still the next step of their story: only the place, its
## opening line and their first line come from here. The night spot at each is in scripts/warm/night_places.gd.
## Spots OK'd by Nero 23:02 UTC ("go with all your recommended up to the first prototype").
## Owner: the warm UI thread.

const IDS := ["seaside", "springs"]
## Starchasers brief for Delia and Clem (Nero, 8 Dec 10:37 UTC): no romance, no hot spring or beach scenes for them.
## Their spots are kept below for reference but never offered. Bringing them back is Nero's call.
const NOT_FOR := ["delia", "clem"]
const GREYBOX := {"seaside": "res://assets/scenes/greybox_seaside.png", "springs": "res://assets/scenes/greybox_springs.png"}

const SPOTS := {
	"aria": {
		"seaside": {"name": "The far pier", "line": "The far pier at low tide. The boards are still warm from the day.",
			"say": "I took my shoes off. Look. Shoes, two fingers. Nobody here needs me to be wearing shoes."},
		"springs": {"name": "The cedar bath", "line": "A cedar bath in the hills, lanterns on the water, a tea tray floating within reach.",
			"say": "Someone else is pouring the tea. I'm going to sit here and let them. I'm going to be very bad at it."},
	},
	"matilda": {
		"seaside": {"name": "The skipping cove", "line": "A small cove of flat grey stones. Exactly the right kind.",
			"say": "Rematch. Same rules. Your coat goes over both of us if the wind picks up. That's tactical."},
		"springs": {"name": "The river pool", "line": "A hot pool beside a cold, fast river. Steam on one side, spray on the other.",
			"say": "Hot, then cold, then hot. I'm timing it. Don't look at me like that. Timing is relaxing."},
	},
	"wilhelm": {
		"seaside": {"name": "The boat slip", "line": "A boat slip at the end of the beach, an old rowboat upturned on trestles.",
			"say": "Somebody's left this to rot. I'm only going to look at it. ...I've got a plane in my bag. By accident."},
		"springs": {"name": "The barrel bath", "line": "An old wooden barrel bath under the pines. The tap drips.",
			"say": "That tap's been dripping since before you were born. Hand me that cloth. No, I'm on holiday. Hand me the cloth anyway."},
	},
	"martin": {
		"seaside": {"name": "The tide rocks", "line": "Flat black rocks where the tide comes in slow and sure.",
			"say": "The tide. The only sure thing I've ever bet on. Comes in, goes out. Never cheats. I'm still watching it."},
		"springs": {"name": "The shrine pool", "line": "A stone pool by a small shrine, candles floating on the water.",
			"say": "Small candles for small prayers. I lit one for you. Don't ask what for. It's a sure thing."},
	},
	"clem": {
		"seaside": {"name": "The boardwalk bar", "line": "The boardwalk bar at sunset. Clem is already behind it.",
			"say": "The owner went for a swim and never came back. Not like that. He's fine. He's in the sea. I've got the bar."},
		"springs": {"name": "The old bathhouse", "line": "A bathhouse just like the one up the hill in Dimwick, counter, tokens and all.",
			"say": "Same tokens! Same counter! I used to run the tab at the one back home. Sit. I'll do the towels. Habit."},
	},
	"delia": {
		"seaside": {"name": "The dunes", "line": "The dunes behind the beach, grass bending in the wind. Delia's first beach.",
			"say": "I brought buns. In my hat. Hedda put them there. The hat is now a bun hat. Sit down before the gulls see."},
		"springs": {"name": "The egg spring", "line": "A steaming spring where baskets of eggs cook in the water.",
			"say": "They cook eggs in it! In the ground! I've put my buns on the steam rack. Rosa would have moved here."},
	},
	"charlotte": {
		"seaside": {"name": "The crooked palm", "line": "The only crooked palm on the beach, and the only shade.",
			"say": "This shade is mine. I claimed it. You may share it. Mara may not. Mara proposed to a crab."},
		"springs": {"name": "The mineral grotto", "line": "A warm mineral pool in a grotto, the rock glowing faintly gold.",
			"say": "It's warm on its own! I don't have to do anything! I'm going to keep it warm anyway. Small. On purpose."},
	},
	"mara": {
		"seaside": {"name": "The rock pools", "line": "Rock pools at the tide line. A buoy bobs out past the breakers.",
			"say": "That's my crab. We have an understanding. Race you to the buoy? I'm asking first. Go!"},
		"springs": {"name": "The waterfall pool", "line": "A pool under a waterfall, warm water falling white and loud.",
			"say": "I'm going to sit under it. Still. Twenty minutes. It's very loud. It's the quietest I've ever felt."},
	},
}


static func is_shore(place: String) -> bool:
	return place in IDS


static func has(id: String) -> bool:
	return SPOTS.has(id) and not (id in NOT_FOR)


## A place dictionary in the game's own shape (name, bg, line) plus their first line ("say").
static func place(id: String, place_id: String) -> Dictionary:
	var s: Dictionary = SPOTS.get(id, {}).get(place_id, {})
	if s.is_empty() or id in NOT_FOR:
		return {}
	var paint := "res://assets/scenes/%s_%s.png" % [id, place_id]
	var bg: String = paint if ResourceLoader.exists(paint) else String(GREYBOX[place_id])
	return {"name": String(s.name), "bg": bg, "line": String(s.line), "say": String(s.say)}
