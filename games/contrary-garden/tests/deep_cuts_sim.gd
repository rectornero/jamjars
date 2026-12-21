extends SceneTree
## DEEP CUTS expansion (21 Dec): how strong is one new card against the current pool? Same method as the
## B-Sides sim (tests/expansion_sim.gd): the card's copies push out the band's weakest filler cards.
## LAY=wide: the sideways board with the shared middle row (8 lanes x 2 rows), as phones and PCs play it;
## LAY=tall (default): the upright 5 x 3 board.
## Rivals keep their starters. Same seeds as tests/card_power_sim.gd, so the win rate compares straight with the base run (CARD unset).
## Env: BAND, CARD (expansion card id, or a comma list), N (matches per rival, default 150), DECK=xp (the band's
## proposed expansion deck XP_DECK instead), RIVAL_XP=1 (rivals use their expansion decks too).
## Run: BAND=doom CARD=dc_late_bloom LAY=wide N=250 godot --headless --path . -s tests/deep_cuts_sim.gd
## The band's weakest cards (card_power_sim, 16 Dec), weakest first: new cards push these out.
const FILL := {"doom": ["sow_amp_lily", "sow_amp_lily", "sow_sunflower", "sow_requiem_orchid"],
	"pit": ["death_wall", "death_wall", "mosh", "sow_rose"], "epic": ["chorus_line", "chorus_line", "baptise", "sow_ballad_iris", "anthem", "anthem"],
	"grim": ["blight_spores", "blight_spores", "black_hail", "reaper", "frost"]}
const GOLD := {"doom": "overgrow", "pit": "sow_thistle", "epic": "sow_daisy", "grim": "sow_moss"}
const THORN := {"doom": "sow_strangler_fig", "pit": "last_call", "epic": "standing_ovation", "grim": "hollow_crown"}
## Proposed decks with B-Sides cards (legal: 16-20 cards, max 2 copies, 2 Gold, 1 Thorn).
const XP_DECK := {
	"doom": ["sow_fern", "sow_fern", "sow_pitcher", "sow_pitcher", "sow_sunflower", "sow_requiem_orchid", "sow_requiem_orchid",
		"overgrow", "sow_elder_oak", "ripen", "ripen", "graft", "graft", "iron_bark", "iron_bark", "xp_sun_gap", "xp_sun_gap",
		"xp_compost_heap", "xp_rain_barrel", "xp_thousand_year_seed"],
	"pit": ["sow_thistle", "sow_dandelion", "sow_dandelion", "sow_cactus", "sow_cactus", "sow_riot_poppy", "sow_riot_poppy",
		"fuse", "fuse", "xp_encore_riff", "xp_encore_riff", "xp_face_off", "xp_face_off", "xp_crowd_surfer",
		"xp_merch_run", "sow_burdock", "sow_burdock", "sow_nettle", "stage_dive", "xp_stage_invasion"],
	"epic": ["sow_daisy", "sow_rose", "sow_rose", "sow_flytrap", "sow_flytrap", "sow_hush_tulip", "sow_clover", "sow_clover",
		"anthem", "choir_harmony", "xp_verse", "xp_verse", "xp_chorus", "xp_chorus", "xp_lullaby", "xp_lullaby",
		"xp_setlist", "xp_bridge", "xp_match_point"],
	"grim": ["sow_moss", "sow_moss", "sow_nightshade", "sow_nightshade", "sow_snowdrop", "sow_snowdrop", "sow_bindweed",
		"sow_bindweed", "frost", "frost", "rot_patch", "rot_patch", "xp_hex_mirror", "xp_hex_mirror", "xp_cuckoo_egg", "xp_cuckoo_egg",
		"xp_drought", "xp_second_pressing", "reaper", "hollow_crown"],
}

## Value over filler: a new card replaces copies of the band's weakest card (FILL): one copy for a Thorn, two
## for anything else. Rarity caps are ignored here on purpose (power test, not a legal deck).
## REF=1: the reverse for an existing card (its copies leave, filler copies come in), for comparison.
static func with_card(B, band: String, id: String, deck: Array) -> Array:
	var d := deck.duplicate()
	var n := 1 if str(B.RARITY.get(id, "")) == "thorn" else 2
	for k in n:
		for f in FILL[band]:
			if f in d:
				d.erase(f)
				break
		d.append(id)
	return d

static func without_card(B, band: String, id: String, deck: Array) -> Array:
	var d := deck.duplicate()
	while id in d:
		d.erase(id)
		d.append(FILL[band][0])
	return d

func _init() -> void:
	var B = load("res://scripts/battle/battle_rules.gd")
	B.SHOWDOWN = false
	B.LONG_GAME = false
	B.DUEL20 = true
	var wide := OS.get_environment("LAY") == "wide"
	B.ROWS = 2 if wide else 3
	B.COLS = 8 if wide else 5
	B.SHARED = wide
	var band := OS.get_environment("BAND") if OS.get_environment("BAND") != "" else "doom"
	var N := int(OS.get_environment("N")) if OS.get_environment("N") != "" else 150
	var cards := OS.get_environment("CARD")
	var rxp := OS.get_environment("RIVAL_XP") == "1"
	var rivals := ["kettlebrand", "grimgor", "vex", "mildew"]
	var deck: Array = B.archetype_deck(band, B.SWAP.keys())
	if OS.get_environment("DECK") == "xp":
		deck = XP_DECK[band].duplicate()
	elif cards != "":
		for id in cards.split(","):
			deck = without_card(B, band, id, deck) if OS.get_environment("REF") == "1" else with_card(B, band, id, deck)
	var wins := 0.0
	var tot := 0
	var played := 0
	var played_w := 0.0
	var per := {}
	var rounds_sum := 0
	for ri in 4:
		for k in N:
			var R = B.new()
			R.level = 1
			R.player_arch = band
			var rd: Array = []
			if rxp:
				rd = XP_DECK[str(B.RIVALS[rivals[ri]].arch)].duplicate()
			R.setup(52000 + k * 13 + ri, rivals[ri], deck.duplicate(), rd)
			var g := 0
			while R.phase != "over" and g < 60:
				g += 1
				R.bot_plan(0)
				if R.phase == "patches":
					R.end_patches()
					continue
				R.end_planting()
			var won: float = 1.0 if R.winner == 0 else (0.5 if R.winner == 2 else 0.0)
			wins += won
			tot += 1
			rounds_sum += R.round_i
			var rv := str(rivals[ri])
			per[rv] = float(per.get(rv, 0.0)) + won
			var used := false
			for line in R.rec:
				var t := str(line)
				if t.begins_with("  you ") and cards != "" and t.find("-> bury") < 0 and t.find("-> bank") < 0:
					for id in cards.split(","):
						if t.substr(6).begins_with(id + " "):
							used = true
			if used:
				played += 1
				played_w += won
	var ps := []
	for rv in rivals:
		ps.append("%s %.0f" % [rv, float(per.get(rv, 0.0)) * 100.0 / N])
	print("DC %s %s %s | win %.1f%% of %d | card played in %d%% (wr %.1f) | %s | rounds %.2f" % ["wide" if wide else "tall", band,
		OS.get_environment("DECK") if OS.get_environment("DECK") != "" else (cards if cards != "" else "base"),
		wins * 100.0 / tot, tot, played * 100 / tot, played_w * 100.0 / maxi(played, 1), ", ".join(ps), float(rounds_sum) / tot])
	quit()
