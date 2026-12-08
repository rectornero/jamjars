extends RefCounted
## Gifts with tastes you discover: all the words and numbers. Logic lives in gifts.gd.
## Seaside resort with hot springs. Every gift is FOUND (on dates, walks and quiet evenings in), never bought.
## Nothing here punishes: a shrug still gets a kind line, and every tier counts as something learned.

const LOVE_HEARTS := 1
const LOVE_CLOSE := 8
const LIKE_CLOSE := 4

## Which finds come from which kind of evening. A date also turns up anything a walk would.
## care finds come every other care evening; date and walk find something every time; games and nights find nothing
## (a night already leaves its own keepsake).
const FIND_EVERY := {"date": 1, "walk": 1, "care": 2}
const GROUP := {"date": "date", "route": "date", "quiet": "date", "epilogue": "date", "friends": "date",
	"walk": "walk", "help": "care", "rest": "care", "care": "care"}

## The 24 found things. short: under the drawing on the log page. the: as written mid-sentence. give: how you hand it over. find: where it turned up.
## shape/col: how gifts.gd draws it (no images).
const ORDER := ["sea_glass", "onsen_egg", "lucky_shell", "postcard", "spring_salts", "driftwood", "heart_pebble", "paper_fan",
	"glass_chime", "towel_swan", "coffee_milk", "beach_rose", "paper_kite", "festival_lantern", "bottle_message", "ceramic_crab",
	"springs_map", "straw_hat", "warm_stone", "yuzu", "moon_snail", "cove_sketch", "salt_toffee", "star_sand"]

const ITEMS := {
	"sea_glass": {"short": "Sea glass", "name": "Sea glass", "the": "the sea glass", "shape": "blob", "col": "#8fc9a8", "where": ["walk", "date"],
		"find": "a pebble of green sea glass on the tideline, frosted soft by years of sea",
		"give": "the pebble of green sea glass from the tideline"},
	"onsen_egg": {"short": "Onsen egg", "name": "Onsen egg", "the": "the onsen egg", "shape": "egg", "col": "#f1e2c2", "where": ["care", "date"],
		"find": "an onsen egg in a little string net, slow-cooked in the spring and still warm",
		"give": "an onsen egg, still warm in its little string net"},
	"lucky_shell": {"short": "Lucky shell", "name": "Lucky shell", "the": "the lucky shell", "shape": "shell", "col": "#e9c9a0", "where": ["walk", "date"],
		"find": "a striped cowrie shell; the lady at the beach hut swears they're lucky",
		"give": "the striped cowrie the beach-hut lady swears is lucky"},
	"postcard": {"short": "Postcard", "name": "Picture postcard", "the": "the picture postcard", "shape": "card", "col": "#e98a5c", "where": ["date"],
		"find": "a picture postcard of the bay at sunset, left in the boardwalk rack marked 'take one'",
		"give": "a picture postcard of the bay at sunset, nothing written on it yet"},
	"spring_salts": {"short": "Salts", "name": "Spring salts", "the": "the spring salts", "shape": "bag", "col": "#d9d2e9", "where": ["care"],
		"find": "a twist of paper full of mineral salts from the springs, a gift from the bath-house",
		"give": "a twist of paper full of mineral salts from the springs"},
	"driftwood": {"short": "Driftwood", "name": "Driftwood bird", "the": "the driftwood bird", "shape": "bird", "col": "#b89a78", "where": ["walk", "date"],
		"find": "a piece of driftwood the sea has already carved into a bird, mostly",
		"give": "a piece of driftwood that is very nearly a bird"},
	"heart_pebble": {"short": "Pebble", "name": "Heart pebble", "the": "the heart pebble", "shape": "heart", "col": "#9a9a9e", "where": ["walk", "date"],
		"find": "a grey pebble that is heart-shaped, if you squint kindly",
		"give": "a grey pebble that is heart-shaped, if they squint kindly"},
	"paper_fan": {"short": "Paper fan", "name": "Paper fan", "the": "the paper fan", "shape": "fan", "col": "#6fa3d0", "where": ["date", "care"],
		"find": "a folding paper fan painted with waves, from the basket by the bath-house door marked 'for guests'",
		"give": "a folding paper fan painted with waves"},
	"glass_chime": {"short": "Wind chime", "name": "Glass wind chime", "the": "the glass chime", "shape": "bell", "col": "#a9d6e5", "where": ["date", "care"],
		"find": "a little glass wind chime that fell from the inn's eaves; the innkeeper said keep it",
		"give": "the little glass wind chime that fell from the inn's eaves"},
	"towel_swan": {"short": "Towel swan", "name": "Towel swan", "the": "the towel swan", "shape": "swan", "col": "#fbf7ef", "where": ["care"],
		"find": "a swan folded out of a towel, left on your pillow by housekeeping",
		"give": "a swan folded out of a towel, very carefully not unfolded"},
	"coffee_milk": {"short": "Coffee milk", "name": "Coffee milk", "the": "the coffee milk", "shape": "bottle", "col": "#c9a27a", "where": ["care"],
		"find": "a cold glass bottle of coffee milk from the bath-house crate marked 'for guests'",
		"give": "a cold glass bottle of coffee milk from the bath-house crate"},
	"beach_rose": {"short": "Beach rose", "name": "Pressed beach rose", "the": "the pressed beach rose", "shape": "flower", "col": "#e48aa8", "where": ["walk", "date"],
		"find": "a beach rose from the dunes, which you pressed flat in a resort leaflet",
		"give": "a beach rose from the dunes, pressed flat in a resort leaflet"},
	"paper_kite": {"short": "Paper kite", "name": "Paper kite", "the": "the paper kite", "shape": "kite", "col": "#e8b45a", "where": ["walk", "date"],
		"find": "a little paper kite tangled in the shore pines, string and all, with 'free kite' on the tail",
		"give": "a little paper kite, string and all"},
	"festival_lantern": {"short": "Lantern", "name": "Festival lantern", "the": "the festival lantern", "shape": "lantern", "col": "#d9534a", "where": ["date"],
		"find": "a paper lantern from the boardwalk festival, handed out at the end and folded flat to keep",
		"give": "a paper lantern from the boardwalk festival, folded flat"},
	"bottle_message": {"short": "Bottle", "name": "Message in a bottle", "the": "the message in a bottle", "shape": "bottle", "col": "#7fb49a", "where": ["walk", "date"],
		"find": "a bottle on the tideline with a message inside that just says 'Hello!'",
		"give": "a bottle from the tideline with a message inside"},
	"ceramic_crab": {"short": "Crab", "name": "Ceramic crab", "the": "the ceramic crab", "shape": "crab", "col": "#e0735a", "where": ["date"],
		"find": "a small chipped ceramic crab from a windowsill box marked 'free to a good home'",
		"give": "a small ceramic crab with one chipped claw"},
	"springs_map": {"short": "Map", "name": "Hand-drawn map", "the": "the map of the springs", "shape": "map", "col": "#e6d3a8", "where": ["care"],
		"find": "a hand-drawn map of the hot springs, with one pool marked 'secret' (it isn't)",
		"give": "a hand-drawn map of the hot springs, one pool marked 'secret'"},
	"straw_hat": {"short": "Sunhat", "name": "Straw sunhat", "the": "the straw sunhat", "shape": "hat", "col": "#e3c477", "where": ["date"],
		"find": "a straw sunhat from the lost-property shelf, unclaimed all season and marked 'please take'",
		"give": "a straw sunhat with a wide, unhurried brim"},
	"warm_stone": {"short": "Warm stone", "name": "Warm stone", "the": "the warm stone", "shape": "stone", "col": "#3d3a40", "where": ["care", "walk"],
		"find": "a smooth black stone from the edge of the spring, still holding the heat",
		"give": "a smooth black stone from the spring, still warm"},
	"yuzu": {"short": "Yuzu", "name": "Yuzu", "the": "the yuzu", "shape": "round", "col": "#f2cf3e", "where": ["care"],
		"find": "a yuzu from the citrus bath; the attendant gave you one when they changed the water",
		"give": "a yuzu from the citrus bath, still smelling of steam"},
	"moon_snail": {"short": "Moon snail", "name": "Moon snail shell", "the": "the moon snail shell", "shape": "spiral", "col": "#d8c0a4", "where": ["walk", "date"],
		"find": "a round moon snail shell with a perfect spiral",
		"give": "a round moon snail shell with a perfect spiral"},
	"cove_sketch": {"short": "Sketch", "name": "Sketch of the cove", "the": "the sketch of the cove", "shape": "sketch", "col": "#f3ecdc", "where": ["date"],
		"find": "a pencil sketch of the cove a painter left on the bench, 'take me' written on the back",
		"give": "a pencil sketch of the cove, 'take me' written on the back"},
	"salt_toffee": {"short": "Toffee", "name": "Sea-salt toffee", "the": "the sea-salt toffee", "shape": "tin", "col": "#8a5a8f", "where": ["date", "care"],
		"find": "a little tin of sea-salt toffee from the inn's welcome tray",
		"give": "a little tin of sea-salt toffee from the inn's welcome tray"},
	"star_sand": {"short": "Star sand", "name": "Jar of star sand", "the": "the jar of star sand", "shape": "jar", "col": "#efe0b8", "where": ["walk", "date"],
		"find": "a pinch of star-shaped sand from the north beach, which you put in a tiny jar",
		"give": "a tiny jar of star-shaped sand from the north beach"},
}

## The full 8 x 24 taste table: every item not under love or like is a shrug (tests check every cell and that each
## item is loved by someone). Four loves and eight likes each.
const TASTES := {
	"aria": {"love": ["towel_swan", "straw_hat", "coffee_milk", "paper_fan"],
		"like": ["postcard", "beach_rose", "glass_chime", "salt_toffee", "star_sand", "heart_pebble", "onsen_egg", "festival_lantern"]},
	"matilda": {"love": ["springs_map", "warm_stone", "paper_kite", "sea_glass"],
		"like": ["onsen_egg", "coffee_milk", "lucky_shell", "driftwood", "moon_snail", "straw_hat", "bottle_message", "yuzu"]},
	"wilhelm": {"love": ["driftwood", "beach_rose", "ceramic_crab", "glass_chime"],
		"like": ["towel_swan", "warm_stone", "yuzu", "onsen_egg", "heart_pebble", "paper_kite", "spring_salts", "moon_snail"]},
	"martin": {"love": ["lucky_shell", "bottle_message", "festival_lantern", "onsen_egg"],
		"like": ["postcard", "paper_fan", "cove_sketch", "star_sand", "coffee_milk", "salt_toffee", "sea_glass", "warm_stone"]},
	"clem": {"love": ["postcard", "springs_map", "towel_swan", "star_sand"],
		"like": ["ceramic_crab", "coffee_milk", "bottle_message", "festival_lantern", "lucky_shell", "paper_fan", "yuzu", "straw_hat"]},
	"delia": {"love": ["onsen_egg", "yuzu", "salt_toffee", "moon_snail"],
		"like": ["beach_rose", "warm_stone", "towel_swan", "coffee_milk", "star_sand", "heart_pebble", "straw_hat", "spring_salts"]},
	"charlotte": {"love": ["festival_lantern", "cove_sketch", "coffee_milk", "warm_stone"],
		"like": ["paper_fan", "star_sand", "yuzu", "sea_glass", "salt_toffee", "glass_chime", "onsen_egg", "springs_map"]},
	"mara": {"love": ["postcard", "heart_pebble", "paper_kite", "spring_salts"],
		"like": ["lucky_shell", "driftwood", "onsen_egg", "bottle_message", "ceramic_crab", "warm_stone", "salt_toffee", "straw_hat"]},
}

## A line for every love, in their voice: [mood, text]. {name} is the player.
const LOVE_LINES := {
	"aria": {
		"towel_swan": ["flustered", "Someone folded a swan. For me. I fold things for four hundred people a day and nobody has ever folded me a swan. It's the steam from the springs, that's all this is. He's staying. His name is Clause Forty."],
		"straw_hat": ["bright", "A day-off hat! Look at that brim. Nobody can hand me a treaty note under a brim like this. I'm wearing it to breakfast. I'm wearing it to the Hall. ...Fine. Nearly to the Hall."],
		"coffee_milk": ["bright", "Cold coffee milk in a glass bottle, straight after the springs? That's the whole holiday in one bottle. Half each. I'm counting the sips, but for fun. I'm allowed to count for fun now."],
		"paper_fan": ["flustered", "Waves on it. Oh, that's lovely. I'll fan myself very elegantly and nobody will guess it's because you're sitting this close. ...You've guessed. Stop looking so pleased with yourself."],
	},
	"matilda": {
		"springs_map": ["bright", "Every pool. Every path. Three ways out of the cedar bath. Whoever drew this thinks like me. 'Secret pool.' Hm. Not for long. Tomorrow, you and me. I'll take the side facing the door."],
		"warm_stone": ["flustered", "Still warm. ...I'm going to hold this for a minute. Don't say anything. My hands are always cold, and you noticed, and you didn't say. That's worse. That's lovely."],
		"paper_kite": ["bright", "Something that goes up into open sky and is supposed to. I'll fly it off the dunes. You hold the string. No, I'll hold the string. You hold on to me. That's an order. A soft one."],
		"sea_glass": ["neutral", "It was a broken bottle, once. Then the sea took the sharp edges off, tide after tide, for years. ...I know how that goes. It's going in my kit roll, next to the picks. It's earned the spot."],
	},
	"wilhelm": {
		"driftwood": ["bright", "Look. Look! The sea's been carving birds, and it's better at it than I am. The wing's right there. I'll just smooth the beak a little. A little! I won't take over. ...I'll take over a bit."],
		"beach_rose": ["flustered", "Pressed flat and still pink. You carried it all the way back and didn't crush it. I'd have crushed it. I'll keep it in the book with the brass petals. Gently. I'm being so gentle right now, you can't even tell."],
		"ceramic_crab": ["bright", "A chipped claw. He's had a hard life, this one. Free to a good home? He's found one. I've got glue, a fine brush and all evening. He'll be pinching again by breakfast."],
		"glass_chime": ["flustered", "It fell off the eaves? Then the hook's gone. I'll make it a proper one and hang it by my bunk, and every time it rings I'll think, that's {name}. ...That came out softer than I planned. I'm leaving it in."],
	},
	"martin": {
		"lucky_shell": ["bright", "A lucky shell. I don't believe in luck, {name}. I believe in sure things. ...But you found it and thought of me, and that's a sure thing, so it's lucky now. By my rules. I make the rules."],
		"bottle_message": ["bright", "'Hello!' That's it? That's the whole message? Somebody threw a bottle into the sea to say hello, and it came to you, and you brought it to me. Best sermon I've ever read. I'm stealing it for Sunday."],
		"festival_lantern": ["neutral", "Folded flat so you could carry it. ...We hung one of these in the gambling-house window, so people could find their way home. I'll light it in the chapel when we're back. In the window. For you."],
		"onsen_egg": ["bright", "An onsen egg! Cooked by the ground itself, no cook to bribe. Breakfast is a sure thing. Eggs at eight, and I'll bless it, and this time I'll eat it before the blessing's finished."],
	},
	"clem": {
		"postcard": ["flustered", "A postcard. From somewhere I've actually been. I'm here! I'm here right now! I'm writing it to myself and posting it to the back rooms so it's waiting when I get home. 'Dear Clem. You went somewhere. For fun.' ...Give us a minute."],
		"springs_map": ["bright", "Look at all the places on it! Seven pools and a secret one! I've been to two. That's five new places in one map, {name}. It's going up by the board. Three columns: Been. Going. Going with you."],
		"towel_swan": ["bright", "That's not a swan. That's a forecaster. Look at its face. It already knows what I'm going to do next. The band would've laughed till they cried. He's sitting on the counter by the board, and he heckles."],
		"star_sand": ["flustered", "Sand. Shaped like stars. They've got stars for sand here. Back home we've got cobbles, shaped like more cobbles. I'm going to shake this jar at everyone two flights down who never left. Gently. Lovingly. Smugly."],
	},
	"delia": {
		"onsen_egg": ["bright", "Cooked in the spring. Look at that yolk. That's exact, and nobody stood over it checking. I've never once let anything ring without listening to it. ...I might learn something on this holiday."],
		"yuzu": ["bright", "A yuzu! Smell that. No, closer. It smells the way a high A sounds. I can't explain that. Don't ask the apprentices, they'll explain it for an hour. It's going on the sill by my forks. With you in the morning it's for."],
		"salt_toffee": ["flustered", "Sea salt and burnt sugar. Oh, that's clever. That's a chord, that is: two things that shouldn't go together, and do. I'm going to eat one and lie awake working out why. ...In a good way. Thank you. Ugh. Thank you."],
		"moon_snail": ["bright", "Listen. No, hold it to your ear. ...It's in D. Like the sea. A perfect little spiral that hums in D. It's going on the sill by my forks, for luck. Wardens are allowed luck."],
	},
	"charlotte": {
		"festival_lantern": ["flustered", "A whole flame, held small inside paper, and the paper doesn't burn. That's what I've been trying to do for a year. Hold still. I'll light it. Small. ...Small! Look! Don't clap, it'll go out."],
		"cove_sketch": ["bright", "Paper. You gave a fire witch paper. That's either very brave or very sweet, and it's both. It's going in the book I don't practise near. I'll read it to you. It's a picture. I'll describe it. Loudly."],
		"coffee_milk": ["bright", "Cold! Properly cold! I've been running warm since the springs. I've been running warm since you sat down, frankly. Give it here. ...Oh, that's good. The bottle's sweating and so am I."],
		"warm_stone": ["neutral", "Heat that stays where it's put. It doesn't flare and it doesn't leak, it just stays warm and gets on with it. I'd like to be a bit more like this stone. ...You're laughing. I'm being profound. Hold it with me."],
	},
	"mara": {
		"postcard": ["bright", "A postcard! Nadir's getting this. 'Dear Nadir. There's a beach. I sat on it. For an hour. Still. Ask anyone.' He won't believe me. You'll have to sign it as a witness."],
		"heart_pebble": ["flustered", "It's a heart. A rock heart. You gave a heart-shaped rock to the one person on the ship who hits things for a living. ...I'm not going to hit it. It's going on THE LIST. Right next to your name."],
		"paper_kite": ["bright", "A kite! Loud on the way up, then it just hangs there, still, and everyone looks at it. That's my whole year! Come on. The dunes. Now. You hold my hand and I'll hold the string."],
		"spring_salts": ["flustered", "For the springs? For my shoulders? ...You've been watching me rub my shoulders. I'll sit in the bath with these. Twenty minutes. Still. You can time me. No, don't time me. Sit in with me."],
	},
}

## Another of something they love (second time and after). %s = the item ("the sea glass").
const LOVE_AGAIN := {
	"aria": ["bright", "Another one! You've found me %s twice. I'm starting a collection, and you're its whole staff. Don't tell the Hall I've hired someone."],
	"matilda": ["bright", "%s again. You remembered. ...You keep remembering. I'm putting this one where I can see it from the door."],
	"wilhelm": ["bright", "Two of them! Now %s has a friend. Everything's better in pairs. I'm aware of what I just said. I'm standing by it."],
	"martin": ["bright", "%s, again. Twice is a pattern. Three times is a sure thing. I'll be watching your pockets, {name}."],
	"clem": ["bright", "Another! That's two marks on the board for %s. One more and it gets its own column."],
	"delia": ["bright", "Another one. You've worked out what I like, haven't you. Wardens get one secret and you've heard it. Keep it, then. Keep bringing %s."],
	"charlotte": ["bright", "You found %s again! Nothing has caught fire yet. That's twice now. That's practically a streak of good behaviour."],
	"mara": ["bright", "Another one of %s! I'm going to need a shelf. I'm going to build the shelf. I'll hit it until it's level."],
}

## Like: three per person, picked in turn. %s = the item.
const LIKE_LINES := {
	"aria": [["bright", "For me? Oh, %s is going on the counter where I can see it between guests. Thank you. Not the Hall thank you. The real one."],
		["neutral", "That's sweet. I'll tell everyone at breakfast where %s came from. You'll have to put up with being talked about. Nicely."],
		["bright", "You thought of me on your walk. That's the part I'm keeping. And %s, of course. Mostly the first part."]],
	"matilda": [["neutral", "Hm. %s. Small, light, fits in a pocket. Good gift. I approve. ...That's high praise, from me."],
		["bright", "You picked out %s and carried it all evening without saying. I like that. Both of those."],
		["neutral", "Thank you. I'll keep %s. Most things I own, I can leave behind in a minute. This one gets two minutes."]],
	"wilhelm": [["bright", "Oh, that's nice. That's very nice. I'll find %s a spot on the bench where nothing heavy goes."],
		["neutral", "You brought me %s? Thank you. Sit down, I'll put the kettle on. That's my way of saying I like it."],
		["bright", "%s. I can tell you picked it up carefully. Thank you. I notice careful."]],
	"martin": [["neutral", "%s. Thank you, {name}. I'd say I'll pray over it, but I think I'll just enjoy it."],
		["bright", "A gift on a holiday, for nothing in particular. My favourite kind. Nobody's keeping score. %s it is."],
		["neutral", "You know, I'd have bet you'd come back empty-handed. Glad I didn't. %s suits the window."]],
	"clem": [["bright", "Ooh. %s. That's going on the counter with a little card. 'Donated by a regular.'"],
		["neutral", "Thank you! You're on a mark for this one. Just the one. %s is nice. It's not a joke, but it's nice."],
		["bright", "I'll tell Laura about %s. She'll pretend not to be jealous. She'll frown. That's jealous, for Laura."]],
	"delia": [["bright", "Oh, %s. That's nice. That's properly nice. It's going on the shelf above the fork case."],
		["neutral", "Thank you. I'm keeping %s where I'll see it at five in the morning. That's my best hour for nice things."],
		["bright", "You brought me something from outside. The apprentices say that's half of what friends are for. Thank you for %s."]],
	"charlotte": [["bright", "%s! Thank you. I'm keeping it well away from my hands. That's a compliment. That's my highest compliment."],
		["neutral", "Oh. That's nice. %s is nice. I'm saying nice a lot. I'm out of practice at being given things."],
		["bright", "For me? I'll put %s on the shelf with the things I'm not allowed to set on fire. It's an exclusive shelf."]],
	"mara": [["bright", "Nice! %s's coming to training. Gerald needs to see this."],
		["neutral", "Thanks. I'm writing %s into my next letter to Nadir. He'll ask who you are again. I'll tell him again."],
		["bright", "You got me %s? That's going on the bench. People will ask. I'll tell them. Loudly."]],
}

## Shrug: three per person, picked in turn, always kind. %s = the item.
const SHRUG_LINES := {
	"aria": [["neutral", "Oh! It's %s. I've absolutely no idea what to do with it, and I love that you picked it up anyway. It's going in the drawer of things people gave me. That's my favourite drawer."],
		["bright", "I'll be honest, because you'd see through the Hall smile: %s isn't really me. You are, though. Sit down."],
		["neutral", "%s. Hm! I'm going to find it the perfect home. Probably somebody else's room. Thank you for thinking of me."]],
	"matilda": [["neutral", "%s. ...I don't know what it's for. I'll keep it anyway. I keep things from you. That's the point."],
		["neutral", "Not really my sort of thing. But you came back to me with it, and that is."],
		["bright", "I'm going to give %s to Aria, if that's all right. She'll love it. I'll love watching her love it."]],
	"wilhelm": [["neutral", "Huh. %s. I'll be honest, I'm not sure what to do with it. I'll think about it over tea. I'll think about you more."],
		["bright", "I don't know what it is, but you were holding it, so I'll hold it too. There. We've both held %s now."],
		["neutral", "Not quite my thing, %s. You're my thing. ...That was clumsy. Thank you. Truly."]],
	"martin": [["neutral", "%s. I'll be honest, the odds weren't with you on this one. They don't need to be. I like being thought of."],
		["bright", "Not my sort of thing. That's all right. I've lost better bets than this, and none with such nice company."],
		["neutral", "I'll find %s a good home. The chapel has a box for that sort of thing. It's never empty. Thank you, {name}."]],
	"clem": [["neutral", "%s. Hm. No mark for this one, sorry. You get a mark for trying, though. That's two marks short of a mark."],
		["bright", "Not really me, %s. That's all right. The back rooms always said a regular who brings you something is worth ten who don't. You're worth ten."],
		["neutral", "I'll put %s behind the bar. Every bar needs a thing nobody can explain. Thank you, love."]],
	"delia": [["neutral", "Oh. %s. I don't quite know where it goes. I'll put it somewhere I'll see it, and I'll think of you, and that's the useful bit."],
		["bright", "It's not really me. You're really me. ...That came out wrong. I mean thank you. I mean sit down, the kettle's on."],
		["neutral", "%s! The hall has a whole cupboard of things people gave the wardens that nobody ever used. It's the best cupboard in the city."]],
	"charlotte": [["neutral", "%s. Um. I don't know what to do with it. That's fine! I don't know what to do with most things. I'm keeping it."],
		["bright", "Not really my thing. But I didn't set it on fire when you handed it over, and I think that means I like you."],
		["neutral", "Thank you for %s. I'll give it to Mara, she collects odd things. You still get the credit. I'll tell her it's from you."]],
	"mara": [["neutral", "%s? Huh. Not sure what I do with it. Can't hit it, can't lift it. I'll find it a nice spot anyway."],
		["bright", "Not my sort of thing. You're my sort of thing. That's the line. That's going on THE LIST."],
		["neutral", "Thanks. I'll send %s to Nadir. He likes odd things. He'll write back asking about you. Everyone does."]],
}

## The note written in your log the first time a taste is learned. %s = their name, then the item's name.
const REVEAL := {
	"love": "Written in your log: %s loves %s.",
	"like": "Written in your log: %s likes %s.",
	"shrug": "Written in your log: %s is fond of you, not of %s.",
}
const MARK := {"love": "♥ loves it", "like": "likes it", "shrug": "not really their thing", "": "you don't know yet"}
