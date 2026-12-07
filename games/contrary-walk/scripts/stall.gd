extends Node2D
## The Lost & Found Box banner scene, drawn by hand in code into a SubViewport (used as the gacha banner art).
## The blank sign plank sits at SIGN (0..1 of the 1280x768 picture); the kit panel writes the title on it.

const K := preload("res://scripts/sketch.gd")
const F := preload("res://scripts/figures.gd")
const SIGN := Rect2(0.3, 0.1, 0.4, 0.13)
const W := 1280.0
const H := 768.0


func _draw() -> void:
	var ink := K.c("ink")
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(W, 0), Vector2(W, H), Vector2(0, H)]),
		PackedColorArray([K.c("sky_top"), K.c("sky_top"), K.c("sky_low"), K.c("sky_low")]))
	# hall wall with bunting
	K.rect(self, Rect2(-20, 200, W + 40, 600), K.c("house4"), ink, 2.5, 1)
	for i in 14:
		var x := 20.0 + i * 92.0
		K.shape(self, PackedVector2Array([Vector2(x, 210), Vector2(x + 80, 210), Vector2(x + 40, 260)]),
			[K.c("house1"), K.c("house3"), K.c("house2"), K.c("house5")][i % 4], ink, 1.6, 10 + i)
	# the sign plank (left blank for the title)
	var sr := Rect2(SIGN.position * Vector2(W, H), SIGN.size * Vector2(W, H))
	K.line(self, Vector2(sr.position.x + 30, sr.end.y), Vector2(sr.position.x + 30, 330), ink, 3.0, 40)
	K.line(self, Vector2(sr.end.x - 30, sr.end.y), Vector2(sr.end.x - 30, 330), ink, 3.0, 41)
	K.rect(self, sr.grow(8), Color("#f7e7c6").lerp(Color("#5a4a3a"), K.dk), ink, 3.0, 42)
	# trestle table and the box
	K.rect(self, Rect2(240, 520, 800, 40), K.c("trunk"), ink, 2.5, 50)
	K.line(self, Vector2(290, 560), Vector2(270, 760), ink, 5.0, 51)
	K.line(self, Vector2(990, 560), Vector2(1010, 760), ink, 5.0, 52)
	K.rect(self, Rect2(470, 400, 340, 130), Color("#d9b48a").lerp(Color("#4a3a2a"), K.dk), ink, 3.0, 53)
	K.shape(self, PackedVector2Array([Vector2(470, 400), Vector2(810, 400), Vector2(860, 350), Vector2(520, 350)]), Color("#e9c9a0").lerp(Color("#5a4a3a"), K.dk), ink, 2.5, 54)
	draw_string(get_meta("font") if has_meta("font") else ThemeDB.fallback_font, Vector2(540, 480), "LOST & FOUND", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, ink)
	# things poking out of the box
	K.circle(self, Vector2(560, 380), 22, Color("#e98fa8"), ink, 2.0, 60, 10)
	K.line(self, Vector2(700, 400), Vector2(760, 300), Color("#6a7fc7"), 5.0, 61)
	K.rect(self, Rect2(620, 330, 40, 60), Color("#ffcf6a"), ink, 2.0, 62)
	K.line(self, Vector2(760, 400), Vector2(800, 330), Color("#e7b676"), 12.0, 63)
	# Mrs. Dabney behind the table (her own colours)
	F.person(self, "dabney", Vector2(1120, 700), 2.0, 0.0, -1, {}, 70)
	# a tag on string
	K.line(self, Vector2(380, 520), Vector2(360, 600), ink, 1.5, 80)
	K.rect(self, Rect2(330, 600, 70, 34), K.c("paper"), ink, 1.6, 81)
	draw_string(get_meta("font") if has_meta("font") else ThemeDB.fallback_font, Vector2(338, 624), "No. 9", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, ink)
