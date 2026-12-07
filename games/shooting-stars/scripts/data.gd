extends RefCounted
## Tables for Contrary Quest: Shooting Stars. Canon names come from the Starchasers repo and codices
## (crew, the Constellation, Megistus, the Creep, Terasparks, Jimmy and Jesse). Anything marked JJ-only
## is this jar's own and never Starchasers canon.

const PULL_COST := 15          # Terasparks a pull
const SPARK := "terasparks"

# Factions. canon = true: from Starchasers. false: invented for this jar (JJ-only).
const FACTIONS := {
	"contrary": {"name": "The Contrary", "canon": true, "hull": Color("#2b2350"), "trim": Color("#e7b45a"), "glow": Color("#c9a6ff"),
		"blurb": "The crew's own old survey ship. Nobody else wanted it."},
	"constellation": {"name": "The Constellation", "canon": true, "hull": Color("#1f3a6e"), "trim": Color("#dfe6f2"), "glow": Color("#8fd3ff"),
		"blurb": "Surveyors and forecasters in blue coats and silver star pins. Polite. They stamp things."},
	"megistus": {"name": "Megistus", "canon": true, "hull": Color("#15121a"), "trim": Color("#e3b341"), "glow": Color("#ffd36b"),
		"blurb": "Three rulers, one empire, somewhere beyond the Great Space Ocean. Black ships trimmed in gold."},
	"gondola": {"name": "Chestra Canal Racers", "canon": false, "hull": Color("#7a1f2b"), "trim": Color("#f4ead8"), "glow": Color("#ffb38a"),
		"blurb": "JJ-only. A racing club of off-duty gondoliers who take the canals up into the Ocean. They sing while they shoot."},
	"lantern": {"name": "The Lantern Post", "canon": false, "hull": Color("#3a2a1a"), "trim": Color("#ffcf7a"), "glow": Color("#ffe3a3"),
		"blurb": "JJ-only. Night-mail couriers. Every ship carries a lantern and a sack of letters that must arrive."},
	"bootleg": {"name": "Jimmy & Jesse's Bootleg Yard", "canon": true, "hull": Color("#4a5a3a"), "trim": Color("#ff7ad9"), "glow": Color("#a6ff7a"),
		"blurb": "Jimmy and Jesse are canon bootleg summoners. Their ship yard is JJ-only. Every hull is a knock-off of something."},
}

# Weapons share one power budget: damage x shots x rate is about the same for every ship (see DECISIONS).
# kind: straight | spread | wave | homing | pierce | bomb | rampup | jackpot | escorts
const SHIPS := {
	"contrary": {"name": "The Contrary", "faction": "contrary", "rarity": "", "hull": 4, "speed": 1.0,
		"weapon": {"kind": "straight", "n": 2, "rate": 6.0, "dmg": 1.0, "spd": 900.0},
		"blurb": "Twin bow guns, a galley that smells of barley, and a crew that would rather nap. Yours from the start."},
	# Constellation
	"cutter": {"name": "Survey Cutter", "faction": "constellation", "rarity": "common", "hull": 4, "speed": 1.05,
		"weapon": {"kind": "straight", "n": 1, "rate": 12.0, "dmg": 1.0, "spd": 1000.0},
		"blurb": "One gun, fired very often, in triplicate."},
	"sloop": {"name": "Forecast Sloop", "faction": "constellation", "rarity": "rare", "hull": 4, "speed": 1.0,
		"weapon": {"kind": "spread", "n": 3, "rate": 5.0, "dmg": 0.8, "spd": 850.0, "arc": 0.36},
		"blurb": "Forty per cent chance of bullets, scattered."},
	"form7b": {"name": "Form 7-B", "faction": "constellation", "rarity": "epic", "hull": 4, "speed": 0.95,
		"weapon": {"kind": "pierce", "n": 1, "rate": 4.0, "dmg": 3.0, "spd": 1200.0},
		"blurb": "Its shots go through everything, the way a form goes through every office."},
	# Megistus
	"raider": {"name": "Gold Tithe Raider", "faction": "megistus", "rarity": "common", "hull": 5, "speed": 0.85,
		"weapon": {"kind": "straight", "n": 2, "rate": 3.5, "dmg": 1.7, "spd": 800.0},
		"blurb": "Heavy, slow and on no one's list. Megistus pays well for that."},
	"collector": {"name": "Collector", "faction": "megistus", "rarity": "rare", "hull": 4, "speed": 0.95,
		"weapon": {"kind": "homing", "n": 2, "rate": 3.0, "dmg": 1.8, "spd": 520.0},
		"blurb": "Curious, the way a collector is curious. Its shots find you."},
	"triumvirate": {"name": "Triumvirate", "faction": "megistus", "rarity": "legend", "hull": 3, "speed": 1.0,
		"weapon": {"kind": "escorts", "n": 3, "rate": 4.0, "dmg": 1.0, "spd": 900.0},
		"blurb": "Three hulls fly as one. Two escorts circle you and soak up stray shots."},
	# Chestra Canal Racers (JJ-only)
	"sprinter": {"name": "Canal Sprinter", "faction": "gondola", "rarity": "common", "hull": 3, "speed": 1.25,
		"weapon": {"kind": "straight", "n": 1, "rate": 10.0, "dmg": 1.2, "spd": 950.0},
		"blurb": "Left at the bakery, under the singing bridge, and faster than anything with a pension."},
	"serenade": {"name": "Serenade", "faction": "gondola", "rarity": "rare", "hull": 4, "speed": 1.05,
		"weapon": {"kind": "wave", "n": 1, "rate": 7.0, "dmg": 1.7, "spd": 700.0, "amp": 70.0},
		"blurb": "Every shot is a verse. They sway."},
	"duet": {"name": "Duet", "faction": "gondola", "rarity": "epic", "hull": 4, "speed": 1.05,
		"weapon": {"kind": "wave", "n": 2, "rate": 6.0, "dmg": 1.0, "spd": 700.0, "amp": 90.0},
		"blurb": "Two voices that cross and cross again. Arguments on Chestra are settled like this."},
	# The Lantern Post (JJ-only)
	"letter": {"name": "Night Letter", "faction": "lantern", "rarity": "common", "hull": 3, "speed": 1.2,
		"weapon": {"kind": "straight", "n": 1, "rate": 9.0, "dmg": 1.3, "spd": 1000.0},
		"blurb": "Small, quick and always on time, which nobody on Sonnet quite trusts."},
	"parcel": {"name": "Parcel Drop", "faction": "lantern", "rarity": "rare", "hull": 4, "speed": 1.0,
		"weapon": {"kind": "bomb", "n": 1, "rate": 2.5, "dmg": 1.0, "spd": 600.0, "frag": 6},
		"blurb": "Lobs a parcel that bursts into six letters. Sign here."},
	"express": {"name": "Express Lantern", "faction": "lantern", "rarity": "epic", "hull": 4, "speed": 1.05,
		"weapon": {"kind": "homing", "n": 3, "rate": 2.5, "dmg": 1.45, "spd": 560.0},
		"blurb": "Three lanterns, each with an address. They will find it."},
	# Bootleg Yard
	"contraryish": {"name": "Contrary-ish", "faction": "bootleg", "rarity": "common", "hull": 4, "speed": 1.0,
		"weapon": {"kind": "straight", "n": 2, "rate": 6.0, "dmg": 1.0, "spd": 900.0},
		"blurb": "Not the Contrary. Do not ask where the sails came from."},
	"rateup": {"name": "Rate-Up Repeater", "faction": "bootleg", "rarity": "rare", "hull": 4, "speed": 1.0,
		"weapon": {"kind": "rampup", "n": 1, "rate": 5.0, "dmg": 1.0, "spd": 950.0, "max_rate": 12.0},
		"blurb": "The rate goes up the longer you fire. A hit puts it back to the start. Like the real thing."},
	"jackpot": {"name": "Jackpot Cannon", "faction": "bootleg", "rarity": "legend", "hull": 4, "speed": 1.0,
		"weapon": {"kind": "jackpot", "n": 1, "rate": 6.0, "dmg": 1.7, "spd": 900.0},
		"blurb": "Each shot rolls its damage: 0 (40%), 1x (30%), 2x (20%), 5x (10%). Average 1.2x, printed on the side. Jimmy calls that honesty."},
}

const JACKPOT_TABLE := [[0.0, 40], [1.0, 30], [2.0, 20], [5.0, 10]]  # multiplier, percent; average 1.2

# Pilots: every crew member flies from the start. Specials echo their canon "call a friend" cards.
const PILOTS := {
	"nero": {"name": "Nero", "role": "Captain", "special": "Make a Friend", "desc": "The nearest foe that isn't a boss changes sides and flies beside you for 10 s.",
		"line": "We don't have to fight. Fly with us for a bit."},
	"laura": {"name": "Laura", "role": "Quartermaster", "special": "Audit", "desc": "For 6 s every foe takes double damage. She has the numbers.",
		"line": "Right. Plan B. I always have a plan B."},
	"charlotte": {"name": "Charlotte", "role": "Summoner of the giant match", "special": "Matchstick", "desc": "A ring of fire around your ship: big damage close by, and it burns away nearby shots.",
		"line": "It's not like I lit it for you."},
	"zephir": {"name": "Zephir", "role": "Chronomancer", "special": "Tick Back", "desc": "Winds you back 3 seconds: where you were, and the hull you had. Shots in flight are gone.",
		"line": "I could do it now. Or three seconds ago."},
	"aria": {"name": "Aria", "role": "Hostess", "special": "Warm Welcome", "desc": "Mends 1 hull and wraps you in a shield that takes one hit.",
		"line": "Oh! You're back! Was it an adventure?"},
	"mara": {"name": "Mara", "role": "Mechanic", "special": "Shoulder Charge", "desc": "Dash ahead, untouchable for a moment, ramming whatever is in the way.",
		"line": "Is that a wall? Not anymore!"},
	"matilda": {"name": "Matilda", "role": "Vault warden turned rogue", "special": "Pocketed", "desc": "Every enemy shot on screen is now yours, and it turns around.",
		"line": "Halt, who goes... sorry. Old habit."},
	"lucene": {"name": "Lucene", "role": "Apprentice wizard", "special": "Lantern Volley", "desc": "Twelve homing lanterns, sent with very neat handwriting.",
		"line": "I wrote it all down first. It helps."},
	"wilhelm": {"name": "Wilhelm", "role": "Vanguard", "special": "Sorry, Coming Through", "desc": "For 5 s nothing hurts you, and anything you touch is shoved aside and damaged.",
		"line": "Sorry. Pardon. So sorry."},
	"martin": {"name": "Martin", "role": "High priest of Luck (doesn't believe a word)", "special": "Small Blessing", "desc": "Mends 2 hull. He also eats a biscuit.",
		"line": "I was not late. I was spiritually early."},
}
const PILOT_ORDER := ["nero", "laura", "charlotte", "zephir", "aria", "mara", "matilda", "lucene", "wilhelm", "martin"]

# Gear: earned only by play (first clear of a stage), never pulled.
const GEAR := {
	"spare_match": {"name": "Spare Match", "from": "Charlotte", "desc": "Guns fire 15% faster."},
	"heart_lantern": {"name": "Heart Lantern", "from": "Aria", "desc": "+1 hull."},
	"colour_tabs": {"name": "Colour Tabs", "from": "Laura", "desc": "Your pilot's special charges 30% faster."},
	"nap_cushion": {"name": "Nap Cushion", "from": "Zephir", "desc": "Enemy shots fly 15% slower."},
	"form_7b": {"name": "Form 7-B, stamped", "from": "the Constellation", "desc": "Your shots go through one extra foe."},
	"gold_contract": {"name": "Gold Contract", "from": "Megistus", "desc": "A gold shield takes the first hit of every stage. Megistus keeps a quarter of that stage's Terasparks."},
	"vault_keys": {"name": "Vault Keys", "from": "Matilda", "desc": "Terasparks fly to you from twice as far."},
	"big_wrench": {"name": "Big Wrench", "from": "Mara", "desc": "Mends 1 hull after 12 s without a hit (once a stage)."},
	"spare_biscuit": {"name": "Spare Biscuit", "from": "Martin", "desc": "Every stage starts with your special half full."},
	"pocket_star": {"name": "Pocket Star", "from": "Nero", "desc": "A second sleeping star drifts by in every stage."},
}

# Wingmates (JJ-only): once a stage a friendly ship from the local yard flies beside you for a while.
const WINGMATES := [
	{"ship": "cutter", "line": "A Constellation survey cutter falls in beside you. \"Lane's ours. Stamp later.\""},
	{"ship": "sloop", "line": "A Forecast Sloop joins you. \"Sixty per cent chance of help.\""},
	{"ship": "sprinter", "line": "A Chestra canal racer cuts in. \"Not racing. Just going the same way, fast.\""},
	{"ship": "letter", "line": "A Lantern Post courier flies with you. \"Delivering you home. Sign here.\""},
	{"ship": "rateup", "line": "Jimmy & Jesse's Repeater shows up. \"Rate-up on friends, today only. Every day.\""},
]

const STAGES := [
	{"id": "harbour", "name": "Harbour Lights", "where": "Sonnet's harbour, where the Great Space Ocean starts",
		"bg": "harbour", "veil": Color(0.08, 0.05, 0.2, 0.55), "sky": [Color("#1b1440"), Color("#3a2a6e")], "foes": ["moth", "jelly", "drip", "seal", "swarmling", "skate", "f_wall"], "boss": "puffer",
		"boss_name": "The Gilded Puffer", "gear": ["spare_match", "heart_lantern"], "len": 70.0,
		"intro": "Creep-touched fauna over the harbour. Clear the lane before the liners come in."},
	{"id": "survey", "name": "Survey Lane", "where": "a Constellation survey lane out on the Ocean",
		"bg": "rooftops", "veil": Color(0.03, 0.05, 0.15, 0.3), "sky": [Color("#0f2340"), Color("#1d4a6e")], "foes": ["eel", "jelly", "armadillo", "goat", "nest", "angler"], "boss": "forge_vault",
		"boss_name": "The Sealed Vault", "gear": ["colour_tabs", "nap_cushion"], "len": 75.0,
		"intro": "The forecast says forty per cent chance of Creep. The forecast is being modest."},
	{"id": "raid", "name": "Gold on the Water", "where": "beyond the harbour, under Megistus colours",
		"bg": "market", "veil": Color(0.08, 0.05, 0.02, 0.5), "sky": [Color("#120d10"), Color("#3a2a12")], "foes": ["raider", "raider", "moth", "drone", "mawgistus", "megi_dog", "thief", "f_vee"], "boss": "flagship",
		"boss_name": "A Megimander's flagship", "gear": ["form_7b", "gold_contract"], "len": 80.0, "gold_zones": true,
		"intro": "Gold water is Megistus property. Fly through it and you pay, in Terasparks."},
	{"id": "shine", "name": "The Shine", "where": "deep water, where everything has a gold sheen",
		"bg": "gardens", "no_bg1": true, "veil": Color(0.1, 0.04, 0.02, 0.72), "sky": [Color("#160a22"), Color("#4a2a10")], "foes": ["eel", "puffer_s", "moth", "drip", "slime", "angler", "bell_beetle"], "boss": "leech",
		"boss_name": "Something that drinks the light", "gear": ["vault_keys", "big_wrench"], "len": 85.0,
		"intro": "The Creep is close here. The gold on every creature is brighter, and hungrier."},
	{"id": "homeward", "name": "The Long Way Home", "where": "back across the Ocean, toward Sonnet's lights",
		"bg": "harbour", "veil": Color(0.12, 0.03, 0.12, 0.66), "sky": [Color("#1a0a24"), Color("#3a1240")], "foes": ["eel", "jelly", "drip", "moth", "raider", "drone", "hermit", "seal", "skate", "f_ring", "f_wall"], "boss": "meter",
		"boss_name": "The Tally Engine", "gear": ["spare_biscuit", "pocket_star"], "len": 75.0,
		"intro": "Everything you met out here wants one more word with you. Something has been counting."},
	{"id": "starfall", "name": "Starfall", "where": "the open Ocean on a night of falling light (endless)", "endless": true,
		"bg": "gardens", "no_bg1": true, "veil": Color(0.05, 0.03, 0.14, 0.7), "sky": [Color("#0a0820"), Color("#2a1440")],
		"foes": ["moth", "jelly", "drip", "eel", "armadillo", "puffer_s", "raider", "drone", "slime", "seal", "hermit", "goat", "nest", "thief", "mawgistus", "megi_dog", "skate", "angler", "bell_beetle", "swarmling", "f_wall", "f_vee", "f_ring"], "boss": "leviathan",
		"boss_name": "Starfall", "gear": [], "len": 70.0,
		"intro": "No harbour at the end of this one. Fly until the hull gives out; every boss you've met comes round again, a little angrier."},
]

# Foes: hp, speed, sprite, score sparks, behaviour.
const FOES := {
	"moth": {"tex": "moth", "hp": 3.0, "spd": 150.0, "sparks": 1, "move": "sine", "shoot": 0.0, "r": 26.0},
	"jelly": {"tex": "jelly", "hp": 5.0, "spd": 90.0, "sparks": 1, "move": "drift", "shoot": 2.6, "r": 28.0},
	"drip": {"tex": "drip", "hp": 2.0, "spd": 220.0, "sparks": 1, "move": "dive", "shoot": 0.0, "r": 20.0},
	"eel": {"tex": "eel", "hp": 4.0, "spd": 260.0, "sparks": 1, "move": "sine", "shoot": 0.0, "r": 26.0},
	"armadillo": {"tex": "armadillo", "hp": 12.0, "spd": 70.0, "sparks": 3, "move": "drift", "shoot": 2.3, "r": 34.0},
	"puffer_s": {"tex": "puffer", "hp": 8.0, "spd": 80.0, "sparks": 2, "move": "drift", "shoot": 2.0, "r": 32.0, "ring": true},
	"raider": {"tex": "", "hp": 6.0, "spd": 170.0, "sparks": 2, "move": "stop", "shoot": 2.4, "r": 26.0},
	# JJ-only: Megistus tithe drones collect loose Terasparks. Shoot one and it pays back double.
	"drone": {"tex": "", "hp": 3.0, "spd": 210.0, "sparks": 1, "move": "seek", "shoot": 0.0, "r": 18.0},
	# Sonnet creatures (Starchasers assets/monsters, SS-012) and the art desk's five (LIC-038). Names JJ-only.
	"slime": {"tex": "slime", "hp": 14.0, "spd": 60.0, "sparks": 3, "move": "drift", "shoot": 0.0, "r": 34.0, "split": true},
	"slimelet": {"tex": "slime", "hp": 3.0, "spd": 150.0, "sparks": 1, "move": "sine", "shoot": 0.0, "r": 18.0, "k": 0.45},
	"seal": {"tex": "seal", "hp": 8.0, "spd": 90.0, "sparks": 2, "move": "drift", "shoot": 2.6, "r": 30.0, "lob": true},
	"hermit": {"tex": "hermit", "hp": 10.0, "spd": 70.0, "sparks": 2, "move": "floor", "shoot": 2.2, "r": 30.0, "up": true},
	"goat": {"tex": "goat", "hp": 12.0, "spd": 70.0, "sparks": 3, "move": "charge", "shoot": 0.0, "r": 34.0},
	"nest": {"tex": "nest", "hp": 16.0, "spd": 45.0, "sparks": 3, "move": "drift", "shoot": 3.2, "r": 30.0, "spawn": "drip"},
	"thief": {"tex": "thief", "hp": 3.0, "spd": 230.0, "sparks": 1, "move": "seek", "shoot": 0.0, "r": 18.0},
	"mawgistus": {"tex": "mawgistus", "hp": 6.0, "spd": 240.0, "sparks": 2, "move": "dive", "shoot": 0.0, "r": 26.0},
	"megi_dog": {"tex": "megi_dog", "hp": 4.0, "spd": 200.0, "sparks": 1, "move": "sine", "shoot": 0.0, "r": 22.0, "k": 0.8},
	"skate": {"tex": "skate", "hp": 6.0, "spd": 160.0, "sparks": 2, "move": "glide", "shoot": 0.0, "r": 28.0},
	"angler": {"tex": "angler", "hp": 9.0, "spd": 80.0, "sparks": 2, "move": "drift", "shoot": 2.2, "r": 30.0},
	"bell_beetle": {"tex": "bell_beetle", "hp": 18.0, "spd": 60.0, "sparks": 4, "move": "drift", "shoot": 3.0, "r": 32.0, "armour": 0.5, "ring": true},
	"swarmling": {"tex": "swarmling", "hp": 2.0, "spd": 190.0, "sparks": 1, "move": "sine", "shoot": 0.0, "r": 14.0, "k": 0.36},
}

const BOSSES := {
	"puffer": {"tex": "puffer", "hp": 220.0, "scale": 2.4, "pattern": "rings"},
	"forge_vault": {"tex": "forge_vault", "hp": 280.0, "scale": 0.9, "pattern": "fans"},
	"flagship": {"tex": "", "hp": 420.0, "scale": 1.0, "pattern": "contract"},
	"leech": {"tex": "leech", "hp": 420.0, "scale": 0.9, "pattern": "drain"},
	"leviathan": {"tex": "leviathan", "hp": 400.0, "scale": 0.85, "pattern": "serpent"},
	"meter": {"tex": "meter", "hp": 380.0, "scale": 1.4, "pattern": "tally"},
}

# In-flight banter (JJ-only lines): stage start, boss arrival, last hull, first card.
const PILOT_BANTER := {
	"nero": {"start": "Everyone strapped in? Good. Nobody shoot anything that waves.", "boss": "That's a big one. Maybe it's lonely?", "low": "We're fine! Mostly fine. Laura, don't write that down.", "card": "Oh, a shooting star! Quick, somebody pick."},
	"laura": {"start": "Course logged. Fuel logged. Snacks: unlogged, somehow.", "boss": "Target noted. Invoice to follow.", "low": "One hull left. Plan B starts now.", "card": "Three options. I'll take the sensible one. Probably."},
	"charlotte": {"start": "I'll keep it small. Small fires only.", "boss": "Finally, something worth lighting.", "low": "I'm not scared. I'm warm. Different thing.", "card": "Fine, I'll take one. Not because I need it."},
	"zephir": {"start": "Wake me if anything explodes. Nicely.", "boss": "Big. Slow. I can work with slow.", "low": "I could rewind this. Ask nicely.", "card": "A star. Neat. Which one's nap-shaped?"},
	"aria": {"start": "Seatbelts, everyone! And tea's in the flask.", "boss": "Oh no, it's huge. Hello, huge!", "low": "Hold on, I've got you. I've got everyone.", "card": "Ooh, presents! Let's share."},
	"mara": {"start": "Let's go fast! Faster! Is this fast?", "boss": "I'm going to bonk it.", "low": "That's fine, I'm basically a wall now.", "card": "I want the shiny one. All the shiny ones."},
	"matilda": {"start": "Patrol route's clear. Mostly clear.", "boss": "Big target. Small gaps. I'll find one.", "low": "Stay calm. I know the way out.", "card": "One card. Make it count."},
	"lucene": {"start": "I wrote the whole flight down. Now we just play it.", "boss": "That's the loud part of the song.", "low": "Breathe. Hold the note.", "card": "A new verse. Let me read it first."},
	"wilhelm": {"start": "Sorry in advance for anything I bump into.", "boss": "Right. I'll stand in front of that.", "low": "Still standing. Sorry it's close.", "card": "I'll take whatever keeps everyone in one piece."},
	"martin": {"start": "A small blessing on the hull, and on the biscuits.", "boss": "Be calm, friend. Or don't. We'll pray either way.", "low": "Spiritually we're at full hull.", "card": "A gift from above. Literally."},
}

# The pilot's own word on the result screen (JJ-only lines).
const PILOT_RESULT := {
	"nero": {"clear": "Nero: Good flying, everyone. Even the ones we shot at.", "lost": "Nero: We'll go back. Nobody's mad. Well, Laura is a bit."},
	"laura": {"clear": "Laura: Logged, of course. Under budget, of course.", "lost": "Laura: Logged. Losses noted. Plan B is already on page two."},
	"charlotte": {"clear": "Charlotte: Hmph. It was a small fire. A tidy one.", "lost": "Charlotte: I wasn't trying. Next time I'll try."},
	"zephir": {"clear": "Zephir: Done? Good. Nap.", "lost": "Zephir: Let me rewind that. ...No? Fine. Nap first."},
	"aria": {"clear": "Aria: Everyone's back! I'll put the kettle on.", "lost": "Aria: You're home, that's the part that counts. Tea?"},
	"mara": {"clear": "Mara: That was the best one! Can we do it again but faster?", "lost": "Mara: I bounced off it. I'll bounce harder."},
	"matilda": {"clear": "Matilda: Clean entry, clean exit. Just like a patrol route.", "lost": "Matilda: I know their pattern now. We'll get through."},
	"lucene": {"clear": "Lucene: Every note landed. I wrote them down first.", "lost": "Lucene: I'll rewrite the score. The middle part was wrong."},
	"wilhelm": {"clear": "Wilhelm: Wall held. Sorry if it was loud.", "lost": "Wilhelm: Sorry. That one's on me."},
	"martin": {"clear": "Martin: A blessed flight, and only one biscuit lost.", "lost": "Martin: Spiritually, we won. Biscuit?"},
}

const CREW_CHEERS := {
	"clear": ["Laura: That came in under budget. I'm writing that down.", "Aria: I made barley. I made too much barley.",
		"Zephir: Wake me for the next one. Or don't.", "Mara: Again! Can we go again?", "Charlotte: I wasn't worried. I was warm."],
	"lost": ["Wilhelm: Sorry. That one's on me. It wasn't, but it's on me.", "Martin: Spiritually, we won.",
		"Matilda: We'll get in next time. I know the patrol now.", "Laura: Plan B. I always have a plan B."],
}
