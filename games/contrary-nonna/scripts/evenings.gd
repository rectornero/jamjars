extends RefCounted
## The week at Nonna's: seven evenings, each with one twist. All open from the start (studio rule:
## everything easy to unlock); the week order is only a suggestion.

const EVENINGS := [
	{"id": "mon", "day": "Monday", "name": "Glasses on the dresser", "twist": "She left her glasses in the bedroom. Her eyebrow rises slowly tonight.", "attention": 0.6, "mistake": 0.15},
	{"id": "tue", "day": "Tuesday", "name": "Minestrone night", "twist": "A normal evening. Full stomach, sharp eyes.", "attention": 1.0, "mistake": 0.15},
	{"id": "wed", "day": "Wednesday", "name": "Cousin Teo is watching", "twist": "Teo sits behind you and sees your hand. Handing her an Ace or a Three is twice as loud.", "attention": 1.0, "mistake": 0.15, "watcher": 2.0},
	{"id": "thu", "day": "Thursday", "name": "The lucky cardigan", "twist": "She's wearing the lucky cardigan and plays her very best. Easier to lose, harder to fool.", "attention": 1.25, "mistake": 0.03},
	{"id": "fri", "day": "Friday", "name": "Shaky hands", "twist": "Her hands are tired tonight and she plays carelessly. Losing takes real work.", "attention": 0.9, "mistake": 0.4},
	{"id": "sat", "day": "Saturday", "name": "Signora Pia drops by", "twist": "Her neighbour is watching. Nonna wants to show off, and she's watching you closely.", "attention": 1.4, "mistake": 0.12},
	{"id": "sun", "day": "Sunday", "name": "Her birthday", "twist": "It's her birthday. A perfect evening means she ends with 64 points at most.", "attention": 1.15, "mistake": 0.15, "perfect_max": 64},
]


static func by_id(id: String) -> Dictionary:
	for e in EVENINGS:
		if e.id == id:
			return e
	return EVENINGS[0]
