extends RefCounted
## Where the night happens (plan, "Nights: the door, themed on each place"; Nero 22:28-22:42 UTC, 7 Dec).
## Once a night is open you choose the place: any of their three places, their seaside spot or their hot spring.
## Every variation keeps the same night (their rhythm, the phases and talk balloons, the shared fast last phase and
## the fade to white). Only what hides them changes, plus its sign and its own particles.
##   cover: door | cloth (awning, curtain, coat, tent) | shutter (slats) | steam | water (a waterfall)
##   sign:  two lines on a card ([] = no card); morning: the card's other face
##   bits:  the place's own particles, ALWAYS on top of the regular hearts (Nero 22:37), never instead of them
##   set:   resort (a warm wooden corridor at the resort, the default) | beach | hills
## Hearts always come from where they are, so they show where the couple is hidden (Nero 22:35, 22:39).
## Nothing behind a cover is ever drawn: no silhouettes, no shapes in the steam or the water.
## Owner: the warm UI thread.

const ORIGINAL := {"cover": "door", "sign": ["DO NOT", "DISTURB"], "morning": ["GOOD", "MORNING"], "bits": "", "tint": "#6b4630", "set": "resort",
	"open": "Her door closes. The resort corridor is very quiet. For a moment."}

const NIGHT := {
	"aria": {
		"rest": {},
		"life": {"cover": "door", "sign": ["TREATY SESSION", "DO NOT ENTER"], "bits": "paper", "open": "The office behind the front desk. She turns the little sign herself, and laughs at her own hands for shaking."},
		"together": {"cover": "door", "sign": ["PRIVATE", "EVENT"], "bits": "feather", "tint": "#5a3048", "open": "The lobby doors swing shut. For once the hostess is the one being welcomed."},
		"seaside": {"cover": "cloth", "sign": [], "bits": "feather", "tint": "#d9a0b8", "set": "beach", "open": "The bathing hut at the end of the pier. Her straw hat hangs on the hook outside, ribbon lifting in the warm wind."},
		"springs": {"cover": "shutter", "sign": ["RESERVED", ""], "bits": "steam", "tint": "#8a6a48", "set": "hills", "open": "The private cedar bath. The shutters slide closed, and two cups of tea go cold on the tray, untouched."},
	},
	"matilda": {
		"rest": {"cover": "door", "sign": ["OCCUPIED", ""], "bits": "chalk", "tint": "#4a5560", "open": "Her room. A chalk mark on the frame says OCCUPIED, underlined twice."},
		"life": {"cover": "door", "sign": ["SECTOR", "CLOSED"], "bits": "sparks", "tint": "#3e4a45", "open": "The lifeguard hut. The padlock hangs on the hasp, and it rattles."},
		"together": {"cover": "door", "sign": ["OFF", "DUTY"], "bits": "paper", "tint": "#2f3a48", "open": "The night desk. The lantern goes out. The roster drifts to the floor and nobody picks it up."},
		"seaside": {"cover": "cloth", "sign": [], "bits": "spray", "tint": "#3d5246", "set": "beach", "open": "A sea cave in the skipping cove. Her coat hangs across the mouth, and the tide tugs at its hem."},
		"springs": {"cover": "steam", "sign": [], "bits": "steam", "tint": "#6b5a48", "set": "hills", "open": "The river hut, barred from the inside. Steam pours out of the roof vent."},
	},
	"wilhelm": {
		"rest": {"cover": "door", "sign": ["DO NOT", "DISTURB"], "bits": "steam", "tint": "#6b4f35", "open": "The lodge stove room. The kettle starts to whistle, then gives up."},
		"life": {"cover": "door", "sign": ["REPAIRS IN", "PROGRESS"], "bits": "shavings", "tint": "#7a5a3a", "open": "The tool shed. The squeaky hinge is squeaking, in time."},
		"together": {"cover": "door", "sign": ["CLOSED", ""], "bits": "shavings", "tint": "#5a4028", "open": "The shed door. Every coat hook beside it swings together."},
		"seaside": {"cover": "shutter", "sign": [], "bits": "shavings", "tint": "#7a6048", "set": "beach", "open": "The boatshed. Inside, the upturned hull rocks on its trestles."},
		"springs": {"cover": "door", "sign": [], "bits": "spray", "tint": "#8a6a40", "set": "hills", "open": "The barrel hut. The tap he fixed drips faster, then pours."},
	},
	"martin": {
		"rest": {"cover": "door", "sign": ["DO NOT", "DISTURB"], "bits": "smoke", "tint": "#3a3a40", "open": "His room. The candle flame leans. A coin spins out under the door and falls flat."},
		"life": {"cover": "door", "sign": ["CONFESSION", "CLOSED"], "bits": "smoke", "tint": "#44403a", "open": "The chapel. The bell rope twitches."},
		"together": {"cover": "cloth", "sign": [], "bits": "smoke", "tint": "#5a4a6a", "open": "The chapel porch, its curtain drawn. One by one the niche candles go out."},
		"seaside": {"cover": "cloth", "sign": [], "bits": "spray", "tint": "#b8a888", "set": "beach", "open": "A fisher's lean-to by the tide rocks, sailcloth for a door. The shell wind chimes ring in time."},
		"springs": {"cover": "shutter", "sign": [], "bits": "smoke", "tint": "#7a8a5a", "set": "hills", "open": "The bamboo fence round the shrine pool. The floating candles drift out between the slats."},
	},
	"clem": {
		"rest": {"cover": "cloth", "sign": [], "bits": "chalk", "tint": "#5a2a4a", "open": "The back room, two steps down. The heavy curtain falls shut. For once nobody is listening, and she doesn't check."},
		"life": {"cover": "shutter", "sign": ["LAST ORDERS", "...CLOSED"], "bits": "chalk", "tint": "#5a4030", "open": "The bar, shutter down. The specials board says CLOSED, and under it, small, in her hand: for one."},
		"together": {"cover": "door", "sign": ["BACK", "TOMORROW"], "bits": "chalk", "tint": "#4a3528", "open": "The terrace door. On the ship-name list beside it, one new line, no ship: just your name."},
		"seaside": {"cover": "door", "sign": [], "bits": "spray", "tint": "#6a6a7a", "set": "beach", "open": "The lighthouse door at the foot of the steps. Above it the beam sweeps out to sea and leaves the two of you in the dark."},
		"springs": {"cover": "shutter", "sign": ["NOBODY FORECASTS", "ANYTHING"], "bits": "steam", "tint": "#7a5a6a", "set": "hills", "open": "The lantern bath, screens slid shut. She blows out the last lantern herself, and the hills go soft and quiet."},
	},
	"delia": {
		"rest": {"cover": "door", "sign": ["TUNING", "PLEASE DON'T KNOCK"], "bits": "notes", "tint": "#55654c", "open": "Her room by the sea wall. The little brass fork on the door handle starts, very softly, to hum."},
		"life": {"cover": "cloth", "sign": [], "bits": "notes", "tint": "#7a9a6a", "open": "The potting shed at the end of the dock, canvas flap tied shut. Out on the water the chimes ring once, softly, and let them be."},
		"together": {"cover": "shutter", "sign": [], "bits": "spray", "tint": "#5a7a8a", "open": "The summerhouse in the fountain court, slatted doors pulled to. The fountain keeps talking quietly to itself."},
		"seaside": {"cover": "cloth", "sign": [], "bits": "sand", "tint": "#d8b060", "set": "beach", "open": "A striped windbreak by the tide pools. The tide comes in slowly and fills each pool with its own soft note."},
		"springs": {"cover": "steam", "sign": [], "bits": "notes", "tint": "#6a8a7a", "set": "hills", "open": "The singing spring. The steam rises thick, and the water hums low and warm, the way she does."},
	},
	"charlotte": {   # rest/life/together play over her own painted porch and nook (door_night.gd NIGHT_FIT); words provisional (21 Dec)
		"rest": {"cover": "door", "sign": ["DO NOT", "DISTURB"], "bits": "paper", "tint": "#5a3a5a", "open": "The reading nook, empty now. The door beside it closes slowly, on purpose. The lantern by it stays small and steady."},
		"life": {"cover": "door", "sign": ["WARDS", "UP"], "bits": "sparks", "tint": "#3a3040", "open": "The furnace-room door. She draws the ward runes on the frame one at a time, carefully, and then it clicks shut."},
		"together": {"cover": "door", "sign": ["EXPERIMENT IN", "PROGRESS"], "bits": "sparks", "tint": "#4a3a48", "open": "The furnace-room door. Two cups wait on the crate outside, and her match lies beside them. Tonight it isn't needed."},
		"seaside": {"cover": "cloth", "sign": [], "bits": "sparks", "tint": "#c88a50", "set": "beach", "open": "A tent strung from the crooked palm, the only shade on the beach. Tonight it only has to hide two people."},
		"springs": {"cover": "steam", "sign": [], "bits": "sparks", "tint": "#b08a40", "set": "hills", "open": "The mineral grotto. The mist at its mouth glows a soft gold, the colour of her small flames."},
	},
	"mara": {
		"rest": {"cover": "door", "sign": ["KNOCK", "FIRST"], "bits": "chalk", "tint": "#2a3830", "open": "The changing hut by her bench. Her hand wraps are tied round the door handle in a neat bow. She practised the bow."},
		"life": {"cover": "door", "sign": ["TRAINING IN", "SESSION"], "bits": "chalk", "tint": "#24322c", "open": "The beach gym. She throws a towel over Gerald's head on the way in. 'He doesn't need to see this.'"},
		"together": {"cover": "door", "sign": ["THE LIST", "+1"], "bits": "paper", "tint": "#34463c", "open": "The gym door. THE LIST gets one more line, underlined, and for once she doesn't read it out loud."},
		"seaside": {"cover": "shutter", "sign": [], "bits": "spray", "tint": "#c86050", "set": "beach", "open": "The lifeguard tower, her wraps tied round the ladder. Off duty, she says. Nobody needs saving tonight."},
		"springs": {"cover": "water", "sign": [], "bits": "spray", "tint": "#a8c8d8", "set": "hills", "open": "Behind the waterfall. The water falls thick and white, loud enough that nobody will hear her laughing."},
	},
}

const PLACES := ["rest", "life", "together", "seaside", "springs"]


## The variation for a person and a place, with every field filled ("rest" or unknown = the original door).
static func of(id: String, place: String) -> Dictionary:
	var v: Dictionary = ORIGINAL.duplicate(true)
	var mine: Dictionary = NIGHT.get(id, {}).get(place, {})
	for k in mine:
		v[k] = mine[k]
	if not mine.has("morning"):
		v["morning"] = ["GOOD", "MORNING"] if (v.sign as Array).size() > 0 else []
	return v
