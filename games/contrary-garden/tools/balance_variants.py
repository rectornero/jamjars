#!/usr/bin/env python3
"""Write patched copies of battle_rules.gd for balance experiments (balance thread, 10 Dec).
Usage: python3 tools/balance_variants.py name patch1,patch2,...  -> tests/balance/name.gd
Patches are small text replacements; each must match exactly once or the script stops."""
import sys, pathlib
ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "scripts/battle/battle_rules.gd"

def rep(s, old, new):
    assert s.count(old) == 1, ("patch did not match once", old[:60])
    return s.replace(old, new)

def p_redraw(s):  # Nero 12:21: each turn you redraw (hand goes to the discard, draw a fresh 5)
    return rep(s, "\t\tif round_i > 0:\n\t\t\t_draw(s, HAND_DRAW)\n",
        "\t\tif round_i > 0:\n\t\t\tside[s].discard.append_array(side[s].hand)\n\t\t\tside[s].hand.clear()\n\t\t\t_draw(s, HAND_START)\n")

def p_roots(s):  # a fallen Grown+ plant drops back to a seedling instead of leaving; seedlings die for good
    return rep(s, "\t\tif u.hp <= 0:\n\t\t\tput(u.side, u.pos, {})\n\t\t\tcontinue\n",
        "\t\tif u.hp <= 0:\n\t\t\tif int(c.stage) >= 1:\n\t\t\t\tc.stage = 0\n\t\t\t\tc.pts = 0\n\t\t\t\tc.sp2 = \"\"\n\t\t\t\tc.scars = 0\n\t\t\t\tc.god_fights = 0\n\t\t\telse:\n\t\t\t\tput(u.side, u.pos, {})\n\t\t\tcontinue\n")

def p_roots_giant(s):  # softer: only Final+ plants (stage 2+) drop to a seedling
    s = p_roots(s)
    return rep(s, "\t\t\tif int(c.stage) >= 1:\n\t\t\t\tc.stage = 0", "\t\t\tif int(c.stage) >= 2:\n\t\t\t\tc.stage = 0")

def p_underdog(s):  # the round loser gets +2 water next round
    s = rep(s, "var next_uid := 1\n", "var next_uid := 1\nvar underdog := -1\n")
    s = rep(s, "\t\tside[s].water = water_for(round_i) + int(side[s].bank)\n", "\t\tside[s].water = water_for(round_i) + int(side[s].bank) + (UNDERDOG_WATER if s == underdog else 0)\n")
    s = rep(s, "const GOD_HOLD := 1\n", "const GOD_HOLD := 1\nconst UNDERDOG_WATER := 2\n")
    return rep(s, "\tif w < 2:\n\t\tscore[w] += 1\n", "\tunderdog = 1 - w if w < 2 else -1\n\tif w < 2:\n\t\tscore[w] += 1\n")

def p_underdog3(s):
    return p_underdog(s).replace("const UNDERDOG_WATER := 2", "const UNDERDOG_WATER := 3")

def p_strike(s):  # nobody always strikes first: side order alternates every tick
    return rep(s, "\t\tfor u in us:\n\t\t\tif u.hp <= 0:\n\t\t\t\tcontinue\n\t\t\tif not is_flower(u.sp) and u.hp < u.max_hp:",
        "\t\tvar order: Array = us.duplicate()\n\t\tif t % 2 == 0:\n\t\t\torder.reverse()\n\t\tfor u in order:\n\t\t\tif u.hp <= 0:\n\t\t\t\tcontinue\n\t\t\tif not is_flower(u.sp) and u.hp < u.max_hp:")

def p_fallback(s):
    """Every card is always playable (Nero 12:21). With no real target it does a weaker thing:
    own-plant cards (overgrow, ripen, fuse, baptise, mosh, anthem) on a plant -> that plant grows a stage at most to Grown
    (ripen/fuse) or gets a small version; with no plant at all -> they sprout a seedling of your band on free soil.
    Rival cards with no target (frost, uproot, reaper, black hail) -> weeds on an empty rival square, or frost if none."""
    s = rep(s, "func targets(s: int, id: String) -> Array:\n\tvar out: Array = []\n",
        "func targets(s: int, id: String) -> Array:\n\tvar out: Array = _real_targets(s, id)\n\tif out.is_empty() and FALLBACK and phase == \"plant\" and cost(id) <= int(side[s].water):\n\t\tout = fallback_targets(s, id)\n\treturn out\n\nfunc _real_targets(s: int, id: String) -> Array:\n\tvar out: Array = []\n")
    s = rep(s, "\tif not can_play(s, id, p):\n\t\treturn \"\"\n\tsd.water -= cost(id)\n",
        "\tif not can_play(s, id, p):\n\t\tif FALLBACK and p in fallback_targets(s, id) and _real_targets(s, id).is_empty():\n\t\t\tsd.water -= cost(id)\n\t\t\tsd.hand.remove_at(i)\n\t\t\tsd.discard.append(id)\n\t\t\treturn _fallback(s, id, p)\n\t\treturn \"\"\n\tsd.water -= cost(id)\n")
    s = rep(s, "const GOD_HOLD := 1\n", "const GOD_HOLD := 1\nconst FALLBACK := true\n")
    s += '''

# ------------------------------------------------------------------ fallbacks (balance proposal)

const OWN_CARDS := ["overgrow", "ripen", "fuse", "baptise", "mosh", "anthem", "seed_burst"]

func band_seed(s: int) -> String:
	for c in side[s].deck:
		if str(c).begins_with("sow_") and not is_flower(str(c).substr(4)):
			return str(c).substr(4)
	return "daisy"

func fallback_targets(s: int, id: String) -> Array:
	var out: Array = []
	if id.begins_with("sow_"):
		return out
	if id in OWN_CARDS:
		if id in ["ripen", "fuse"]:
			for p in plants(s):
				if not is_flower(at(s, p).sp) and at(s, p).stage < 1:
					out.append(p)
		if out.is_empty() and plants(s).filter(func(p): return not is_flower(at(s, p).sp)).is_empty():
			out = free_soil(s)
		return out
	for y in ROWS:
		for x in COLS:
			var p := Vector2i(x, y)
			if at(1 - s, p).is_empty() and not side[1 - s].weeds.has(p):
				out.append(p)
	return out

func _fallback(s: int, id: String, p: Vector2i) -> String:
	if id in OWN_CARDS:
		if at(s, p).is_empty():
			put(s, p, _new_plant(band_seed(s)))
			return "sow"
		at(s, p).stage = 1
		return "grow"
	side[1 - s].weeds[p] = 1
	return "weeds"
'''
    # bot: fallback plays are worth less
    s = rep(s, "\t\t\tfor p in targets(s, id):\n\t\t\t\tvar v := _value(s, id, p) if smarts > 0 else rng.randf() * 10.0\n",
        "\t\t\tvar fb: bool = FALLBACK and _real_targets(s, id).is_empty()\n\t\t\tfor p in targets(s, id):\n\t\t\t\tvar v := (_fb_value(s, id, p) if fb else _value(s, id, p)) if smarts > 0 else rng.randf() * 10.0\n")
    s += '''
func _fb_value(s: int, id: String, p: Vector2i) -> float:
	if id in OWN_CARDS:
		return 5.0 if at(s, p).is_empty() else 3.0
	return 1.5 + (1.0 if p.y == 0 else 0.0)
'''
    return s

def p_revenge(s):  # the round loser's new seedlings start Grown next round (needs underdog)
    return rep(s, "\t\t\tput(s, p, np)\n\t\t\twhat = \"sow\"\n",
        "\t\t\tif s == underdog and not is_flower(np.sp):\n\t\t\t\tnp.stage = maxi(int(np.stage), 1)\n\t\t\tput(s, p, np)\n\t\t\twhat = \"sow\"\n")

def p_nogrow_win(s):  # survivors grow only on the side that LOST the round (or a drawn round)
    return rep(s, "\t\tif c.stage < 2:\n\t\t\tc.stage += 1\n\t\t\tgrew.append(c.uid)\n",
        "\t\tif c.stage < 2 and u.side != w:\n\t\t\tc.stage += 1\n\t\t\tgrew.append(c.uid)\n")

PATCHES = {k[2:]: v for k, v in globals().items() if k.startswith("p_")}

if __name__ == "__main__":
    name, plist = sys.argv[1], sys.argv[2]
    s = SRC.read_text()
    for p in [x for x in plist.split(",") if x]:
        s = PATCHES[p](s)
    out = ROOT / "tests/balance" / (name + ".gd")
    out.parent.mkdir(exist_ok=True)
    out.write_text(s)
    print(out)
