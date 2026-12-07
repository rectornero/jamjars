extends RefCounted
## Pixel art drawn in code: every sprite is a 16x16 grid of palette letters, turned into a texture.
## Studio-owned, no AI, no third-party art. Hornwall's plate, cape and horns are palette swaps,
## which is how the Wardrobe (the gacha) dresses him.

const PAL := {
	"k": "1d1024", "s": "5a4466", "w": "f3e8f7", "g": "c9bcd6", "h": "a89cb0", "H": "6e6278",
	"a": "7d6bb8", "A": "4b3b80", "q": "b7a8e8", "c": "c2243b", "C": "7d1328",
	"r": "c2243b", "o": "ff9a3c", "y": "ffd86b", "Y": "c79a3a", "m": "bfe3c8", "M": "7fb08f",
	"l": "e9dcf2", "p": "f7e3d7", "P": "e0b9a3", "b": "8a5a44", "B": "5d3a2b", "v": "7b3fe4",
	"n": "5d8c4f", "x": "9ec9ff", "X": "dff3ff", "e": "ffffff", "i": "8f8f9f", "I": "cfcfdf", "z": "ff7eb6",
}

const HERO := [
	"..hhhh....hhhh..",
	".hHHHHh..hHHHHh.",
	"hH...kkkkkk...Hh",
	"hH..kwwwwwwk..Hh",
	".hHkwwwwwwwwkHh.",
	"..kwkkwwwwkkwk..",
	"..kwkkkwwkkkwk..",
	"...kwwwwwwwwk...",
	"....kwwwwwwk....",
	"....kwwggwwk....",
	".....kgkkgk.....",
	".ckqaakkkkaaqkc.",
	"ckqaaaayyaaaaqkc",
	"ckaaAaaaaaaAaakc",
	".ckAAAk..kAAAkc.",
	"..kkkk....kkkk..",
]

const HERO_SCARED := [
	"..hhhh....hhhh..",
	".hHHHHh..hHHHHh.",
	"hH...kkkkkk...Hh",
	"hH..kwwwwwwk..Hh",
	".hHkwwwwwwwwkHh.",
	"..kwkkwwwwkkwk..",
	"..kwkekwwkekwk..",
	"...kwwwwwwwwk...",
	"....kwwwwwwk....",
	"....kwkkkkwk....",
	".....kkwwkk.....",
	".ckqaakkkkaaqkc.",
	"ckqaaaayyaaaaqkc",
	"ckaaAaaaaaaAaakc",
	".ckAAAk..kAAAkc.",
	"..kkkk....kkkk..",
]

const SWEAT := [
	"................",
	"..............x.",
	".............xX.",
	".............xx.",
	"................",
	"................",
	"................",
	"................",
	"................",
	"................",
	"................",
	"................",
	"................",
	"................",
	"................",
	"................",
]

const CRATE := [
	"................",
	".kkkkkkkkkkkkkk.",
	".kbbbbbbbbbbbbk.",
	".kbBBBBBBBBBBbk.",
	".kbBbbbbbbbbBbk.",
	".kbBbBbbbbBbBbk.",
	".kbBbbBbbBbbBbk.",
	".kbBbbbBBbbbBbk.",
	".kbBbbbBBbbbBbk.",
	".kbBbbBbbBbbBbk.",
	".kbBbBbbbbBbBbk.",
	".kbBbbbbbbbbBbk.",
	".kbBBBBBBBBBBbk.",
	".kbbbbbbbbbbbbk.",
	".kkkkkkkkkkkkkk.",
	"................",
]

const JAR := [
	"................",
	"....kkkkkkkk....",
	"....kzzzzzzk....",
	"....kkkkkkkk....",
	"...kXXXXXXXXk...",
	"..kXeXXXXXXXXk..",
	"..kXeXXXXXXXXk..",
	"..kXXXXXXXXXXk..",
	"..kXXXXXXXXXXk..",
	"..kXXXXXXXXXXk..",
	"..kXXXXXXXXXXk..",
	"..kXXXXXXXXXXk..",
	"..kXXXXXXXXXXk..",
	"...kXXXXXXXXk...",
	"....kkkkkkkk....",
	"................",
]

const LAMP_ON := [
	"......kkkk......",
	".....kyyyyk.....",
	"....kkkkkkkk....",
	"....kyoyyoyk....",
	"....kyyeeyyk....",
	"....kyyeeyyk....",
	"....kyoyyoyk....",
	"....kkkkkkkk....",
	"......kssk......",
	"......kssk......",
	"......kssk......",
	"......kssk......",
	"......kssk......",
	".....kssssk.....",
	"....kssssssk....",
	"....kkkkkkkk....",
]

const LAMP_OFF := [
	"......kkkk......",
	".....kssssk.....",
	"....kkkkkkkk....",
	"....kgsggsgk....",
	"....kggggggk....",
	"....kgggggggk...",
	"....kgsggsgk....",
	"....kkkkkkkk....",
	"......kssk......",
	"......kssk......",
	"......kssk......",
	"......kssk......",
	"......kssk......",
	".....kssssk.....",
	"....kssssssk....",
	"....kkkkkkkk....",
]

const EXIT := [
	"...kkkkkkkkkk...",
	"..kwwwwwwwwwwk..",
	".kwgkkkkkkkkgwk.",
	".kwk........kwk.",
	".kwk........kwk.",
	".kwk...mm...kwk.",
	".kwk..mMMm..kwk.",
	".kwk..mMMm..kwk.",
	".kwk...mm...kwk.",
	".kwk........kwk.",
	".kwk........kwk.",
	".kwk........kwk.",
	".kwk........kwk.",
	".kwk........kwk.",
	"kkwkk......kkwkk",
	"kkkkk......kkkkk",
]

# The small things: tiny on purpose. That is the joke.
const SMALL := {
	"crumb": [
		"................", "................", "................", "................",
		"................", "................", "................", "................",
		"................", ".......yY.......", "......yyYo......", "................",
		"................", "................", "................", "................"],
	"button": [
		"................", "................", "................", "................",
		"................", "................", "................", "......zzzz......",
		".....zkzzkz.....", ".....zzzzzz.....", ".....zkzzkz.....", "......zzzz......",
		"................", "................", "................", "................"],
	"pebble": [
		"................", "................", "................", "................",
		"................", "................", "................", "................",
		"................", ".......II.......", "......Iiii......", "......iiiH......",
		"................", "................", "................", "................"],
	"thimble": [
		"................", "................", "................", "................",
		"................", "................", ".......II.......", "......IiIi......",
		"......iIiI......", "......IiIi......", ".....iiiiii.....", "................",
		"................", "................", "................", "................"],
	"ant": [
		"................", "................", "................", "................",
		"................", "................", "................", "................",
		"......k..k......", ".....kk.kkk.....", "......k..k......", "................",
		"................", "................", "................", "................"],
	"ladybug": [
		"................", "................", "................", "................",
		"................", "................", "................", "......kk........",
		".....rrkrr......", ".....rkrkr......", ".....rrkrr......", "......rrr.......",
		"................", "................", "................", "................"],
	"moth": [
		"................", "................", "................", "................",
		"................", "................", "................", ".....p..p.......",
		"....ppkkpp......", "....pPkkPp......", ".....p..p.......", "................",
		"................", "................", "................", "................"],
}

# Second frames: ant legs swap, moth wings fold, ladybug wing case opens a crack.
const SMALL_B := {
	"ant": [
		"................", "................", "................", "................",
		"................", "................", "................", "................",
		".....k..k.......", ".....kk.kkk.....", ".......k..k.....", "................",
		"................", "................", "................", "................"],
	"moth": [
		"................", "................", "................", "................",
		"................", "................", "................", "................",
		".....ppkkpp.....", ".....pPkkPp.....", "................", "................",
		"................", "................", "................", "................"],
	"ladybug": [
		"................", "................", "................", "................",
		"................", "................", "................", "......kk........",
		"....rrrkrrr.....", ".....rkrkr......", ".....rrkrr......", "......rrr.......",
		"................", "................", "................", "................"],
}

# Plate, cape and horn sets for the Wardrobe. Each swaps three palette letters.
const PLATES := {
	"default": ["7d6bb8", "4b3b80", "b7a8e8"],
	"slag": ["6b6470", "3e3946", "9d96a3"], "mint": ["8fcca2", "4f8a62", "c9f0d6"],
	"peach": ["f0b394", "b8735a", "ffd9c4"], "lavender": ["c9a6dc", "8b64a6", "eedcf7"],
	"bone": ["e8dccb", "a8987f", "fff8ec"], "ember": ["ff9a3c", "b3531a", "ffc98f"],
	"void": ["3b1f6e", "1d1024", "7b3fe4"], "crumbproof": ["e8c34a", "9c7a1c", "fff0a8"],
}
const CAPES := {
	"default": ["c2243b", "7d1328"], "grey": ["8f8496", "5a4f60"], "mint": ["9fd8b4", "5d9a74"],
	"ember": ["ff7a2c", "b34312"], "void": ["7b3fe4", "3b1f6e"], "picnic": ["e8475f", "f3e8f7"],
	"nocrumbs": ["f3e8f7", "c9bcd6"],
}
const HORNS := {
	"default": ["a89cb0", "6e6278"], "gilded": ["ffd86b", "c79a3a"], "notched": ["d8cfc2", "8a7d6a"],
	"ladybug": ["c2243b", "1d1024"],
}

# Overlays that turn Hornwall's sprite into the other Skulled Ones (drawn on top; '.' keeps what is under).
const CAST_OVERLAY := {
	"vex": [  # Sister Vex: a mint veil over the horns
		"................", "....MMMMMMMM....", "...MmmmmmmmmM...", "..MmmkkkkkkmmM..",
		"..Mm.kwwwwk.mM..", "..Mm........mM..", "..M..........M..", "................",
		"................", "................", "................", "................",
		"................", "................", "................", "................"],
	"grimgor": [  # Grimgor the Hoarder: one broken horn, a sack on his back
		"..........kkkk..", "..........k..k..", "..............k.", "................",
		"................", "................", "................", "................",
		"................", "................", "bBb.............", "bbbB............",
		"bbbB............", "bbBB............", "................", "................"],
	"vorga": [  # Mother Vorga: a bone crown and a dark hood
		"....y.y..y.y....", "....yyyyyyyy....", "..ss.......ss...", ".ss..........ss.",
		".s............s.", ".s............s.", ".s............s.", "................",
		"................", "................", "................", "................",
		"................", "................", "................", "................"],
	"wellbreaker": [  # Wellbreaker: a scar across one eye and a notched horn
		"................", "................", "................", "................",
		"..........r.....", ".........r......", "........r.......", "................",
		"................", "................", "................", "................",
		"................", "................", "................", "................"],
}

static var _cache := {}


static func tex(rows: Array, swaps: Dictionary = {}) -> ImageTexture:
	var key := str(rows.hash()) + str(swaps)
	if _cache.has(key):
		return _cache[key]
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	for y in 16:
		var row: String = rows[y]
		for x in mini(16, row.length()):
			var ch := row[x]
			if ch == "." or ch == " ":
				continue
			var hexv: String = swaps.get(ch, PAL.get(ch, "ff00ff"))
			img.set_pixel(x, y, Color(hexv))
	var t := ImageTexture.create_from_image(img)
	_cache[key] = t
	return t


static func hero_swaps(plate: String, cape: String, horns: String) -> Dictionary:
	var p: Array = PLATES.get(plate, PLATES.default)
	var c: Array = CAPES.get(cape, CAPES.default)
	var h: Array = HORNS.get(horns, HORNS.default)
	return {"a": p[0], "A": p[1], "q": p[2], "c": c[0], "C": c[1], "h": h[0], "H": h[1]}


static func cast(who: String, plate: String, cape: String, horns: String) -> ImageTexture:
	var key := "cast:" + who + plate + cape + horns
	if _cache.has(key):
		return _cache[key]
	var img: Image = hero(false, plate, cape, horns).get_image()
	img = img.duplicate()
	var ov: Array = CAST_OVERLAY.get(who, [])
	for y in ov.size():
		var row: String = ov[y]
		for x in mini(16, row.length()):
			var ch := row[x]
			if ch == ".":
				continue
			if ch == "k" and who == "grimgor":
				img.set_pixel(x, y, Color(0, 0, 0, 0))  # the broken horn tip is gone
				continue
			img.set_pixel(x, y, Color(PAL.get(ch, "ff00ff")))
	var t := ImageTexture.create_from_image(img)
	_cache[key] = t
	return t


static func hero(scared: bool, plate := "default", cape := "default", horns := "default") -> ImageTexture:
	var rows: Array = (HERO_SCARED if scared else HERO).duplicate()
	if cape == "picnic":  # red-and-white check: the most crumb-attracting cape in Marrow Country
		for y in [12, 14]:
			rows[y] = (rows[y] as String).replace("c", "C")
	return tex(rows, hero_swaps(plate, cape, horns))
