## Frame-by-frame plant animations (pilot, 15 Dec).
## A sheet is res://assets/anim/<species>/<action>.png (horizontal strip) + <action>.json
## written by tools/anim_ingest.py: {frames, fps, w, h, pivot:[x, y], loop}.
## Actions in use: idle, attack, hurt, jump (burrowers may use burrow instead of jump).
## Nothing here is wired yet: battle_screen keeps drawing the still model when no sheet exists,
## so adding sheets one plant at a time is safe.
class_name AnimSheet
extends RefCounted

static var _cache: Dictionary = {}

## Returns {} when the plant has no sheet for that action.
static func get_sheet(species: String, action: String) -> Dictionary:
	var key := species + "/" + action
	if _cache.has(key):
		return _cache[key]
	var base := "res://assets/anim/%s/%s" % [species, action]
	var out := {}
	if ResourceLoader.exists(base + ".png") and FileAccess.file_exists(base + ".json"):
		var meta = JSON.parse_string(FileAccess.get_file_as_string(base + ".json"))
		if meta is Dictionary:
			out = meta.duplicate()
			out["tex"] = load(base + ".png")
	_cache[key] = out
	return out

## Frame index at time t (seconds since the action began). One-shot actions hold the last frame.
static func frame_at(sheet: Dictionary, t: float) -> int:
	var n := int(sheet.get("frames", 1))
	var i := int(floor(t * float(sheet.get("fps", 12))))
	return posmod(i, n) if bool(sheet.get("loop", false)) else clampi(i, 0, n - 1)

## Draws the frame with its feet (pivot) on `feet`, `height` pixels tall. flip = face left.
static func draw_frame(ci: CanvasItem, sheet: Dictionary, t: float, feet: Vector2, height: float, flip := false, mod := Color.WHITE) -> void:
	var w := float(sheet.w)
	var h := float(sheet.h)
	var s := height / h
	var src := Rect2(frame_at(sheet, t) * w, 0, w, h)
	var piv: Array = sheet.get("pivot", [w / 2.0, h])
	var px := (w - float(piv[0])) if flip else float(piv[0])
	var dst := Rect2(feet.x - px * s, feet.y - float(piv[1]) * s, w * s, h * s)
	if flip:
		dst.size.x = -dst.size.x  # Godot mirrors a negative-width rect in place (checked 15 Dec)
	ci.draw_texture_rect_region(sheet.tex, dst, src, mod)

## Seconds a one-shot action lasts (for the brawl timing).
static func length(sheet: Dictionary) -> float:
	return float(sheet.get("frames", 1)) / maxf(1.0, float(sheet.get("fps", 12)))
