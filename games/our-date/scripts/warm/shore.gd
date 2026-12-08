extends RefCounted
## Shore leave (Nero, 7 Dec 22:38 UTC): a seaside date and a hot springs date for each person, in places of their own.
## Each seaside spot is that person's own corner of Halcyon Shore (the shared Halcyon Shore stays as it is); the springs
## are in the hills above it, one pool each. A date there is still the next step of their story: only the place, its
## opening line and their first line come from here. The night spot at each is in scripts/warm/night_places.gd.
## Spots OK'd by Nero 23:02 UTC ("go with all your recommended up to the first prototype").
## Owner: the warm UI thread.

const IDS := ["seaside", "springs"]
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
		"seaside": {"name": "The lighthouse steps", "line": "The steps under the old lighthouse, where nobody comes after dark. Clem brought two mugs.",
			"say": "I know every ship that comes in under this light by her bell. That's the Wren. That's the Merrow. That's nobody. Nobody's my favourite."},
		"springs": {"name": "The lantern bath", "line": "A small bath up in the hills, lanterns on the rocks, nobody listening.",
			"say": "Nobody up here forecasts anything. I asked. They looked at me funny. That's going on my sign one day. Little sign. Very funny look."},
	},
	"delia": {
		"seaside": {"name": "The tide pools", "line": "Rock pools at low tide, each a different depth. Delia already has a fork out.",
			"say": "Tap the rock and every pool rings a different note. This one's a G. This one's yours. It's a bit flat. So's mine. Sit."},
		"springs": {"name": "The singing spring", "line": "A hot spring in the hills whose bubbles hum, ringed with green.",
			"say": "It hums! Nearly a B flat, like my kettle. I'm not tuning it. I'm sitting in it. That's completely different."},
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
	return SPOTS.has(id)


## A place dictionary in the game's own shape (name, bg, line) plus their first line ("say").
static func place(id: String, place_id: String) -> Dictionary:
	var s: Dictionary = SPOTS.get(id, {}).get(place_id, {})
	if s.is_empty():
		return {}
	var paint := "res://assets/scenes/%s_%s.png" % [id, place_id]
	var bg: String = paint if ResourceLoader.exists(paint) else String(GREYBOX[place_id])
	return {"name": String(s.name), "bg": bg, "line": String(s.line), "say": String(s.say)}
