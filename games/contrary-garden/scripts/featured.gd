extends RefCounted
## Featured banners at the Merch Stand (Nero 9 Dec 09:54-09:56). One a week, each with ONE 5★
## featured plant in fancy clothes and TWO 4★ plants (new ones, or reruns of base plants), plus
## 3★ seed packets of the same three. Kit rules hold: banners never close, odds are printed, and
## every item can be taken directly at a fixed price. After its week a banner shows the
## "Banner has ended." note once and stays open for good: ended banners are the Pick a Plant shelf.
## Upcoming banners stay hidden until their week, unless "Unchain time" is on (studio rule):
## then every banner is open, with no dates at all.
## Nero 10:07 (card): NEW 4★ species appear only through banners (owning one unlocks the species,
## key "unlock", once its art and rules exist); reruns of base plants give 6 seeds instead.
## Nero 14 Dec 23:45-23:46 (card B): 5★ = NEW CARDS (the new species), 4★ = SKINS (outfits),
## 3★ = GARDEN GOODS (seed packets and reruns). Cards and skins carry "once": owned, they leave the pool.
## Nero 23:57: the garden is cut, so 3★ = MERCH COINS (1, 2 or 3 at random, as three equal items), and
## the Merch Table (take anything directly) is paid in coins, never Mulch: TAKE_COINS per rarity.
const TAKE_COINS := {"rare": 10, "legend": 25}
## GUARANTEES (Nero 21 Dec 15:55 "add guarantees to the gacha"): on every banner at the stand, a 4★ or
## better at least once in every 10 pulls (so every ×10 holds one) and a 5★ at least once in every 20.
## Counters are per banner, never expire and never reset with time; a guarantee only stands while
## an item of that rarity is still unowned. Printed on the stand and in the odds.
const PITY := {"legend": 20, "rare": 10}
## ONE ART STYLE at the stand (Nero 21 Dec 15:55 "all painterly, or all drawings"): "drawn" = the cel
## drawings the cards use. New species show their cel card (assets/merch/cards/<sp>.jpg); outfits use
## <name>_cel.jpg / <name>_cel_model_192.png beside the painting once the art desk delivers them.
## "painted" = the 9-13 Dec paintings.
static var ART := "drawn"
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
			{"id": "bloodmoon_gala_coin1", "name": "1 Merch coin", "rarity": "common", "coins": 1, "art": "res://assets/merch/coins/coin_1.png", "blurb": "One rusty coin for the Merch Table."},
			{"id": "bloodmoon_gala_coin2", "name": "2 Merch coins", "rarity": "common", "coins": 2, "art": "res://assets/merch/coins/coin_2.png", "blurb": "Two coins for the Merch Table. Grimgor bit them both."},
			{"id": "bloodmoon_gala_coin3", "name": "3 Merch coins", "rarity": "common", "coins": 3, "art": "res://assets/merch/coins/coin_3.png", "blurb": "Three coins for the Merch Table. Still warm from the pit."},
			{"id": "gala_pitcher", "name": "Pitcher Plant (new species)", "rarity": "legend", "once": true, "unlock": "pitcher", "seeds": "pitcher", "n": 6, "art": "res://assets/merch/banners/bloodmoon_gala/pitcher_full.jpg", "shout": "I SWALLOW. I DIGEST. I REMEMBER.", "blurb": "A brand-new species, only from banners: sludge metal in a dripping jar. Unlocks it in the Quiet Plot, with six seeds."},
			{"id": "gala_diva", "name": "Gala Diva (Rose outfit)", "rarity": "rare", "once": true, "skin": true, "species": "rose", "art": "res://assets/merch/banners/bloodmoon_gala/gala_diva_full.jpg", "model": "res://assets/merch/banners/bloodmoon_gala/gala_diva_model_192.png", "shout": "KNEEL BEFORE THE GOWN. THEN DIE IN IT.", "blurb": "Black thorn-lace, a crimson veil, skull pearls. Looks only. Rose only. Wear it in the Wardrobe."},
		]},
	{"id": "stadium_anthem", "week": 1, "title": "Stadium Anthem",
		"tagline": "Lighters up. The Daisy wrote a power ballad about your funeral.",
		"hero": "res://assets/merch/banners/stadium_anthem/daisy_anthem_full.jpg",
		"cost": {"mulch": 5, "lumens": 1},
		"rates": {"common": 72.0, "rare": 26.0, "legend": 2.0},
		"pool": [
			{"id": "stadium_anthem_coin1", "name": "1 Merch coin", "rarity": "common", "coins": 1, "art": "res://assets/merch/coins/coin_1.png", "blurb": "One rusty coin for the Merch Table."},
			{"id": "stadium_anthem_coin2", "name": "2 Merch coins", "rarity": "common", "coins": 2, "art": "res://assets/merch/coins/coin_2.png", "blurb": "Two coins for the Merch Table. Grimgor bit them both."},
			{"id": "stadium_anthem_coin3", "name": "3 Merch coins", "rarity": "common", "coins": 3, "art": "res://assets/merch/coins/coin_3.png", "blurb": "Three coins for the Merch Table. Still warm from the pit."},
			{"id": "anthem_dandelion", "name": "Dandelion (new species)", "rarity": "legend", "once": true, "unlock": "dandelion", "seeds": "dandelion", "n": 6, "art": "res://assets/merch/banners/stadium_anthem/dandelion_full.jpg", "shout": "MAKE A WISH. IT WILL BE YOUR LAST.", "blurb": "A brand-new species, only from banners: nu metal in a red cap and wallet chains. Unlocks it in the Quiet Plot, with six seeds."},
			{"id": "daisy_anthem", "name": "Stadium Anthem (Daisy outfit)", "rarity": "rare", "once": true, "skin": true, "species": "daisy", "art": "res://assets/merch/banners/stadium_anthem/daisy_anthem_full.jpg", "model": "res://assets/merch/banners/stadium_anthem/daisy_anthem_model_192.png", "shout": "SING ALONG. OR BE THE CHORUS OF THE FALLEN.", "blurb": "White-gold parade armour, a stadium cape, a crown of spikes. Looks only. Daisy only. Wear it in the Wardrobe."},
		]},
	{"id": "masquerade_ball", "week": 2, "title": "Masquerade Ball",
		"tagline": "Masks on. Knives out. Nobody leaves the ballroom with the face they came in.",
		"hero": "res://assets/merch/banners/masquerade_ball/banner.jpg",
		"cost": {"mulch": 5, "lumens": 1},
		"rates": {"common": 72.0, "rare": 26.0, "legend": 2.0},
		"pool": [
			{"id": "masquerade_ball_coin1", "name": "1 Merch coin", "rarity": "common", "coins": 1, "art": "res://assets/merch/coins/coin_1.png", "blurb": "One rusty coin for the Merch Table."},
			{"id": "masquerade_ball_coin2", "name": "2 Merch coins", "rarity": "common", "coins": 2, "art": "res://assets/merch/coins/coin_2.png", "blurb": "Two coins for the Merch Table. Grimgor bit them both."},
			{"id": "masquerade_ball_coin3", "name": "3 Merch coins", "rarity": "common", "coins": 3, "art": "res://assets/merch/coins/coin_3.png", "blurb": "Three coins for the Merch Table. Still warm from the pit."},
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
			{"id": "frostbite_ballet_coin1", "name": "1 Merch coin", "rarity": "common", "coins": 1, "art": "res://assets/merch/coins/coin_1.png", "blurb": "One rusty coin for the Merch Table."},
			{"id": "frostbite_ballet_coin2", "name": "2 Merch coins", "rarity": "common", "coins": 2, "art": "res://assets/merch/coins/coin_2.png", "blurb": "Two coins for the Merch Table. Grimgor bit them both."},
			{"id": "frostbite_ballet_coin3", "name": "3 Merch coins", "rarity": "common", "coins": 3, "art": "res://assets/merch/coins/coin_3.png", "blurb": "Three coins for the Merch Table. Still warm from the pit."},
			{"id": "frost_prima", "name": "Frostbite Prima (Nightshade outfit)", "rarity": "rare", "once": true, "skin": true, "species": "nightshade", "art": "res://assets/merch/banners/frostbite_ballet/nightshade_prima_full.jpg", "model": "res://assets/merch/banners/frostbite_ballet/nightshade_prima_model_192.png", "shout": "ONE MORE PIROUETTE. THEN THE ICE BREAKS UNDER YOU.", "blurb": "A tutu of frozen petals, a crown of icicles and frost on every bell. Looks only. Nightshade only. Wear it in the Wardrobe."},
			{"id": "frost_snowdrop", "name": "Snowdrop (new species)", "rarity": "legend", "once": true, "unlock": "snowdrop", "seeds": "snowdrop", "n": 6, "art": "res://assets/merch/banners/frostbite_ballet/snowdrop_full.jpg", "shout": "THE COLD IS THE LAST THING YOU FEEL.", "blurb": "A brand-new species, only from banners: black metal on point shoes. Its hits slow whatever they touch. Unlocks it in the Quiet Plot, with six seeds."},
		]},
	{"id": "thrash_rodeo", "week": 4, "title": "Thrash Rodeo",
		"tagline": "Eight seconds on a chainsaw bull. The Thistle wants eight hours.",
		"hero": "res://assets/merch/banners/thrash_rodeo/banner.jpg",
		"cost": {"mulch": 5, "lumens": 1},
		"rates": {"common": 72.0, "rare": 26.0, "legend": 2.0},
		"pool": [
			{"id": "thrash_rodeo_coin1", "name": "1 Merch coin", "rarity": "common", "coins": 1, "art": "res://assets/merch/coins/coin_1.png", "blurb": "One rusty coin for the Merch Table."},
			{"id": "thrash_rodeo_coin2", "name": "2 Merch coins", "rarity": "common", "coins": 2, "art": "res://assets/merch/coins/coin_2.png", "blurb": "Two coins for the Merch Table. Grimgor bit them both."},
			{"id": "thrash_rodeo_coin3", "name": "3 Merch coins", "rarity": "common", "coins": 3, "art": "res://assets/merch/coins/coin_3.png", "blurb": "Three coins for the Merch Table. Still warm from the pit."},
			{"id": "rodeo_wrecker", "name": "Rodeo Wrecker (Thistle outfit)", "rarity": "rare", "once": true, "skin": true, "species": "thistle", "art": "res://assets/merch/banners/thrash_rodeo/thistle_rodeo_full.jpg", "model": "res://assets/merch/banners/thrash_rodeo/thistle_rodeo_model_192.png", "shout": "YEEHAW. NOW RUN.", "blurb": "Spurred boots, a chain lasso and a steel bull to ride. Looks only. Thistle only. Wear it in the Wardrobe."},
			{"id": "rodeo_cactus", "name": "Cactus (new species)", "rarity": "legend", "once": true, "unlock": "cactus", "seeds": "cactus", "n": 6, "art": "res://assets/merch/banners/thrash_rodeo/cactus_full.jpg", "shout": "HIT ME. I DARE YOU. HIT ME AGAIN.", "blurb": "A brand-new species, only from banners: thrash metal in chains, standing in the way on purpose. Unlocks it in the Quiet Plot, with six seeds."},
		]},
	{"id": "total_eclipse", "week": 5, "title": "Total Eclipse",
		"tagline": "The sun went out. The Moss says it ate it.",
		"hero": "res://assets/merch/banners/total_eclipse/banner.jpg",
		"cost": {"mulch": 5, "lumens": 1},
		"rates": {"common": 72.0, "rare": 26.0, "legend": 2.0},
		"pool": [
			{"id": "total_eclipse_coin1", "name": "1 Merch coin", "rarity": "common", "coins": 1, "art": "res://assets/merch/coins/coin_1.png", "blurb": "One rusty coin for the Merch Table."},
			{"id": "total_eclipse_coin2", "name": "2 Merch coins", "rarity": "common", "coins": 2, "art": "res://assets/merch/coins/coin_2.png", "blurb": "Two coins for the Merch Table. Grimgor bit them both."},
			{"id": "total_eclipse_coin3", "name": "3 Merch coins", "rarity": "common", "coins": 3, "art": "res://assets/merch/coins/coin_3.png", "blurb": "Three coins for the Merch Table. Still warm from the pit."},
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
		d["pity"] = PITY.duplicate()
		for i in d.pool.size():
			d.pool[i] = drawn(d.pool[i])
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
		for it in b.pool:
			out.append(drawn(it))
	return out


## A stand picture in the one art style: <name>_cel.<ext> beside it when ART is "drawn" and it exists.
static func styled(path: String) -> String:
	if ART != "drawn":
		return path
	var i := path.rfind(".")
	var cp := path.substr(0, i) + "_cel" + path.substr(i)
	return cp if ResourceLoader.exists(cp) else path


## The item in the stand's one art style (ART): its cel card or cel outfit when they exist.
static func drawn(it: Dictionary) -> Dictionary:
	if ART != "drawn":
		return it
	var d: Dictionary = it.duplicate()
	if it.has("unlock"):
		var cp := "res://assets/merch/cards/%s.jpg" % str(it.unlock)
		if ResourceLoader.exists(cp):
			d["painting"] = it.art
			d["art"] = cp
	elif it.get("skin", false):
		var cp := str(it.art).replace("_full.jpg", "_cel.jpg")
		if ResourceLoader.exists(cp):
			d["painting"] = it.art
			d["art"] = cp
		var mp := str(it.get("model", "")).replace("_model_192.png", "_cel_model_192.png")
		if mp != "" and ResourceLoader.exists(mp):
			d["model"] = mp
	return d


static func item(id: String) -> Dictionary:
	for it in all_items():
		if it.id == id:
			return it
	return {}
