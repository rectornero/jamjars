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
	[
		["n", "The candle he lit last night has burned down to a coin of wax. Martin is watching it, one arm loose around you, his thumb moving slowly at your hip."],
		["s", "dozing", "I prayed last night. Afterwards. Not the proper kind. Just 'thank you', over and over, like a man who's forgotten every other word."],
		["s", "flustered", "You were so warm. I kept thinking I'd wake up in the chapel on the cold bench. Then you'd say my name and I'd be here again. ...Say it now? Just once. I like it best in the morning."],
	],
	[
		["n", "You wake because he's laughing, very softly, trying not to shake the bunk."],
		["s", "bright", "Sorry. Sorry. I just remembered you saying 'is this all right' in that serious voice, about everything, every single thing. Like I'm a sacrament."],
		["y", "Was it all right?"],
		["s", "flustered", "It was holy, {name}. I don't use that word loosely. I'm a professional. ...Come here. The service can start late. God's very patient. So am I. Mostly."],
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

## The "very special" conversation before each night together: 1st, 2nd, 3rd, then they cycle.
const ASKS := [
	[
		["n", "His cabin, one lamp. Martin has taken his hat off three times and put it back on twice. The deck sits on the desk, untouched, which is how you know it's serious."],
		["s", "flustered", "I'd like to confess something. Which is strange. I'm usually the one on the other side of the grille, nodding."],
		["y", "I'm listening. Take your time."],
		["s", "neutral", "I've wanted this since the galley. Since you counted my own cards back at me. My whole life I've only wanted things I could work the odds on, and I can't work these. My hands are shaking like a boy at his first table."],
		["c", [
			["Take his shaking hands in yours", 0, [
				["n", "You fold his hands between yours. They go still almost at once, as if they'd only been waiting to be held."],
				["s", "flustered", "Oh. That's a trick. All those years hearing confessions and nobody ever showed me that one."]]],
			["I'm nervous too. Mine are shaking as well", 0, [
				["s", "bright", "Are they? Good. Not good. Fair. Two pairs of shaking hands is a matched set. I can work with a matched set."]]],
			["Then don't count. Just tell me what you want", 0, [
				["s", "neutral", "You. Here. The lamp low and no reason for you to leave. That's it. That's the whole sum."]]]]],
		["s", "flustered", "So. Not a bet. Not a sure thing. Just a man asking. Stay with me tonight, {name}?"],
		["n", "You say yes. He laughs, mostly from relief, and hangs his hat on the hook like a man who won't need it again until morning."],
	],
	[
		["n", "The galley, after everyone's gone. Martin turns his brass bell over in his hands like a card he hasn't decided whether to play."],
		["s", "neutral", "Everyone thinks the Order gave me this at my ordination. Polished, blessed, very official. It didn't."],
		["y", "Then where did it come from?"],
		["s", "flustered", "I won it. I was twelve. A ship's chaplain sat down at my father's table and bet it against my whole week's pocket money. He lost. And instead of sulking, he laughed and said, 'Then you'd better learn to ring it properly.'"],
		["s", "bright", "So I did. Every morning, at his little chapel by the docks. I became a priest because of a bad bet. I've never told a soul. Not the abbot, not Captain Nero. Not even the Pigeon, and the Pigeon knows everything."],
		["c", [
			["Ring it, softly. 'Properly, like he said'", 0, [
				["n", "One small, clear note. He closes his eyes like he's twelve again and hearing it for the first time."],
				["s", "flustered", "Better than me. Don't tell the chaplain. Well. He'd be delighted, actually."]]],
			["Your secret's safe with me", 0, [
				["s", "neutral", "I know. That's why I told you. I've kept thousands of other people's. It's nice to finally hand one over."]]],
			["So I'm dating a card shark in a collar", 0, [
				["s", "bright", "Reformed card shark. Mostly reformed. Thursdays excepted."]]]]],
		["s", "flustered", "Now you're holding the only secret I own. I'd like you to keep it somewhere close tonight. ...Stay? I'd rather it didn't leave the room."],
		["n", "He wraps the bell in its sock so it won't ring, tucks it under one arm, and offers you the other. You take it, and the two of you walk to his cabin."],
	],
	[
		["n", "His cabin. Martin has the four of hearts in one hand and a stub of pencil in the other, and he's written something very small on the back of the card."],
		["s", "neutral", "I've said a few thousand blessings. Every one of them came out of a book. I wanted one that didn't. Just ours."],
		["y", "Read it to me?"],
		["s", "flustered", "'For the one across the table. May the deck be kind, the tea be warm, and may I never once count the nights.' ...It's short. Priests are usually terrible at short."],
		["s", "bright", "So here's the ritual, if you'll have it. Every night we're together, before the lamp goes out, I say it and you cut the deck. And here's the promise: I'll never count. Not the nights, not the odds, not anything."],
		["c", [
			["Cut the deck. 'Starting tonight'", 0, [
				["n", "You cut. The queen of hearts comes up. He laughs, delighted, like the deck has finally taken his side."],
				["s", "flustered", "I didn't touch it. I swear on the bell. The deck just knows."]]],
			["Then I promise something back", 0, [
				["y", "I'll always cut. Every night. Even when you fall asleep halfway through the blessing."],
				["s", "flustered", "Especially then. ...That's a vow, you know. I'm a professional. I noticed."]]],
			["Say it once more. Slowly", 0, [
				["s", "neutral", "'May the deck be kind, the tea be warm, and may I never once count the nights.' I'll say it as often as you like. That's rather the point."]]]]],
		["s", "dozing", "Then it's sealed. Stay, {name}. Tonight, and all the nights after it that I'm not counting."],
		["n", "He tucks the card under your pillow, turns the lamp down to a glow, and doesn't check the door. Everything he wants is already on this side of it."],
	],
]

## The "very special" conversations for nights 4 to 10. #10 is the question, and leads into the ending.
const ASKS_MORE := [
	[
		["n", "His cabin, late. Somewhere along the way you stopped asking. He puts the kettle on when you knock; you put the sock on the bell before you sit down."],
		["s", "bright", "I've been keeping a list. Not a tally, I promised. A list. Of you. You hum when you shuffle. You steal the left pillow and swear it was always yours. You say 'hm' right before you win."],
		["y", "You tap the deck twice before every deal. And you bless your tea before you drink it."],
		["c", [
			["You do. Since the galley. I love it", 0, [
				["s", "flustered", "Since the galley? I bless my tea? Oh no. Then I'll never stop. The tea and I have an understanding now."]]],
			["Bless mine too, then", 0, [
				["n", "He makes the smallest sign over your mug, completely solemn, and then ruins it by grinning."],
				["s", "bright", "There. Warm and holy. Drink it before the Pigeon wants one."]]]]],
		["s", "flustered", "I've spent my whole life noticing other people. Nobody ever kept a list of me before. I didn't know I'd been waiting for one."],
		["s", "dozing", "Stay tonight? You can have the left pillow. It was always yours. I've ruled on it."],
		["n", "You stay. He taps the deck twice, puts it away, and doesn't deal. The kettle clicks off on its own."],
	],
	[
		["n", "The galley after hours. Mara has left the last bun on a plate with a note: 'FOR THE TWO OF YOU. SPLIT IT. I'M WATCHING.' The Pigeon is also watching, from the top of the cupboard."],
		["s", "bright", "Half the ship speaks our language now. Charlotte said 'sure thing' to the engineer yesterday and then glared at me like I'd cursed her."],
		["y", "Wilhelm called me 'a parishioner' this morning. Very formally."],
		["c", [
			["Split the bun exactly in half. Count the crumbs", 0, [
				["s", "bright", "Thirty-one each. You did the counting, so my vow's intact. Most romantic arithmetic I've ever seen."]]],
			["Bribe the Pigeon with one crumb", 0, [
				["n", "The Pigeon takes the crumb, looks at you both for a long moment, and leaves. It promises nothing."],
				["s", "flustered", "That wasn't silence. That was a down payment. We'll be paying that bird for years."]]]]],
		["s", "neutral", "A priest belongs to the whole ship. That's the job, and I've never minded it. But I've never been one person's before. Out loud, where Mara can see. I'd like to stay that."],
		["s", "flustered", "Walk me home? And then don't walk home. Stay. ...Sure thing?"],
		["n", "Sure thing. You leave Mara a thank-you crumb on the plate and go to his cabin together."],
	],
	[
		["n", "After the nine o'clock service. You sat in the front row beside Wilhelm, who held your hymn sheet and sang very, very softly so as not to startle anyone."],
		["s", "flustered", "You came. Wilhelm told me after, very seriously, that you sang the wrong verse with total conviction. He's never respected anyone more."],
		["y", "Your turn tomorrow. You're coming to see where I spend my days."],
		["c", [
			["They already know all about you", 0, [
				["s", "flustered", "All about me? What's 'all'? Is the card counting in 'all'? ...It's in 'all'. Of course it is."]]],
			["Wear the good collar", 0, [
				["s", "bright", "The good collar, in daylight? They'll think I've come to bless the place. ...I might. Discreetly."]]]]],
		["s", "neutral", "I'll bring buns for everyone. I want them to like me. I want to be part of your days as well as your nights."],
		["n", "He takes the long way back, past the Dock and the galley, so the whole ship can see you together. At his door he doesn't ask. He just holds it open, and you stay."],
	],
	[
		["n", "His cabin, very late. Martin is lying awake on his back, and he hasn't said anything funny in ten whole minutes. That's how you know."],
		["s", "neutral", "Can I tell you what I'm scared of? It's small. It's silly. Promise you won't bless it."],
		["y", "I promise. Tell me."],
		["s", "flustered", "That one day I'll start counting again without meaning to. How long this lasts, when the luck runs out. My father did that with every good thing he had. Counted it right out of the room."],
		["c", [
			["Then I'll shuffle the numbers out of you", 0, [
				["s", "bright", "You would. You'd sit on me and shuffle until I laughed. ...That's a very good plan."]]],
			["If you count, count me. I'm not going anywhere", 0, [
				["s", "neutral", "Then I'd only ever get to one. One's a good number. I could live on one."]]]]],
		["n", "The scared breath goes out of him. You stay, and for once he falls asleep first, still holding your hand."],
	],
	[
		["n", "Halcyon shore, the last of the light. Martin has drawn a square in the sand with his heel and stands in it like a man inspecting a property."],
		["s", "bright", "Hear me out. Next long leave: a cabin, right here. One room, one lamp, one bell with a permanent sock on it. A porch for card night. Wilhelm can visit. The Pigeon cannot."],
		["y", "You've thought about this."],
		["s", "flustered", "Every night for a month. I've drawn floor plans on the backs of sermons. Wilhelm found one and blessed it. I didn't stop him."],
		["c", [
			["Draw a second square. 'Kitchen. For the eggs'", 0, [
				["s", "bright", "A kitchen! I planned a whole house with no kitchen. This is why I need you."]]],
			["Step into the square with him", 0, [
				["n", "You step over the line. He looks at your feet, then at you, like you've just moved in."],
				["s", "flustered", "Well. That's settled. Welcome home. It's very small. It's perfect."]]]]],
		["n", "The tide takes the floor plan by moonrise. He doesn't mind; he knows it by heart. You walk back to his cabin together, and you stay."],
	],
	[
		["n", "His cabin. On your pillow sits a small parcel wrapped in a sermon draft and tied with the bell's sock."],
		["s", "flustered", "Before you open it: it's not much. I don't own much. Priests mostly own opinions and candles."],
		["n", "Inside is a hand-painted deck. The galley table, the Dock crates, the bun, two moons over the shore. The joker is the Pigeon, looking judgmental. Half the cards are still blank."],
		["s", "neutral", "I painted twenty-six. The rest are blank on purpose. That isn't counting. That's leaving room."],
		["c", [
			["Which card is tonight?", 0, [
				["s", "flustered", "A blank one. We'll paint it tomorrow. ...If you stay."]]],
			["I have one for you too", 0, [
				["n", "You give him a small brass hook for the wall, just right for a bell in a sock. He holds it like it's gold."],
				["s", "flustered", "You gave my bell a home. I'm not crying. Priests don't cry. We 'reflect'."]]]]],
		["n", "He shuffles the new deck once, carefully, and lets you cut it. Then the lamp goes low, and you stay."],
	],
	[
		["n", "His cabin, one lamp, the painted deck on the desk. Martin isn't shuffling, or counting, or joking. He's just looking at you."],
		["s", "neutral", "I haven't counted the nights. And somehow I know it's ten. So I have to ask, because I've spent my life answering everyone else's: what are we, {name}? After all this?"],
		["y", "What do you want us to be?"],
		["s", "flustered", "Not a bet. Not a hand I'm playing. A door that stays open and a second mug that never gets put away. I don't have the word. I'd like us to find it together."],
		["c", [
			["We're a sure thing. That's the word", 0, [
				["s", "flustered", "...You've stolen my line again. Keep it. Keep all of them."]]],
			["We're home. Wherever the lamp is", 0, [
				["s", "neutral", "Home. I've blessed a hundred houses and never had one of my own. Turns out it fits in one cabin, as long as you're in it."]]]]],
		["n", "He cuts the deck himself, for once, and doesn't look at the card. You stay. You were always going to stay."],
	],
]

## Endings after the 10th night, by the need you cared for most.
const FOCUS_ENDINGS := {
	"rest": {"name": "Slow Mornings, No Sums", "steps": [
		["n", "A year on. The brass bell still wears its sock, but it lives on a little hook by the bunk now, and nobody has rung it before nine in months."],
		["s", "dozing", "Morning. I've done no maths. None. I woke up and just lay here like a normal person. Is this what everyone else has been doing all along?"],
		["n", "Mara runs Thursday card night now. Wilhelm rings the bell for the nine o'clock when Martin oversleeps, which is often, and which nobody minds."],
		["y", "You used to be up before the kettle."],
		["s", "neutral", "I used to lie awake doing sums until the kettle gave up on me. You taught me to stop. Tea first. Kiss second. Then, maybe, the world."],
		["s", "bright", "Captain Nero asked me yesterday if I'd been on holiday. I said no, I've just been resting. He looked at me like I'd confessed to something wonderful."],
		["n", "You share slow mornings now: barley tea in bed, the painted deck between you, one card turned over a day and no hurry about the next."],
		["s", "dozing", "Five more minutes. Not counting them. I never count them any more. That's your doing, {name}. I'd bless you for it if I could be bothered to sit up."]]},
	"closeness": {"name": "Thursdays and Every Day", "steps": [
		["n", "A year on. Martin's calendar is covered in small pencil hearts: the galley on Thursdays, the shore on leave days, the Dock whenever the cargo lights are low and pretty."],
		["s", "bright", "I'm not allowed to count our dates. So the Pigeon keeps the tally. I don't know where. I'm frightened to ask."],
		["y", "Which one was your favourite?"],
		["s", "flustered", "All of them. That's a cheat answer. ...The one where it rained on the shore and we sat under the crate. Yes, I carried the crate down again. My back remembers."],
		["n", "He holds your hand everywhere now. In the galley, on the bridge, all through the nine o'clock service, where he blesses the congregation one-handed and nobody says a word."],
		["s", "neutral", "Twenty years behind a grille, close to everyone and touching no one. Now I can't walk down a corridor without reaching for you. Terrible habit. I'm never breaking it."],
		["n", "On the anniversary of that first card game he deals two hands on the big galley table and doesn't keep score. Mara brings two buns. The Pigeon pretends not to watch."],
		["s", "bright", "Same time next week, {name}? And the week after, and every one after that. I don't need the odds. I just need the date."]]},
	"intimacy": {"name": "The Warm Side, Forever", "steps": [
		["n", "A year on. The second pillow stopped being a guest long ago. So did the second mug, and the sign on the door that now says 'Odds in progress' in very neat handwriting."],
		["s", "flustered", "Wilhelm asked what the sign meant. I said it was a gambling joke. He nodded very slowly and walked away. He knows. He's always known."],
		["n", "Nights are his favourite part of the day now. The lamp low, the deck cut, the blessing whispered, and then nobody counting anything until morning."],
		["y", "You still say the blessing every night."],
		["s", "neutral", "Every night. 'May the deck be kind, the tea be warm, and may I never once count the nights.' I've kept my vow. I couldn't tell you how many there have been. Only that each one was the best one."],
		["s", "dozing", "Mornings are my second favourite. You, warm, the bell knocked off the shelf again, and nobody getting up to fix it."],
		["n", "He still loses count when you kiss him. He has stopped pretending to look for the number."],
		["s", "flustered", "Rule three still stands: you get the warm side of the bunk forever. Every rule I've written since is the same one. It just says 'stay', {name}."],
		["s", "neutral", "I used to think closeness was something you confessed. Now it's just where I live. Your hand on my back in the dark, telling me I'm allowed. Every night I'm allowed."]]},
	"own": {"name": "Partners in the Parish", "steps": [
		["n", "A year on. The chapel by the Dock has a new sign, painted by Martin and corrected twice by you: 'Order of the Open Ear. Confessions Tuesdays. Cards Thursdays. Quiet hour daily, no exceptions.'"],
		["s", "bright", "The quiet hour was your idea. One hour a day when nobody kneels, nobody confesses and nobody asks me the odds. The flock loves it. Charlotte naps. Wilhelm knits."],
		["y", "And you?"],
		["s", "flustered", "I sit with you and do absolutely nothing. Hardest work I've ever done. I'm getting very good at it."],
		["n", "You write the sermons together now, under the lamp: he brings the stories, you cut the card tricks. You keep the list of who needs a visit, who needs a bun, and who needs reminding he can still sit at the front."],
		["s", "neutral", "Twenty years I carried the whole flock alone and called it faith. It was mostly stubbornness. Two people can carry a lot more. And the bell sounds better when you ring it."],
		["n", "On Sundays you ring the bell properly, the way the old chaplain said. On Thursdays he deals. The Pigeon attends both and approves of neither."],
		["s", "bright", "Partners, {name}. In the parish, at the table, and everywhere else. That isn't a bet. That's the surest thing I own."]]},
}

## Our Place: intimacy rises his own way (a guess, not yet reviewed). Bonus per evening activity, added in evening().
const INTIMACY_WAY := {"date": 8, "game": 4}

## The balanced ending: every need cared for about equally. On purpose the smallest ending, and no coda.
const PLAIN_ENDING := {"name": "Even Money", "steps": [
	["n", "A year on. Martin keeps the year's tally on the back of the four of hearts, wins in one column and losses in the other. They come out exactly even."],
	["s", "neutral", "Even money. Every column. I've checked it three times. Nothing went wrong. Nothing went spectacularly right. The dullest year of my life."],
	["n", "The bell rings at nine. Thursday is cards. You win about half. He blesses breakfast in under ten words."],
	["s", "bright", "...I'd bet on another one just like it. Which tells you something. I only bet on sure things."],
]}

## Played after the story ending, for the need you gave least. He handled it his own contrary way, and it worked.
const CONTRARY_CODAS := {
	"rest": {"name": "Losing Streak", "steps": [
		["n", "Nobody ever took the deck out of his hands and sent him to bed. So Martin did the only thing he knows how to do. He made it a bet."],
		["s", "bright", "I bet Mara a bun I couldn't sleep eight hours straight. Then I remembered I only bet on sure things. So I have to lose. On purpose. Every night."],
		["s", "dozing", "Eleven nights running. Nine hours, last night. I owe her eleven buns. Best money I've ever spent. She chews them at me. I'm too rested to mind."],
		["n", "Mara keeps the tally on the galley wall. It runs to forty before anyone notices it's a sleep chart. The nine o'clock service moves to half past. Nobody complains."],
		["s", "neutral", "Worst gambler on the ship. Every night I go to bed knowing I'll lose. I've never slept better."],
	]},
	"closeness": {"name": "Pick a Card", "steps": [
		["n", "You were never one for holding hands in corridors. Martin respected that. Then he found a loophole, because at heart he's still a boy behind a card table."],
		["s", "bright", "Pick a card. Any card. ...No, I'll need to see your hand. Properly. Palm up. Hold still. This may take a while."],
		["n", "It's always the four of hearts. It always ends up in your palm. Getting it there always means he holds your hand for a very long time, for reasons he calls technical."],
		["y", "You've done this trick nine times today."],
		["s", "flustered", "Ten. You weren't counting. I was. ...It's a very difficult trick. It needs a lot of practice. With you specifically. Again?"],
		["n", "By midwinter the whole ship has seen the trick and nobody has worked out how it's done. You have. You keep his secret."],
	]},
	"own": {"name": "The Wrong Side of the Grille", "steps": [
		["n", "Nobody helped with the sermons or kept the flock off his back. So Martin, cornered, tried something no chaplain on record had dared. He sat on the wrong side of the grille."],
		["s", "bright", "Now I confess to them. Tuesdays. 'Forgive me, Wilhelm, I took the last bun.' They have to sit there and listen. They're terrible at absolution. It's the quietest hour of my week."],
		["n", "The sermon goes the same way. Everyone brings one sentence to the nine o'clock. Mara's is always about buns. Charlotte's is usually on fire. The whole service takes eleven minutes."],
		["s", "neutral", "Turns out a flock can look after itself if you stop counting it. Who knew. Well. Sheep, presumably."],
		["s", "flustered", "Wilhelm still sits at the front. Every week his sentence is 'Martin is doing well.' Every week it's true. I can't keep blushing in my own chapel."],
	]},
	"intimacy": {"name": "Fifty-Two Hearts", "steps": [
		["n", "You were always the one who said goodnight at his door. Martin didn't take it personally. He took it to the card table."],
		["n", "One evening he deals you a single hand on the big galley table. You turn the cards over. Four of hearts. Four of hearts. Four of hearts. Four of hearts. Four of hearts."],
		["s", "flustered", "Twenty years, I've never once cheated. I want that on the record. This deck is special. I had it printed. Fifty-two of them, and every one asks the same thing."],
		["y", "And if I fold?"],
		["s", "neutral", "Then I pick them up, we have tea, and I keep the deck for another night. No odds on it. It's the only bet I've ever made that I don't mind losing."],
		["n", "You don't fold. He blows out the galley lamp, takes your hand, and leaves all fifty-two hearts face up on the table. What happens next stays behind his door."],
		["s", "bright", "Morning. ...The Pigeon's been at the deck. It took one card. Fifty-one left. I like my chances."],
	]},
}
