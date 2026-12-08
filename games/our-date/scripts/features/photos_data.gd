extends RefCounted
## Photos they send: all the words. Logic in photos.gd; the art desk brief is art-requests/photos.md.
## Four a date, 32 in all. Each lands in the Moments album as "photo_<key>" with the picture
## res://assets/album/<id>_photo_<key>.png when the art desk has drawn it (else the album's placeholder card).
##
## when: what has to be true at the end of an evening with them (checked in order, at most one photo an evening):
##   {"after": n}                   the nth evening with them this shore leave, or later
##   {"after": n, "acts": [..]}     ...and tonight was one of these (help, rest, date, game, night)
##   {"moment": key}                the album has this moment with them this shore leave (first_kiss, anniversary...)
## title: the album card. caption: their line, in their voice. Nothing explicit: the hot-springs photos are
## shoulders-up selfies with steam and towels.

const PHOTOS := {
	"aria": [
		{"key": "far_pier", "title": "Aria's shoes, off", "when": {"after": 2},
			"caption": "Evidence. Shoes: off. Feet: on holiday. Don't tell the Hall."},
		{"key": "empty_desk", "title": "Aria's empty desk", "when": {"after": 3, "acts": ["help", "rest"]},
			"caption": "I cleared my desk. Look how empty it is. I'm frightened. Come and look at it with me."},
		{"key": "springs", "title": "Aria at the cedar bath", "when": {"moment": "first_kiss"},
			"caption": "Somebody else poured the tea and I let them. Wish you were here. Next time I'm asking for two cups."},
		{"key": "gulls", "title": "The gulls, seated", "when": {"after": 7},
			"caption": "They're still in the seating plan. The loud one's in your seat. I've told him it's temporary."},
	],
	"matilda": [
		{"key": "skips", "title": "Seven skips in the cove", "when": {"after": 2},
			"caption": "Seven skips. It's blurry because the stone was fast. Rematch."},
		{"key": "map", "title": "Matilda's map of the resort", "when": {"after": 3, "acts": ["help", "rest"]},
			"caption": "Updated. More stars than crosses now. One of them's you. Don't ask which. The one by the bench."},
		{"key": "springs", "title": "Matilda at the river pool", "when": {"moment": "first_kiss"},
			"caption": "Hot side. Four minutes, timed. Thinking about you isn't part of the timing. That's separate."},
		{"key": "deckchairs", "title": "Two deckchairs facing the sea", "when": {"after": 7},
			"caption": "Turned two round. Not to the path. To the sea. That's how sure I am about this place. And you."},
	],
	"wilhelm": [
		{"key": "sandcastle", "title": "Wilhelm's sandcastle", "when": {"after": 2},
			"caption": "It leans. It's listening. The spoon is structural."},
		{"key": "rowboat", "title": "The rowboat, afloat", "when": {"after": 3, "acts": ["help", "rest"]},
			"caption": "She floats! Took her out at first light. Your seat's the one at the back. It doesn't leak. Much."},
		{"key": "springs", "title": "Wilhelm at the barrel bath", "when": {"moment": "first_kiss"},
			"caption": "Fixed the tap. Then sat in the bath. In that order, I promise. The chamomile's for you, if you come up."},
		{"key": "two_cups", "title": "Two cups on the dock", "when": {"after": 7},
			"caption": "Made two out of habit. The habit's you now."},
	],
	"martin": [
		{"key": "seventh_wave", "title": "The seventh wave", "when": {"after": 2},
			"caption": "Seventh wave. Called it. I'd bet my collar on it, and I'm attached to my collar."},
		{"key": "losing_hand", "title": "A losing hand", "when": {"after": 3, "acts": ["help", "rest"]},
			"caption": "Lost to the waiters again. Nine games straight. My finest work."},
		{"key": "springs", "title": "Martin at the shrine pool", "when": {"moment": "first_kiss"},
			"caption": "Lit a candle and sat in the pool. Nobody watching but the candles, and they're discreet. Sure thing."},
		{"key": "three_shells", "title": "Three shells, overpaid for", "when": {"after": 7},
			"caption": "Paid eleven. Worth twelve. One's yours, one's mine, one's Nero's, and he can't have it yet."},
	],
	"clem": [
		{"key": "bar", "title": "Clem behind the resort bar", "when": {"after": 2},
			"caption": "Got the bar again. First drink's on the house. Not my house. Still on it."},
		{"key": "tokens", "title": "Four hundred and twelve tokens", "when": {"after": 3, "acts": ["help", "rest"]},
			"caption": "Counted them. All here. I used to count things for other people. These I counted for fun. That's new."},
		{"key": "springs", "title": "Clem at the old bathhouse", "when": {"moment": "first_kiss"},
			"caption": "Off the clock in a bathhouse. Strange. Good strange. One mark for the bath, two for whoever's reading this."},
		{"key": "board", "title": "The scoreboard, wiped", "when": {"after": 7},
			"caption": "Wiped the board. Wrote one name. Don't let it go to your head. It's gone to mine."},
	],
	"delia": [
		{"key": "fork_case", "title": "Nine forks on a beach towel", "when": {"after": 2},
			"caption": "I brought nine forks on holiday. Mara says that's eight too many. I say it's a very small orchestra."},
		{"key": "sand_score", "title": "A score in the sand", "when": {"after": 3, "acts": ["help", "rest"]},
			"caption": "Wrote the morning round out on the beach. The tide's playing it now. Slightly flat. I'm letting it."},
		{"key": "springs", "title": "Delia at the singing spring", "when": {"moment": "first_kiss"},
			"caption": "The spout over this pool hums an E. I'm humming the harmony. Come and be the third note."},
		{"key": "hat_nap", "title": "Delia's hat, over her face", "when": {"after": 7},
			"caption": "Evidence of a nap. Off duty, warden. Mara took it, I sent it. I look very peaceful. Don't get used to it."},
	],
	"charlotte": [
		{"key": "marshmallow", "title": "A gold marshmallow", "when": {"after": 2},
			"caption": "GOLD. Not on fire. Gold! Eat this photo."},
		{"key": "lanterns", "title": "Twenty-two lanterns", "when": {"after": 3, "acts": ["help", "rest"]},
			"caption": "Lit the whole hill. Nothing exploded. No exams were cancelled."},
		{"key": "springs", "title": "Charlotte in the mineral grotto", "when": {"moment": "first_kiss"},
			"caption": "It's warm on its own and I'm keeping it warm anyway. Small. On purpose. Thinking about you a medium amount. A large amount."},
		{"key": "toast", "title": "Toast, by agreement", "when": {"after": 7},
			"caption": "The toaster and I made you breakfast. I didn't help. That's the best thing I know how to make."},
	],
	"mara": [
		{"key": "letter", "title": "A letter to Nadir", "when": {"after": 2},
			"caption": "Wrote small this time! Nadir won't believe it, so here's proof."},
		{"key": "gerald", "title": "Gerald on holiday", "when": {"after": 3, "acts": ["help", "rest"]},
			"caption": "Gerald with his towel on. He's had a lovely day. He's mostly sand."},
		{"key": "springs", "title": "Mara at the waterfall pool", "when": {"moment": "first_kiss"},
			"caption": "Sat still under the waterfall for twenty minutes! Loud in here. Quietest I've ever been. You'd like it."},
		{"key": "crab", "title": "The crab, approving", "when": {"after": 7},
			"caption": "He says hello. He says you're acceptable. High praise. He's never said it to Charlotte."},
	],
}

## The line on the result card; %s = their name, then the photo's title.
const SENT := "%s sent you a photo: %s."
const LOOK := "Look at it"
const CLOSE := "Into the album"
