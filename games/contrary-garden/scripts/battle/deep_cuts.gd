extends RefCounted
## DEEP CUTS, the second Contrary Garden expansion set (Nero 21 Dec 14:14: "work on ... new cards").
## Built on the B-Sides method: six cards a band (2 Common, 2 Silver, 1 Gold, 1 Thorn), sim-tested against
## the current pool, names license-checked against other card games.
## Set ideas, none of them used by the base game or the B-Sides:
##   WHEN IT FALLS   effects that go off in the fight when a plant falls (Heartroot, Last Note, Seed of Rot, Bellflower)
##   KNOCKOUTS       effects for knocking a rival plant out (Headbang, Trophy Belt, King of the Pit)
##   MOVES           plants change squares (Transplant, Pilgrimage, Shove); Shove frees a square of the shared row
##   POTS OF SHAME   the plant that fell on a square comes back (Reprise, Reunion Tour)
##   WATER LOANS     play now, pay with next round's water (Late Bloom); spare water as strength (Deep Well)
##   RIVAL HAND      the rival's hand loses or lends a card (Bad Review, Bootleg Tape)
##   FIRST BLOWS     hits and screams as the fight starts (Pit Opener, Mandrake)
## "Across from it" = the rival plant nearest the fence in the same lane: it reads the same on the upright
## board and on the sideways board with the shared middle row.
## Everything here takes the rules object R (battle_rules.gd) as its first argument.

const SPELLS := {
	# Overgrowth: water loans, a plant that gets back up, the walk to the Altar
	"dc_late_bloom": {"name": "Late Bloom", "cost": 0, "target": "plant", "band": "doom",
		"text": "Next round, as it starts, a plant of yours climbs one stage (it counts as a merge)."},
	"dc_rootstock": {"name": "Rootstock", "cost": 0, "target": "plant", "band": "doom",
		"text": "For the rest of the match a plant of yours gets +3 health, +3 more for every stage above Seedling (it grows with the plant)."},
	"dc_transplant": {"name": "Transplant", "cost": 0, "target": "plant", "band": "doom",
		"text": "A plant of yours (Final or smaller) moves to the other end of its lane, front to back or back to front, swapping with whatever plant of yours stands there. Fresh soil: it climbs one stage (Final at most) and gets +3 health for the rest of the match."},
	"dc_deep_well": {"name": "Deep Well", "cost": 0, "target": "plant", "band": "doom",
		"text": "For the rest of the match a plant of yours gets +1 health and +1 attack for every water you have as you play this (up to 5)."},
	"dc_heartroot": {"name": "Heartroot", "cost": 1, "target": "plant", "band": "doom",
		"text": "For the rest of the match, the first time a plant of yours falls in each fight, it gets straight back up with half its health."},
	"dc_pilgrimage": {"name": "Pilgrimage", "cost": 2, "target": "plant", "band": "doom",
		"text": "Thorn. A plant of yours (Final or smaller) walks onto the Altar (a small plant of yours standing there takes its old square) and climbs two stages. It counts as a merge."},
	# Mosh: shoves, knockouts, a big opening blow
	"dc_shove": {"name": "Shove", "cost": 0, "target": "foe_plant", "band": "pit",
		"text": "A rival plant (Final or smaller, not in its back row) is shoved one row back, swapping with whatever stands there, and starts the next fight 4 ticks late."},
	"dc_headbang": {"name": "Headbang", "cost": 0, "target": "plant", "band": "pit",
		"text": "This plant takes a scar now (+2 attack for the rest of the match). This round, every time it knocks a rival plant out, it gets +3 attack, heals 3 and takes another scar."},
	"dc_pit_call": {"name": "Pit Call", "cost": 0, "target": "none", "band": "pit",
		"text": "Draw a card for every card you played before this one this round (up to 3)."},
	"dc_trophy_belt": {"name": "Trophy Belt", "cost": 0, "target": "plant", "band": "pit",
		"text": "A plant of yours takes two scars (+4 attack for the match), and one more every time it knocks a rival plant out, for the rest of the match."},
	"dc_pit_opener": {"name": "Pit Opener", "cost": 0, "target": "none", "band": "pit",
		"text": "For the rest of the match, as every fight starts, each plant of yours hits the rival plant across from it in its lane for its attack. Once per match."},
	"dc_king_of_the_pit": {"name": "King of the Pit", "cost": 2, "target": "plant", "band": "pit",
		"text": "Thorn. For the rest of the match a plant of yours gets +4 attack and +10 health, shrugs off poison, starts every fight with an 8 shield, and gets +2 attack every time any plant falls."},
	# Choir: pots that sing again, charge when it falls, covers
	"dc_reprise": {"name": "Reprise", "cost": 1, "target": "none", "band": "epic",
		"text": "A daisy seedling sprouts on up to 3 Pots of Shame in your garden."},
	"dc_last_note": {"name": "Last Note", "cost": 0, "target": "plant", "band": "epic",
		"text": "This round, the first time a plant of yours falls, every plant of yours gets its ultimate fully charged and +2 attack for the fight."},
	"dc_cover_version": {"name": "Cover Version", "cost": 0, "target": "plant", "band": "epic",
		"text": "A plant of yours (Final or smaller) becomes the same kind as the rival plant across from it and climbs one stage (Final at most). It gets +2 health this round."},
	"dc_backing_vocals": {"name": "Backing Vocals", "cost": 0, "target": "plant", "band": "epic",
		"text": "This round a plant of yours gets +3 health and +2 attack for every plant of yours touching it, and the flowers touching it lift it twice."},
	"dc_reunion_tour": {"name": "Reunion Tour", "cost": 3, "target": "none", "band": "epic",
		"text": "Thorn. Every Pot of Shame in your garden: the plant that fell there comes back, Grown. Every plant of yours starts the next fight with its ultimate half charged."},
	# Blight: the rival's hand, rot that spreads when a plant falls, a big wilt
	"dc_bad_review": {"name": "Bad Review", "cost": 1, "target": "none", "band": "grim",
		"text": "Next round the rival starts with 2 cards fewer: two random cards leave its new hand (never its leader)."},
	"dc_unplugged": {"name": "Unplugged", "cost": 0, "target": "foe_plant", "band": "grim",
		"text": "A rival plant loses what cards gave it this round and one scar, fights with 2 less attack for the rest of the match, and starts the next fight 1 tick late."},
	"dc_seed_of_rot": {"name": "Seed of Rot", "cost": 0, "target": "foe_plant", "band": "grim",
		"text": "A rival plant starts every fight for the rest of the match poisoned (6) and 3 ticks late. When it falls, every rival plant touching it is poisoned 6."},
	"dc_bootleg_tape": {"name": "Bootleg Tape", "cost": 1, "target": "none", "band": "grim",
		"text": "Steal the costliest card from the rival's hand into yours (never its leader)."},
	"dc_drop_tuning": {"name": "Drop Tuning", "cost": 1, "target": "none", "band": "grim",
		"text": "Thorn. Every rival plant Final or smaller drops one stage and starts the next fight 2 ticks late; rival Seedlings are pulled up. Flowers stay."},
}
## New plants (Gold): their numbers live in battle_rules UNIT, their look in data.gd. Rarity: battle_rules RARITY.
const PLANTS := ["sow_bellflower", "sow_mandrake"]
## Rootstock (card rework 22 Dec): health a stage, for the match (stats() adds ROOTSTOCK_HP x (1 + stage)).
const ROOTSTOCK_HP := 3
const CARDS := {
	"doom": ["dc_late_bloom", "dc_rootstock", "dc_transplant", "dc_deep_well", "dc_heartroot", "dc_pilgrimage"],
	"pit": ["dc_shove", "dc_headbang", "dc_pit_call", "dc_trophy_belt", "dc_pit_opener", "dc_king_of_the_pit"],
	"epic": ["dc_reprise", "dc_last_note", "dc_cover_version", "dc_backing_vocals", "sow_bellflower", "dc_reunion_tour"],
	"grim": ["dc_bad_review", "dc_unplugged", "dc_seed_of_rot", "dc_bootleg_tape", "sow_mandrake", "dc_drop_tuning"],
}
## Short tags, effect icons and stand-in art live in battle_screen.gd (SHORT, EFFECT_ICON, ART_STAND_IN).
const NO_TARGET := ["dc_pit_call", "dc_pit_opener", "dc_reprise", "dc_reunion_tour", "dc_bad_review", "dc_bootleg_tape", "dc_drop_tuning"]

static func is_dc(id: String) -> bool:
	return SPELLS.has(id) or id in PLANTS

static func band_of(id: String) -> String:
	for b in CARDS:
		if id in CARDS[b]:
			return b
	return ""

# ------------------------------------------------------------------ squares

## The rival plant across from square p of side s: the rival's plant nearest the fence in the same lane.
static func across(R, s: int, p: Vector2i) -> Vector2i:
	return R.across(s, p)   # shared with the B-Sides cards (card-quality pass 21 Dec): giants count, flowers skipped

static func _small(R, c: Dictionary) -> bool:
	return not c.is_empty() and not R.is_flower(str(c.sp)) and int(c.stage) <= 2 and not c.get("hl", false) and not c.get("dormant", false)

## Can a plant of side v land on q (empty, plantable) or swap with the small plant of side v standing there?
static func _room(R, v: int, q: Vector2i) -> bool:
	if not R.inside(q) or R.cover_of(v, q).x >= 0:
		return false
	var o: Dictionary = R.at(v, q)
	if o.is_empty():
		return not R.side[v].weeds.has(q) and R.plantable(v, q)
	return _small(R, o)

## Move side v's plant from a to b, swapping with what stands on b.
static func _swap(R, v: int, a: Vector2i, b: Vector2i) -> void:
	var ca: Dictionary = R.at(v, a)
	var cb: Dictionary = R.at(v, b)
	R.put(v, b, ca)
	R.put(v, a, cb)

static func _other_end(R, p: Vector2i) -> Vector2i:
	return Vector2i(p.x, R.ROWS - 1 if p.y == 0 else 0)

static func altar(R) -> Vector2i:
	for q in R.tiles.keys():
		if str(R.tiles[q]) == "altar":
			return q
	return Vector2i(-1, -1)

static func _grave_spots(R, s: int) -> Array:
	var out: Array = []
	for q in R.side[s].graves.keys():
		if R.at(s, q).is_empty() and not R.side[s].weeds.has(q) and R.plantable(s, q):
			out.append(q)
	out.sort_custom(func(a, b): return a.y < b.y if a.y != b.y else a.x < b.x)
	return out

static func _rival_cards(R, s: int) -> Array:
	var out: Array = []
	for h in R.side[1 - s].hand:
		var id := str(h)
		if not R.LEADERS.has(id) and not id.begins_with("hl_") and not id.begins_with("pt_"):
			out.append(id)
	return out

# ------------------------------------------------------------------ playing

## No-target cards: can side s use it now? (false = it banks a water like any card with no target)
static func ok(R, s: int, id: String) -> bool:
	match id:
		"dc_pit_call": return int(R.side[s].get("rcount", 0)) >= 1
		"dc_pit_opener": return not R.side[s].get("opener", false)
		"dc_reprise": return not _grave_spots(R, s).is_empty()
		"dc_reunion_tour": return true
		"dc_bad_review": return R.round_i < R.rounds() - 1
		"dc_bootleg_tape": return not _rival_cards(R, s).is_empty()
		"dc_drop_tuning":
			for q in R.plants(1 - s):
				if _small(R, R.at(1 - s, q)):
					return true
			return false
	return true

static func direct(R, s: int, id: String, p: Vector2i) -> bool:
	if id in NO_TARGET:
		return ok(R, s, id)
	if id == "dc_shove":
		var f: Dictionary = R.at(1 - s, p)
		return _small(R, f) and p.y < R.ROWS - 1 and _room(R, 1 - s, p + Vector2i(0, 1))
	if id == "dc_unplugged" or id == "dc_seed_of_rot":
		var f2: Dictionary = R.at(1 - s, p)
		return not f2.is_empty() and not R.is_flower(str(f2.sp)) and not f2.get("dormant", false)
	var c: Dictionary = R.at(s, p)
	if c.is_empty() or R.is_flower(str(c.sp)) or c.get("dormant", false):
		return false
	match id:
		"dc_late_bloom": return int(c.stage) < 5 and not c.get("bloom", false) and not c.get("hl", false)
		"dc_heartroot": return int(c.get("heart", 0)) == 0
		"dc_transplant":
			var q := _other_end(R, p)
			# card rework 22 Dec: it may also swap with a flower of yours (it banked half the time behind one)
			var fq: Dictionary = R.at(s, q)
			return _small(R, c) and q != p and (_room(R, s, q) or (not fq.is_empty() and R.is_flower(str(fq.sp)) and R.cover_of(s, q).x < 0))
		"dc_pilgrimage":
			var a := altar(R)
			return a.x >= 0 and a != p and _small(R, c) and _room(R, s, a)
		"dc_cover_version":
			var aq := across(R, s, p)
			if not _small(R, c) or str(c.sp2) != "" or aq.x < 0:
				return false
			var f3: Dictionary = R.at(1 - s, aq)
			return not R.is_flower(str(f3.sp)) and str(f3.sp) != str(c.sp) and not f3.get("hl", false) and str(f3.sp) != "elder_oak"
		"dc_king_of_the_pit": return not c.get("king", false)
		"dc_trophy_belt": return not c.get("belt", false)
	return true

static func play(R, s: int, id: String, p: Vector2i) -> String:
	var sd: Dictionary = R.side[s]
	var c: Dictionary = R.at(s, p)
	match id:
		"dc_late_bloom":
			c["bloom"] = true   # card rework 22 Dec: no water loan any more
			return "grow"
		"dc_rootstock":
			c["rootstock"] = true   # battle_rules stats(): +ROOTSTOCK_HP x (1 + stage), for the match
			return "baptise"
		"dc_transplant":
			var q := _other_end(R, p)
			_swap(R, s, p, q)
			c["perm_hp"] = int(c.get("perm_hp", 0)) + 3
			if int(c.stage) < 2:
				c.stage = int(c.stage) + 1   # card rework 22 Dec: fresh soil (not a merge, so no road to a God)
			R.xp_notes.append({"s": s, "p": q, "txt": "TRANSPLANTED"})
			return "move"
		"dc_deep_well":
			var w := mini(int(sd.water) + R.cost(id), 5)   # the water you had as you played it
			c["perm_hp"] = int(c.get("perm_hp", 0)) + w
			c["perm_atk"] = int(c.get("perm_atk", 0)) + w
			return "baptise"
		"dc_heartroot":
			c["heart"] = 1
			return "baptise"
		"dc_pilgrimage":
			var a := altar(R)
			_swap(R, s, p, a)
			R._cs = s
			var w1: String = R._climb(c, true)
			var w2: String = R._climb(c, true)
			if w2 in ["titan", "colossus", "god"]:
				w1 = w2
			c["rm"] = int(c.get("rm", 0)) + 1
			R.xp_notes.append({"s": s, "p": a, "txt": "PILGRIMAGE: TO THE ALTAR", "big": true})
			return w1 if w1 != "" else "grow"
		"dc_shove":
			var f: Dictionary = R.at(1 - s, p)
			var q2 := p + Vector2i(0, 1)
			_swap(R, 1 - s, p, q2)
			f.frost = maxi(int(f.frost), 4)
			R.xp_notes.append({"s": 1 - s, "p": q2, "txt": "SHOVED!"})
			return "uproot"
		"dc_headbang":
			c["bang"] = true
			c.scars = int(c.scars) + 1
			return "mosh"
		"dc_pit_call":
			R._draw(s, mini(int(sd.get("rcount", 0)), 3))
			return "search"
		"dc_trophy_belt":
			c["belt"] = true
			c.scars = int(c.scars) + 2
			return "mosh"
		"dc_pit_opener":
			sd["opener"] = true
			return "mosh"
		"dc_king_of_the_pit":
			c["king"] = true
			c["boost_atk"] = int(c.get("boost_atk", 0)) + 4
			c["perm_hp"] = int(c.get("perm_hp", 0)) + 10
			return "mosh"
		"dc_reprise":
			var n := 0
			for q3 in _grave_spots(R, s):
				if n >= 3:
					break
				R.side[s].graves.erase(q3)
				R.put(s, q3, R._new_plant("daisy"))
				R.xp_notes.append({"s": s, "p": q3, "txt": "REPRISE"})
				n += 1
			return "burst"
		"dc_last_note":
			c["note"] = true
			return "anthem"
		"dc_cover_version":
			var f4: Dictionary = R.at(1 - s, across(R, s, p))
			c.sp = str(f4.sp)
			c.boost_hp = int(c.boost_hp) + 2
			if int(c.stage) < 2:
				c.stage = int(c.stage) + 1
			R.xp_notes.append({"s": s, "p": p, "txt": "COVER: " + str(f4.sp).replace("_", " ").to_upper()})
			return "fuse"
		"dc_backing_vocals":
			c["vocals"] = true
			return "anthem"
		"dc_reunion_tour":
			for q4 in _grave_spots(R, s):
				var sp: String = str(R.side[s].graves[q4])
				if not R.UNIT.has(sp):
					sp = "daisy"
				R.side[s].graves.erase(q4)
				var back: Dictionary = R._new_plant(sp)
				if not R.is_flower(sp):
					back.stage = 1
				R.put(s, q4, back)
				R.xp_notes.append({"s": s, "p": q4, "txt": "REUNION TOUR"})
			for q5 in R.plants(s):
				var o: Dictionary = R.at(s, q5)
				if not R.is_flower(str(o.sp)):
					o.charge0 = maxi(int(o.charge0), R.CHARGE_MAX / 2)
			R.rec.append("  REUNION TOUR %s: the fallen come back" % ["you", "rival"][s])
			return "burst"
		"dc_bad_review":
			R.side[1 - s]["review"] = int(R.side[1 - s].get("review", 0)) + 2
			return "weeds"
		"dc_unplugged":
			var f5: Dictionary = R.at(1 - s, p)
			for k in ["xatk", "wall", "dive", "bark", "finale", "bang", "note", "vocals", "bloom"]:
				f5.erase(k)
			f5.boost_hp = 0
			f5.charge0 = 0
			f5.scars = maxi(0, int(f5.scars) - 1)
			f5.frost = maxi(int(f5.frost), 1)
			f5["sour"] = int(f5.get("sour", 0)) + 2   # Blight rework 22 Dec: -2 attack for the rest of the match
			return "frost"
		"dc_seed_of_rot":
			var f6: Dictionary = R.at(1 - s, p)
			f6["rotm"] = int(f6.get("rotm", 0)) + 6   # Blight rework 22 Dec: every fight for the rest of the match
			f6["rotseed"] = true
			return "blight"
		"dc_bootleg_tape":
			var cards2 := _rival_cards(R, s)
			cards2.sort_custom(func(a, b): return R.cost(a) > R.cost(b))
			var got: String = cards2[0]
			R.side[1 - s].hand.erase(got)
			sd.hand.append(got)
			R.xp_notes.append({"s": s, "p": Vector2i(-1, -1), "txt": "BOOTLEG: " + str(R.card(got).get("name", got)).to_upper()})
			return "search"
		"dc_drop_tuning":
			for q6 in R.plants(1 - s):
				var o2: Dictionary = R.at(1 - s, q6)
				if not _small(R, o2):
					continue
				if int(o2.stage) == 0:
					R.put(1 - s, q6, {})
				else:
					o2.stage = int(o2.stage) - 1
					o2.pts = 0
					o2.frost = maxi(int(o2.get("frost", 0)), 2)
			R.xp_notes.append({"s": 1 - s, "p": Vector2i(-1, -1), "txt": "DROP TUNING", "big": true})
			return "uproot"
	return ""

## Sowing a Deep Cuts plant: nothing special as it lands (their skills work in the fight).

# ------------------------------------------------------------------ rounds

## Round start (from round 2): Late Bloom climbs, round-only flags end. Call after the B-Sides round start.
static func round_start(R) -> void:
	for s in 2:
		var rv := int(R.side[s].get("review", 0))
		if rv > 0:
			R.side[s].erase("review")
			for k in rv:
				var cs: Array = []
				for h in R.side[s].hand:
					if not R.LEADERS.has(str(h)) and not str(h).begins_with("hl_"):
						cs.append(str(h))
				if cs.is_empty():
					break
				var gone: String = cs[R.rng.randi_range(0, cs.size() - 1)]
				R.side[s].hand.erase(gone)
				R.side[s].discard.append(gone)
			R.xp_notes.append({"s": s, "p": Vector2i(-1, -1), "txt": "BAD REVIEW: -%d CARDS" % rv})
		for q in R.plants(s):
			var c: Dictionary = R.at(s, q)
			for k in ["bang", "note", "vocals"]:   # Seed of Rot stays for the match (Blight rework 22 Dec)
				c.erase(k)
			if c.get("bloom", false):
				c.erase("bloom")
				if int(c.stage) < 5:
					R._cs = s
					R._climb(c, true)
					c["rm"] = int(c.get("rm", 0)) + 1
					R.xp_notes.append({"s": s, "p": q, "txt": "LATE BLOOM"})

# ------------------------------------------------------------------ the fight

static func _plant_of(R, u: Dictionary) -> Dictionary:
	var c: Dictionary = R.at(u.side, u.pos)
	return c if not c.is_empty() and int(c.get("uid", -1)) == int(u.uid) else {}

## Fight start: copy the flags onto the fighters, then the first blows (Pit Opener, Mandrake's scream).
static func fight_start(R, us: Array) -> void:
	for u in us:
		var c := _plant_of(R, u)
		if c.is_empty() or R.is_flower(str(u.sp)):
			continue
		for k in ["bang", "note", "rotseed", "belt", "king"]:
			if c.get(k, false):
				u[k] = true
		if int(c.get("heart", 0)) >= 1:
			u["heart"] = true   # card rework 22 Dec: every fight, not once a match
		if c.get("king", false):
			u.shield = int(u.shield) + 8
			u.poison = 0
			R.log.append({"t": 0, "kind": "tag", "to": u.uid, "txt": "KING OF THE PIT", "col": "#ffd36b"})
		if c.get("rotseed", false):
			R.log.append({"t": 0, "kind": "tag", "to": u.uid, "txt": "SEED OF ROT", "col": "#b07ae0"})
		if int(c.get("heart", 0)) >= 1:
			R.log.append({"t": 0, "kind": "tag", "to": u.uid, "txt": "HEARTROOT", "col": "#c9a86a"})
	for s in 2:
		if not R.side[s].get("opener", false):
			continue
		for u in us:
			if u.side != s or u.hp <= 0 or R.is_flower(str(u.sp)):
				continue
			var tg := _across_unit(R, us, u)
			if not tg.is_empty():
				R.log.append({"t": 0, "kind": "tag", "to": u.uid, "txt": "PIT OPENER!", "col": "#ff7a4a"})
				R._hit(us, u, tg, int(u.atk), 0, "dive")
	for u in us:
		if u.hp <= 0 or str(u.sp) != "mandrake":
			continue
		R.log.append({"t": 0, "kind": "tag", "to": u.uid, "txt": "MANDRAKE SCREAM", "col": "#b07ae0"})
		for f in us:
			if f.side != u.side and f.hp > 0 and not R.is_flower(str(f.sp)) and not R._giant_guard(f):
				if int(f.pos.x) != int(u.pos.x):
					continue
				var w := 1
				f.cd += w
				R.log.append({"t": 0, "kind": "chill", "from": u.uid, "to": f.uid, "amt": w})

static func _across_unit(R, us: Array, u: Dictionary) -> Dictionary:
	var best: Dictionary = {}
	for f in us:
		if f.side != u.side and f.hp > 0 and not R.is_flower(str(f.sp)) and f.pos.x == u.pos.x and (best.is_empty() or f.pos.y < best.pos.y):
			best = f
	return best

## A fighter is about to fall. True = it got back up (Heartroot) and doesn't fall.
static func on_fall(R, us: Array, u: Dictionary, t: int) -> bool:
	if u.get("heart", false):
		u.erase("heart")
		u.hp = maxi(1, int(u.max_hp) / 2)
		R.log.append({"t": t, "kind": "heal", "from": u.uid, "to": u.uid, "amt": u.hp, "hp": u.hp})
		R.log.append({"t": t, "kind": "tag", "to": u.uid, "txt": "HEARTROOT: BACK UP!", "col": "#c9a86a", "hp": u.hp})
		return true
	return false

## A fighter fell: its own last effects and everyone who cares.
static func after_fall(R, us: Array, u: Dictionary, t: int) -> void:
	if R.is_flower(str(u.sp)):
		return
	var note := false
	for o in us:
		if o.side == u.side and o != u and o.get("note", false) and o.hp > 0:
			note = true
	if u.get("note", false):
		note = true
	if note:
		R.log.append({"t": t, "kind": "tag", "to": u.uid, "txt": "LAST NOTE", "col": "#ffd36b"})
		for o in us:
			if o.side == u.side and o.hp > 0 and not R.is_flower(str(o.sp)) and not o.get("bound", false):
				o.charge = maxi(int(o.charge), R.CHARGE_MAX)
				o.atk += 2
		for o in us:
			o.erase("note")   # once per fight
	if u.get("rotseed", false):
		R.log.append({"t": t, "kind": "tag", "to": u.uid, "txt": "THE ROT SPREADS", "col": "#b07ae0"})
		for o in us:
			if o.side == u.side and o.hp > 0 and not R.is_flower(str(o.sp)) and absi(o.pos.x - u.pos.x) + absi(o.pos.y - u.pos.y) == 1:
				o.poison += 6
				R.log.append({"t": t, "kind": "poison", "from": u.uid, "to": o.uid, "amt": 6})
	for o in us:
		if o.hp <= 0 or o == u:
			continue
		if o.get("king", false):
			o.atk += 2
		if str(o.sp) == "bellflower" and o.side == u.side:
			R.log.append({"t": t, "kind": "tag", "to": o.uid, "txt": "THE BELL TOLLS", "col": "#c8a8ff"})
			for a in us:
				if a.side == o.side and a.hp > 0 and not R.is_flower(str(a.sp)) and a.hp < a.max_hp:
					a.hp = mini(int(a.hp) + 3, int(a.max_hp))
					R.log.append({"t": t, "kind": "heal", "from": o.uid, "to": a.uid, "amt": 3, "hp": a.hp})

## src knocked dst out.
static func on_ko(R, us: Array, src: Dictionary, dst: Dictionary, t: int) -> void:
	if src.hp <= 0 or src.get("uid", -1) == -1:
		return
	if src.get("bang", false):
		src.atk += 3
		src.hp = mini(int(src.hp) + 3, int(src.max_hp) + 3)
		var bc := _plant_of(R, src)
		if not bc.is_empty():
			bc.scars = int(bc.scars) + 1
		R.log.append({"t": t, "kind": "tag", "to": src.uid, "txt": "HEADBANG +3", "col": "#ff7a4a"})
	if src.get("belt", false):
		src.atk += 2
		var c := _plant_of(R, src)
		if not c.is_empty():
			c.scars = int(c.scars) + 1
		R.log.append({"t": t, "kind": "tag", "to": src.uid, "txt": "TROPHY: SCAR", "col": "#ffd36b"})

## The new plants' ultimates.
static func ult(R, us: Array, me: Dictionary, t: int) -> void:
	var foes: Array = []
	for u in us:
		if u.side != me.side and u.hp > 0 and not R.is_flower(str(u.sp)):
			foes.append(u)
	match str(me.sp):
		"bellflower":   # Death Knell: every rival plant loses its charge and takes the Bellflower's attack
			for f in foes:
				f.charge = 0
				R._hit(us, me, f, maxi(1, int(me.atk)), t, "ult_hit")
		"mandrake":     # Root Scream: rival plants in its lane and the lanes beside it wait 2 ticks
			for f in foes:
				if R._giant_guard(f) or absi(int(f.pos.x) - int(me.pos.x)) > 1:
					continue
				f.cd += 2
				R.log.append({"t": t, "kind": "chill", "from": me.uid, "to": f.uid, "amt": 2})

# ------------------------------------------------------------------ the bot

static func value(R, s: int, id: String, p: Vector2i) -> float:
	var sd: Dictionary = R.side[s]
	var c: Dictionary = R.at(s, p)
	var last: bool = R.round_i >= R.rounds() - 1
	match id:
		"dc_late_bloom": return -1.0 if last else 5.0 + int(c.stage) * 1.5 + (3.0 if R.tile(p) == "altar" else 0.0)
		"dc_rootstock": return 3.0 + int(c.stage) * 1.5 + (1.5 if p.y == 0 else 0.0) + (R.rounds() - R.round_i) * 0.4
		"dc_transplant":
			var q := _other_end(R, p)
			var me_front: bool = R.reach(str(c.sp)) in ["melee", "pierce"]
			var good: bool = (q.y == 0) == me_front
			return (4.0 if good else 1.5) + int(c.stage) * 0.5 + (3.0 if int(c.stage) < 2 else 0.0)
		"dc_deep_well":
			var w := mini(int(sd.water), 5)
			return 1.0 + w * 1.4 + (R.rounds() - R.round_i) * 0.3
		"dc_heartroot": return 3.0 + int(c.stage) * 2.0 + (R.rounds() - R.round_i) * 0.6
		"dc_pilgrimage": return 6.0 + int(c.stage) * 2.5 + (3.0 if R.arch_of(s) == "doom" else 0.0)
		"dc_shove":
			var f: Dictionary = R.at(1 - s, p)
			return 2.5 + int(f.stage) * 1.0 + (2.0 if R.SHARED and p.y == 0 else 0.0)
		"dc_headbang": return 4.0 + float(R.stats(s, p).atk) * 0.25 + (1.5 if p.y == 0 else 0.0)
		"dc_pit_call": return -1.0 if int(sd.hand.size()) >= R.hand_max() else 1.0 + mini(int(sd.get("rcount", 0)), 3) * 1.5
		"dc_trophy_belt": return 2.5 + float(R.stats(s, p).atk) * 0.3 + (1.5 if p.y == 0 else 0.0) + (R.rounds() - R.round_i) * 0.3
		"dc_pit_opener":
			var n := 0
			for x in R.COLS:
				var o: Dictionary = R.at(s, Vector2i(x, 0))
				if not o.is_empty() and not R.is_flower(str(o.sp)):
					n += 1
			for h in sd.hand:
				if str(h).begins_with("sow_") and not R.is_flower(str(h).substr(4)):
					n += 1
			return 1.0 + mini(n, 5) * 1.6
		"dc_king_of_the_pit": return 4.0 + int(c.stage) * 1.5 + (2.0 if p.y == 0 else 0.0) + (R.rounds() - R.round_i) * 0.5
		"dc_reprise": return 1.5 + mini(_grave_spots(R, s).size(), 3) * 2.0
		"dc_last_note":
			var nf := 0
			for q in R.plants(s):
				if not R.is_flower(str(R.at(s, q).sp)):
					nf += 1
			return 0.5 + nf * 0.6 if not _has_flag(R, s, "note") else 0.0
		"dc_cover_version":
			var f2: Dictionary = R.at(1 - s, across(R, s, p))
			var mine := float(R.UNIT[c.sp].hp) + float(R.UNIT[c.sp].atk) * 3.0
			var theirs := float(R.UNIT[f2.sp].hp) + float(R.UNIT[f2.sp].atk) * 3.0
			return 2.5 + (theirs - mine) * 0.3 + (2.0 if int(c.stage) < 2 else 0.0)
		"dc_backing_vocals":
			var fl := 0
			for q in R.around(p):
				var o: Dictionary = R.at(s, q)
				if not o.is_empty():
					fl += 1
			return 1.5 + fl * 2.0
		"dc_reunion_tour": return 1.0 + _grave_spots(R, s).size() * 3.5 + R.plants(s).size() * 0.5
		"dc_bad_review": return 4.0
		"dc_unplugged":
			var f3: Dictionary = R.at(1 - s, p)
			var b := int(f3.get("xatk", 0)) * 1.0 + int(f3.boost_hp) * 0.3 + int(f3.scars) * 1.5 + int(f3.charge0) / 25.0 \
				+ (3.0 if f3.get("finale", false) else 0.0) + (1.5 if f3.get("dive", false) or f3.get("bark", false) else 0.0)
			return 2.5 + b + int(f3.stage) * 0.8 + float(R.round_i < R.rounds() - 1) * 1.0
		"dc_seed_of_rot":
			var f4: Dictionary = R.at(1 - s, p)
			var n2 := 0
			for q in R.around(p):
				var o: Dictionary = R.at(1 - s, q)
				if not o.is_empty() and not R.is_flower(str(o.sp)):
					n2 += 1
			return (0.0 if f4.get("rotseed", false) else 2.0 + (R.rounds() - R.round_i) * 0.8) + n2 * 1.5 + (1.0 if p.y == 0 else 0.0)
		"dc_bootleg_tape":
			var best := 0
			for h in _rival_cards(R, s):
				best = maxi(best, R.cost(h))
			return 1.5 + best * 1.2
		"dc_drop_tuning":
			var v := 0.0
			for q in R.plants(1 - s):
				var o2: Dictionary = R.at(1 - s, q)
				if _small(R, o2):
					v += 2.0 + int(o2.stage) * 1.0
			return v - 1.0
	return 1.0

static func _has_flag(R, s: int, k: String) -> bool:
	for q in R.plants(s):
		if R.at(s, q).get(k, false):
			return true
	return false

## Sow value extras for the new plants (added to the bot's usual sow value).
static func sow_bonus(R, s: int, sp: String, p: Vector2i) -> float:
	match sp:
		"bellflower":
			return R.plants(s).size() * 0.4
		"mandrake":
			var n := 0
			for q in R.plants(1 - s):
				if q.x == p.x and not R.is_flower(str(R.at(1 - s, q).sp)):
					n += 1
			return n * 1.2
	return 0.0
