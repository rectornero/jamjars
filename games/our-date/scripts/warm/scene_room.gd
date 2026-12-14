extends "res://scripts/warm/hub_room.gd"
## One of a person's three places ("the screen is the place", scripts/warm/scenes.gd). The picture is the
## interface: every option is a thing in it, marked by a small breathing ring and named only when pointed at.
## A painting from the art desk (assets/scenes/<id>_<scene>.png) is used when it exists; until then the place
## is a greybox: flat shapes in the person's colours, each named, with an "art coming" mark.
## Their lines, fonts and stand-in figure still come from their earlier code-drawn room (scripts/warm/rooms/).
## Owner: the warm UI thread.

const Scenes := preload("res://scripts/warm/scenes.gd")
const Keep := preload("res://scripts/warm/keepsakes.gd")
const Hub := preload("res://scripts/warm/hub.gd")
const ROOMS := {
	"clem": "res://scripts/warm/rooms/room_clem.gd", "delia": "res://scripts/warm/rooms/room_delia.gd",
	"charlotte": "res://scripts/warm/rooms/room_charlotte.gd", "mara": "res://scripts/warm/rooms/room_mara.gd",
	"wilhelm": "res://scripts/warm/rooms/room_wilhelm.gd", "martin": "res://scripts/warm/rooms/room_martin.gd",
	"matilda": "res://scripts/warm/rooms/room_matilda.gd", "aria": "res://scripts/warm/rooms/room_aria.gd",
}

var _old: Control = null          # their earlier room: lines, palette, font, toy lines, stand-in
var _look: Dictionary = {}
var _paint: Texture2D = null
var _near: Texture2D = null        # the painting's cut front layer (tools/art/cut_front.py): she stands behind it
var _near_sh: Texture2D = null     # its soft paper shadow
var _poke := 9.0


static func has_scenes(id: String) -> bool:
	return Scenes.has(id)


func _id() -> String:
	return String(ctx.get("room", ctx.get("id", "")))


func scene() -> String:
	var s := String(ctx.get("scene", Scenes.START))
	return s if Scenes.LAYOUT.has(s) else Scenes.START


func _lay() -> Dictionary:
	var lay := Scenes.layout_of(_id(), scene(), _paint != null or ResourceLoader.exists(Scenes.painting(_id(), scene())))
	var n := (ctx.get("places", []) as Array).size()
	if lay.has("go") and n > (lay.go as Array).size():     # the resort grows: more rows, same board
		lay = lay.duplicate(true)
		var first: Rect2 = lay.go[0]
		var last: Rect2 = lay.go[(lay.go as Array).size() - 1]
		var bottom := minf(last.end.y + 60.0, 600.0)
		var h := (bottom - first.position.y) / n
		var rows: Array = []
		for i in n:
			rows.append(Rect2(first.position.x, first.position.y + i * h, first.size.x, h - 2.0))
		lay.go = rows
		for pr in lay.get("props", []):
			if pr[0] == "board":
				var br: Rect2 = pr[1]
				pr[1] = Rect2(br.position, Vector2(br.size.x, maxf(br.size.y, bottom + 12.0 - br.position.y)))
	return lay


func _ready() -> void:
	var p := Scenes.painting(_id(), scene())
	if ResourceLoader.exists(p):
		_paint = load(p)
		var fp := p.replace(".png", "_front.png")
		if ResourceLoader.exists(fp) and Hub.depth_mode == "A":
			_near = load(fp)
			var bp := p.replace(".png", "_back.png")     # the room with the front things painted out
			if ResourceLoader.exists(bp):
				_paint = load(bp)
		var sp := p.replace(".png", "_front_shadow.png")
		if ResourceLoader.exists(sp):
			_near_sh = load(sp)


func _exit_tree() -> void:
	if _old != null:
		_old.free()
		_old = null


func _old_room() -> Control:
	if _old == null and ROOMS.has(_id()):
		_old = load(ROOMS[_id()]).new()
		_old.ctx = ctx
		_old.fonts = fonts
		_old.reduced = reduced
	return _old


func look() -> Dictionary:
	if _look.is_empty():
		var o := _old_room()
		var base: Dictionary = o.look().duplicate(true) if o != null else {}
		var d: Dictionary = Scenes.DATA.get(_id(), {})
		var pal: Dictionary = base.get("pal", {})
		pal["wall"] = d.get("wall", pal.get("wall", "#2a2430"))
		pal["floor"] = d.get("floor", pal.get("floor", "#3a3038"))
		if not pal.has("card"):
			pal["card"] = "#141016"
		if not pal.has("card_ink"):
			pal["card_ink"] = "#f3e9d8"
		if not pal.has("light"):
			pal["light"] = "#f0c27a"
		base["pal"] = pal
		base["title"] = Scenes.place_title(_id(), scene())
		base["style"] = "spot"
		base["font"] = "body"
		base["size"] = 17
		base["small"] = 10
		base["caps"] = false
		base["heart"] = Vector2(1214, 640)
		_look = base
	return _look


func painted_place() -> bool:
	return _paint != null or ResourceLoader.exists(Scenes.painting(_id(), scene()))


func person() -> Dictionary:
	var p: Array = _lay().person
	return {"feet": p[0], "h": p[1]}


func layout(place_count: int) -> Dictionary:
	var lay := _lay()
	var out: Dictionary = {}
	for k in lay.get("options", {}):
		out[k] = {"rect": lay.options[k], "tilt": 0.0}
	if bool(ctx.get("gate", {}).get("open", false)):
		for k in lay.get("night_open", {}):
			out[k] = {"rect": lay.night_open[k], "tilt": 0.0}
	if not Keep.item(_id(), scene()).is_empty():
		out["item"] = {"rect": lay.get("item", Keep.RECT[scene()]), "tilt": 0.0}
	if lay.has("diary") and String(ctx.get("diary", {}).get("mode", "none")) != "none":
		out["diary"] = {"rect": lay.diary, "tilt": 0.0}
	if lay.has("go"):
		var go: Array = []
		for i in mini(place_count, (lay.go as Array).size()):
			go.append({"rect": lay.go[i], "tilt": 0.0})
		out["go"] = go
	var ex: Array = []
	for e in Scenes.exits(scene()):
		var t := Scenes.place_title(_id(), String(e.scene))
		var what: String = {"life": "Their own life: help them, or play together.", "rest": "Where they rest, and where a night together happens.",
			"together": "Where you meet them, and the way out to the rest of the resort."}.get(String(e.scene), "")
		ex.append({"rect": e.rect, "tilt": 0.0, "scene": e.scene, "title": t, "line": "Walk to %s." % t.to_lower() if t.begins_with("The") else "Walk to %s." % t, "what": what})
	out["exits"] = ex
	return out


func need_spots() -> Dictionary:
	return _lay().get("needs", {})


func toy_rect() -> Rect2:
	return _lay().get("toy", Rect2())


func touch(at: Vector2) -> String:
	_poke = 0.0
	var o := _old_room()
	return String(o.touch(at)) if o != null else ""


func _process(delta: float) -> void:
	super._process(delta)
	_poke += delta


# --- painting ----------------------------------------------------------------------------

func paint_back(ci: CanvasItem) -> void:
	var lay := _lay()
	if _paint != null:
		ci.draw_texture_rect(_paint, Rect2(0, 0, 1280, 720), false)
	else:
		_greybox_room(ci)
		for pr in lay.get("props", []):
			if not (Scenes.POSTCARDS and String(pr[0]) == "board"):   # the postcards are the board now
				_prop(ci, String(pr[0]), pr[1])
	if lay.has("go") and not Scenes.POSTCARDS:
		_board_words(ci, lay)
	for e in Scenes.exits(scene()):
		_doorway(ci, e)
	if scene() == "rest" and glow > 0.02:
		var r: Rect2 = lay.options.night
		light(ci, r.get_center(), 320.0 * glow, pal("light"), 0.45 * glow)


func has_near() -> bool:     # asked while the hub is still building, before _ready
	return _near != null or (Hub.depth_mode == "A" and ResourceLoader.exists(Scenes.painting(_id(), scene()).replace(".png", "_front.png")))


## The depth prototype (Nero 14 Dec): the cut front layer over her, its paper shadow first.
func paint_near(ci: CanvasItem, shadow: bool) -> void:
	if _near == null:
		return
	if shadow and _near_sh != null:
		ci.draw_texture_rect(_near_sh, Rect2(7, -9, 1280, 720), false, Color(1, 1, 1, 0.42))
	ci.draw_texture_rect(_near, Rect2(0, 0, 1280, 720), false)


func paint_front(ci: CanvasItem) -> void:
	var lay := _lay()
	if _paint == null:
		for pr in lay.get("front", []):
			_prop(ci, String(pr[0]), pr[1], true)
		_mark(ci)
	# tired evenings are dimmer everywhere
	var rest := need_v("rest")
	if rest < 0.5:
		ci.draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, (0.5 - rest) * 0.4))
	vignette(ci, 0.35)


func _greybox_room(ci: CanvasItem) -> void:
	var wall := pal("wall")
	var floor_c := pal("floor")
	vgrad(ci, Rect2(0, 0, 1280, 560), wall.lightened(0.06), wall.darkened(0.25))
	vgrad(ci, Rect2(0, 560, 1280, 160), floor_c.darkened(0.15), floor_c.darkened(0.55))
	line(ci, Vector2(0, 560), Vector2(1280, 560), Color(0, 0, 0, 0.35), 3.0)
	for k in 9:      # faint planks or panels, so it reads as a room
		line(ci, Vector2(70 + k * 145, 60), Vector2(70 + k * 145, 560), Color(1, 1, 1, 0.025), 2.0)
	light(ci, Vector2(640, 240), 520, pal("light"), 0.07 + 0.08 * need_v("rest"))


## A flat named shape standing in for a thing the painting will show.
func _prop(ci: CanvasItem, key: String, r: Rect2, front := false) -> void:
	var base := pal("wall").lightened(0.16 if not front else 0.1)
	if key in ["desk", "table"]:
		base = pal("floor").lightened(0.05)
	elif key == "night" and glow > 0.02:
		base = base.lerp(pal("light"), 0.35 * glow)
	elif key in ["help", "mini", "cups", "toy"]:
		base = base.lightened(0.12)
	rrect(ci, r, 8.0, Color(base, 1.0 if front else 0.92), Color(1, 1, 1, 0.16), 2.0)
	if key in ["lamp"]:
		light(ci, r.get_center(), 90.0 + 80.0 * need_v("rest"), pal("light"), 0.18 + 0.3 * need_v("rest"))
	var f: Font = fonts.get("body")
	if f == null or key in ["board"]:
		return
	var s := Scenes.thing(_id(), key).to_upper()
	var size := 12
	if f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > r.size.x - 8.0:
		return       # too small to name: its tag names it when pointed at
	var y := r.position.y + (r.size.y * 0.5 + 5.0 if r.size.y < 120.0 else 38.0)
	ci.draw_string(f, Vector2(r.position.x, y), s, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, size, Color(1, 1, 1, 0.42))


## The ship's places, written on the board by the door: words are drawn in code, never painted.
func _board_words(ci: CanvasItem, lay: Dictionary) -> void:
	var places: Array = ctx.get("places", [])
	var f: Font = fonts.get("hand", fonts.get("body"))
	if f == null:
		return
	if _paint == null:
		var b: Rect2 = lay.props[1][1]
		ci.draw_string(fonts.get("body"), Vector2(b.position.x, b.position.y - 6), Scenes.thing(_id(), "board").to_upper(), HORIZONTAL_ALIGNMENT_CENTER, b.size.x, 12, Color(1, 1, 1, 0.42))
	for i in mini(places.size(), (lay.go as Array).size()):
		var r: Rect2 = lay.go[i]
		var hot_it := hot == "go" and hot_key == String(places[i].get("id", ""))
		rrect(ci, r.grow(-4), 4.0, Color(pal("paper") if look().pal.has("paper") else Color("#e8e0d0"), 0.9 if hot_it else 0.78))
		ci.draw_string(f, Vector2(r.position.x + 10, r.position.y + r.size.y * 0.5 + 7), String(places[i].get("name", "")), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 20, 20, Color("#2a2420"))
		if bool(places[i].get("fav", false)):
			ci.draw_circle(r.end - Vector2(14, r.size.y - 14), 4, pal("accent"))


## A doorway at the edge of the picture, to the next of their places.
func _doorway(ci: CanvasItem, e: Dictionary) -> void:
	var r: Rect2 = e.rect
	var side := int(e.side)
	var hot_it := hot == "move" and hot_key == String(e.scene)
	if _paint == null:
		rrect(ci, r, 6.0, Color(0, 0, 0, 0.32), Color(1, 1, 1, 0.12), 1.0)
	var c := Vector2(r.get_center().x, r.end.y - 40)
	var a := 0.55 + (0.4 if hot_it else 0.0)
	var tip := c + Vector2(10.0 * side, 0)
	line(ci, tip, c + Vector2(-6.0 * side, -12), Color(1, 1, 1, a), 3.0)
	line(ci, tip, c + Vector2(-6.0 * side, 12), Color(1, 1, 1, a), 3.0)


func _mark(ci: CanvasItem) -> void:
	var f: Font = fonts.get("body")
	if f == null:
		return
	ci.draw_string(f, Vector2(250, 706), "Placeholder: %s (art coming)" % Scenes.place_title(_id(), scene()), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1, 1, 1, 0.35))


func paint_person(ci: CanvasItem, feet: Vector2, h: float, breath: float, lean: float) -> void:
	var o := _old_room()
	if o != null:
		o.paint_person(ci, feet, h, breath, lean)


func person_lights(is_painted: bool) -> Array:
	var who := person()
	var f: Vector2 = who.feet
	var h := float(who.h)
	if is_painted:
		return [{"at": f + Vector2(0.3, -0.8) * h, "r": 0.4 * h, "c": pal("light"), "a": 0.12 * glow}]
	return [
		{"at": f + Vector2(-0.3, -0.95) * h, "r": 0.5 * h, "c": pal("light"), "a": 0.2 + 0.2 * need_v("rest")},
		{"at": f + Vector2(0.35, -0.8) * h, "r": 0.45 * h, "c": pal("light"), "a": 0.4 * glow},
	]
