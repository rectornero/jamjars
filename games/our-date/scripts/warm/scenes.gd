extends RefCounted
## "The screen is the place" (Nero, 7 Dec 22:11): each person is three painted places from their life,
## at the seaside resort where the whole crew is on vacation, hot springs included (Nero, 23:11),
## and each place looks after one need (WARM-UI.md, plan https://claude.ai/artifact/HHLu34fZvEvbfXvr4psCMw).
##   life     = their own two needs: help, the game together; their two own-need objects
##   rest     = Rest by day, Intimacy by night: rest, the night, the kept things
##   together = Closeness: the way out to the ship's places, two cups, their toy
## The words here are the names of things in the picture; what an option does still comes from the game.
## Until the art desk paints a place, scene_room.gd draws it as a greybox from these names.
## A painting goes in assets/scenes/<id>_<scene>.png (1920 x 1080, empty of people and words).
## Owner: the warm UI thread.

## Q5 recommended A (13 Dec): the places to go are painted postcards (hub.gd _postcard_slots), not the room's
## own board words. false brings the old tags back.
const POSTCARDS := true
const ORDER := ["life", "together", "rest"]          # left to right: you walk along them
const START := "together"

const DATA := {
	"aria": {"wall": "#3a2236", "floor": "#5a3b2e",
		"places": {"life": "The front desk", "rest": "Her sea-view room", "together": "The lobby after hours"},
		"things": {"help": "The treaty notes", "mini": "The dance floor", "own0": "The clock", "own1": "The paper pile", "desk": "Her desk",
			"bed": "The window seat", "lamp": "The reading lamp", "keep": "Ticket stubs", "night": "The door sign",
			"cups": "Two barley cups", "table": "The counter", "door": "The lobby doors", "board": "The resort posters", "toy": "The service bell"}},
	"matilda": {"wall": "#1f2a3a", "floor": "#3e4a45",
		"places": {"life": "The lifeguard hut", "rest": "Her room, bed facing the door", "together": "The night desk on the terrace"},
		"things": {"help": "The kit roll", "mini": "The padlock", "own0": "The roster", "own1": "Boots and picks", "desk": "The workbench",
			"bed": "Her bed", "lamp": "The bedside light", "keep": "A tin of notes", "night": "The lantern",
			"cups": "Two mugs", "table": "The duty desk", "door": "The terrace door", "board": "The pinboard", "toy": "Her pen"}},
	"wilhelm": {"wall": "#2b2118", "floor": "#6b4f35",
		"places": {"life": "The resort tool shed", "rest": "The lodge stove", "together": "The tool shed door"},
		"things": {"help": "The hinge list", "mini": "The kettle", "own0": "The pegboard", "own1": "The brass flower", "desk": "The bench",
			"bed": "The armchair", "lamp": "The stove", "keep": "Carved birds", "night": "The door, left ajar",
			"cups": "His mug and yours", "table": "The side table", "door": "The shed door", "board": "The coat hooks", "toy": "The squeaky hinge"}},
	"martin": {"wall": "#3a3a40", "floor": "#2c2c33",
		"places": {"life": "The little seaside chapel", "rest": "His room with the moon window", "together": "The chapel porch"},
		"things": {"help": "The sermon book", "mini": "The card felt", "own0": "The hourglass", "own1": "The votives", "desk": "The lectern",
			"bed": "The settle", "lamp": "The moon window", "keep": "Kept chips", "night": "The last candle",
			"cups": "Two face-down cards", "table": "The altar rail", "door": "The chapel door", "board": "The niches", "toy": "The coin"}},
	"clem": {"wall": "#2a1f1b", "floor": "#4a3528",
		"places": {"life": "The bar after closing", "rest": "The back room, two steps down", "together": "The bar terrace"},
		"things": {"help": "The glass rack", "mini": "The taps", "own0": "The chalk board", "own1": "The silver sun pin", "desk": "The counter",
			"bed": "The curtain quilt", "lamp": "The low lamp", "keep": "Her little slate", "night": "The curtain to the back",
			"cups": "Two mugs, one plum band", "table": "The end of the counter", "door": "The terrace door", "board": "The ship-name list", "toy": "The last-orders bell"}},
	"delia": {"wall": "#2a3a52", "floor": "#5d6b55",
		"places": {"life": "The dock garden at dawn", "rest": "Her room by the sea wall", "together": "The fountain court"},
		"things": {"help": "The chime line", "mini": "The brass fork", "own0": "The velvet fork case", "own1": "The pots and chimes", "desk": "The potting bench",
			"bed": "The window bunk", "lamp": "The lamp she checked twice", "keep": "Chimes she tuned", "night": "Her door, a fork on the handle",
			"cups": "Two cups, one sings flat", "table": "The fountain rim", "door": "The garden gate", "board": "The tide board", "toy": "The wind chime"}},
	"charlotte": {"wall": "#2d2735", "floor": "#332c39",
		"places": {"life": "The sauna furnace room", "rest": "Her reading nook", "together": "The furnace room door"},
		"things": {"help": "The open grimoire", "mini": "The practice candle", "own0": "The mana vial", "own1": "The small flames", "desk": "The desk",
			"bed": "The cushions", "lamp": "The lab lamp", "keep": "Flames in jars", "night": "The hand lantern",
			"cups": "Two barley cups", "table": "The crate", "door": "The door", "board": "The scorched pages", "toy": "The giant match"}},
	"mara": {"wall": "#24322c", "floor": "#2a3830",
		"places": {"life": "The beach gym", "rest": "The bench by the changing huts", "together": "The gym door"},
		"things": {"help": "The mat", "mini": "Gerald", "own0": "The stopwatch", "own1": "Letters to Nadir", "desk": "The ring ropes",
			"bed": "The bench", "lamp": "The caged lamp", "keep": "THE LIST", "night": "Light under her door",
			"cups": "Two pairs of gloves", "table": "The peg rail", "door": "The gym door", "board": "The medal wall", "toy": "The skipping rope"}},
}

## Where things sit in each kind of place (1280 x 720). The same for everyone, so the player learns it once;
## a painting is commissioned to match it. "front" things are drawn in front of the person.
const LAYOUT := {
	"life": {
		"person": [Vector2(640, 1010), 860.0],
		"props": [["own0", Rect2(70, 170, 190, 170)], ["own1", Rect2(1020, 170, 190, 170)]],
		"front": [["desk", Rect2(250, 500, 780, 230)], ["help", Rect2(300, 430, 220, 70)], ["mini", Rect2(760, 430, 220, 70)]],
		"options": {"help": Rect2(300, 430, 220, 70), "mini": Rect2(760, 430, 220, 70)},
		"night_open": {"night": Rect2(1046, 372, 170, 120)},    # only while a night is open: it can happen here too
		"needs": {"own0": Rect2(70, 170, 190, 170), "own1": Rect2(1020, 170, 190, 170)},
	},
	"together": {
		"person": [Vector2(470, 1010), 860.0],
		"props": [["door", Rect2(930, 130, 220, 430)], ["board", Rect2(700, 150, 190, 340)]],
		"front": [["table", Rect2(140, 520, 580, 210)], ["cups", Rect2(380, 466, 130, 56)], ["toy", Rect2(196, 472, 64, 50)]],
		"go": [Rect2(708, 160, 174, 46), Rect2(708, 216, 174, 46), Rect2(708, 272, 174, 46), Rect2(708, 328, 174, 46), Rect2(708, 384, 174, 46),
			Rect2(708, 440, 174, 46), Rect2(708, 496, 174, 46)],   # the five places, then their seaside and their hot spring
		"night_open": {"night": Rect2(930, 130, 220, 430), "night_seaside": Rect2(916, 572, 120, 44), "night_springs": Rect2(1044, 572, 120, 44)},
		"needs": {"closeness": Rect2(380, 466, 130, 56)},
		"toy": Rect2(196, 472, 64, 50),
	},
	"rest": {
		"person": [Vector2(800, 1010), 860.0],
		"props": [["lamp", Rect2(110, 170, 90, 190)], ["keep", Rect2(250, 200, 230, 70)], ["bed", Rect2(90, 410, 440, 170)], ["night", Rect2(1010, 150, 200, 400)]],
		"front": [],
		"options": {"rest": Rect2(90, 410, 440, 170), "night": Rect2(1010, 150, 200, 400)},
		"diary": Rect2(452, 352, 120, 50),
		"needs": {"rest": Rect2(110, 170, 90, 190), "intimacy": Rect2(250, 200, 230, 70)},
	},
}
## A painting can place things a little differently from LAYOUT: its own boxes (1280 x 720 frame), used only while
## that painting exists. Keys: a prop/option/need key ("lamp", "keep", "bed", "night", "door", ...), "diary", "item",
## and "person_x" (a float: where her feet stand when the painting's clear floor is not LAYOUT's).
const FIT := {
	"aria_rest": {"lamp": Rect2(60, 78, 150, 262), "keep": Rect2(476, 152, 132, 66), "night": Rect2(1084, 22, 182, 540),
		"diary": Rect2(446, 388, 104, 40), "item": Rect2(980, 180, 88, 154)},
	# Delia and Clem (art desk, 9 Dec; Nero 12:17 "Our Place background approved!")
	"delia_life": {"own0": Rect2(40, 110, 265, 150), "own1": Rect2(975, 60, 130, 290), "desk": Rect2(0, 370, 540, 240),
		"help": Rect2(880, 10, 100, 215), "mini": Rect2(350, 280, 150, 100), "night": Rect2(1125, 140, 150, 330),
		"item": Rect2(60, 110, 240, 145)},
	"delia_together": {"door": Rect2(1020, 60, 220, 460), "board": Rect2(800, 105, 150, 215), "table": Rect2(0, 440, 400, 220),
		"cups": Rect2(140, 515, 165, 100), "toy": Rect2(285, 530, 90, 100), "night": Rect2(1030, 60, 200, 400),
		"item": Rect2(228, 180, 105, 240)},
	"delia_rest": {"lamp": Rect2(0, 140, 145, 200), "keep": Rect2(40, 20, 130, 150), "bed": Rect2(120, 330, 550, 230),
		"night": Rect2(1100, 20, 180, 570),
		"diary": Rect2(150, 530, 170, 60), "item": Rect2(840, 95, 155, 100)},
	"clem_life": {"own0": Rect2(15, 85, 180, 245), "own1": Rect2(1012, 518, 84, 56), "desk": Rect2(0, 570, 1280, 150),
		"help": Rect2(40, 480, 290, 145), "mini": Rect2(1070, 330, 200, 290), "night": Rect2(1170, 110, 110, 270),
		"item": Rect2(20, 90, 170, 235)},
	"clem_together": {"door": Rect2(1120, 90, 160, 500), "board": Rect2(925, 140, 140, 250), "table": Rect2(0, 580, 470, 140),
		"cups": Rect2(165, 510, 170, 120), "toy": Rect2(330, 575, 85, 70), "night": Rect2(1120, 90, 160, 420),
		"item": Rect2(150, 575, 110, 45)},
	"clem_rest": {"lamp": Rect2(0, 220, 160, 285), "keep": Rect2(522, 108, 72, 115), "bed": Rect2(150, 290, 490, 170),
		"night": Rect2(940, 15, 340, 560),
		"diary": Rect2(160, 510, 195, 70), "item": Rect2(360, 440, 270, 110)},
	# Charlotte (GPT Images, 13 Dec 22:33 UTC, licence OD-053; waiting for Nero's OK)
	"charlotte_life": {"own0": Rect2(205, 55, 80, 90), "own1": Rect2(1075, 95, 170, 75), "desk": Rect2(0, 500, 1280, 220),
		"help": Rect2(15, 485, 535, 180), "mini": Rect2(1075, 435, 170, 170), "night": Rect2(800, 70, 200, 205),
		"item": Rect2(150, 120, 165, 75)},
	"charlotte_together": {"door": Rect2(1040, 25, 240, 575), "board": Rect2(760, 25, 220, 375), "table": Rect2(0, 560, 355, 160),
		"cups": Rect2(50, 505, 145, 95), "toy": Rect2(110, 568, 185, 55), "night": Rect2(1040, 25, 240, 515),
		"item": Rect2(205, 592, 130, 38)},
	"charlotte_rest": {"lamp": Rect2(0, 60, 190, 170), "keep": Rect2(160, 55, 200, 95), "bed": Rect2(70, 310, 590, 190),
		"night": Rect2(1080, 70, 200, 510),
		"diary": Rect2(60, 545, 195, 125), "item": Rect2(860, 150, 150, 120)},
	# Aria and Mara (image-queue thread, 14 Dec, GPT Images, licence OD-054; waiting for Nero's OK)
	"aria_life": {"own0": Rect2(130, 5, 185, 245), "own1": Rect2(820, 40, 245, 340), "desk": Rect2(0, 520, 1280, 200),
		"help": Rect2(160, 520, 290, 110), "mini": Rect2(995, 410, 175, 165), "night": Rect2(1125, 20, 155, 370),
		"item": Rect2(1140, 550, 70, 45)},
	"aria_together": {"door": Rect2(980, 20, 300, 520), "board": Rect2(615, 85, 315, 275), "table": Rect2(0, 520, 590, 200),
		"cups": Rect2(45, 470, 195, 105), "toy": Rect2(255, 480, 115, 95), "night": Rect2(980, 20, 300, 440),
		"item": Rect2(620, 380, 190, 110)},
	"mara_life": {"own0": Rect2(50, 25, 120, 195), "own1": Rect2(1130, 90, 150, 130), "desk": Rect2(0, 630, 1280, 90),
		"help": Rect2(50, 540, 220, 120), "mini": Rect2(1010, 20, 120, 440), "night": Rect2(190, 250, 110, 140),
		"item": Rect2(235, 345, 60, 50)},
	"mara_rest": {"person_x": 1060.0, "lamp": Rect2(55, 0, 180, 240), "keep": Rect2(270, 80, 125, 270), "bed": Rect2(135, 360, 665, 180),
		"night": Rect2(755, 60, 160, 520),
		"diary": Rect2(230, 420, 220, 80), "item": Rect2(590, 330, 160, 130)},
	"mara_together": {"door": Rect2(1020, 20, 255, 640), "board": Rect2(655, 25, 305, 420), "table": Rect2(60, 420, 500, 260),
		"cups": Rect2(240, 480, 290, 160), "toy": Rect2(95, 445, 110, 235), "night": Rect2(1020, 20, 255, 520),
		"item": Rect2(1030, 380, 60, 40)},
}
const EXIT_LEFT := Rect2(6, 240, 70, 300)
const EXIT_RIGHT := Rect2(1204, 240, 70, 300)


static func has(id: String) -> bool:
	return DATA.has(id)


static func place_title(id: String, scene: String) -> String:
	return String(DATA.get(id, {}).get("places", {}).get(scene, scene.capitalize()))


static func thing(id: String, key: String) -> String:
	return String(DATA.get(id, {}).get("things", {}).get(key, key.capitalize()))


## The doorways at the edges of a place: [{scene, side}] (left to right along ORDER).
static func exits(scene: String) -> Array:
	var i := ORDER.find(scene)
	var out: Array = []
	if i > 0:
		out.append({"scene": ORDER[i - 1], "rect": EXIT_LEFT, "side": -1})
	if i >= 0 and i < ORDER.size() - 1:
		out.append({"scene": ORDER[i + 1], "rect": EXIT_RIGHT, "side": 1})
	return out


## The layout of one person's place: LAYOUT, with the painting's own boxes when it has them.
static func layout_of(id: String, scene: String, painted: bool) -> Dictionary:
	var lay: Dictionary = LAYOUT[scene]
	var fit: Dictionary = FIT.get("%s_%s" % [id, scene], {})
	if not painted or fit.is_empty():
		return lay
	lay = lay.duplicate(true)
	for k in fit:
		if k == "person_x":    # the painting leaves its clear floor somewhere else: she stands there
			lay.person = [Vector2(float(fit[k]), (lay.person[0] as Vector2).y), lay.person[1]]
			continue
		var r: Rect2 = fit[k]
		if k == "diary" or k == "item" or k == "toy":
			lay[k] = r
		var was = null
		for pr in lay.get("props", []) + lay.get("front", []):
			if pr[0] == k:
				was = pr[1]
				pr[1] = r
		# whatever sat on that thing moves with it (the bed's rest option, the lamp's need...)
		if was != null:
			for part in ["options", "needs", "night_open"]:
				var dd: Dictionary = lay.get(part, {})
				for kk in dd:
					if dd[kk] == was and not fit.has(kk):
						dd[kk] = r
		for part in ["options", "needs", "night_open"]:
			if (lay.get(part, {}) as Dictionary).has(k):
				lay[part][k] = r
	return lay


static func painting(id: String, scene: String) -> String:
	return "res://assets/scenes/%s_%s.png" % [id, scene]
