extends RefCounted
## Shared knobs for the six Shed minigames (minigames-spec.md v3, Nero 7 Dec 14:52-14:53).
## Every game reads the same three things from the plant you pick, so play varies a little:
## type sets the style and tempo, stage sets lives, scars widen the timing window.
## Wild forms add one twist per game. Minigames never touch the plot; they only pay Mulch.
## Function names are stable: the build thread uses them for games 1 to 3 too.

const D := preload("res://scripts/data.gd")
const GardenT := preload("res://scripts/garden.gd")

const GRADES := {-1: "CRACKED", 0: "SOLID", 1: "LOUD", 2: "PERFECT"}
const PAY := {-1: 1, 0: 2, 1: 4, 2: 6}
const SCAR_MS := 0.015          # seconds of timing window per scar
const MAX_SCAR_BONUS := 2

## Metal type of the plant: pit, epic, grim or doom.
static func type_of(c: Dictionary) -> String:
	return D.SPECIES[c.species].get("type", "epic")

static func is_wild(c: Dictionary) -> bool:
	return c.get("form", "S") == "W"

static func stage(c: Dictionary) -> int:
	return GardenT.stage(c)

## Lives from the stage: seedling 1, adult 2, final 3, wild 3.
static func lives(c: Dictionary) -> int:
	if is_wild(c):
		return 3
	return [1, 2, 3][clampi(stage(c), 0, 2)]

## Extra timing window in seconds: +15 ms per scar, at most 2 scars count.
static func scar_bonus(c: Dictionary) -> float:
	return SCAR_MS * float(mini(int(c.get("scars", 0)), MAX_SCAR_BONUS))

## Same thresholds as the Shout-Off grading (showdown.gd): 0.85 / 0.6 / 0.3.
static func grade_from_ratio(r: float) -> int:
	if r >= 0.85:
		return 2
	if r >= 0.6:
		return 1
	if r >= 0.3:
		return 0
	return -1

static func grade_name(gr: int) -> String:
	return GRADES.get(gr, "CRACKED")

## Mulch per play by grade: PERFECT 6, LOUD 4, SOLID 2, CRACKED 1. No caps, streaks or bonuses.
static func pay(gr: int) -> int:
	return PAY.get(gr, 1)

## The plant's form name for the end card, e.g. "DAISY OF TEN THOUSAND SUNS".
static func form_title(c: Dictionary) -> String:
	return GardenT.form_name(c).to_upper()

## The Dictionary every minigame emits with finished(result). quit = left early, pays nothing.
static func result(game: String, gr: int, score: int, quit := false) -> Dictionary:
	return {"game": game, "grade": gr, "grade_name": grade_name(gr), "mulch": 0 if quit else pay(gr), "score": score, "quit": quit}

## A stable number from the plant, so a plant's level layout is always the same (no dice).
static func plant_seed(c: Dictionary, salt: int = 0) -> int:
	return hash(str(c.get("species", "")) + str(c.get("form", "")) + str(salt))
