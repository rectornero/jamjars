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
## Item keys the game reads: "skin" (a Wardrobe outfit, for "species"), "seeds" (+ "n").
## New species so far: Pitcher Plant (week 0), Dandelion (week 1).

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
			{"id": "gala_thistle", "name": "Thistle rerun: 6 seeds", "rarity": "rare", "seeds": "thistle", "n": 6, "art": "res://assets/models/thistle_B.png", "blurb": "A base plant back for the Gala, in a tux it refuses to button. Six thistle seeds."},
			{"id": "gala_nightshade", "name": "Nightshade rerun: 6 seeds", "rarity": "common", "seeds": "nightshade", "n": 6, "art": "res://assets/models/nightshade_B.png", "blurb": "A base plant back for the Gala, with a poison-green pocket square. Six nightshade seeds."},
			{"id": "gala_pitcher", "name": "Pitcher Plant (new species)", "rarity": "rare", "unlock": "pitcher", "seeds": "pitcher", "n": 6, "art": "res://assets/merch/banners/bloodmoon_gala/pitcher_full.jpg", "shout": "I SWALLOW. I DIGEST. I REMEMBER.", "blurb": "A brand-new species, only from banners: sludge metal in a dripping jar. Unlocks it in the Quiet Plot, with six seeds."},
			{"id": "gala_diva", "name": "Gala Diva (Rose outfit)", "rarity": "legend", "skin": true, "species": "rose", "art": "res://assets/merch/banners/bloodmoon_gala/gala_diva_full.jpg", "model": "res://assets/merch/banners/bloodmoon_gala/gala_diva_model_192.png", "shout": "KNEEL BEFORE THE GOWN. THEN DIE IN IT.", "blurb": "Black thorn-lace, a crimson veil, skull pearls. Looks only. Rose only. Wear it in the Wardrobe."},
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
			{"id": "anthem_fern", "name": "Fern rerun: 6 seeds", "rarity": "rare", "seeds": "fern", "n": 6, "art": "res://assets/models/fern_B.png", "blurb": "A base plant back for the stadium, hanging off the lighting rig. Six fern seeds."},
			{"id": "anthem_dandelion", "name": "Dandelion (new species)", "rarity": "rare", "unlock": "dandelion", "seeds": "dandelion", "n": 6, "art": "res://assets/merch/banners/stadium_anthem/dandelion_full.jpg", "shout": "MAKE A WISH. IT WILL BE YOUR LAST.", "blurb": "A brand-new species, only from banners: nu metal in a red cap and wallet chains. Unlocks it in the Quiet Plot, with six seeds."},
			{"id": "daisy_anthem", "name": "Stadium Anthem (Daisy outfit)", "rarity": "legend", "skin": true, "species": "daisy", "art": "res://assets/merch/banners/stadium_anthem/daisy_anthem_full.jpg", "model": "res://assets/merch/banners/stadium_anthem/daisy_anthem_model_192.png", "shout": "SING ALONG. OR BE THE CHORUS OF THE FALLEN.", "blurb": "White-gold parade armour, a stadium cape, a crown of spikes. Looks only. Daisy only. Wear it in the Wardrobe."},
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
