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

## Which way each 1-2 heart choice leans. Feeds the morning-after coda.
const TONES := {
	"Those are the same bet": "playful",
	"Deal me in": "bold",
	"What did you want, back then?": "tender",
	"Is that why you became a priest?": "tender",
	"Then confess something. I'm listening": "bold",
	"Do you want to?": "tender",
	"I like the boy. Tell him I said so": "tender",
	"Both are nice": "playful",
	"Kiss his cheek. Sixty percent he didn't see it coming": "bold",
	"Is that bad?": "playful",
	"Put your hand in his. 'Bet on me'": "bold",
	"What would you bet?": "playful",
	"Ring his bell. 'Sure thing'": "playful",
	"Did you let me win?": "playful",
	"Kiss him instead of answering": "bold",
	"Yes. You're allowed to ask a sure thing": "tender",
	"Sit next to him. Lean on his shoulder": "tender",
	"Maybe the system's working fine": "tender",
	"Me too. We can be scared together": "tender",
	"Then don't look at your cards. Look at me": "bold",
	"Rule four: you kiss me good morning": "bold",
	"What do I have to give up?": "playful",
}

## The last evening, when the hearts didn't add up to "Stay a while?".
const FRIENDS := {"title": "Good company", "steps": [
	["n", "The last night of shore leave. Halcyon shore, two moons, and Martin sitting on an upturned crate he has very clearly carried down from the Dock himself."],
	["s", "bright", "I brought the deck, a flask of barley tea, and a crate. The crate was a mistake. It's heavier than my sins."],
	["s", "neutral", "I haven't had shore leave like this in twenty years. No confessions. Nobody kneeling. Just sand in places I'll be finding until spring."],
	["y", "Was it a good one?"],
	["s", "bright", "The best. I've done the maths. You're most of the reason, {name}."],
	["s", "flustered", "I'll be honest, since I spent twenty years asking everyone else to be. I wondered if this might turn into something else. I counted the odds. They kept coming out friends. Very good friends. The surest kind."],
	["c", [
		["Friends. The best kind of sure thing", 1, [
			["s", "bright", "There it is. You've stolen my line again. I'm going to have to start charging."]]],
		["I wondered too. I think this is right", 1, [
			["s", "neutral", "Me too. It doesn't feel like losing a hand. It feels like being dealt in for good."]]],
		["Did you count it twice?", 0, [
			["s", "flustered", "Three times. Then I asked the Pigeon. The Pigeon walked off, which I took as a yes."]]]]],
	["s", "neutral", "Do you know what you did? Every week you asked me something and then actually waited for the answer. Twenty years hearing everyone, and you're the first person who heard me back."],
	["s", "flustered", "That's worth more than any hand I've ever won. I'm keeping it. Like a card up my sleeve, only honest."],
	["n", "He deals two hands on the crate by moonlight. You play until the tide comes in and steals a corner of the crate. He wins. He looks a little sorry about it. You both laugh anyway."],
	["s", "bright", "Card night. Galley. Thursdays. Standing invitation for life. Now that is a sure thing."],
	["n", "Back on board, the Interstellar Pigeon is waiting by the airlock. It inspects you both, finds nothing worth gossiping about, and leaves in visible disappointment."],
	["s", "bright", "Look at that. Even the Pigeon thinks we're boring. Best review I've had all year."],
]}
const FRIENDS_NAME := "Dealt In For Good"

## Kissed him goodnight at the door instead of staying.
const NOT_YET := "Next Week, Sure Thing"

## The morning after, flavoured by how you played him all along. Follows the finale's "after".
const CODAS := {
	"tender": {"name": "The Surest Thing", "steps": [
		["n", "Breakfast does not happen yet. He lies back down instead, as if a higher authority has ruled on it, and finds your hand under the blanket."],
		["s", "dozing", "Five more minutes. I'm not counting them. I want that on the record."],
		["n", "His thumb moves over your knuckles, slow, like he's learning them by heart. Twenty years of keeping everyone's secrets, and he's telling you one without a word."],
		["s", "neutral", "I used to lie awake doing sums. What I owed, what I'd won, who'd lose next. Last night I just listened to you breathe. It's the quietest my head has been since I was a boy behind a card table."],
		["y", "Stay quiet with me, then."],
		["s", "flustered", "I'll try. I'm terrible at quiet. ...Next shore leave I want a whole week of this. The beach, the two moons, no deck. Well. A small deck. For emergencies."],
		["s", "bright", "That's a promise, not a bet. I don't need odds for you. I just need you to keep turning up. You will. I know you will."],
		["n", "Somewhere down the corridor the Pigeon coos once, disapprovingly. Neither of you moves. Breakfast can wait."]]},
	"bold": {"name": "Double or Nothing", "steps": [
		["n", "You take him by the collar before he can get up. The good collar. It's had quite a night already."],
		["s", "flustered", "Ah. Right. Breakfast is... postponed. Indefinitely. By popular vote."],
		["s", "bright", "Double or nothing, then. If I lose count again, we stay here all morning. If I don't, we stay here all morning."],
		["y", "Those are the same bet."],
		["s", "flustered", "I know. I only bet on sure things."],
		["n", "At some point the brass bell gets knocked off the shelf. It rings once, very loudly, and nobody goes to pick it up for quite a while."],
		["s", "dozing", "Next shore leave I'm booking the cabin on the beach. The one with a lock. And a sign on the door: 'Do not disturb. Odds in progress.'"],
		["n", "Breakfast, when it finally happens, is at lunchtime. He blesses it very briefly. He's starving, and he can't stop smiling at you over the eggs."]]},
	"playful": {"name": "House Always Wins", "steps": [
		["n", "He gets as far as sitting up, then reaches under your pillow and pulls out the four of hearts. He holds it up like evidence."],
		["s", "bright", "Four of hearts. Your side. For the record, I have never once cheated with this card. Last night I wasn't even playing."],
		["y", "That's exactly what a cheat would say."],
		["s", "flustered", "It is! I know! I taught the class. ...I'm keeping it. As evidence. Against myself."],
		["n", "You end up picking cards out of the blanket and out of each other's hair, laughing too hard to sort them. He finds the queen of hearts behind your ear and presents it with a bow, which is difficult lying down."],
		["s", "bright", "Next shore leave: card night on the beach. You, me, two moons, no Mara, no bun. Loser buys the drinks. I'll lose on purpose. Don't tell anyone."],
		["n", "A sharp tap at the door. Martin opens it a crack. The Interstellar Pigeon looks past him at the cards on the floor, at you, at him, and walks away with enormous disdain."],
		["s", "bright", "Judged by the mascot. Worth it. The house always wins, {name}. And for once, I think I'm the house."]]},
}

## Needs shown on his card. The first two are shared by everyone; the last two are his.
const NEEDS := [
	{"key": "rest", "label": "Rest", "shared": true, "blurb": "Sleep that isn't spent doing sums in the dark."},
	{"key": "closeness", "label": "Closeness", "shared": true, "blurb": "A hand in his that he didn't have to win."},
	{"key": "quiet", "label": "Quiet", "shared": false, "blurb": "An hour where nobody kneels, confesses or asks him for odds."},
	{"key": "flock", "label": "Flock", "shared": false, "blurb": "His people looked after: bell rung, sermon written, Wilhelm reassured."},
]

## Evening care scenes. "help" raises quiet and flock; "rest" sends him to bed and you home early.
const CARE := {
	"help": {"title": "Sermon by lamplight", "steps": [
		["n", "Martin's cabin. One lamp, a pile of crossed-out sermon drafts, and the brass bell wearing a sock so it stops ringing every time he knocks the desk."],
		["s", "flustered", "Nine o'clock service tomorrow and all I've got is 'Be nice. Amen.' It's accurate. It's not twenty minutes."],
		["y", "Give me a stack. I'll sort them while you write."],
		["n", "You sort. Keep, maybe, absolutely not. One draft is just a list of who owes him a bun. Another is a sermon on honesty with three card tricks written in the margin."],
		["c", [
			["Read the bun list out loud, very solemnly", 1, [
				["s", "bright", "That's not scripture. That's accounting. ...Although Mara does owe me four. Amen."]]],
			["Hold up the honesty one. 'This. Minus the card tricks'", 1, [
				["s", "flustered", "You'd cut my best material. ...You're right. You're always right on Thursdays. It's unsettling."]]],
			["Just rub his shoulders while he writes", 0, [
				["n", "He stops writing entirely for a full minute. Then he writes one very good sentence."],
				["s", "flustered", "That one was yours. I'm crediting you as 'a parishioner'. A very distracting parishioner."]]]]],
		["n", "Half an hour later there is a sermon, a tidy desk, and a note for Wilhelm that says 'Yes, you can still sit at the front. No, you're not too big.'"],
		["s", "neutral", "Do you know what's strange? I wasn't counting anything just now. Not pages, not minutes. Just you, turning them over."],
		["s", "bright", "Sure thing, {name}. That's tomorrow's sermon. It's about you, mostly. Nobody will notice. Wilhelm will notice."]]},
	"rest": {"title": "House rules: sit", "steps": [
		["n", "The galley, late. Martin is shuffling the same deck for the fourth time without dealing it. His eyes are doing that slow, heavy blink."],
		["s", "neutral", "Three confessions, two baptisms of a very wet engine, and Charlotte wanted a blessing for her new boots. I'm fine. I'm wide awake. Look at my eyes."],
		["y", "I'm looking. They're closing."],
		["n", "You put a mug of barley tea in front of him and gently take the deck out of his hands. He lets you. That's how you know."],
		["c", [
			["'House rule: no cards after ten. Sit'", 1, [
				["s", "flustered", "You can't make house rules. ...You can, actually. I said you could. I regret nothing. I'm sitting."]]],
			["'I'll ring the bell for tomorrow's service. You sleep in'", 1, [
				["s", "bright", "You'd ring my bell? In public? That's practically a proposal. ...Thank you. Truly."]]],
			["Sit beside him and let him lean on you", 0, [
				["n", "He tips sideways onto your shoulder like a card falling off the table. He's warm, and he's out of jokes."],
				["s", "dozing", "Just a minute. Don't count it."]]]]],
		["s", "dozing", "You're very bossy when you're kind. It's my favourite thing. Don't tell anyone. I'll be ruined."],
		["n", "You walk him to his cabin door. He leans on the frame and tries to look like a man who'd stay up another hour. He fails beautifully."],
		["s", "flustered", "Going home early? On purpose? For me? ...The odds of me dreaming about you just went up to roughly a hundred percent. Goodnight, {name}."]]},
}

## When you both decide to stay the night. Repeatable.
const ASK_NIGHT := [
	["n", "His cabin door. He has his hand on it, not opening it, and he's very obviously working something out."],
	["s", "flustered", "I've done the maths on asking you in. The odds are excellent. My hands didn't get the memo."],
	["y", "Ask anyway. You only bet on sure things."],
	["s", "flustered", "Right. Yes. Stay? ...Stay. I'll take the hat off. I'll take the bell off the shelf so it doesn't ring at the wrong moment. Again."],
	["n", "He holds the door, then holds your hand, then forgets the door entirely. It closes on its own. Neither of you checks if it latched."],
]

## Morning-after vignettes for repeated nights.
const NIGHTS := [
	[
		["n", "Morning. Martin is lying on his back, very awake, looking at the ceiling with the expression of a man doing sums."],
		["s", "dozing", "I've been counting your breaths. Lost track at forty. Started again. Lost track at forty. You do something at forty. I won't say what. It's adorable."],
		["s", "bright", "Nine o'clock service. I'm going to be late, and I'm going to bless everyone extremely warmly, and Wilhelm is going to know why."],
	],
	[
		["n", "You wake to the soft slap of cards. Martin is sitting on the end of the bunk in yesterday's shirt, dealing solitaire on the blanket over your knees."],
		["s", "bright", "Don't move. You're the table. Best table I've ever had. Warm, patient, occasionally steals the king."],
		["y", "I'm not stealing it. It's just near my hand."],
		["s", "flustered", "That's how it starts. That's exactly how it started for me. ...Keep it. Kiss me first, then keep it."],
	],
	[
		["n", "The brass bell is on the pillow between you. Nobody remembers putting it there. Martin is holding it very carefully so it won't ring."],
		["s", "dozing", "If I put it down it rings, and if it rings the whole corridor thinks it's Sunday. So I'm just going to hold it. Forever. Here. With you."],
		["n", "A tap at the door. The Interstellar Pigeon. It looks at the bell, at you, at Martin, and leaves before anyone has to say anything."],
		["s", "flustered", "That's the second time this month. I think it's taking notes. I think the notes are good."],
	],
]

## Why tonight isn't the night, by whichever need is lowest (or hearts too few).
const NOT_TONIGHT := {
	"rest": "He yawns mid-sentence, mid-joke and mid-kiss. 'I'd fall asleep on you. Lovingly, but asleep. Next time, when I can stay awake for it.'",
	"closeness": "'I'd like to ask you in. I'd like to hold your hand for a whole evening first, though. I've missed it. Odd thing to miss so much.'",
	"quiet": "His head is still full of other people's confessions. 'Tonight I'd bring a crowd in with us. Let me empty the room first. Then it's just you.'",
	"flock": "'Wilhelm's waiting on a blessing and there's no sermon written. If I stay with you I'll worry about them. I want to only think about you.'",
	"hearts": "'I like you. A lot. But I've only seen half your cards and you've seen fewer of mine. Let's play a few more hands first. Sure thing.'",
}
