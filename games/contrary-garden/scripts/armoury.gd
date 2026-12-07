extends RefCounted
## The Armoury (Nero 14:47; coordinator's design): a weapons stall at the fence that is secretly
## a seed shop. Collectors buy your evolved plants as "weapons" for Mulch; seeds come in crates
## stamped AMMUNITION. Fixed prices, no chance, no timers. Rules only; the screen is in main.gd.

const D := preload("res://scripts/data.gd")
const GardenT := preload("res://scripts/garden.gd")

const SEED_PLANT := 6
const SEED_FLOWER := 8
const CONTRABAND := 6        # extra for a species you haven't unlocked yet (this year only)

## What a collector pays, in requisition notes (this year only; never Mulch, so nothing
## from the Merch Stand or the minigames can buy power in a run): adults 4, final forms 10, wild forms 14, hybrids +3. Seedlings and flowers aren't weapons.
static func sale_price(c: Dictionary) -> int:
	if c.get("type", "") != "plant" or GardenT.is_flower(c) or GardenT.stage(c) == 0:
		return 0
	var p: int = {"A": 4, "B": 4, "AF": 10, "BF": 10, "W": 14}.get(c.form, 0)
	if c.get("graft", "") != "":
		p += 3
	return p

static func seed_price(sp: String, unlocked: Array) -> int:
	var p := SEED_FLOWER if D.is_flower(sp) else SEED_PLANT
	if not sp in unlocked:
		p += CONTRABAND
	return p
