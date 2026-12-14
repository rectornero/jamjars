extends RefCounted
## Featured banners at the Merch Stand (Nero 9 Dec 09:54-09:56). One a week, each with ONE 5★
## featured plant in fancy clothes and TWO 4★ plants (new ones, or reruns of base plants), plus
## 3★ seed packets of the same three. Kit rules hold: banners never close, odds are printed, and
## every item can be taken directly at a fixed price. After its week a banner shows the
## "...if we were evil!" gag once and stays open for good: ended banners are the Pick a Plant shelf.
## Upcoming banners stay hidden until their week, unless "Unchain time" is on (studio rule):
## then every banner is open, with no dates at all.
## Nero 10:07 (card): NEW 4★ species appear only through banners (owning one unlocks the species,
## key "unlock", once its art and rules exist); reruns of base plants give 6 seeds instead.
## Nero 14 Dec 23:45-23:46 (card B): 5★ = NEW CARDS (the new species), 4★ = SKINS (outfits),
## 3★ = GARDEN GOODS (seed packets and reruns). Cards and skins carry "once": owned, they leave the pool.
## Item keys the game reads: "skin" (a Wardrobe outfit, for "species"), "seeds" (+ "n").
## New species so far: Pitcher Plant (week 0), Dandelion (week 1).
## Weeks 2-5: Masquerade Ball, Frostbite Ballet, Thrash Rodeo, Total Eclipse (Nero card 14 Dec 08:49),
## new species Venus Flytrap, Snowdrop, Cactus, Sunflower (battle rows from the balance thread).

const WEEK := 604800
const START_UNIX := 1796601600   # Monday 7 Dec 2026, 00:00 UTC = week 0

const BANNERS := [
	{"id": "bloodmoon_gala", "week": 0, "title": "Bloodmoon Gala",
		"tagline": "Red carpet, black thorns. The Rose came dressed to kill. Literally.",
		"hero": "res://assets/merch/banners/bloodmoon_gala/banner.jpg",
		"cost": {"mulch": 5, "lumens": 1},
		"rates": {"common": 72.0, "rare": 26.0, "legend": 2.0},
		"pool": [
			{"id": "gala_seed_rose", "name": "Gala packet: Rose", "rarity": "common", "seeds": "rose", "n": 3, "art": "res://assets/models/rose_S.png", "blurb": "Three rose seeds, in a packet with a velvet ribbon."},
			{"id": "gala_seed_thistle", "name": "Gala packet: Thistle", "rarity": "common", "seeds": "thistle", "n": 3, "art": "res://assets/models/thistle_S.png", "blurb": "Three thistle seeds. The packet has a bow tie."},
			{"id": "gala_seed_nightshade", "name": "Gala packet: Nightshade", "rarity": "common", "seeds": "nightshade", "n": 3, "art": "res://assets/models/nightshade_S.png", "blurb": "Three nightshade seeds. Do not eat the canapés."},
			{"id": "gala_thistle", "name": "Thistle rerun: 6 seeds", "rarity": "common", "seeds": "thistle", "n": 6, "art": "res://assets/models/thistle_B.png", "blurb": "A base plant back for the Gala, in a tux it refuses to button. Six thistle seeds."},
			{"id": "gala_nightshade", "name": "Nightshade rerun: 6 seeds", "rarity": "common", "seeds": "nightshade", "n": 6, "art": "res://assets/models/nightshade_B.png", "blurb": "A base plant back for the Gala, with a poison-green pocket square. Six nightshade seeds."},
			{"id": "gala_pitcher", "name": "Pitcher Plant (new species)", "rarity": "legend", "once": true, "unlock": "pitcher", "seeds": "pitcher", "n": 6, "art": "res://assets/merch/banners/bloodmoon_gala/pitcher_full.jpg", "shout": "I SWALLOW. I DIGEST. I REMEMBER.", "blurb": "A brand-new species, only from banners: sludge metal in a dripping jar. Unlocks it in the Quiet Plot, with six seeds."},
			{"id": "gala_diva", "name": "Gala Diva (Rose outfit)", "rarity": "rare", "once": true, "skin": true, "species": "rose", "art": "res://assets/merch/banners/bloodmoon_gala/gala_diva_full.jpg", "model": "res://assets/merch/banners/bloodmoon_gala/gala_diva_model_192.png", "shout": "KNEEL BEFORE THE GOWN. THEN DIE IN IT.", "blurb": "Black thorn-lace, a crimson veil, skull pearls. Looks only. Rose only. Wear it in the Wardrobe."},
		]},
	{"id": "stadium_anthem", "week": 1, "title": "Stadium Anthem",
		"tagline": "Lighters up. The Daisy wrote a power ballad about your funeral.",
		"hero": "res://assets/merch/banners/stadium_anthem/daisy_anthem_full.jpg",
		"cost": {"mulch": 5, "lumens": 1},
		"rates": {"common": 72.0, "rare": 26.0, "legend": 2.0},
		"pool": [
			{"id": "anthem_seed_daisy", "name": "Anthem packet: Daisy", "rarity": "common", "seeds": "daisy", "n": 3, "art": "res://assets/models/daisy_S.png", "blurb": "Three daisy seeds, in a packet with a tour-date sticker."},
			{"id": "anthem_seed_fern", "name": "Anthem packet: Fern", "rarity": "common", "seeds": "fern", "n": 3, "art": "res://assets/models/fern_S.png", "blurb": "Three fern seeds. The packet smells of fog machine."},
			{"id": "anthem_seed_moss", "name": "Anthem packet: Moss", "rarity": "common", "seeds": "moss", "n": 3, "art": "res://assets/models/moss_S.png", "blurb": "Three moss seeds. It grew on the amps between shows."},
			{"id": "anthem_fern", "name": "Fern rerun: 6 seeds", "rarity": "common", "seeds": "fern", "n": 6, "art": "res://assets/models/fern_B.png", "blurb": "A base plant back for the stadium, hanging off the lighting rig. Six fern seeds."},
			{"id": "anthem_dandelion", "name": "Dandelion (new species)", "rarity": "legend", "once": true, "unlock": "dandelion", "seeds": "dandelion", "n": 6, "art": "res://assets/merch/banners/stadium_anthem/dandelion_full.jpg", "shout": "MAKE A WISH. IT WILL BE YOUR LAST.", "blurb": "A brand-new species, only from banners: nu metal in a red cap and wallet chains. Unlocks it in the Quiet Plot, with six seeds."},
			{"id": "daisy_anthem", "name": "Stadium Anthem (Daisy outfit)", "rarity": "rare", "once": true, "skin": true, "species": "daisy", "art": "res://assets/merch/banners/stadium_anthem/daisy_anthem_full.jpg", "model": "res://assets/merch/banners/stadium_anthem/daisy_anthem_model_192.png", "shout": "SING ALONG. OR BE THE CHORUS OF THE FALLEN.", "blurb": "White-gold parade armour, a stadium cape, a crown of spikes. Looks only. Daisy only. Wear it in the Wardrobe."},
		]},
	{"id": "masquerade_ball", "week": 2, "title": "Masquerade Ball",
		"tagline": "Masks on. Knives out. Nobody leaves the ballroom with the face they came in.",
		"hero": "res://assets/merch/banners/masquerade_ball/banner.jpg",
		"cost": {"mulch": 5, "lumens": 1},
		"rates": {"common": 72.0, "rare": 26.0, "legend": 2.0},
		"pool": [
			{"id": "masq_seed_rose", "name": "Masquerade packet: Rose", "rarity": "common", "seeds": "rose", "n": 3, "art": "res://assets/models/rose_S.png", "blurb": "Three rose seeds. The packet has a feather glued on."},
			{"id": "masq_seed_nightshade", "name": "Masquerade packet: Nightshade", "rarity": "common", "seeds": "nightshade", "n": 3, "art": "res://assets/models/nightshade_S.png", "blurb": "Three nightshade seeds. Sealed with black wax."},
			{"id": "masq_seed_daisy", "name": "Masquerade packet: Daisy", "rarity": "common", "seeds": "daisy", "n": 3, "art": "res://assets/models/daisy_S.png", "blurb": "Three daisy seeds. It came with a tiny mask."},
			{"id": "masq_rose", "name": "Rose rerun: 6 seeds", "rarity": "common", "seeds": "rose", "n": 6, "art": "res://assets/models/rose_B.png", "blurb": "A base plant back for the ball, waltzing badly on purpose. Six rose seeds."},
			{"id": "masq_tulip", "name": "Masquerade (Tulip outfit)", "rarity": "rare", "once": true, "skin": true, "species": "hush_tulip", "art": "res://assets/merch/banners/masquerade_ball/tulip_masquerade_full.jpg", "model": "res://assets/merch/banners/masquerade_ball/tulip_masquerade_model_192.png", "shout": "SMILE BEHIND THE MASK. BLEED BEHIND IT TOO.", "blurb": "A rose-pink ball gown, a pearl veil and a lace fan. Looks only. Tulip only. Wear it in the Wardrobe."},
			{"id": "masq_iris", "name": "Masquerade Duelist (Iris outfit)", "rarity": "rare", "once": true, "skin": true, "species": "ballad_iris", "art": "res://assets/merch/banners/masquerade_ball/iris_masquerade_full.jpg", "model": "res://assets/merch/banners/masquerade_ball/iris_masquerade_model_192.png", "shout": "MAY I HAVE THIS DANCE? YOU MAY NOT HAVE THE NEXT.", "blurb": "A feathered mask, a petal gown and a rapier under the skirts. Looks only. Iris only. Wear it in the Wardrobe."},
			{"id": "masq_flytrap", "name": "Venus Flytrap (new species)", "rarity": "legend", "once": true, "unlock": "flytrap", "seeds": "flytrap", "n": 6, "art": "res://assets/merch/banners/masquerade_ball/flytrap_full.jpg", "shout": "HOLD STILL. I ONLY BITE TWICE.", "blurb": "A brand-new species, only from banners: symphonic metal with a mouthful of teeth behind a masquerade mask. Unlocks it in the Quiet Plot, with six seeds."},
		]},
	{"id": "frostbite_ballet", "week": 3, "title": "Frostbite Ballet",
		"tagline": "The lake froze over. The Nightshade took that as a stage.",
		"hero": "res://assets/merch/banners/frostbite_ballet/banner.jpg",
		"cost": {"mulch": 5, "lumens": 1},
		"rates": {"common": 72.0, "rare": 26.0, "legend": 2.0},
		"pool": [
			{"id": "frost_seed_nightshade", "name": "Frost packet: Nightshade", "rarity": "common", "seeds": "nightshade", "n": 3, "art": "res://assets/models/nightshade_S.png", "blurb": "Three nightshade seeds. The packet is cold to the touch."},
			{"id": "frost_seed_fern", "name": "Frost packet: Fern", "rarity": "common", "seeds": "fern", "n": 3, "art": "res://assets/models/fern_S.png", "blurb": "Three fern seeds. Frost ferns on the paper."},
			{"id": "frost_seed_moss", "name": "Frost packet: Moss", "rarity": "common", "seeds": "moss", "n": 3, "art": "res://assets/models/moss_S.png", "blurb": "Three moss seeds. It came out of a snowdrift."},
			{"id": "frost_nightshade", "name": "Nightshade rerun: 6 seeds", "rarity": "common", "seeds": "nightshade", "n": 6, "art": "res://assets/models/nightshade_B.png", "blurb": "A base plant back for the ballet, en pointe on a thin crust of ice. Six nightshade seeds."},
			{"id": "frost_prima", "name": "Frostbite Prima (Nightshade outfit)", "rarity": "rare", "once": true, "skin": true, "species": "nightshade", "art": "res://assets/merch/banners/frostbite_ballet/nightshade_prima_full.jpg", "model": "res://assets/merch/banners/frostbite_ballet/nightshade_prima_model_192.png", "shout": "ONE MORE PIROUETTE. THEN THE ICE BREAKS UNDER YOU.", "blurb": "A tutu of frozen petals, a crown of icicles and frost on every bell. Looks only. Nightshade only. Wear it in the Wardrobe."},
			{"id": "frost_snowdrop", "name": "Snowdrop (new species)", "rarity": "legend", "once": true, "unlock": "snowdrop", "seeds": "snowdrop", "n": 6, "art": "res://assets/merch/banners/frostbite_ballet/snowdrop_full.jpg", "shout": "THE COLD IS THE LAST THING YOU FEEL.", "blurb": "A brand-new species, only from banners: black metal on point shoes. Its hits slow whatever they touch. Unlocks it in the Quiet Plot, with six seeds."},
		]},
	{"id": "thrash_rodeo", "week": 4, "title": "Thrash Rodeo",
		"tagline": "Eight seconds on a chainsaw bull. The Thistle wants eight hours.",
		"hero": "res://assets/merch/banners/thrash_rodeo/banner.jpg",
		"cost": {"mulch": 5, "lumens": 1},
		"rates": {"common": 72.0, "rare": 26.0, "legend": 2.0},
		"pool": [
			{"id": "rodeo_seed_thistle", "name": "Rodeo packet: Thistle", "rarity": "common", "seeds": "thistle", "n": 3, "art": "res://assets/models/thistle_S.png", "blurb": "Three thistle seeds. The packet is branded, with a real iron."},
			{"id": "rodeo_seed_daisy", "name": "Rodeo packet: Daisy", "rarity": "common", "seeds": "daisy", "n": 3, "art": "res://assets/models/daisy_S.png", "blurb": "Three daisy seeds. Dust in every fold."},
			{"id": "rodeo_seed_rose", "name": "Rodeo packet: Rose", "rarity": "common", "seeds": "rose", "n": 3, "art": "res://assets/models/rose_S.png", "blurb": "Three rose seeds. It smells of hot sand."},
			{"id": "rodeo_thistle", "name": "Thistle rerun: 6 seeds", "rarity": "common", "seeds": "thistle", "n": 6, "art": "res://assets/models/thistle_B.png", "blurb": "A base plant back for the rodeo, riding anything that moves. Six thistle seeds."},
			{"id": "rodeo_wrecker", "name": "Rodeo Wrecker (Thistle outfit)", "rarity": "rare", "once": true, "skin": true, "species": "thistle", "art": "res://assets/merch/banners/thrash_rodeo/thistle_rodeo_full.jpg", "model": "res://assets/merch/banners/thrash_rodeo/thistle_rodeo_model_192.png", "shout": "YEEHAW. NOW RUN.", "blurb": "Spurred boots, a chain lasso and a steel bull to ride. Looks only. Thistle only. Wear it in the Wardrobe."},
			{"id": "rodeo_cactus", "name": "Cactus (new species)", "rarity": "legend", "once": true, "unlock": "cactus", "seeds": "cactus", "n": 6, "art": "res://assets/merch/banners/thrash_rodeo/cactus_full.jpg", "shout": "HIT ME. I DARE YOU. HIT ME AGAIN.", "blurb": "A brand-new species, only from banners: thrash metal in chains, standing in the way on purpose. Unlocks it in the Quiet Plot, with six seeds."},
		]},
	{"id": "total_eclipse", "week": 5, "title": "Total Eclipse",
		"tagline": "The sun went out. The Moss says it ate it.",
		"hero": "res://assets/merch/banners/total_eclipse/banner.jpg",
		"cost": {"mulch": 5, "lumens": 1},
		"rates": {"common": 72.0, "rare": 26.0, "legend": 2.0},
		"pool": [
			{"id": "eclipse_seed_moss", "name": "Eclipse packet: Moss", "rarity": "common", "seeds": "moss", "n": 3, "art": "res://assets/models/moss_S.png", "blurb": "Three moss seeds. The packet glows faintly in the dark."},
			{"id": "eclipse_seed_fern", "name": "Eclipse packet: Fern", "rarity": "common", "seeds": "fern", "n": 3, "art": "res://assets/models/fern_S.png", "blurb": "Three fern seeds. Printed by moonlight."},
			{"id": "eclipse_seed_thistle", "name": "Eclipse packet: Thistle", "rarity": "common", "seeds": "thistle", "n": 3, "art": "res://assets/models/thistle_S.png", "blurb": "Three thistle seeds. It came with smoked glass."},
			{"id": "eclipse_moss", "name": "Moss rerun: 6 seeds", "rarity": "common", "seeds": "moss", "n": 6, "art": "res://assets/models/moss_B.png", "blurb": "A base plant back for the eclipse, soaking up the dark. Six moss seeds."},
			{"id": "eclipse_warden", "name": "Eclipse Warden (Moss outfit)", "rarity": "rare", "once": true, "skin": true, "species": "moss", "art": "res://assets/merch/banners/total_eclipse/moss_eclipse_full.jpg", "model": "res://assets/merch/banners/total_eclipse/moss_eclipse_model_192.png", "shout": "THE LIGHT IS GONE. I AM WHAT IS LEFT.", "blurb": "A crown of dark sun, iron gauntlets and a cloak of night moss. Looks only. Moss only. Wear it in the Wardrobe."},
			{"id": "eclipse_sunflower", "name": "Sunflower (new species)", "rarity": "legend", "once": true, "unlock": "sunflower", "seeds": "sunflower", "n": 6, "art": "res://assets/merch/banners/total_eclipse/sunflower_full.jpg", "shout": "THE SUN IS DEAD. I KEEP ITS LIGHT.", "blurb": "A brand-new species, only from banners: stoner doom the size of a barn, keeping its friends standing. Unlocks it in the Quiet Plot, with six seeds."},
		]},
]


## Banners for the stand: those whose week has started (all of them when unchained), newest first,
## each with its spotlight window unless unchained.
static func banners(now_unix: float, unchained: bool) -> Array:
	var out: Array = []
	for b in BANNERS:
		var start := float(START_UNIX + int(b.week) * WEEK)
		if not unchained and now_unix < start:
			continue
		var d: Dictionary = b.duplicate(true)
		d.erase("week")
		if not unchained:
			d["highlight"] = {"label": "week of " + Time.get_date_string_from_unix_time(int(start)), "ends_unix": start + WEEK}
		out.append(d)
	out.reverse()
	# QA 1.0 (P2-11): past the last scheduled week the stand never runs dry: each week one older
	# banner comes back as an Encore at the front (in turn), until a new banner is added.
	var wk := int(floor((now_unix - START_UNIX) / WEEK))
	var last := 0
	for b in BANNERS:
		last = maxi(last, int(b.week))
	if not unchained and wk > last and not out.is_empty():
		var pick: String = BANNERS[wk % BANNERS.size()].id
		for i in out.size():
			if out[i].id == pick:
				var e: Dictionary = out[i]
				var ws := float(START_UNIX + wk * WEEK)
				e["highlight"] = {"label": "Encore · week of " + Time.get_date_string_from_unix_time(int(ws)), "ends_unix": ws + WEEK}
				out.remove_at(i)
				out.push_front(e)
				break
	return out


static func all_items() -> Array:
	var out: Array = []
	for b in BANNERS:
		out.append_array(b.pool)
	return out


static func item(id: String) -> Dictionary:
	for it in all_items():
		if it.id == id:
			return it
	return {}
