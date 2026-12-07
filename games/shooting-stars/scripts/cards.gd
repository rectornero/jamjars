extends RefCounted
## Power-up cards (JJ-only). A falling star offers three; you keep one for the rest of the sortie.
## Every card is open to everyone: none are pulled, bought or kept between sorties.
## Tags steer the offer toward your build: "any", "wpn:<kind>", "fac:<faction>", "pilot:<id>", "gear:<id>".

const CARDS := {
	# Anyone
	"hot_barrels": {"name": "Hot Barrels", "text": "Guns fire 15% faster.", "tag": "any", "max": 4},
	"heavy_rounds": {"name": "Heavy Rounds", "text": "Shots hit 20% harder.", "tag": "any", "max": 4},
	"side_gun": {"name": "Side Gun", "text": "Bolt on a small forward gun.", "tag": "any", "max": 2},
	"rear_gun": {"name": "Rear Gun", "text": "A gun that fires behind you.", "tag": "any", "max": 1},
	"patch": {"name": "Hull Patch", "text": "+1 max hull, and mend 1 now.", "tag": "any", "max": 3},
	"thrusters": {"name": "Quick Thrusters", "text": "Fly 12% faster.", "tag": "any", "max": 3},
	"magnet": {"name": "Magnet Sails", "text": "Terasparks fly to you from 60% farther.", "tag": "any", "max": 2},
	"deflector": {"name": "Deflector", "text": "A free shield now, refilled when a boss arrives.", "tag": "any", "max": 2},
	"tips": {"name": "Sharp Tips", "text": "Shots go through one more foe.", "tag": "any", "max": 2},
	"spark_plugs": {"name": "Spark Plugs", "text": "Your special charges 25% faster.", "tag": "any", "max": 3},
	"lucky": {"name": "Lucky Star", "text": "Foes sometimes drop an extra Teraspark.", "tag": "any", "max": 2},
	"afterburner": {"name": "Afterburner", "text": "After your special, guns fire 50% faster for 4 s.", "tag": "any", "max": 1},
	"second_wind": {"name": "Second Wind", "text": "Once per sortie, a hit that would end you leaves you on 1 hull.", "tag": "any", "max": 1},
	"scatter": {"name": "Scatter Stars", "text": "Foes burst into three little shots when they fall.", "tag": "any", "max": 2},
	"bounty": {"name": "Bounty", "text": "Bosses drop 15 more Terasparks.", "tag": "any", "max": 2},
	"battery": {"name": "Shield Battery", "text": "Every 20 s without a hit, gain a shield (up to 1).", "tag": "any", "max": 1},
	"big_bullets": {"name": "Big Bullets", "text": "Your shots are 40% bigger, so they hit more.", "tag": "any", "max": 2},
	"bulwark": {"name": "Bulwark", "text": "+1 gold shield (no invoice, for once).", "tag": "any", "max": 1},
	"cool_head": {"name": "Cool Head", "text": "After a hit you stay safe 0.6 s longer.", "tag": "any", "max": 1},
	# Your guns
	"tracer": {"name": "Extra Barrel", "text": "Forward guns: +1 barrel.", "tag": "wpn:straight", "max": 2},
	"tracer_r": {"name": "Extra Barrel", "text": "Repeater: +1 barrel.", "tag": "wpn:rampup", "max": 1},
	"warm": {"name": "Warm Barrels", "text": "Repeater spins up twice as fast.", "tag": "wpn:rampup", "max": 1},
	"fan": {"name": "Wider Fan", "text": "Spread: +2 shots in the fan.", "tag": "wpn:spread", "max": 2},
	"harmony": {"name": "Harmony", "text": "Waves: +1 wave and a wider swing.", "tag": "wpn:wave", "max": 2},
	"noses": {"name": "Keen Noses", "text": "Homing: +1 seeker.", "tag": "wpn:homing", "max": 2},
	"twin_lance": {"name": "Twin Lance", "text": "Lance: fire a second lance.", "tag": "wpn:pierce", "max": 1},
	"parcels": {"name": "Bigger Parcels", "text": "Parcels burst into 3 more pieces.", "tag": "wpn:bomb", "max": 2},
	"dice": {"name": "Loaded Dice", "text": "Jackpot: duds hit for x1 instead of nothing.", "tag": "wpn:jackpot", "max": 1},
	"escort_eyes": {"name": "Escort Eyes", "text": "Escort shots home in on foes.", "tag": "wpn:escorts", "max": 1},
	# Your yard
	"good_bones": {"name": "Good Bones", "text": "When you're hit, a shockwave clears nearby bullets.", "tag": "fac:contrary", "max": 1},
	"triplicate": {"name": "In Triplicate", "text": "Every third volley adds a homing star.", "tag": "fac:constellation", "max": 2},
	"gold_plating": {"name": "Gold Plating", "text": "+1 gold shield. Megistus will invoice.", "tag": "fac:megistus", "max": 2},
	"slipstream": {"name": "Slipstream", "text": "Fly 20% faster; after a hit you stay safe a little longer.", "tag": "fac:gondola", "max": 1},
	"lantern_glow": {"name": "Lantern Glow", "text": "Foes close to you take steady damage.", "tag": "fac:lantern", "max": 2},
	"knock_off": {"name": "Knock-off", "text": "Copies one of your other cards. Probably fine.", "tag": "fac:bootleg", "max": 3},
	# Your pilot
	"more_friends": {"name": "More Friends", "text": "Make a Friend befriends two foes.", "tag": "pilot:nero", "max": 1},
	"compound": {"name": "Compound Interest", "text": "Audit lasts 3 s longer.", "tag": "pilot:laura", "max": 2},
	"bigger_fire": {"name": "Bigger Fire", "text": "Matchstick's ring is 40% wider.", "tag": "pilot:charlotte", "max": 2},
	"spare_seconds": {"name": "Spare Seconds", "text": "Tick Back also mends 1 hull.", "tag": "pilot:zephir", "max": 1},
	"second_cup": {"name": "Second Cup", "text": "Warm Welcome gives two shields.", "tag": "pilot:aria", "max": 1},
	"longer_charge": {"name": "Longer Charge", "text": "Shoulder Charge lasts twice as long.", "tag": "pilot:mara", "max": 1},
	"deep_pockets": {"name": "Deep Pockets", "text": "Pocketed bullets hit twice as hard.", "tag": "pilot:matilda", "max": 2},
	"encore": {"name": "Encore", "text": "Lantern Volley: +6 homing notes.", "tag": "pilot:lucene", "max": 2},
	"thicker_wall": {"name": "Thicker Wall", "text": "Sorry, Coming Through: the wall lasts 2 s longer.", "tag": "pilot:wilhelm", "max": 2},
	"second_biscuit": {"name": "Second Biscuit", "text": "Small Blessing mends 1 more.", "tag": "pilot:martin", "max": 1},
	# Your gear
	"feather_pillow": {"name": "Feather Pillow", "text": "Enemy shots fly 10% slower again.", "tag": "gear:nap_cushion", "max": 1},
	"skeleton_key": {"name": "Skeleton Key", "text": "Terasparks fly to you from much farther.", "tag": "gear:vault_keys", "max": 1},
	"highlighter": {"name": "Highlighter", "text": "Your special charges 20% faster.", "tag": "gear:colour_tabs", "max": 1},
	"spare_wick": {"name": "Spare Wick", "text": "+1 max hull, and mend 1 now.", "tag": "gear:heart_lantern", "max": 1},
	"bigger_wrench": {"name": "Bigger Wrench", "text": "The Big Wrench works twice a stage.", "tag": "gear:big_wrench", "max": 1},
	"star_map": {"name": "Star Map", "text": "A woken sleeping star fills your special.", "tag": "gear:pocket_star", "max": 1},
	"form_7c": {"name": "Form 7-C", "text": "Shots go through one more foe.", "tag": "gear:form_7b", "max": 1},
	"matchbook": {"name": "Matchbook", "text": "Guns fire 10% faster.", "tag": "gear:spare_match", "max": 1},
	"fine_print": {"name": "Fine Print", "text": "Your gold shield refills when a boss arrives.", "tag": "gear:gold_contract", "max": 1},
	"biscuit_tin": {"name": "Biscuit Tin", "text": "When a boss arrives, your special fills by half.", "tag": "gear:spare_biscuit", "max": 1},
	# Combos: only offered once you hold their parts.
	"overdrive": {"name": "Overdrive", "text": "Combo: guns fire another 25% faster.", "tag": "combo", "max": 1, "req": {"hot_barrels": 2}},
	"comet_tail": {"name": "Comet Tail", "text": "Combo: ramming small foes hurts them, not you.", "tag": "combo", "max": 1, "req": {"thrusters": 1, "patch": 1}},
	"broadside": {"name": "Broadside", "text": "Combo: side and rear guns fire homing shots.", "tag": "combo", "max": 1, "req": {"side_gun": 1, "rear_gun": 1}},
	"gold_rush": {"name": "Gold Rush", "text": "Combo: every Teraspark you catch charges your special a little.", "tag": "combo", "max": 1, "req": {"lucky": 1, "magnet": 1}},
	"full_house": {"name": "Full House", "text": "Combo: shots hit 15% harder and go through one more foe.", "tag": "combo", "max": 1, "req": {"heavy_rounds": 2, "tips": 1}},
	"starlit": {"name": "Starlit", "text": "Combo: your special also wipes every enemy bullet on screen.", "tag": "combo", "max": 1, "req": {"spark_plugs": 2}},
	"iron_lung": {"name": "Iron Lung", "text": "Combo: +2 max hull and a shield now.", "tag": "combo", "max": 1, "req": {"patch": 2, "deflector": 1}},
	"jackpot_night": {"name": "Jackpot Night", "text": "Combo: x5 rolls come twice as often.", "tag": "combo", "max": 1, "req": {"dice": 1, "lucky": 1}},
}

const WPN_WORDS := {"straight": "forward guns", "spread": "spread guns", "wave": "wave guns", "homing": "homing guns",
	"pierce": "lance", "bomb": "parcels", "rampup": "repeater", "jackpot": "jackpot gun", "escorts": "escorts"}


## Weighted pick of up to 3 distinct cards that still have room to stack.
static func offer(have: Dictionary, wpn_kind: String, faction: String, pilot: String, gear: Array, rng: RandomNumberGenerator) -> Array:
	var pool := []
	var weights := []
	for id in CARDS:
		var c: Dictionary = CARDS[id]
		if int(have.get(id, 0)) >= int(c.max):
			continue
		if id == "knock_off" and have.is_empty():
			continue
		if c.has("req"):
			var ok := true
			for rk in c.req:
				if int(have.get(rk, 0)) < int(c.req[rk]): ok = false
			if not ok:
				continue
		var tag: String = c.tag
		var w := 0.0
		if tag == "any": w = 1.0
		elif tag == "combo": w = 5.0
		elif tag == "wpn:" + wpn_kind: w = 3.5
		elif tag == "fac:" + faction: w = 3.0
		elif tag == "pilot:" + pilot: w = 3.0
		elif tag.begins_with("gear:") and gear.has(tag.substr(5)): w = 3.0
		if w > 0.0:
			pool.append(id); weights.append(w)
	var out := []
	while out.size() < 3 and not pool.is_empty():
		var total := 0.0
		for w in weights: total += w
		var r := rng.randf() * total
		var i := 0
		while i < weights.size() - 1 and r > weights[i]:
			r -= weights[i]; i += 1
		out.append(pool[i])
		pool.remove_at(i); weights.remove_at(i)
	return out


static func why(id: String, pilot_names: Dictionary, gear_names: Dictionary, faction_names: Dictionary) -> String:
	var tag: String = CARDS[id].tag
	if tag == "any": return "Any ship"
	if tag == "combo":
		var parts := []
		for rk in CARDS[id].req: parts.append(String(CARDS[rk].name))
		return "Combo of " + " + ".join(parts)
	var k := tag.substr(tag.find(":") + 1)
	if tag.begins_with("wpn:"): return "For your " + String(WPN_WORDS.get(k, k))
	if tag.begins_with("fac:"): return String(faction_names.get(k, k)) + " hull"
	if tag.begins_with("pilot:"): return String(pilot_names.get(k, k)) + " flying"
	if tag.begins_with("gear:"): return "With your " + String(gear_names.get(k, k))
	return ""
