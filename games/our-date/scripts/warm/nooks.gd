extends RefCounted
## The small things (Nero 14 Dec 10:41 UTC: "also interaction depth: the small things"). Every painted place has a
## few things in the picture that are not options: tap one and the paper flexes there, a pink-pen ring circles it,
## she glances at it and says a line about it. Nothing here changes a number, gives a reward or is counted; there is
## nothing to collect (WARM-UI.md, licence check OD-055: no hidden coins, no reticle, no "investigation").
## Left alone, she glances at one of them now and then; tap the thing she looked at and you share the moment.
## Tapping her three times quickly makes her look away, flustered (her "fuss" lines).
##
## Boxes are in the 1280 x 720 frame of the painting (assets/scenes/<id>_<scene>.png) and keep clear of her body,
## the options, the need spots and the together board's postcards (tests/nooks_test.gd checks it).
## lines: said in turn, one per tap, remembered across evenings (save.nooks); "close" joins them once the bond is
## near (CLOSE hearts). sfx: a warm_sfx.gd name. mood: her face while she says it.
## Owner: the warm UI thread.

const CLOSE := 12          # hearts from which the "close" line joins the others
const GLANCE_EVERY := Vector2(10.0, 16.0)   # seconds between her own glances, when nothing else is going on

const FUSS := {
	"aria": ["...You're ringing me like the service bell.", "Ding. There. Happy?", "If you keep doing that I'll start a tab."],
	"delia": ["That's three. I counted. Do you need something?", "I'm right here. You don't have to check.", "You're checking on me. That's meant to be my job."],
	"clem": ["Three taps. That's a round. Who's paying?", "Keep poking and you go on the board.", "Easy. I bruise like a peach. I don't. Be nice anyway."],
	"charlotte": ["Stop. ...All right, once more. Then stop.", "I'm not a button.", "That tickles. Forget I said that."],
	"mara": ["Ha! Again! No, wait, my turn.", "You call that a jab? Again!", "Tag! You're it. We're not playing tag. We are now."],
}
## Said when you tap the very thing she just glanced at.
const SEEN := {
	"aria": ["You followed my eyes. Hostess trick. It worked.", "You looked too. Good. Now we've both seen it."],
	"delia": ["You looked where I looked. That's keeping watch together.", "Two on watch. The thing is very well watched now."],
	"clem": ["Good eyes. In my old line of work, that got you hired.", "Caught me looking. Fair. I'll pour you one for that."],
	"charlotte": ["...You saw me looking. Don't tell anyone.", "You noticed. Hm. I like that you notice."],
	"mara": ["You looked too! Teamwork!", "Same thing, same time. We're a tag team now."],
}

const NOOKS := {
	# --- Aria: soft, a hostess off duty ---------------------------------------------------
	"aria_life": [
		{"key": "lamp", "name": "The desk lamp", "rect": Rect2(0, 225, 135, 160), "sfx": "flick", "pitch": 1.0, "mood": "neutral",
			"lines": ["It hums if you leave it on too long. I leave it on too long.", "Guests think a lit lamp means someone's still at the desk. Tonight it does."],
			"close": "I keep it on later than I need to. In case you come down."},
		{"key": "flowers", "name": "The hydrangeas", "rect": Rect2(30, 390, 160, 200), "sfx": "rustle", "pitch": 1.1, "mood": "bright",
			"lines": ["Hydrangeas change colour with the soil. I like a flower that admits where it's from.", "I trim them every morning. The vase gets the good water."]},
		{"key": "ivy", "name": "The ivy", "rect": Rect2(0, 84, 120, 140), "sfx": "rustle", "pitch": 0.9, "mood": "neutral",
			"lines": ["It came in through the window one summer. Nobody had the heart to send it out.", "Don't pull it. It's a guest. It's been checked in for years."]},
		{"key": "window", "name": "The window", "rect": Rect2(1130, 20, 150, 210), "sfx": "glass", "pitch": 1.0, "mood": "neutral",
			"lines": ["The lighthouse blinks every nine seconds. I counted. It was a slow night.", "From here you see who's coming up the path before they see you. Mostly gulls."],
			"close": "I used to watch the path for guests. Now I watch it for you."},
	],
	"aria_together": [
		{"key": "lamp", "name": "The lamp", "rect": Rect2(76, 170, 90, 200), "sfx": "flick", "pitch": 1.0, "mood": "neutral",
			"lines": ["Last lamp I turn off, first one I turn on. It's seen more of the lobby than I have.", "Everyone calls it a tulip. It's a bluebell, upside down."]},
		{"key": "ficus", "name": "The plant", "rect": Rect2(160, 0, 140, 150), "sfx": "rustle", "pitch": 1.0, "mood": "bright",
			"lines": ["The plant has a name. I'm not telling you yet.", "I water it on quiet nights. It's had a lot of water this season."],
			"close": "Fine. It's called Reginald. You've earned that."},
		{"key": "doors", "name": "The lobby doors", "rect": Rect2(1076, 40, 128, 480), "sfx": "bump", "pitch": 1.0, "mood": "neutral",
			"lines": ["I polish the handles every night. Nobody touches them after ten. Except you.", "You can hear the sea if they're open a crack. I'll leave them a crack."]},
		{"key": "mat", "name": "The doormat", "rect": Rect2(1070, 540, 200, 70), "sfx": "pat", "pitch": 1.0, "mood": "bright",
			"lines": ["It says welcome in three languages. One is spelled wrong. I love it too much to fix."]},
		{"key": "palm", "name": "The palm", "rect": Rect2(625, 600, 130, 120), "sfx": "rustle", "pitch": 1.2, "mood": "neutral",
			"lines": ["That palm leans toward the desk. I turn the pot. It leans back. We've been doing this for months."]},
	],
	"aria_rest": [
		{"key": "window", "name": "The window", "rect": Rect2(290, 30, 115, 215), "sfx": "glass", "pitch": 0.95, "mood": "neutral",
			"lines": ["Same lighthouse as downstairs. It looks kinder from up here.", "I leave the curtain open. Mornings come in slowly that way."]},
		{"key": "cushions", "name": "The cushions", "rect": Rect2(295, 300, 200, 100), "sfx": "pat", "pitch": 1.0, "mood": "flustered",
			"lines": ["The round one is mine. The square one was also mine. It's yours now.", "I fluffed them before you came up. Then again. Don't look at me like that."]},
		{"key": "jar", "name": "The glass jar", "rect": Rect2(440, 50, 62, 70), "sfx": "glass", "pitch": 1.3, "mood": "bright",
			"lines": ["Sea glass. Green, white, and one blue. The blue took a whole summer.", "If you find a blue one, you keep it. That's the rule. I just made it."],
			"close": "If you find a blue one... bring it here. We'll keep it together."},
		{"key": "lantern", "name": "The little lantern", "rect": Rect2(505, 25, 55, 100), "sfx": "flick", "pitch": 1.2, "mood": "neutral",
			"lines": ["It's only a tiny bulb. I still call it lighting the lantern."]},
		{"key": "books", "name": "The books", "rect": Rect2(565, 30, 80, 80), "sfx": "rustle", "pitch": 0.8, "mood": "flustered",
			"lines": ["Etiquette, etiquette, a romance, etiquette. Don't open the third one.", "...You want to open it. Page forty is the good part."]},
	],
	# --- Delia: polite, precise, an old sentry's habits ------------------------------------
	"delia_life": [
		{"key": "lantern", "name": "The lantern", "rect": Rect2(306, 60, 66, 140), "sfx": "flick", "pitch": 0.9, "mood": "neutral",
			"lines": ["I put it out at dawn. Exactly at dawn. The sun and I have an agreement.", "It burns oil. Oil smells like the old night watch."]},
		{"key": "seedlings", "name": "The seedling tray", "rect": Rect2(20, 365, 280, 65), "sfx": "pat", "pitch": 1.2, "mood": "neutral",
			"lines": ["Twelve basil. Eleven doing well. I'm not naming the twelfth. It knows.", "I turn the tray a quarter every morning so none of them leans."],
			"close": "I named the twelfth after you. It's catching up."},
		{"key": "lavender", "name": "The lavender", "rect": Rect2(0, 450, 135, 270), "sfx": "rustle", "pitch": 1.0, "mood": "bright",
			"lines": ["Rub a leaf. ...There. Now your hands smell like sleep."]},
		{"key": "basket", "name": "The towel basket", "rect": Rect2(300, 520, 130, 110), "sfx": "pat", "pitch": 0.9, "mood": "neutral",
			"lines": ["Dry towels for the dock. Folded in thirds. Halves look tired."]},
		{"key": "box", "name": "The lavender box", "rect": Rect2(895, 365, 140, 140), "sfx": "rustle", "pitch": 1.1, "mood": "neutral",
			"lines": ["I planted that box on my first morning here. My hands wanted a job."]},
		{"key": "awning", "name": "The awning", "rect": Rect2(380, 0, 210, 110), "sfx": "flick", "pitch": 0.7, "mood": "neutral",
			"lines": ["Blue and white, like the old uniforms. I didn't pick it. I just keep sitting under it."]},
	],
	"delia_together": [
		{"key": "fountain", "name": "The fountain", "rect": Rect2(78, 420, 62, 90), "sfx": "slosh", "pitch": 1.0, "mood": "neutral",
			"lines": ["Water can be out of tune. This one runs a little flat on the left.", "Each coin you drop lands on a different note. I've tested eleven."]},
		{"key": "wisteria", "name": "The wisteria", "rect": Rect2(20, 84, 150, 110), "sfx": "rustle", "pitch": 1.1, "mood": "bright",
			"lines": ["It grows a hand's width a week. I measure on Sundays.", "Stand under it when the wind turns. It rings like soft chimes."]},
		{"key": "shedlamp", "name": "The shed lamp", "rect": Rect2(170, 175, 55, 90), "sfx": "flick", "pitch": 1.0, "mood": "neutral",
			"lines": ["That's the lamp I check last. Then once more."]},
		{"key": "roses", "name": "The roses", "rect": Rect2(0, 560, 140, 160), "sfx": "rustle", "pitch": 0.9, "mood": "neutral",
			"lines": ["Yellow roses. They don't mean anything in particular. I checked."],
			"close": "I looked again. Yellow can mean friendship. I'm hoping it can mean more than one thing."},
		{"key": "gate", "name": "The garden gate", "rect": Rect2(1070, 60, 134, 440), "sfx": "bump", "pitch": 1.1, "mood": "neutral",
			"lines": ["I oiled the first two hinges. The third one squeaks. It tells me who's coming."]},
	],
	"delia_rest": [
		{"key": "window", "name": "The window", "rect": Rect2(310, 20, 280, 300), "sfx": "glass", "pitch": 0.9, "mood": "neutral",
			"lines": ["That's the sea wall. I can hear the tide turn. It sounds different going out.", "I sleep with it open an inch. Exactly an inch."],
			"close": "Some nights I listen for your footsteps instead of the tide. Yours are easier."},
		{"key": "spyglass", "name": "The spyglass", "rect": Rect2(175, 180, 105, 90), "sfx": "glass", "pitch": 1.2, "mood": "flustered",
			"lines": ["I don't use it for watching. Mostly. It's for checking the lighthouse is still there."]},
		{"key": "lavender", "name": "The lavender basket", "rect": Rect2(950, 370, 120, 200), "sfx": "rustle", "pitch": 1.0, "mood": "bright",
			"lines": ["Lavender for the room. People say I overdo it. There's no such thing."]},
		{"key": "rug", "name": "The rug", "rect": Rect2(300, 600, 340, 110), "sfx": "pat", "pitch": 0.9, "mood": "neutral",
			"lines": ["Blue border, white field. I keep the corners square. A square corner is restful."]},
	],
	# --- Clem: lively, a barkeep with an old line of work -----------------------------------
	"clem_life": [
		{"key": "porthole", "name": "The porthole", "rect": Rect2(340, 60, 150, 280), "sfx": "glass", "pitch": 1.0, "mood": "bright",
			"lines": ["Best seat in the bar is the one by that window. I never let anyone have it. Sit there.", "That's the lighthouse. It winks. I wink back. It's a whole thing."]},
		{"key": "lantern", "name": "The lantern", "rect": Rect2(725, 0, 70, 148), "sfx": "flick", "pitch": 1.0, "mood": "neutral",
			"lines": ["Lit last, out first. That's the closing-time lantern."]},
		{"key": "bottles", "name": "The bottles", "rect": Rect2(850, 90, 240, 200), "sfx": "glass", "pitch": 1.1, "mood": "neutral",
			"lines": ["Half of those are empty. A full shelf looks friendlier. Don't tell the guests.", "Top left is plum cordial. Mine. I'll open it when there's a reason."],
			"close": "That plum cordial. I think there's a reason now."},
		{"key": "candle", "name": "The candle jar", "rect": Rect2(115, 310, 120, 100), "sfx": "flick", "pitch": 1.2, "mood": "neutral",
			"lines": ["Lit since opening. I trim the wick like a fringe."]},
		{"key": "flowers", "name": "The flowers", "rect": Rect2(0, 630, 220, 90), "sfx": "rustle", "pitch": 1.0, "mood": "flustered",
			"lines": ["Someone leaves flowers at the end of the bar. I know exactly who. I'm not saying."]},
		{"key": "mirror", "name": "The little mirror", "rect": Rect2(788, 140, 64, 120), "sfx": "glass", "pitch": 1.4, "mood": "neutral",
			"lines": ["For watching the door without turning round. Old habit. These days I check my hair."]},
	],
	"clem_together": [
		{"key": "lemons", "name": "The lemon tree", "rect": Rect2(0, 130, 160, 108), "sfx": "rustle", "pitch": 1.1, "mood": "bright",
			"lines": ["About four lemons a year. Each one's an event. I announce it.", "Don't pick one. They're counted. By me. Loudly."],
			"close": "Next lemon's yours. That's not a joke. It's reserved."},
		{"key": "lantern", "name": "The lantern", "rect": Rect2(160, 20, 90, 120), "sfx": "flick", "pitch": 1.0, "mood": "neutral",
			"lines": ["Lanterns for us, string lights for the guests. Don't mix them up."]},
		{"key": "lights", "name": "The string lights", "rect": Rect2(300, 40, 320, 100), "sfx": "flick", "pitch": 1.3, "mood": "neutral",
			"lines": ["One bulb's out. Fourth from the left. I keep meaning to. I keep not."]},
		{"key": "candle", "name": "The candle", "rect": Rect2(65, 520, 75, 90), "sfx": "flick", "pitch": 1.1, "mood": "neutral",
			"lines": ["Out here it's candles. The breeze likes something to play with."]},
		{"key": "chair", "name": "The empty chair", "rect": Rect2(1090, 610, 190, 110), "sfx": "bump", "pitch": 0.9, "mood": "neutral",
			"lines": ["That chair's been out of the circle all season. Pull it in if you like."]},
		{"key": "door", "name": "The terrace door", "rect": Rect2(1125, 100, 79, 480), "sfx": "bump", "pitch": 1.0, "mood": "neutral",
			"lines": ["Locks from the inside. I check it twice. Then once more and pretend I didn't."]},
	],
	"clem_rest": [
		{"key": "ship", "name": "The ship in the bottle", "rect": Rect2(425, 50, 95, 120), "sfx": "glass", "pitch": 1.2, "mood": "bright",
			"lines": ["Built that on a very long, very quiet job. Boring story. Nice ship.", "Every rope is one thread. Forty-one. I had a lot of time."]},
		{"key": "mug", "name": "The copper mug", "rect": Rect2(210, 60, 80, 85), "sfx": "chime", "pitch": 1.2, "mood": "neutral",
			"lines": ["My first tip jar. Retired. It still gets the good shelf."]},
		{"key": "map", "name": "The rolled map", "rect": Rect2(295, 55, 125, 110), "sfx": "rustle", "pitch": 1.0, "mood": "neutral",
			"lines": ["Every bar on this coast. Ticks on the ones I've worked. A circle on the one I like."],
			"close": "There's a new circle on it. It's this one. Because of you."},
		{"key": "rug", "name": "The rug", "rect": Rect2(360, 580, 290, 140), "sfx": "pat", "pitch": 0.9, "mood": "neutral",
			"lines": ["I beat that rug every morning. Best workout in the building."]},
		{"key": "stool", "name": "The stool", "rect": Rect2(150, 590, 200, 130), "sfx": "bump", "pitch": 1.1, "mood": "neutral",
			"lines": ["The stool's for the book. I don't sit on it. The book outranks me."]},
		{"key": "ivy", "name": "The ivy", "rect": Rect2(0, 84, 110, 120), "sfx": "rustle", "pitch": 0.9, "mood": "neutral",
			"lines": ["It went red overnight. Like it heard something embarrassing."]},
	],
	# --- Charlotte: small and deliberate, keeps fire ----------------------------------------
	"charlotte_life": [
		{"key": "walllamp", "name": "The wall lamp", "rect": Rect2(50, 40, 90, 150), "sfx": "flick", "pitch": 0.9, "mood": "neutral",
			"lines": ["Electric. I didn't light it. I could have. I chose not to.", "It flickers when the furnace breathes. They get along."]},
		{"key": "furnace", "name": "The furnace", "rect": Rect2(340, 180, 150, 200), "sfx": "match", "pitch": 0.8, "mood": "bright",
			"lines": ["It's warm because I asked it nicely. And fed it. Mostly fed it.", "Listen. It ticks when it's happy."],
			"close": "I keep it lit later now. The room's cold without you in it."},
		{"key": "logs", "name": "The birch logs", "rect": Rect2(790, 280, 170, 110), "sfx": "bump", "pitch": 1.0, "mood": "neutral",
			"lines": ["Birch burns bright and fast. Oak burns slow. I'm oak. People think I'm birch."]},
		{"key": "bucket", "name": "The water bucket", "rect": Rect2(95, 310, 135, 170), "sfx": "slosh", "pitch": 1.0, "mood": "flustered",
			"lines": ["In case. I've never needed it. I keep it full anyway."]},
		{"key": "porthole", "name": "The porthole", "rect": Rect2(805, 75, 190, 195), "sfx": "glass", "pitch": 0.9, "mood": "neutral",
			"lines": ["All that water on the other side. I don't mind it. It doesn't mind me."]},
	],
	"charlotte_together": [
		{"key": "lantern", "name": "The porch lantern", "rect": Rect2(195, 10, 110, 140), "sfx": "match", "pitch": 1.1, "mood": "neutral",
			"lines": ["I lit it with a normal match. Not the big one. The big one is for occasions."]},
		{"key": "view", "name": "The view", "rect": Rect2(76, 150, 140, 230), "sfx": "glass", "pitch": 0.9, "mood": "neutral",
			"lines": ["The village lights go out one by one. I like being the last one up."],
			"close": "Last one up. ...Second to last, with you here."},
		{"key": "leaves", "name": "The red leaves", "rect": Rect2(0, 84, 120, 66), "sfx": "rustle", "pitch": 1.1, "mood": "bright",
			"lines": ["They turned before everything else. Impatient leaves. I respect them."]},
		{"key": "railing", "name": "The railing", "rect": Rect2(216, 370, 104, 130), "sfx": "bump", "pitch": 1.0, "mood": "neutral",
			"lines": ["Lean on it. It's sturdy. I tested it with my whole weight. It isn't much weight."]},
		{"key": "door", "name": "The door", "rect": Rect2(1070, 30, 134, 520), "sfx": "bump", "pitch": 0.8, "mood": "neutral",
			"lines": ["Iron bands. It keeps the warm in. That's all a door is for, really."]},
		{"key": "glow", "name": "The light under the door", "rect": Rect2(1050, 560, 230, 40), "sfx": "hum", "pitch": 1.1, "mood": "neutral",
			"lines": ["That glow is the furnace. It's never fully dark down here."]},
	],
	"charlotte_rest": [
		{"key": "window", "name": "The window", "rect": Rect2(370, 20, 215, 285), "sfx": "glass", "pitch": 0.9, "mood": "neutral",
			"lines": ["Moon's out. I read better by moonlight. That's not true. I like saying it.", "The lighthouse is the only light I didn't make. I allow it."]},
		{"key": "rug", "name": "The rug", "rect": Rect2(260, 610, 390, 110), "sfx": "pat", "pitch": 0.9, "mood": "neutral",
			"lines": ["The rug was here first. I moved the whole nook to match it."]},
		{"key": "tassels", "name": "The tassels", "rect": Rect2(320, 500, 130, 100), "sfx": "pat", "pitch": 1.2, "mood": "flustered",
			"lines": ["I knitted it. Badly. The tassels were the easy part. There are a lot of tassels."],
			"close": "I'm knitting another. Smaller. It's for you. It has fewer tassels. I got tired."},
		{"key": "beam", "name": "The beam", "rect": Rect2(690, 0, 180, 140), "sfx": "bump", "pitch": 1.1, "mood": "flustered",
			"lines": ["I hit my head on that once. Once. I'm small and I still hit it."]},
	],
	# --- Mara: bouncy, a boxer on a beach -------------------------------------------------
	"mara_life": [
		{"key": "lantern", "name": "The lantern", "rect": Rect2(310, 180, 70, 100), "sfx": "flick", "pitch": 1.0, "mood": "neutral",
			"lines": ["That lantern's survived three storms and one me. I was worse."]},
		{"key": "sea", "name": "The sea", "rect": Rect2(790, 330, 210, 140), "sfx": "slosh", "pitch": 0.9, "mood": "bright",
			"lines": ["Run to that rock and back every morning. The rock always wins.", "The water's cold until it isn't. Same as sparring."],
			"close": "Come run with me sometime? You can lose to the rock with me."},
		{"key": "post", "name": "The corner post", "rect": Rect2(20, 320, 90, 210), "sfx": "bump", "pitch": 1.0, "mood": "neutral",
			"lines": ["My corner. Yours is over there. We swap if you win."]},
		{"key": "blue", "name": "The other corner", "rect": Rect2(1145, 545, 120, 80), "sfx": "bump", "pitch": 1.1, "mood": "bright",
			"lines": ["Nobody's stood in that corner all season. It's yours if you want it."]},
		{"key": "ropes", "name": "The ropes", "rect": Rect2(280, 370, 210, 40), "sfx": "rope", "pitch": 1.0, "mood": "bright",
			"lines": ["Push the rope. ...See? It pushes back. Best friend in the gym, a rope."]},
		{"key": "awning", "name": "The awning", "rect": Rect2(390, 0, 600, 110), "sfx": "flick", "pitch": 0.7, "mood": "neutral",
			"lines": ["Green and white. I asked for red. Green grew on me. Like moss."]},
	],
	"mara_together": [
		{"key": "lantern", "name": "The door lantern", "rect": Rect2(495, 40, 70, 108), "sfx": "flick", "pitch": 1.0, "mood": "neutral",
			"lines": ["Gloves dry under that lantern by morning. Gloves first, me second."]},
		{"key": "awning", "name": "The awning", "rect": Rect2(200, 0, 150, 110), "sfx": "flick", "pitch": 0.8, "mood": "neutral",
			"lines": ["It flaps like a flag when the wind's up. I salute it. It doesn't salute back."]},
		{"key": "sunset", "name": "The sunset", "rect": Rect2(76, 170, 240, 150), "sfx": "slosh", "pitch": 0.9, "mood": "bright",
			"lines": ["Sun goes into the sea right there. Every night. I've never missed it. I missed it twice."],
			"close": "Watch it with me. I'll stop talking. For the whole sunset. Probably."},
		{"key": "grass", "name": "The dune grass", "rect": Rect2(620, 580, 160, 140), "sfx": "rustle", "pitch": 1.1, "mood": "neutral",
			"lines": ["Don't step on the grass. It holds the beach together. Somebody has to."]},
		{"key": "door", "name": "The gym door", "rect": Rect2(1070, 40, 134, 560), "sfx": "bump", "pitch": 1.0, "mood": "neutral",
			"lines": ["Leave it open. Gerald likes the breeze."]},
	],
	"mara_rest": [
		{"key": "lighthouse", "name": "The lighthouse", "rect": Rect2(1210, 180, 70, 100), "sfx": "glass", "pitch": 1.0, "mood": "neutral",
			"lines": ["That light's everyone's. I just watch it the most."]},
		{"key": "post", "name": "The lamp post", "rect": Rect2(0, 540, 80, 180), "sfx": "bump", "pitch": 1.2, "mood": "flustered",
			"lines": ["I tried pull-ups on that once. The lamp disagreed."]},
		{"key": "sand", "name": "The sand", "rect": Rect2(300, 560, 560, 160), "sfx": "pat", "pitch": 0.8, "mood": "bright",
			"lines": ["Still warm. Put your feet in. The beach saves the day for later."],
			"close": "Feet in. Both of us. That's the whole plan for tonight."},
		{"key": "hut", "name": "The hut wall", "rect": Rect2(410, 60, 330, 180), "sfx": "pat", "pitch": 1.0, "mood": "neutral",
			"lines": ["Hut number four. I painted the four. It's a bit wonky. It's a confident four."]},
	],
}


static func of(id: String, scene: String) -> Array:
	return NOOKS.get("%s_%s" % [id, scene], [])


## The lines she has for this thing at this bond: its own, then its close one once you're near.
static func lines_for(n: Dictionary, hearts: int) -> Array:
	var out: Array = (n.get("lines", []) as Array).duplicate()
	if hearts >= CLOSE and String(n.get("close", "")) != "":
		out.append(String(n.close))
	return out


static func fuss(id: String) -> Array:
	return FUSS.get(id, ["...Hm?"])


static func seen(id: String) -> Array:
	return SEEN.get(id, ["You saw that too."])
