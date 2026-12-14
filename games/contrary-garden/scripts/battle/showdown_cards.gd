extends RefCounted
## Showdown mode decks and cards (plan "The fast close" 3, 14 Dec): four 24-card band decks
## (at most 2 copies, 16-17 distinct), the eight new combo spells, and each band's combo.
## battle_rules.card(id) falls back to NEW_SPELLS; setup uses DECKS when SHOWDOWN is on.

## Same keys as battle_rules SPELLS, plus "combo": the band whose combo it belongs to.
const NEW_SPELLS := {
	"deep_graft": {"name": "Deep Graft", "cost": 2, "target": "plant", "combo": "doom",
		"text": "Graft deep roots into one of your plants: it climbs one stage toward a God."},
	"crowning_night": {"name": "Crowning Night", "cost": 3, "target": "plant", "combo": "doom",
		"text": "Your Colossus on the Altar is crowned a God at once, under a black moon."},
	"wall_of_death": {"name": "Wall of Death", "cost": 2, "target": "plant", "combo": "pit",
		"text": "The crowd splits and slams together: swap two of your lanes, plants and all."},
	"circle_pit": {"name": "Circle Pit", "cost": 3, "target": "none", "combo": "pit",
		"text": "Your scarred plants hit twice as hard in the showdown; your other plants get +1 attack."},
	"harmony": {"name": "Harmony", "cost": 2, "target": "none", "combo": "epic",
		"text": "Your garden sings in tune: every plant of yours gets +1 attack and +1 health."},
	"grand_chorus": {"name": "Grand Chorus", "cost": 3, "target": "none", "combo": "epic",
		"text": "Every plant of yours gets +1 attack and +1 health for every two plants you own."},
	"spore_cloud": {"name": "Spore Cloud", "cost": 1, "target": "foe_plant", "combo": "grim",
		"text": "A choking cloud of spores poisons every rival plant in that lane."},
	"rot_bloom": {"name": "Rot Bloom", "cost": 3, "target": "none", "combo": "grim",
		"text": "Poisoned rival plants lose half their health and attack; the other rival plants lose 1 attack."},
}

## 24 cards each, from the plan's draft lists.
const DECKS := {
	"doom": ["sow_fern", "sow_fern", "sow_pitcher", "sow_pitcher", "sow_sunflower", "sow_sunflower",
		"sow_amp_lily", "sow_requiem_orchid", "sow_moss", "sow_cactus", "sow_hush_tulip",
		"overgrow", "overgrow", "ripen", "ripen", "baptise", "baptise", "anthem", "uproot", "frost",
		"deep_graft", "deep_graft", "deep_graft", "crowning_night"],
	"pit": ["sow_thistle", "sow_thistle", "sow_dandelion", "sow_dandelion", "sow_cactus", "sow_cactus",
		"sow_riot_poppy", "sow_riot_poppy", "sow_rose", "sow_flytrap", "sow_nightshade",
		"fuse", "fuse", "mosh", "mosh", "overgrow", "baptise", "anthem", "weeds", "frost",
		"wall_of_death", "wall_of_death", "circle_pit", "circle_pit"],
	"epic": ["sow_daisy", "sow_daisy", "sow_rose", "sow_rose", "sow_flytrap", "sow_flytrap",
		"sow_sunflower", "sow_snowdrop", "sow_hush_tulip", "sow_ballad_iris", "sow_amp_lily", "sow_requiem_orchid",
		"seed_burst", "seed_burst", "anthem", "anthem", "baptise", "baptise", "overgrow", "frost",
		"harmony", "harmony", "grand_chorus", "grand_chorus"],
	"grim": ["sow_moss", "sow_moss", "sow_nightshade", "sow_nightshade", "sow_snowdrop", "sow_snowdrop",
		"sow_pitcher", "sow_fern", "sow_requiem_orchid", "sow_hush_tulip",
		"weeds", "weeds", "frost", "frost", "reaper", "uproot", "black_hail", "overgrow", "baptise", "mosh",
		"spore_cloud", "spore_cloud", "rot_bloom", "rot_bloom"],
}

## Two pieces and a payoff per band; a payoff is playable only once both pieces were played this
## match by that side (grey-box tuning)., all in that band's deck. With 11 draws from 24 the full set
## shows up in roughly a third of matches: reachable, never guaranteed.
const COMBO := {
	"doom": {"pieces": ["overgrow", "ripen"], "payoff": "crowning_night"},
	"pit": {"pieces": ["mosh", "fuse"], "payoff": "circle_pit"},
	"epic": {"pieces": ["seed_burst", "sow_ballad_iris"], "payoff": "grand_chorus"},
	"grim": {"pieces": ["sow_nightshade", "spore_cloud"], "payoff": "rot_bloom"},
}

## The mark the screen draws on a band's combo pieces and payoff.
const COMBO_MARK := {"doom": "root", "pit": "horns", "epic": "note", "grim": "skull"}
