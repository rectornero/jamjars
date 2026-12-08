extends RefCounted
## Things close to them (Nero, 7 Dec 22:23 UTC): touch something near the person and it opens a short talk with
## personal things and a secret memory. One thing per place; the game in their life place is their minigame, as before.
## Women first, as Nero asked; drafted from their own lines in the game (scripts/extra/<id>.gd, data.gd).
## Steps use the game's own form: ["n", text] narration, ["s", mood, text] them, ["y", text] you.
## Talks give no hearts and change no need: they are for knowing them. Seen talks are kept in save.keepsakes_seen.
## Owner: the warm UI thread.

const ITEMS := {
	"aria": {
		"life": {"name": "The guest book", "steps": [
			["n", "A fat guest book lies open on the front desk. The resort's, but she has taken it over. Every line is full."],
			["s", "neutral", "Four hundred names on a busy day. I write them all. Spelling checked twice, because a name is the first thing anyone gives you."],
			["y", "Is yours in there?"],
			["s", "flustered", "...No. You don't sign in to your own Hall, and here I'm behind the desk again. I've said welcome to everyone who ever walked through those doors."],
			["s", "neutral", "Nobody has ever said it to me. Which is fine. It's my job. It's a very good job."],
			["n", "She turns to a fresh page and, very small, at the bottom corner, writes 'Aria'. Then she closes the book quickly, as if it might object."]]},
		"together": {"name": "A chipped barley cup", "steps": [
			["n", "On the lobby counter, set apart from the resort's cups, there is one barley cup she brought from the ship with a chip out of the rim."],
			["s", "bright", "That's the first cup I ever poured on this ship. Day one. My hands were shaking so much I knocked it on the tap."],
			["s", "neutral", "I should throw it out. Guests notice a chip. But it's the cup that saw me before I knew what I was doing here."],
			["y", "Then it's the most important cup on the ship."],
			["s", "flustered", "Don't. I'll start giving it a name. ...I already have. It's called Tuesday. Please forget that."]]},
		"rest": {"name": "The apron on the door", "steps": [
			["n", "An apron hangs on the back of her door, inside out. You can just make out the letters through the cloth: KISS THE COOK."],
			["s", "flustered", "Wilhelm lent it to me for the first dinner I ever cooked. I turned it inside out so nobody would get ideas."],
			["s", "neutral", "I kept it because it was the first evening I was the one sitting down while somebody else cleared the plates. It felt illegal."],
			["y", "And it's still inside out."],
			["s", "flustered", "It's... staying inside out until I decide what it says. That's a policy. I have a lot of policies. This one is new."]]},
	},
	"matilda": {
		"life": {"name": "Star charts", "steps": [
			["n", "A roll of star charts sits on the lifeguard hut's bench. Every system has three small arrows pencilled at its edge."],
			["s", "neutral", "Exits. Three per system. Fastest way to anywhere that wasn't where I was. Seven years in the Empire's colours, you learn to plan the way out first."],
			["y", "And now?"],
			["s", "neutral", "Now I look at them and I don't count the arrows. I look at the stars. It's very inefficient."],
			["n", "She rubs out one arrow with her thumb. Just one. She doesn't comment on it, so neither do you."]]},
		"together": {"name": "A key on its own ring", "steps": [
			["n", "A small new key lies on the night desk, on a tiny ring of its own, next to the roster."],
			["s", "neutral", "Locker key. Nobody's ever had a key to anything of mine. In the Empire your locker was opened for inspection whether you liked it or not."],
			["s", "neutral", "So I keep that one in my pocket. Or on the desk where I can see it. Facing the door. Like me."],
			["y", "Who's it for?"],
			["s", "flustered", "Nobody. Yet. Don't look at it like that. Ask me again later and I'll pretend I didn't hear."]]},
		"rest": {"name": "A flat stone in a dish", "steps": [
			["n", "On the shelf by her bed, in a tin dish, there is a single flat grey stone."],
			["s", "bright", "Nine skips. Official. Then I didn't throw it again. One thing on this ship that stays put."],
			["s", "neutral", "My gran used to hum harbour songs over the washing. Seven years of night watch, I sang them to the fence so I'd stay awake. The fence knows all the verses."],
			["y", "Would you sing one now?"],
			["s", "flustered", "No. ...Maybe the first line. Don't look at me while I do it."],
			["n", "She sings it very low, eyes on the stone. It's a song about someone waiting at a harbour wall, and it ends before she wants it to."]]},
	},
	"clem": {
		"life": {"name": "The first letters down the board", "steps": [
			["n", "On the specials board behind the bar, the first letters of each line run down the left side. Tonight they spell nothing at all: T, B, S, F, O."],
			["s", "neutral", "Old habit. For three years those first letters spelled a report. Who drank with whom, which ship came in late. Somebody read the menu very carefully every week."],
			["s", "bright", "Now it spells whatever the specials start with. TBSFO. It's gibberish. It's the most beautiful gibberish I've ever written."],
			["y", "Did anyone ever notice?"],
			["s", "flustered", "One person. Laura. She ordered the soup, frowned at the board, and never said a word. She still frowns the same way. I owe her a drink forever."]]},
		"together": {"name": "A coaster with the sun crossed out", "steps": [
			["n", "Under her mug on the terrace rail is a coaster with a little sun drawn on it in ink, crossed out twice."],
			["s", "neutral", "Their sign. They gave me a silver pin with that sun on it. I don't wear it now. The coaster's for practice."],
			["y", "Practice at what?"],
			["s", "bright", "Crossing it out. First time my hand shook. Second time I gave it a moustache. Third time I'm going to put my drink on it and forget it's there."],
			["s", "flustered", "That's how you put something down. You stop noticing you put it down. ...Stop watching me notice."]]},
		"rest": {"name": "The curtain quilt", "steps": [
			["n", "Folded on the bench is a patchwork quilt sewn from heavy old curtains, deep red and plum, a dozen colours."],
			["s", "neutral", "The back rooms' curtains. They changed them every winter, because curtains hear things. I kept the old ones. Somebody had to."],
			["s", "bright", "I sewed them together on slow nights. Every square heard a secret. Now they keep each other warm and nobody's listening."],
			["y", "And the report you never sent?"],
			["s", "flustered", "...In the lining, where nobody can read it. One day I'll use it to light the stove in my own bar. Little sign over the door. Good end for a report."]]},
	},
	"delia": {
		"life": {"name": "The velvet case of nine forks", "steps": [
			["n", "On the potting bench lies a velvet case: nine forks in nine slots, and one slot worn deeper than the rest."],
			["s", "bright", "Nine. Just in case. In case of what, Mara asked. In case something goes flat, I said. She said it's a holiday. Things are allowed to go flat on holiday."],
			["y", "Why is one slot worn deeper?"],
			["s", "neutral", "That one's a low E. My father's travelling fork, not the hall's. He said a fork in your pocket is a friend who only knows one word."],
			["s", "flustered", "I haven't struck it since. I take it out and hold it, and I put it back. Don't tell the apprentices. They think I'm very sensible."]]},
		"together": {"name": "The apprentices' list", "steps": [
			["n", "A thick fold of paper sits on the fountain rim under a stone: fourteen pages, both sides, in six different hands."],
			["s", "bright", "The apprentices' list, for the holiday. Page one: rest. Page two: rest, underlined. Page nine is a drawing of me asleep. Very unflattering. Very accurate."],
			["y", "What's on page fourteen?"],
			["s", "neutral", "...'Let somebody else listen for a while.' Signed by all six. I read that one at night."],
			["s", "flustered", "I've been trying. You're the somebody. I hadn't told you that. Now I have."]]},
		"rest": {"name": "The little brass fork", "steps": [
			["n", "A little brass fork hangs on a ribbon by her bunk and turns slowly in the draught from the window."],
			["s", "neutral", "I tuned it to the Contrary's hum before we came ashore. A quarter-tone flat, the way she runs."],
			["s", "bright", "When I can't sleep in a strange room, I strike it, and it's the ship, and I'm home. That's silly. It's a very good silly."],
			["n", "She strikes it on her knee and holds it by your ear: a low, slightly wrong note, like a cat purring in another room."],
			["s", "flustered", "That's home. ...You're in it now. You were in it before I tuned it. I just hadn't noticed."]]},
	},
	"charlotte": {
		"life": {"name": "The scorched page", "steps": [
			["n", "Among the practice sheets on the furnace room bench, one page is scorched in a perfect circle, the middle burnt clean through."],
			["s", "neutral", "That's the first time the flame went where I told it. A circle. Exactly. Then it went through the desk."],
			["s", "bright", "Everyone saw the hole in the desk. Nobody saw the circle. I keep the page so somebody remembers the circle."],
			["y", "I'll remember the circle."],
			["s", "flustered", "...Good. Now you have to. That's how memory works, I've read about it."]]},
		"together": {"name": "Her beret", "steps": [
			["n", "Her beret hangs on the door handle, slightly singed at the brim."],
			["s", "neutral", "The academy said fire witches shouldn't wear wool. I said I'd wear it until it burned. It's been six years."],
			["s", "bright", "It's not a hat. It's an argument. I've won it every morning."],
			["y", "Can I try it on?"],
			["s", "flustered", "No. ...Yes. Stand still. You look ridiculous. Give it back. You look too good in it and I'm not having that."]]},
		"rest": {"name": "A bucket by the cushions", "steps": [
			["n", "A plain tin bucket of water stands beside the reading cushions."],
			["s", "flustered", "Don't laugh. When I was small I slept next to one. In case I dreamed hot. Twice I did. Once it was the curtains."],
			["s", "neutral", "I don't need it any more. Probably. My feelings leak as heat. Strong ones. The bucket's just a habit."],
			["y", "And lately?"],
			["s", "flustered", "Lately I've had to refill it twice a week. ...That's a fact, not a confession. Go away. Stay. You know what I mean."]]},
	},
	"mara": {
		"life": {"name": "Nadir's letters", "steps": [
			["n", "A stack of letters sits on the edge of the training mat, weighed down with a hand wrap. Each one is two straight lines long."],
			["s", "neutral", "My brother writes two lines a letter. Always two. Always straight. That's how you know he's all right."],
			["s", "bright", "Except this one. Look. He underlined 'glad'. Nadir doesn't underline. I've had it framed in my head for a month."],
			["y", "What were you glad about?"],
			["s", "flustered", "I told him I'd sat still for twenty minutes. He underlined it. That's the most anyone in my family has ever said."]]},
		"together": {"name": "THE LIST", "steps": [
			["n", "THE LIST is pinned by the gym door: a long sheet of things Mara likes, in big letters, in no order."],
			["s", "bright", "Pie. Rain on the hull. Sir the toaster. Gerald. Four sugars. People who ask first. You're on it, by the way."],
			["y", "Where?"],
			["s", "flustered", "Between Sir the toaster and the next thing. You'll have to budge up. It's a very good spot. Sir doesn't mind sharing."]]},
		"rest": {"name": "The bench", "steps": [
			["n", "The bench by the changing huts. She has already worn it smooth at one end where someone sits a lot."],
			["s", "neutral", "First time I sat still for twenty minutes was on a bench just like this, on the ship. I counted every second out loud. Wilhelm came in at minute twelve and sat with me without saying anything."],
			["s", "neutral", "That's the trick, it turns out. Not being still. Being still next to someone."],
			["y", "Twenty minutes, then?"],
			["n", "She shuffles over to make room. Neither of you counts. It is a long, quiet, good while."]]},
	},
}

## Where the thing sits in each kind of place, close to where they stand (1280 x 720).
const RECT := {
	"life": Rect2(856, 352, 150, 70),
	"together": Rect2(560, 300, 128, 66),
	"rest": Rect2(560, 250, 150, 66),
}


static func has(id: String) -> bool:
	return ITEMS.has(id)


static func item(id: String, scene: String) -> Dictionary:
	return ITEMS.get(id, {}).get(scene, {})
