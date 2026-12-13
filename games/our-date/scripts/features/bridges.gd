extends RefCounted
## Bridge lines (UX pass 10 Dec, story flow, option B of Nero's open card; built while the card waits).
## One handwritten line on the day card carries what just happened into the next part of the day:
##   morning card  <- last evening (who with, and how it went: date, night, game, or a good night at the door)
##   evening card  <- this morning's breakfast (who sat beside you)
## Only the five you can date (Aria, Delia, Clem, Mara, Charlotte) have lines; anyone else gets the plain card line.
## Pure: reads breakfast_last / breakfast_beside / breakfast_day, writes nothing.

const Breakfast := preload("res://scripts/features/breakfast.gd")

const MORNING := {
	"aria": {
		"date": ["Aria's clipboard has your name on it now", "Aria slept in. First time in years"],
		"night": ["Aria is smiling at the front desk", "Aria left the window open for the sea"],
		"game": ["Aria wants a rematch, in writing", "Aria has drawn up rules for next time"],
		"declined": ["Aria said good night at the door, and meant it"],
	},
	"delia": {
		"date": ["Delia is humming something new", "Delia says the ship sounds truer today"],
		"night": ["Delia hums under her breath all morning", "Delia's tuning fork turned up on your pillow"],
		"game": ["Delia is still counting the score, quietly", "Delia has tuned the dice. She says"],
		"declined": ["Delia rang one soft chime for good night"],
	},
	"clem": {
		"date": ["your name is still up on Clem's chalkboard", "Clem scored last night a ten. Out loud"],
		"night": ["Clem is wearing your jacket and won't give it back", "Clem winks at you over the coffee pot"],
		"game": ["Clem wants the rematch on the board", "Clem chalked the score by the hatch. She won"],
		"declined": ["Clem chalked 'next time' by the hatch"],
	},
	"mara": {
		"date": ["Mara has told everyone. Twice", "Mara is sitting still. Almost"],
		"night": ["Mara is trying very hard not to grin", "Mara wrote to her brother about you. Probably"],
		"game": ["Mara says she let you win. She didn't", "Mara wants two out of three"],
		"declined": ["Mara waved good night all the way down the hall"],
	},
	"charlotte": {
		"date": ["Charlotte's candle is still lit on her windowsill", "Charlotte says it was fine. She's humming"],
		"night": ["Charlotte burnt the toast and didn't mind at all", "the blankets are still warm. Charlotte's doing"],
		"game": ["Charlotte wants a rematch. She says the cards were damp", "Charlotte has a new label for her jar"],
		"declined": ["Charlotte lit the corridor lamp for you on the way out"],
	},
}

const EVENING := {
	"aria": ["Aria kept the seat beside you, and the jam", "Aria passed you the jam before you asked"],
	"delia": ["Delia tuned her cup to yours at breakfast", "Delia sat beside you and hummed the whole time"],
	"clem": ["Clem chalked your seat at breakfast", "Clem stole your toast at breakfast. Fair"],
	"mara": ["Mara saved you the last of the toast", "Mara sat beside you. Mostly still"],
	"charlotte": ["Charlotte kept your tea warm with one finger", "Charlotte sat beside you and only burnt one slice"],
}


## The morning card's line, or "" for the plain one. Only the evening that just ended counts.
static func morning(save: Dictionary) -> String:
	var last = save.get("breakfast_last", {})
	if not (last is Dictionary) or str(last.get("key", "")) != Breakfast.day_key(save):
		return ""
	var by: Dictionary = MORNING.get(str(last.get("id", "")), {})
	var pool: Array = by.get(str(last.get("kind", "")), by.get("date", [])) if not by.is_empty() else []
	if pool.is_empty():
		return ""
	return str(pool[int(save.get("evenings", 0)) % pool.size()])


## The evening card's line, or "": who sat beside you at this morning's breakfast.
static func evening(save: Dictionary) -> String:
	if str(save.get("breakfast_day", "")) != Breakfast.day_key(save):
		return ""
	var pool: Array = EVENING.get(str(save.get("breakfast_beside", "")), [])
	if pool.is_empty():
		return ""
	return str(pool[int(save.get("evenings", 0)) % pool.size()])
