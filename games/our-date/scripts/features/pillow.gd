extends Control
## Pillow talk (Nero 9 Dec 10:48, idea 4 of 6): after the night, on the black, before the morning comes up, a short
## quiet talk in the dark. She asks one thing; you answer from three; she answers back. Then sleep.
## Every other night (nights 1, 3, 5, 7, 9): five talks each for Aria, Delia, Clem and Mara (Nero's directive).
## No hearts, no needs, nothing to get right: like keepsakes, it is for knowing her.
##
## API: Pillow.talk_for(save, id, night) -> Dictionary ({} if none tonight; night = this night's number, 1-based)
##      Pillow.make(talk, who_id, opts) -> Control (signal finished). Wired by door_night.gd's before_morning.
## Save key: pillow_seen {id: [indices]}.

signal finished

const D := preload("res://scripts/data.gd")

## Each: [her question, [[your answer, her answer back] x3]]
const TALKS := {
	"aria": [
		["Are you awake? ...Good. Can I ask you something with no plan behind it? What did you want to be, when you were small?", [
			["A lighthouse keeper.", "Of course you did. You'd have waved at every ship. Even the rude ones."],
			["Someone brave. I don't remember what exactly.", "You are. You knocked on my door. That was very brave."],
			["Someone with a day off.", "...Oh. Me too. Look at us. We made it."]]],
		["Do you think my sister likes you? She already does. I'm asking so I can hear you say something.", [
			["I liked her oranges.", "She'll be unbearable when I tell her. I'm telling her first thing."],
			["I hope so.", "You don't need to hope. ...But I like that you do."],
			["Does it matter?", "Not tonight. It's the first thing in years that doesn't matter. It's lovely."]]],
		["If I stopped planning altogether, would you still know where to find me?", [
			["Here.", "Here. That's a good answer. That's the best clause in the treaty."],
			["I'd follow the trail of clipboards.", "There is no trail. ...There might be a small trail."],
			["I'd wait at the front desk.", "Then I'd come down in my nightdress. Scandalous. Worth it."]]],
		["What's the quietest thing you know?", [
			["This.", "...Yes. Let's not spoil it. Let's be quiet inside it."],
			["Snow falling on the sea.", "I've never seen that. Put it on a list for us. Not my list. Ours."],
			["You, asleep.", "You've watched me sleep? ...I hope I looked very orderly."]]],
		["Say my name. Just once. I want to hear how it sounds in the dark.", [
			["Aria.", "...Oh. It sounds like someone who's allowed to rest."],
			["Ask me again in the morning.", "I will. First item on the schedule. The only item."],
			["Welcome, Aria.", "...That's my line. You can have it. Keep it."]]],
	],
	"delia": [
		["May I ask you something? What's the first sound you remember?", [
			["Rain on a roof.", "That's a good one. Rain plays everything it touches. Even tin."],
			["Someone humming in a kitchen.", "Then you've always known a home by its sound. I thought so."],
			["I don't know.", "Then let's make you one. ...That. The sea, and me saying goodnight."]]],
		["Would you mind if I hummed? Only a little. Only until you're asleep.", [
			["Please.", "Then close your eyes. It's very short. It goes round and round."],
			["What's the song?", "It hasn't got a name. The hall sings it to the newest fork. You're the newest... something."],
			["Only if I can hum back.", "You'll be flat. I don't mind. I'll tune myself to you."]]],
		["Can a person be tired and happy at once? I think I am. I'd like a second opinion.", [
			["Yes. Both.", "Good. Then I'll stay both. It's very comfortable."],
			["Sleep. Ask me in the morning.", "...That's very sensible. You sound like me. I like it."],
			["You're allowed to be both.", "I keep forgetting that. Thank you for remembering it for me."]]],
		["If I went back to the hall for a day, what should I bring you?", [
			["Nothing. Just come back.", "I'd come back quickly. I'd walk in time all the way."],
			["A fork that matches me.", "I'd have to tune it to you first. That would take years. Good."],
			["The song, written down.", "It isn't written. It's only sung. I'll sing it to you instead. Often."]]],
		["Listen. ...Do you hear that? The house settling. It does it every night about now. I wanted you to know it.", [
			["I hear it.", "Good. Now it's yours as well as mine."],
			["What note is it?", "A low F. Nearly. Nearly is lovely."],
			["Tell me again tomorrow.", "I will. Every night, if you'll stay to hear it."]]],
	],
	"clem": [
		["You awake? Good. Truth or truth. You first. What's your worst habit?", [
			["I hum when I'm nervous.", "So that's what that was. It was nice. Keep it."],
			["I keep notes on people.", "Takes one to know one. Mine are better. Show me yours sometime."],
			["Asking you questions.", "That's not a bad habit. That's the best one you've got."]]],
		["Ask me something. Anything. I'll answer. Tonight only, so don't waste it.", [
			["Are you happy?", "...Yeah. Annoyingly. Don't tell anyone, it ruins my look."],
			["Is Clem your real name?", "That's the real one. The others were for work. This one's for you."],
			["Why a bar?", "People tell a barkeep the truth. I wanted somewhere the truth came to me, for once."]]],
		["Ever think about where we'd be if you hadn't sat at my counter that first night?", [
			["Somewhere duller.", "Much duller. You'd be talking to Nero. Shudder."],
			["I'd have found you anyway.", "Bold. Correct. One mark."],
			["Asleep, probably.", "Ha. Go on, then. Sleep. I'll keep watch. Old habit."]]],
		["Tell me something you've never told anyone. Small counts.", [
			["I'm scared of moths.", "MOTHS? Oh, I'm keeping this forever. ...I'll keep the moths off you."],
			["I like being looked after.", "...Yeah. Me too. Keep that between us."],
			["I don't want this to end.", "Then it doesn't. Not tonight. Tonight's mine, and I say it keeps going."]]],
		["If I stopped joking for a minute, would you still know it was me?", [
			["Yes.", "...Okay. Then just a minute. Shh. ...That was me."],
			["Joke anyway.", "No. Not this time. ...Fine. One. Later. Shh."],
			["I'd know your breathing.", "Spy talk. I love it. ...You'd be right, though."]]],
	],
	"mara": [
		["Are you asleep? I'm not! I'm trying! What do you do to fall asleep? Tell me your trick!", [
			["Count the waves.", "One... two... I'm on six and I'm WIDE awake. Keep counting with me."],
			["Lie still and breathe.", "Like this? ...Oh. Oh, that's working. Don't move."],
			["I don't. I watch you.", "Then I'll never sleep! ...Okay, a little. Watch me do it."]]],
		["Do you think Nadir would like you? He'd act tough first. Then he'd like you. That's how he does it.", [
			["I'll act tough back.", "HA! You'd lose! He's very tough! ...He'd love that."],
			["I'll write to him.", "In two straight lines? He'd frame it."],
			["I hope so.", "He will. I'll tell him you're still. He'll know what that means."]]],
		["What's on your list? Everyone has a list. Mine's THE LIST. What's on yours?", [
			["You.", "That's not a list, that's one thing! ...It's a very good one thing."],
			["Learn to sit still.", "I'll teach you! I'm getting good! Look! ...I'm getting okay."],
			["A sunrise with you.", "Tomorrow! I'll wake you! Loudly! Gently loudly!"]]],
		["Can I tell you a secret? Sometimes being loud is easier than being still. Is that silly?", [
			["Not silly.", "Okay. Then I'll be still with you. It's easier with you."],
			["Be loud, then.", "...Not tonight. Tonight I want to be quiet. With you. Is that okay?"],
			["I like both.", "You like BOTH? Even loud me? ...Even loud me. Okay."]]],
		["How long have we been lying here? Guess!", [
			["Twenty-one minutes.", "...How did you know? That's my record. We broke it together."],
			["A minute.", "LONGER. I counted! Okay, I lost count. That means it was long."],
			["Not long enough.", "...Then stay longer. I'll be so still. You'll see."]]],
	],
	"charlotte": [
		["Are you awake? Don't answer if you're asleep. ...You answered. Can I ask something? What's the first thing you were ever bad at?", [
			["Tying my shoes.", "Hmph. I'm going to picture tiny you with laces everywhere. Forever. That's mine now."],
			["Talking to people I like.", "...You're doing fine at it. I'd know. I'm the person."],
			["I'm still finding out.", "Good answer. Keep a jar. I'll lend you a label."]]],
		["Is it warm enough? I can make it warmer. A little. I won't. ...Unless you want me to.", [
			["It's perfect.", "It is, isn't it. I didn't do anything. That's the nice part."],
			["A little warmer.", "Just a little. There. Teacup size. Don't tell Friedrich I'm using it on blankets."],
			["You're warm enough.", "Stop it. ...Say it again, slower. I'm making a note."]]],
		["Do you think I should take the post? At the academy. You can say no. You can say yes. Just say something.", [
			["Take it, and come home after.", "That's what I wrote. In the reply. You read my mind. Witches are meant to do that, not you."],
			["Only if you want it.", "I want it a bit. I want this more. I'm allowed to want both, aren't I."],
			["I'll visit you there.", "In the little room? With the robe? ...You'd laugh at the robe. Come and laugh at the robe."]]],
		["What do you think the match is for? Really. Not the joke.", [
			["So nobody says it first.", "...Yes. You listened. Nobody listens to that part."],
			["So you've got something to hold.", "Hm. That too. It's very good for holding. It's holding nothing right now. My hand is busy."],
			["It's just yours.", "It's just mine. Like a scar, but nicer. You can hold it tomorrow. Carefully."]]],
		["Say something boring. I want to fall asleep to something boring that you said.", [
			["The pier has forty-two boards.", "Forty-two. You counted. ...That's not boring, that's sweet. Try again. No. Don't. Stay."],
			["Barley is a cereal grain.", "Mm. Tell me more about barley. ...I'm asleep. I'm not. Keep going."],
			["I like you.", "That's not boring. That's the opposite of boring. Now I'm awake. Thanks a lot."]]],
	],
}


## Tonight's talk: on odd nights, the next one she hasn't had. night = this night's number (1 = the first).
static func talk_for(save: Dictionary, id: String, night: int) -> Dictionary:
	if not TALKS.has(id) or night < 1 or night % 2 == 0:
		return {}
	var k := (night - 1) / 2
	if k >= (TALKS[id] as Array).size():
		return {}
	var seen_all: Dictionary = save.get("pillow_seen", {})
	var seen: Array = seen_all.get(id, [])
	if seen.has(k):
		return {}
	seen.append(k)
	seen_all[id] = seen
	save["pillow_seen"] = seen_all
	return {"k": k, "ask": TALKS[id][k][0], "answers": TALKS[id][k][1]}


static func make(talk: Dictionary, who_id: String, opts := {}) -> Control:
	var p: Control = load("res://scripts/features/pillow.gd").new()
	p.talk = talk
	p.who_id = who_id
	p.text_scale = float(opts.get("text_scale", 1.0))
	p.panel = bool(opts.get("panel", false))
	p.go_label = String(opts.get("go", "Sleep"))
	if opts.has("her_color"):
		p.her_color = opts.her_color
	return p


# --- Screen: the dark room, the window's moonlight, her words, yours -------------------------------

var talk: Dictionary = {}
var who_id := ""
var text_scale := 1.0
var panel := false          # as a panel over a picture (door night start/end talks) instead of the dark room
var go_label := "Sleep"
var her_color := Color(0, 0, 0, 0)
var _box: VBoxContainer
var _t := 0.0
var f_body: Font = preload("res://assets/fonts/Nunito.ttf")
var f_hand: Font = preload("res://assets/fonts/Caveat.ttf")


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_box = VBoxContainer.new()
	_box.position = Vector2(290, 440 if panel else 230)
	_box.custom_minimum_size = Vector2(700, 0)
	_box.add_theme_constant_override("separation", 14)
	add_child(_box)
	_say(String(talk.ask), true)
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.name = "Answers"
	_box.add_child(row)
	for a in talk.answers:
		row.add_child(_choice(String(a[0]), String(a[1])))
	var skip := _plain("Skip" if panel else go_label, _done, 15)
	skip.position = Vector2(1160, 670 if panel else 24)
	add_child(skip)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	if panel:   # the picture stays; a soft dark rise from the bottom carries the words
		var c0 := Color(0.05, 0.02, 0.06, 0.0)
		var c1 := Color(0.05, 0.02, 0.06, 0.62)
		var c2 := Color(0.05, 0.02, 0.06, 0.9)
		draw_polygon(PackedVector2Array([Vector2(0, 280), Vector2(1280, 280), Vector2(1280, 430), Vector2(0, 430)]),
			PackedColorArray([c0, c0, c1, c1]))
		draw_polygon(PackedVector2Array([Vector2(0, 430), Vector2(1280, 430), Vector2(1280, 720), Vector2(0, 720)]),
			PackedColorArray([c1, c1, c2, c2]))
		return
	draw_rect(Rect2(0, 0, 1280, 720), Color("#07060d"))
	# moonlight through the window, very faint, breathing
	var a := 0.08 + 0.015 * sin(_t * 0.7)
	for i in 5:
		draw_rect(Rect2(1010 - i * 16, 70 - i * 8, 150 + i * 32, 210 + i * 16), Color(0.55, 0.6, 0.85, a / (i + 1.5)))
	draw_rect(Rect2(1082, 70, 6, 210), Color(0.03, 0.03, 0.07, 0.6))
	draw_rect(Rect2(1010, 172, 150, 6), Color(0.03, 0.03, 0.07, 0.6))


func _col() -> Color:
	if her_color.a > 0.0:
		return her_color
	return Color(D.CAST[who_id].color).lightened(0.35) if D.CAST.has(who_id) else Color("#f5e9d4")


func _say(t: String, hers: bool) -> void:
	var l := Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(700, 0)
	l.add_theme_font_override("font", f_hand)
	l.add_theme_font_size_override("font_size", int(round((30 if hers else 26) * text_scale)))
	l.add_theme_color_override("font_color", _col() if hers else Color(0.85, 0.84, 0.92))
	if not hers:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if panel:   # a soft dark edge so the words read over the picture
		l.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.06, 0.55))
		l.add_theme_constant_override("outline_size", 6)
	l.modulate.a = 0.0
	_box.add_child(l)
	create_tween().tween_property(l, "modulate:a", 1.0, 0.9)


func _plain(t: String, cb: Callable, size := 18) -> Button:
	var b := Button.new()
	b.text = t
	b.flat = true
	b.add_theme_font_override("font", f_body)
	b.add_theme_font_size_override("font_size", int(round(size * text_scale)))
	for k in ["font_color", "font_focus_color"]:
		b.add_theme_color_override(k, Color(0.78, 0.76, 0.88))
	b.add_theme_color_override("font_hover_color", Color(1, 0.92, 0.95))
	b.pressed.connect(cb)
	return b


func _choice(mine: String, hers: String) -> Button:
	var b := _plain("“%s”" % mine, func(): _answer(mine, hers), 20)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	return b


func _answer(mine: String, hers: String) -> void:
	var row := _box.get_node_or_null("Answers")
	if row:
		row.queue_free()
	_say(mine, false)
	await get_tree().create_timer(1.1).timeout
	if not is_inside_tree():
		return
	_say(hers, true)
	await get_tree().create_timer(1.0).timeout
	if not is_inside_tree():
		return
	var go := _plain(go_label, _done, 20)
	go.name = "SleepNow"
	_box.add_child(go)
	go.grab_focus()


func _done() -> void:
	finished.emit()
