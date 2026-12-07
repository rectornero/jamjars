extends RefCounted
## The week at Nonna's: seven evenings, each with one twist. All open from the start (studio rule:
## everything easy to unlock); the week order is only a suggestion.

const EVENINGS := [
	{"id": "mon", "day": "Monday", "name": "Glasses on the dresser", "twist": "She left her glasses in the bedroom. Her eyebrow rises slowly tonight.", "attention": 0.6, "mistake": 0.15},
	{"id": "tue", "day": "Tuesday", "name": "Minestrone night", "twist": "A normal evening. Full stomach, sharp eyes.", "attention": 1.0, "mistake": 0.15},
	{"id": "wed", "day": "Wednesday", "name": "Cousin Teo is watching", "twist": "Teo sits behind you and sees your hand. Handing her an Ace or a Three is twice as loud.", "attention": 1.0, "mistake": 0.15, "watcher": 2.0, "guest": "teo"},
	{"id": "thu", "day": "Thursday", "name": "The lucky cardigan", "twist": "She's wearing the lucky cardigan and plays her very best. Easier to lose, harder to fool.", "attention": 1.25, "mistake": 0.03},
	{"id": "fri", "day": "Friday", "name": "Shaky hands", "twist": "Her hands are tired tonight and she plays carelessly. Losing takes real work.", "attention": 0.9, "mistake": 0.4},
	{"id": "sat", "day": "Saturday", "name": "Signora Pia drops by", "twist": "Her neighbour is watching. Nonna wants to show off, and she's watching you closely.", "attention": 1.4, "mistake": 0.12, "guest": "pia"},
	{"id": "sun", "day": "Sunday", "name": "Her birthday", "twist": "It's her birthday. A perfect evening means she ends with 64 points at most.", "attention": 1.15, "mistake": 0.15, "perfect_max": 64},
]


## Week two: the family hears about card night. Same rules, new twists.
const WEEK_TWO := [
	{"id": "mon2", "day": "Monday", "name": "Zio Franco's stories", "twist": "Her brother Franco never stops talking. She forgets odd plays fast, but he spots every Ace.", "attention": 0.9, "mistake": 0.15, "forget": 3.0, "watcher": 1.4, "guest": "franco"},
	{"id": "tue2", "day": "Tuesday", "name": "The power cut", "twist": "Candlelight only. No hints on your cards, and she can't see much either.", "attention": 0.7, "mistake": 0.2, "no_hints": true},
	{"id": "wed2", "day": "Wednesday", "name": "Pia's bet", "twist": "She bet Pia she'd win by a lot. Perfect tonight means she ends with 70 to 76.", "attention": 1.1, "mistake": 0.15, "perfect_min": 70, "perfect_max": 76, "guest": "pia"},
	{"id": "thu2", "day": "Thursday", "name": "She heard about last week", "twist": "Someone told her you were going easy. Her eyebrow starts at 35%.", "attention": 1.0, "mistake": 0.15, "start_eyebrow": 35.0},
	{"id": "fri2", "day": "Friday", "name": "Zia Carla keeps score", "twist": "Carla the accountant writes down every point. Taking tricks calms Nonna less.", "attention": 1.15, "mistake": 0.12, "relief": 2.0, "guest": "carla"},
	{"id": "sat2", "day": "Saturday", "name": "Teo wants a rematch", "twist": "Teo is back, sure you cheated last time. He watches your hand even harder.", "attention": 1.0, "mistake": 0.15, "watcher": 2.6, "guest": "teo"},
	{"id": "sun2", "day": "Sunday", "name": "Lunch for twelve", "twist": "The whole family watches. A perfect evening means 64 points at most.", "attention": 1.3, "mistake": 0.15, "watcher": 1.5, "perfect_max": 64, "start_eyebrow": 10.0, "guest": "carla"},
]

const WEEKS := [EVENINGS, WEEK_TWO]


static func all() -> Array:
	return EVENINGS + WEEK_TWO


static func by_id(id: String) -> Dictionary:
	for e in all():
		if e.id == id:
			return e
	return EVENINGS[0]
