extends RefCounted

const DATES := [
	{"title": "Beginner's luck", "steps": [
		["n", "The galley, after hours. Martin has cleared the big table, laid out one deck, and placed his brass bell beside it like a referee."],
		["s", "bright", "Tonight I teach you to count cards. Purely academic. The Order of the Open Ear does not endorse taking money off anyone."],
		["s", "neutral", "Stakes: loser makes breakfast. Tomorrow. For both of us. And the loser has to wrestle Mara for the last bun."],
		["y", "You've never lost that bun fight, have you?"],
		["s", "flustered", "I've never entered it. Mara looks at you while she chews. It's spiritually upsetting."],
		["n", "He explains. Low cards, plus one. High cards, minus one. Keep the number in your head and your face very still. You nod. You count. Twenty minutes later you are winning, quite badly for him."],
		["c", [
			["Ring his bell. 'Sure thing'", 2, [
				["n", "The bell chimes across the empty galley. He stares at it like it's betrayed him personally."],
				["s", "flustered", "That's my bell. That's my line. You've stolen my whole personality in one evening and I've never been happier."]]],
			["Did you let me win?", 1, [
				["s", "bright", "I would never. ...I would, normally. Tonight I genuinely tried. You're terrifying. Do it again."]]],
			["Beginner's luck", 0, [
				["s", "neutral", "There's no such thing. There's only counting. You counted. I'm choosing to be proud instead of devastated."]]]]],
		["s", "neutral", "Thirty years I've been reading tables. My father could clear a room with one look. And {name} just sat down and ate my lunch."],
		["n", "The Interstellar Pigeon lands on the table, knocks the discard pile onto the floor, and leaves with total dignity. Martin doesn't even look at the mess. He's looking at you."],
		["s", "flustered", "I've worked out the odds of something. I'd like to stop working them out and just ask. May I kiss you?"],
		["c", [
			["Kiss him instead of answering", 2, [
				["n", "He goes perfectly still, the way he does before a big hand, and then not still at all. When you pull back he has lost his count entirely."],
				["s", "flustered", "...What was the number. There was a number. I had it a second ago."]]],
			["Yes. You're allowed to ask a sure thing", 2, [
				["n", "He kisses you carefully, like he's laying down a card he's been holding all night. His hand finds yours on the table and stays there."],
				["s", "bright", "Sure thing. I'll be insufferable about it. Fair warning."]]],
			["Slowly. You still owe me breakfast", 0, [
				["s", "bright", "Slowly. Absolutely. I'm a patient man. I'll make eggs. I'll make them slowly too."]]]]],
		["s", "bright", "Eggs at eight. I'll even bless them. Don't tell Mara about the bun. She'll want a rematch."]]},
	{"title": "All in", "steps": [
		["n", "The Dock, late. Martin is sitting on a crate with his deck in his hands and not shuffling it. That's new."],
		["s", "neutral", "I came down here to count things. Crates, mostly. Thirty-one. Nets: nine. Forklifts: one, very judgmental."],
		["y", "And what didn't add up?"],
		["s", "flustered", "Me. I keep doing the sums and getting you. Every time. It's a terrible system. I'd fail myself."],
		["c", [
			["Sit next to him. Lean on his shoulder", 2, [
				["n", "He lets out a breath he's clearly been holding since the galley. His head tips against yours."],
				["s", "flustered", "That helps. That's unfair how much that helps."]]],
			["Maybe the system's working fine", 1, [
				["s", "bright", "Spoken like someone who's never had to explain it to Captain Nero. He asked why I was smiling at the cargo manifest."]]],
			["Try counting something else", 0, [
				["s", "neutral", "I did. The stars. Got to two hundred and then I wanted to show you one. Useless."]]]]],
		["s", "neutral", "I only bet on sure things. My whole life. Even the priesthood was a safe seat. Warm room, everyone has to be nice to you."],
		["s", "flustered", "And now I'm all in. On you. No odds, no edge, nothing up my sleeve. And it scares me a little. In a good way. Mostly good."],
		["c", [
			["Me too. We can be scared together", 2, [
				["s", "flustered", "Together. Right. Two scared people is just a club. We'll need snacks. ...I have snacks."]]],
			["Then don't look at your cards. Look at me", 1, [
				["s", "bright", "Oh, that's good. That's a line. I'm stealing it for a sermon. I'll credit you as 'a parishioner'."]]],
			["You can always fold", 0, [
				["s", "neutral", "I could. I won't. That's the whole frightening part, you see."]]]]],
		["n", "He puts the deck away in his coat and takes your hand instead, palm to palm, like he's checking it's real."],
		["s", "neutral", "I'd like to ask you something. Not tonight. I need a few days to rehearse it in a mirror and get it horribly wrong."],
		["s", "bright", "Next week. My cabin. One lamp. I'll wear the good collar. That's all the hints you get."]]},
]

const EPILOGUE := {"title": "House rules", "steps": [
	["n", "Weeks later. Martin's cabin is now somehow also yours. There is a second mug, a second pillow, and a framed four of hearts above the bunk."],
	["s", "dozing", "Morning. I've decided we're not getting up. I've done the maths. Staying here wins by a mile."],
	["y", "You have a service at nine."],
	["s", "dozing", "I'll ring the bell from here. The faithful will hear it in their hearts. Mostly Wilhelm. He's very faithful."],
	["n", "He drapes an arm over you, then remembers something and sits up, hair flattened on one side, very serious."],
	["s", "bright", "New house rules. One: you deal on Thursdays. Two: no counting cards at Aria's table, she cries. Three: you get the warm side of the bunk forever."],
	["c", [
		["Rule four: you kiss me good morning", 2, [
			["n", "He does, with enormous ceremony, and then once more for luck, which he claims not to believe in."],
			["s", "flustered", "Ratified. Unanimously. The Order of the Open Ear has never passed a better motion."]]],
		["What do I have to give up?", 1, [
			["s", "bright", "Your dignity at breakfast. I sing in the galley now. Charlotte says it's a hate crime. I say it's joy."]]],
		["I'll need that in writing", 0, [
			["s", "neutral", "Already done. It's on the back of a napkin. The Pigeon is sitting on it. Good luck."]]]]],
	["s", "neutral", "Do you know what I counted this morning? Nothing. I just lay here and looked at you. First time in my life the number didn't matter."],
	["s", "flustered", "That's soppy. Strike it from the record. ...Actually, leave it. Sure thing."],
	["n", "At nine, the bell rings from the bunk. Faintly. Somewhere down the corridor, Wilhelm stands up anyway."]]}

const NOTES_NEW := [
	"Breakfast is on me, as agreed. Eggs: four. Times I've replayed the kiss: I stopped counting. Mara knows about the bun. Run. — M.",
	"Thirty-one crates, nine nets, one forklift, and you. I recounted twice. You're still the only part that matters. Next week. Good collar. — M.",
	"Left for the nine o'clock. Warm side is yours, tea's on the shelf, and the Pigeon has eaten the house rules. We'll write new ones tonight. — M.",
]
