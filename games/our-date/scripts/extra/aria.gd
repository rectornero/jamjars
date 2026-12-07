extends RefCounted
## Aria: two extra evenings between "Two moons" and the finale, plus an epilogue after it.

const DATES := [
	{"title": "Somebody cooks for the hostess", "steps": [
		["n", "The Galley, after the dinner rush. Aria is wearing an apron that says KISS THE COOK. She has turned it inside out."],
		["s", "bright", "Welcome! Sit. No, don't help. Tonight I'm being served. By me. It's a pilot programme."],
		["s", "flustered", "I've poured four thousand cups of barley and never once cooked a real dinner. Wilhelm wrote me instructions. In very big letters."],
		["n", "Something on the stove makes a noise that pans are not meant to make."],
		["c", [
			["Read Wilhelm's instructions out loud, in his voice", 2, [
				["y", "\"Step four. Do not panic. Step five. If panicking, see step four.\""],
				["s", "bright", "Stop! That's exactly him! He even underlined 'gently' three times!"],
				["s", "flustered", "...You're very good at voices. I'm going to need you to never do mine."]]],
			["Turn the heat down. Quietly. Say nothing", 1, [
				["s", "neutral", "I saw that. I'm choosing not to have seen that. Thank you for the thing I didn't see."]]],
			["Is it supposed to smoke like that?", 0, [
				["s", "flustered", "It's... adding flavour. Smoky flavour. On purpose. Please don't open the window, the Pigeon will come in."]]]]],
		["n", "The Pigeon comes in anyway. It lands on the counter, inspects the pan, and leaves with a single noodle, looking deeply disappointed in both of you."],
		["s", "bright", "The ship's mascot just reviewed my cooking. One noodle out of five."],
		["s", "neutral", "It's nice, though. Being the one who's nervous whether the guest likes it. I always wondered what it feels like from this side of the counter."],
		["c", [
			["Tell her it's the best thing you've eaten on the Contrary", 2, [
				["s", "flustered", "You're lying. You've had Charlotte's stew. ...You're lying so nicely, though. Keep going."]]],
			["Steal a bite off her fork instead", 2, [
				["s", "flustered", "That was MY bite! ...Is it better off my fork? It's better off my fork, isn't it. Don't answer."]]],
			["Ask if there's dessert", 0, [
				["s", "neutral", "There was. The Pigeon's sitting on it."]]]]],
		["n", "Washing up, she flicks soap at you. You flick it back. She turns around to protest and you are suddenly very close."],
		["s", "flustered", "{name}. I'm going to turn the apron the right way round now. Just so you know what it says."],
		["n", "She does. You read it. You follow the instructions. Her hands are still wet and she doesn't care at all."],
		["s", "flustered", "...Okay. Okay. That one wasn't practised in any mirror. That was the real one."]]},
	{"title": "The word no", "steps": [
		["n", "The Dock, late. Aria sits on a crate with her shoes off and a datapad face down beside her, like it might bite."],
		["s", "neutral", "Martin asked me to cover the Hall tomorrow. My day off. I wrote 'of course' and then I deleted it. Then I wrote it again."],
		["s", "flustered", "Then I wrote 'no'. Just 'no'. Two letters. It's still sitting there, unsent. It looks so rude."],
		["c", [
			["Sit with her. Send it together, on three", 2, [
				["n", "One. Two. She presses it on two."],
				["s", "bright", "I sent it on two! I've never done anything early in my life! I feel like a pirate!"]]],
			["Add 'thank you' so it feels softer", 1, [
				["s", "neutral", "'No, thank you.' ...Oh, that's better. That sounds like a person with plans. I'm a person with plans."]]],
			["Just cover it. It's one day", 0, [
				["s", "neutral", "That's what I always say. Then it's always one day."]]]]],
		["n", "The datapad pings. Martin: 'Fair. Enjoy it. I'll bet on Laura covering.' Aria stares at it for a long time."],
		["s", "dozing", "That's it? Nothing fell down? The Constellation is still there?"],
		["s", "neutral", "Can I say something now, while I'm being brave? I don't want the bravery to wear off."],
		["s", "flustered", "I like our dates. I like them so much I make lists about them. But I don't want just dates anymore. I want the days in between, too. The boring ones."],
		["c", [
			["Tell her you've been wanting the boring days for weeks", 2, [
				["s", "flustered", "Weeks! You could have said! I've been drafting this speech since the noodles!"],
				["s", "bright", "...Wait. That means it worked. The speech worked. I only did the first paragraph."]]],
			["Pull her in and rest your chin on her head", 1, [
				["n", "She fits there like she was measured for it."],
				["s", "dozing", "Mm. I'll take that as a yes. A very warm yes with a chin on it."]]],
			["What counts as a boring day?", 0, [
				["s", "neutral", "Oh. You know. Laundry. Treaty notes. Nobody kissing me. ...I'd like to fix that last one."]]]]],
		["s", "neutral", "There's a little room behind the Hall. I've been tidying it. For no reason. Definitely no reason."],
		["s", "bright", "Next time, I'm hanging a sign on the door. I'm going to need your help spelling 'private'. My hands will be shaking."]]},
]

const EPILOGUE := {"title": "Do not disturb (mostly)", "steps": [
	["n", "Morning, in the little room behind the Hall. The rug is in the wrong place. Two mismatched cups steam on the shelf."],
	["n", "You open your eyes. Aria is already awake, propped on one elbow, watching you with the small smile."],
	["s", "bright", "Welcome! ...No. No, I didn't. That didn't happen. You were asleep, it doesn't count."],
	["s", "dozing", "I've been up for an hour. I didn't get up. I just lay here not doing anything. I'm very bad at it. I'm getting better."],
	["c", [
		["Pull the blanket over both your heads. 'Hall's closed'", 2, [
			["s", "flustered", "You can't just close the Hall from in here! ...You just did. Oh. That's so unfair. Do it again."]]],
		["Ask if she made the barley at dawn", 1, [
			["s", "neutral", "Six fifteen. Habit. I made yours exactly how you like it, and I put it where you can't reach it. So you have to stay."]]],
		["Remind her it's a workday", 0, [
			["s", "neutral", "I know. Matilda's opening. I asked. With the word. Two letters. I'm a professional now."]]]]],
	["n", "Something taps on the little window. The Interstellar Pigeon is outside, puffed up and judgemental, as if it has been personally inconvenienced by love."],
	["s", "bright", "Don't let it in. It'll want a welcome. It always wants a welcome. It's never once welcomed me back."],
	["s", "neutral", "Zephir asked me yesterday if we're 'a thing'. I said yes so fast I knocked a banner down. Then I left it there. On the floor. For six whole minutes."],
	["c", [
		["Kiss her good morning, properly", 2, [
			["s", "flustered", "That's... that's definitely going on the list. The list is very long now. It's mostly you."]]],
		["Six minutes? Who are you?", 2, [
			["s", "bright", "I know! I don't recognise me either! I like her. She sleeps in. She lets you have the good pillow."]]],
		["Get up and straighten the rug for her", 0, [
			["s", "neutral", "Leave it. That's where it lives now. Come back. You're letting the warm out."]]]]],
	["s", "dozing", "Five more minutes. Then barley. Then you can tell me how you are, and I'll wait for the real answer."]]}

const NOTES_NEW := [
	"I turned the apron back inside out and hung it on my door. Wilhelm saw it. He smiled at me all through breakfast. I didn't burn the toast. Much. — A.",
	"I sent a no and the ship is still flying. I sent a yes to you and the ship is flying even better. Bring the spelling of 'private'. — A.",
	"You left your cup on my shelf. I'm not washing it. It lives there now, next to mine. They still don't match. That's the point. — A.",
]

## Tone of every 1-2 heart choice on the route (base scenes, extra dates, epilogue).
const TONES := {
	"Take the clipboard. Gently. Hide it behind your back": "playful",
	"Say welcome back. Make it a game": "playful",
	"Tonight somebody did": "tender",
	"You must be tired": "tender",
	"Then I'll wait for it. No rush": "tender",
	"Make a terrible face to set it off": "playful",
	"Hold out your hand. 'Show me'": "bold",
	"How did mirror-me do?": "playful",
	"Good. Stop thinking. Walk with me": "bold",
	"What do you need, then?": "tender",
	"Lace your fingers with hers": "bold",
	"Kiss her knuckles instead": "bold",
	"Read Wilhelm's instructions out loud, in his voice": "playful",
	"Turn the heat down. Quietly. Say nothing": "tender",
	"Tell her it's the best thing you've eaten on the Contrary": "tender",
	"Steal a bite off her fork instead": "bold",
	"Sit with her. Send it together, on three": "playful",
	"Add 'thank you' so it feels softer": "tender",
	"Tell her you've been wanting the boring days for weeks": "bold",
	"Pull her in and rest your chin on her head": "bold",
	"Pull the blanket over both your heads. 'Hall's closed'": "playful",
	"Ask if she made the barley at dawn": "tender",
	"Kiss her good morning, properly": "bold",
	"Six minutes? Who are you?": "playful",
}

## The last evening when the hearts aren't there: good friends, door open.
const FRIENDS := {"title": "Open as usual", "steps": [
	["n", "The Summoning Hall, after hours. The door is open. On it, in Aria's neatest handwriting: BACK IN FIVE MINUTES (REALLY)."],
	["s", "bright", "You came! I was going to say welcome. I'm saying it. Welcome. It's allowed between friends."],
	["s", "neutral", "Shore leave ends tomorrow. I took four whole evenings off. Four! Martin thinks I've been replaced by a decoy."],
	["s", "flustered", "I thought about asking you something tonight. Something with a sign on the door. And then I thought... no. Not because of you. Because what we've got is already good, and I don't want to schedule it into something it isn't."],
	["y", "Friends, then?"],
	["s", "bright", "Good friends. The best kind. The kind who know where I hide the good barley."],
	["c", [
		["Tell her she's the first person on the ship you'd call at three in the morning", 1, [
			["s", "flustered", "At three in the morning I'm doing treaty notes, so... yes. I'd pick up. On the first ring. Before the first ring."]]],
		["Promise to steal her clipboard every shore leave", 1, [
			["s", "bright", "Deal. Bring a bag. I've got three now. One of them just says 'no' on it. For practice."]]],
		["Say you'd hoped for more", 0, [
			["s", "neutral", "I know. Me too, a little. But 'a little' isn't enough to close the Hall for. You'd want the whole thing. So would I."]]]]],
	["s", "neutral", "Can I tell you something kind? I've been saving it. You're the only person on the Contrary who never once needed anything from me. You just asked how I was. And then you waited for the real answer."],
	["s", "bright", "So that's what I'm keeping from this leave. The real answer. And the small smile. You've seen it more times than my mirror has."],
	["n", "She pours two cups of barley. They match. She looks at them for a second, shrugs, and hands you one."],
	["n", "The Interstellar Pigeon strolls in through the open door, surveys the two of you, and settles on the good banner with the air of someone who expected nothing and is still disappointed."],
	["s", "bright", "Welcome! ...See? It comes in for the banners. Never for me. Some things never change. Thank goodness."]]}

## Morning-after endings, played after the finale's "after" steps, by how you treated her all along.
const CODAS := {
	"tender": {"name": "The Small Smile", "steps": [
		["n", "She doesn't get up. She tucks herself back under your arm, cold feet first, and sighs like someone putting down a very heavy clipboard."],
		["s", "dozing", "Can I ask for one more thing? I'm practising. ...Stay like this until the barley goes cold."],
		["y", "And after that?"],
		["s", "neutral", "After that you tell me how you are, and I wait for the real answer. And next shore leave we don't plan anything. Not one thing. We find the good rock and sit on it until the moons get bored."],
		["n", "She traces the back of your hand with one finger, slowly, like she's learning it by heart for a test she fully intends to pass."],
		["s", "flustered", "I'm not saying welcome. I'm saying I'm glad you're here. Every morning I can have. That's the promise. It's a very small promise. It's the real one."],
		["n", "Outside, the Hall stays closed. Nobody comes in for a pull. Somebody came in for her."]]},
	"bold": {"name": "Closed All Day", "steps": [
		["n", "Aria looks at the door. Then at the CLOSED sign through the gap. Then back at you, with an expression no hostess school ever taught."],
		["s", "flustered", "The sign says closed for a private event. It doesn't say when the event ends. I wrote it very carefully. Technically, it's still going."],
		["y", "Then I'd hate to break the rules."],
		["s", "bright", "You'd never. You're a very law-abiding guest. Come here and abide."],
		["n", "Some time later the barley is stone cold, the blanket is on the floor, and the rug has somehow moved again. Neither of you can explain the rug."],
		["s", "dozing", "I've decided. Next shore leave I'm closing the Hall for two days. I'm putting a second sign on the first sign. Pack light. Lighter than that. ...I said that out loud. I'm keeping it."],
		["n", "Someone knocks on the Hall door. She shouts CLOSED without lifting her head off your shoulder, then laughs into your neck for a full minute."]]},
	"playful": {"name": "Five Noodles", "steps": [
		["n", "Aria rolls over, fishes the clipboard off the floor where it landed last night, and writes on it with enormous ceremony."],
		["s", "bright", "Review. Date with {name}. Service: excellent. Barley: cold. Rug: missing in action. Pigeon rating: pending."],
		["y", "And my score?"],
		["s", "flustered", "Five noodles out of five. The Pigeon never gives five noodles. I am not the Pigeon. I'm biased. I'm extremely biased."],
		["n", "You steal the pen and add a line underneath. She reads it upside down and laughs so hard she has to hide under the blanket, and you have to go in after her."],
		["s", "dozing", "'Be normal' is off the clipboard forever. Next shore leave we do everything wrong on purpose. Dessert first. Welcome last. And you're doing mirror-you, in the mirror. I want to know if mirror-you still likes my hands."],
		["s", "bright", "...Welcome back, by the way. I'm allowed one. You earned it."]]},
}

const NOT_YET := "A Small Heart"
const FRIENDS_NAME := "The Best Kind"

## Needs shown on her card. "shared" needs drop for both of you.
const NEEDS := [
	{"key": "rest", "label": "Rest", "shared": true, "blurb": "Actual sleep. Not 'resting her eyes' over treaty notes."},
	{"key": "closeness", "label": "Closeness", "shared": true, "blurb": "Somebody who came in for her, not for a pull."},
	{"key": "timeoff", "label": "Time off", "shared": false, "blurb": "An evening the Hall doesn't get. She is still learning the word no."},
	{"key": "notes", "label": "Treaty notes", "shared": false, "blurb": "Four hours of Constellation paperwork a night. Caught up means she can sleep."},
]

## Two evening scenes when you look after her instead of taking her out.
const CARE := {
	"help": {"title": "Two pens, one pile", "steps": [
		["n", "The Summoning Hall, after closing. Aria sits at the front desk behind a stack of treaty notes taller than the stapler."],
		["s", "bright", "Welcome! ...Sorry. Habit. I'd hug you, but if I move, the pile moves, and if the pile moves, there's a diplomatic incident."],
		["s", "neutral", "Clause forty. 'The party of the second part shall'... shall what? I've read it six times. It doesn't want to tell me."],
		["c", [
			["Take half the pile. 'Show me how you do it'", 1, [
				["s", "flustered", "You want to do treaty notes. Voluntarily. On purpose. ...Sit here. No, closer. The lamp only reaches this far. That's the only reason."],
				["n", "She shows you her system. It has colours. The colours have sub-colours. You get the hang of green."]]],
			["Read clause forty out loud, very dramatically", 1, [
				["y", "\"The party of the second part shall, upon the third moon, PROVIDE ONE (1) GOAT.\""],
				["s", "bright", "It does not say goat! ...Oh no. It says goat. It really says goat. Why does it say goat?"]]],
			["Just bring her a cup of barley", 0, [
				["s", "neutral", "Thank you. That's very kind. I'll drink it in an hour when it's cold. That's how I like it. That's a lie."]]]]],
		["n", "An hour later the pile is two piles, and the small one is done. Aria has ink on her cheek. You decide not to mention it yet."],
		["s", "neutral", "Tomorrow I'm off at six. I asked. Out loud. Martin said 'finally' and put it in the rota before I could take it back."],
		["s", "flustered", "Is there ink on my face? There's ink on my face. You've been looking at my face for ten minutes."],
		["n", "You wipe it off with your thumb. She holds very still, like a person who has been told not to scare off a bird."],
		["s", "dozing", "...Same time tomorrow? Not for the notes. The notes are done. I just want the part where you sit too close."]]},
	"rest": {"title": "Sit. Stay.", "steps": [
		["n", "The Galley, late. Aria is wiping a table that is already clean. It is the third time. You count."],
		["s", "bright", "Welcome! I'm almost done. I just have to wipe this, then restock the barley, then check the banners, then—"],
		["n", "You take the cloth out of her hand. She looks at her empty hand as if it has betrayed her."],
		["c", [
			["Pull out a chair. Point at it. 'Sit'", 1, [
				["s", "flustered", "You can't just... use the hostess voice on the hostess. That's my voice. ...I'm sitting. Look. I'm sitting so well."]]],
			["Put a cup of chamomile in front of her. Wilhelm's recipe", 1, [
				["s", "dozing", "He told you about the honey. Nobody's allowed to know about the honey. ...Oh. Oh, that's good. I'm not getting up now. That's your fault."]]],
			["Offer to do the banners for her", 0, [
				["s", "neutral", "That's sweet. You'll hang them wrong, and I'll lie awake. ...Leave them. Just for tonight. They're only banners."]]]]],
		["s", "neutral", "Nobody makes me sit. Every chair in the Hall, I've pulled out for somebody else. Never once for me."],
		["n", "Halfway through the cup she leans her head on your shoulder. Two minutes later the cup is tilting. You take it before it spills."],
		["s", "dozing", "I'm not asleep. I'm reviewing your shoulder. Five stars. Very professional shoulder."],
		["y", "Bed. Now. I'll see myself out."],
		["s", "flustered", "You're leaving early? On purpose? So I can sleep? ...That's the most romantic thing anyone's ever done to me, and you're not even kissing me."],
		["n", "So you kiss her forehead, once, and go. Behind you, for the first time in living memory, the Galley lights go out before midnight."]]},
}

## The lead-in when you both decide to spend the night (any night, not just the first).
const ASK_NIGHT := [
	["n", "The Hall is closed. The little room behind it has its sign up already. She hung it before she asked. She noticed you noticing."],
	["s", "flustered", "I'm going to ask the way I practise. Fast, before I schedule it. ...Stay tonight?"],
	["y", "I was hoping you'd ask."],
	["s", "bright", "You were hoping! You could have said! I wrote three versions of that sentence and used the shortest one!"],
	["n", "She takes your hand and walks you in backwards, so she can watch your face the whole way, and kicks the door shut with one bare heel."],
]

## Mornings after, for nights together after the first.
const NIGHTS := [
	[
		["n", "Morning. Six fifteen by her body clock, which is never wrong. She doesn't get up. She lies there, very visibly not getting up."],
		["s", "dozing", "I'm practising. Lying here. Doing nothing. I'm on minute twelve. It's going terribly. Hold me down."],
		["n", "You do. She makes a satisfied little noise and plants her cold feet on your shins like she's signing a treaty."],
		["s", "flustered", "Clause one. The party of the second part shall stay exactly there. ...No goat required."],
	],
	[
		["n", "You wake to the smell of barley. Two mismatched cups on the shelf. Aria is back in bed in your shirt, writing on the clipboard."],
		["s", "bright", "Don't look. It's a list. It's private. ...Fine. It's called 'Things {name} does in their sleep'. It's up to nine."],
		["y", "Nine?"],
		["s", "flustered", "Number four is 'says my name'. Number nine is 'steals the good pillow and then apologises to it'. I'm keeping both. Forever."],
	],
	[
		["n", "Someone knocks on the Hall door. Then knocks again. Aria pulls the blanket over both your heads like it's soundproof."],
		["s", "neutral", "That's Zephir. He wants a pull. The sign says closed. He can read. I taught him to read the sign."],
		["n", "The knocking stops. Something taps on the little window instead. The Pigeon. Of course it's the Pigeon."],
		["s", "dozing", "Nobody gets a welcome this morning. Not Zephir. Not the Pigeon. ...You can have one. Quietly. Welcome. Stay till nine."],
	],
	[
		["n", "Grey light. Aria is awake, not writing, not counting anything. Just looking at you with her chin on her folded hands."],
		["s", "neutral", "I always know what comes next. Shift, inventory, Zephir, sign, close. Last night I didn't know what came next. And I wasn't scared. That's never happened."],
		["y", "What came next?"],
		["s", "flustered", "You did. Gently. Twice I forgot to breathe and you waited for me. ...Nobody waits for me. I'm the one who waits. Stay a bit. Let me get used to it."],
	],
	[
		["n", "She has drawn a tiny map on the back of your hand in clipboard pencil while you slept: the Hall, the counter, and a little star on the bed marked 'here'."],
		["s", "bright", "That's so you know where you are. In case you wake up somewhere else one day and forget. You won't, but. Contingencies."],
		["s", "flustered", "Last night you kissed my wrist where the pen calluses are. Nobody's ever kissed the working parts. ...Do it again. For the record."],
	],
]

## Why tonight isn't the night, when a need is low (or the hearts aren't there yet).
const NOT_TONIGHT := {
	"rest": "Aria yawns so hard mid-sentence she has to start the sentence over. \"I want to. I'd fall asleep on you halfway through the asking. Tuck me in instead?\"",
	"closeness": "\"I've smiled at four hundred people today and I haven't really seen you once. Sit with me first. Tonight I just want to hold your hand like a person, not a contract.\"",
	"timeoff": "\"I'm on the early shift. If you stay, I'll lie awake doing the arithmetic. Ask me again on a night I said no to somebody else.\"",
	"notes": "She glances at the stack of treaty notes on her desk, then at you, with real regret. \"If I close that door with these out here, I'll be thinking about clause forty. You deserve all of me. Not most of me.\"",
	"hearts": "\"I like you. I like you a lot. But I want to know how you take your barley before I know how you take up a pillow. Next time. Ask again next time.\"",
}

## The very special talk before each night together: 1st, 2nd, 3rd (later ones cycle). Each ends in staying.
const ASKS := [
	[
		["n", "The little room behind the Hall. One lamp. Aria sits on the edge of the bed with the clipboard in her lap, very carefully not looking at it."],
		["s", "flustered", "{name}, I made a list for tonight. It has one item on it. I've been staring at it for twenty minutes."],
		["s", "neutral", "It says 'tell them the truth'. So. The truth is I've wanted this since the noodles. And I'm so nervous my hands keep doing the barley pour on their own."],
		["c", [
			["Take her hands and hold them still", 0, [
				["s", "flustered", "Oh. That works. They stopped. Nobody's ever stopped them before. ...Don't let go yet."]]],
			["Tell her you're nervous too", 0, [
				["s", "bright", "You are? You look so calm! ...Your ears have gone red. They have. I love that. I'm putting it on a different list."]]],
			["Ask to see the list", 0, [
				["s", "flustered", "It's one line! There's nothing to... fine. Look. I underlined 'truth' three times. Like Wilhelm does with 'gently'."]]]]],
		["s", "neutral", "I've welcomed so many people in. I've never once been the one hoping somebody stays. It's a lot, being the one on the hoping side."],
		["y", "Then let me stay."],
		["s", "dozing", "...Yes. Stay. I'm crossing it off. Look, the list is done. I've never finished a list this fast in my life."],
		["n", "She drops the clipboard on the rug, face down, and reaches over you for the lamp."],
	],
	[
		["n", "The little room. Aria takes a folded square of paper from the drawer under the bed. It's gone soft as cloth from being opened too many times."],
		["s", "neutral", "I've never shown anybody this. Not Martin, not the Constellation. It's my first treaty. I was eight."],
		["s", "flustered", "My sister and I shared a bunk. Clause one: the party of the top bunk shall not dangle feet. Clause two: the party of the bottom bunk shall not read with the big light on. We both signed. In crayon."],
		["c", [
			["Ask who broke it first", 0, [
				["s", "bright", "Me! Three nights in! I read under the blanket with the big light. She found out and dangled both feet for a week. That's diplomacy."]]],
			["Read clause three out loud, softly", 0, [
				["y", "\"Clause three. Whoever gets scared first may come up. No questions.\""],
				["s", "flustered", "...That one was mine. I went up every single night. She never asked one question."]]],
			["Tell her that's why she's so good at treaty notes", 0, [
				["s", "neutral", "That's what I think too. Every treaty is just two people trying to sleep in the same room without kicking each other."]]]]],
		["s", "dozing", "I always felt silly, keeping it. But it was the first time anybody wrote down that I was allowed to need somebody."],
		["y", "Then let's write a new one."],
		["s", "bright", "New treaty. Article one: you stay tonight. ...Sign here. I don't have a crayon. Use your thumb."],
		["n", "You press your thumb into the corner. She folds it up, tucks it under her pillow, and turns off the big light."],
	],
	[
		["n", "The little room. Aria has hung a second sign under the first, facing in. It's blank. She's holding the pen like it might go off."],
		["s", "neutral", "Everybody on the Contrary gets 'welcome'. Four hundred a day. I want a word that's only yours. Nobody else gets it. Not even the Pigeon."],
		["s", "flustered", "And a promise to go with it. Every night we're in here, before the lamp goes off, I ask how you are and you give me the real answer. Then you ask me. Even if it's 'tired'. Especially then."],
		["c", [
			["Ask for 'hello, you', like she's waited all day", 0, [
				["s", "flustered", "Hello, you. ...Oh no, that's dangerous. I'll say it in the Hall by accident and Martin will know everything."]]],
			["'Welcome home.' Just for you", 0, [
				["s", "dozing", "Welcome home. ...I said it to a room with the rug in the wrong place, and it was true. I'm keeping it."]]],
			["Let her pick. You'll know it when you hear it", 0, [
				["s", "bright", "Then I'll pick it in the morning, when you're half asleep and can't argue. That's part of the ritual now. I've decided."]]]]],
		["s", "neutral", "Okay. Ritual. I'll go first. ...How are you? The real answer."],
		["y", "Nervous. Happy. Hoping you'll ask me to stay."],
		["s", "flustered", "That's three answers! That's cheating. ...I'm tired, and I'm happy, and yes. Stay. Every night we can. That's the promise."],
		["n", "She taps the blank sign once, for the word, and turns down the lamp."],
	],
]

## Special talks before nights 4 to 10 (with ASKS, ten in all). The tenth leads into the ending.
const ASKS_MORE := [
	[
		["n", "The little room. Aria sits cross-legged on the bed with the clipboard. The list at the top says OUR THINGS, in her very best capitals."],
		["s", "bright", "Item one: you hum when the kettle boils. Item two: I say welcome to the door, and you say thank you back. Item three: the rug moves by itself. We have agreed on this."],
		["s", "flustered", "Wilhelm read it over my shoulder and said 'that's not a list, that's a marriage'. I dropped a whole tray of barley. He helped me mop and never once stopped smiling."],
		["c", [
			["Add one: 'She reads me the list every night'", 0, [
				["s", "bright", "You can't put the list on the list! That's... it's on. I wrote it in green. Green is yours now."]]],
			["Ask what item one hundred will be", 0, [
				["s", "dozing", "I don't know yet. That's the best part. I never liked not knowing things before. I like this one."]]]]],
		["n", "The kettle clicks off. You hum. She says welcome to the door, to nobody. Then she lays the clipboard face down and lifts the blanket for you."],
	],
	[
		["n", "The little room, with a long-range comm propped against the lamp. Aria keeps smoothing her hair. The screen says CONNECTING: MY SISTER (TOP BUNK)."],
		["s", "flustered", "She's four systems away and three hours behind and she's going to ask you everything. Everything. She once asked my landlord his intentions."],
		["n", "The call connects. Her sister is in a dressing gown, eating cereal. She looks at you for a very long time, then says two words: 'Clause three?' Aria goes pink to the ears."],
		["c", [
			["Promise her sister you'll never dangle your feet", 0, [
				["s", "bright", "She laughed! She never laughs on calls, it costs extra! ...She says you're allowed up. That's the highest honour in our family."]]],
			["Tell her sister Aria finally sleeps past six", 0, [
				["s", "flustered", "Don't tell her that! Now she knows why! ...She's doing the eyebrows. She'll be doing the eyebrows for a year."]]]]],
		["n", "The call ends with a wave and a crumb on the screen. Aria flops back across your lap, swears she will never introduce you to anyone again, and pulls you down beside her for the night anyway."],
	],
	[
		["n", "Tonight it's your room, not hers. Aria stands in your doorway with a cup of barley in each hand, looking around like an inspector who has been asked not to inspect."],
		["s", "bright", "Nobody's welcoming anybody. That's the rule. I'm a guest. I'll sit where you tell me and straighten nothing. ...Is that sock meant to be on the lamp?"],
		["s", "neutral", "I wanted to see your things. Where you go when the Hall is shut and I'm not in it. What you look at before you sleep."],
		["c", [
			["Show her the drawer where you keep her notes", 0, [
				["s", "flustered", "You kept them? All of them? Even the noodle one? ...They're in order. You put them in order. I'm going to cry on your sock."]]],
			["Hand her the sock. 'Go on. Fix one thing'", 0, [
				["s", "bright", "Just one? ...Fine. There. Folded. Don't look at me like that. I'm on holiday from fixing. This was a souvenir."]]]]],
		["s", "dozing", "Your pillow smells like you. That's not information, that's a decision. I'm staying here. You'll have to fit around me."],
	],
	[
		["n", "The little room. The lamp is low. Aria is quiet for so long you wonder if she's asleep, until she says your name to the ceiling."],
		["s", "neutral", "Can I tell you a scared thing? A small one. People come into the Hall wanting something. I'm good at that. I'm very good at handing people things."],
		["s", "flustered", "What if one day I run out of things to hand you, and you notice I'm just a person standing there with empty hands?"],
		["c", [
			["Take her empty hands. 'These are the ones I came for'", 0, [
				["s", "flustered", "...That's a very unfair answer. It's going straight to the top of the list. Above the kettle."]]],
			["Tell her your scared thing too", 0, [
				["y", "That one day you'll be polite to me. Kind and busy, the way you are with everyone."],
				["s", "bright", "Polite? To you? I stole your pillow last night and said 'mine'. That's the rudest I've been in my whole life."]]]]],
		["s", "dozing", "Okay. Said it. It's smaller out loud. ...Stay anyway? No. Not anyway. Just stay."],
	],
	[
		["n", "The little room. Aria has a new clipboard. It is blank except for one heading: AFTER THE CONTRARY. She has been looking at it all evening and writing nothing."],
		["s", "neutral", "The voyage ends one day. Everybody pretends it won't. I've never planned past the next shore leave. I'm a planner. It's embarrassing."],
		["s", "bright", "So. A proposal. Not that kind! A plan. A small house near water. Two moons optional. A door with a sign that only ever says OPEN, for you."],
		["c", [
			["Add a kettle. And a rug that moves by itself", 0, [
				["s", "bright", "Obviously the rug. It's coming with us. It knows too much. ...Kettle, written. You hum, I pour. That's the whole economy."]]],
			["Ask what she'd do all day, with no Hall", 0, [
				["s", "dozing", "Write treaties. Real ones. Slowly, in the mornings. And in the afternoons... I don't know. That's the part I'd like to find out with you."]]]]],
		["s", "flustered", "Sign it? ...Then it's a plan. Then you have to stay tonight, for the paperwork. Paperwork takes all night. Ask anyone."],
	],
	[
		["n", "The little room. On your pillow, a small parcel wrapped in an old treaty page and tied with ribbon from a Hall banner. Aria is pretending to read. Upside down."],
		["s", "flustered", "It's nothing. It's very small. Open it. Don't open it. ...Open it."],
		["n", "Inside is a key, and a cup that matches nothing on the whole ship. The tag on the key, in her neatest hand: NO KNOCKING REQUIRED."],
		["c", [
			["Put the key on straight away. Wear it to bed", 0, [
				["s", "bright", "You're wearing it! To bed! It'll leave a little key shape on you. ...I'm going to check for that in the morning."]]],
			["Give her your own key, warm from your pocket", 0, [
				["s", "flustered", "You had one ready? Since when? ...Since the sock. It was since the sock, wasn't it. Oh, we're the same. We're so the same."]]]]],
		["s", "dozing", "The cup's for the shelf. Two cups was a visit. Three cups is a home. ...Now come here. You're letting the warm out."],
	],
	[
		["n", "The little room. The lamp, the rug, three cups on the shelf. Aria sits facing you on the bed, knees against yours, the clipboard nowhere in sight."],
		["s", "neutral", "Nine nights so far. I counted. Of course I counted. Zephir asked again today if we're a thing. I said yes. But 'a thing' isn't a word. I've got one question left and no list for it."],
		["s", "flustered", "So... what are we? After all this? Not a schedule. Not a guest. I need the real answer. You know I'll wait for it."],
		["c", [
			["'Yours. If you'll have the whole thing'", 0, [
				["s", "flustered", "The whole thing. Laundry and treaty notes and the boring days. ...Yes. I'll have it. I'm writing it down. I'm writing it everywhere."]]],
			["'Us. Whatever comes next, we do it together'", 0, [
				["s", "bright", "Us. Two letters, like no. But this one's the opposite. ...That's the best word anyone's ever given me. Better than welcome."]]]]],
		["n", "She reaches past you, turns the lamp all the way down, and pulls you in for the night. Neither of you says goodnight. It isn't that kind of ending. It's the kind that keeps going."],
	],
]

## Story endings after the tenth night, by the need you cared for most.
const FOCUS_ENDINGS := {
	"rest": {"name": "Slow Mornings", "steps": [
		["n", "A year on. A small house near the water, with a rug that still moves on its own. It is nine o'clock. Aria is still in bed. On purpose."],
		["s", "dozing", "Don't move. I'm doing nothing. I'm extremely good at it now. I have a certificate. You made it. It's on the fridge."],
		["n", "The barley goes cold on the windowsill and neither of you minds. A gull lands outside and gets no welcome at all."],
		["s", "neutral", "Remember when I wiped the same table three times? I thought if I stopped, everything would fall down. I stopped. Nothing fell. Except me. Into this pillow."],
		["y", "You've slept eight hours four nights running."],
		["s", "flustered", "Five! It's five now. I counted. Don't make that face. Counting sleep is resting. It's restful counting."],
		["n", "Slow mornings become the shape of every week: sun across the blanket, one cup each, her cold feet on your shins as a matter of treaty."],
		["s", "bright", "Here's my whole schedule for today. Item one: stay. ...That's it. That's the list. It's the best list I've ever written."],
	]},
	"closeness": {"name": "Every Day After", "steps": [
		["n", "The Contrary sails on, and somewhere along the way the dates stop being dates. They're just your evenings. Every one of them, together."],
		["s", "bright", "Tuesday is barley on the bridge. Thursday is the dock, for the planet smell. Saturday is the shore, if there's a shore. If there isn't, I draw one."],
		["n", "Shore leave after shore leave, you find the good rock and sit on it until the moons get bored."],
		["s", "neutral", "I used to say welcome to four hundred people a day and never really see one of them. Now I see you every day. That's a better number."],
		["y", "Even on the boring days?"],
		["s", "flustered", "Especially then. Laundry with you is my favourite date. Don't tell the shore. The shore gets jealous."],
		["n", "Zephir starts calling you 'the two of them'. The Pigeon lands on each of your shoulders in turn, to be fair. Nobody on the ship can remember seeing one of you without the other."],
		["s", "bright", "Same time tomorrow? ...I always ask. You always say yes. I'll keep asking anyway. It's my favourite question."],
	]},
	"intimacy": {"name": "The Sign Stays Up", "steps": [
		["n", "The little room behind the Hall stops being a secret. The sign on the door becomes permanent, and so does the rug's new spot, and so does the second pillow."],
		["s", "flustered", "I've stopped practising in the mirror. I don't need to. I look at you and my hands remember what to do. ...That came out bolder than it was in my head."],
		["n", "Nights together become the safest place either of you knows: the lamp turned down, her head on your chest, long unhurried hours that are nobody's business but yours."],
		["s", "dozing", "I used to fall asleep at my desk with a pen in my hand. Now I fall asleep holding you. Better grip. Fewer ink stains."],
		["y", "You still talk in your sleep."],
		["s", "bright", "I do not! ...What do I say? No. Don't tell me. Tell me in the morning. Tell me every morning."],
		["n", "Martin, unasked, adds a line to the rota: HOSTESS UNAVAILABLE BEFORE NINE. He bets it never changes. It's the surest bet he's ever made."],
		["s", "neutral", "How are you? The real answer. ...I know. I can always tell now. Come back here and tell me anyway."],
		["s", "neutral", "Do you know what I write on the clipboard now, last thing at night? Nothing. I put it face down and come to bed. Whatever we are in the dark doesn't need a list. It needs you, and then more of you."],
	]},
	"own": {"name": "Both Parties Agree", "steps": [
		["n", "The Constellation offers Aria a real treaty post: her own desk, her own hours, and somebody else at the front of the Hall. She reads the letter four times, then says yes on the first try."],
		["s", "bright", "I trained Laura to say welcome. She says it differently. Everyone still comes back. The Hall didn't fall down! It just got a new voice!"],
		["n", "Her new desk has two chairs. One of them is yours. The colour system fills a whole drawer now, and green is still yours."],
		["s", "neutral", "You helped me say no, and you helped me carry the pile. So now I say yes to the things I actually want. You're item one. Treaties are item two. They know."],
		["y", "And clause forty?"],
		["s", "flustered", "Still says goat. Every treaty I write now has one small goat in it somewhere. It's my signature. Nobody's noticed yet."],
		["n", "Her days end at six. Her weekends are hers. Some mornings she writes with her feet in your lap, and the pages come out slower, and kinder, and better."],
		["s", "dozing", "Partner of the second part. That's you. In every treaty that matters. ...Sign here. Use your thumb. You know how."],
	]},
}

## Our Place: intimacy rises her own way. Bonus per evening activity, added in evening().
const INTIMACY_WAY := {"rest": 8, "help": 4}

## The balanced ending: every need cared for about equally. On purpose the smallest ending, and no coda.
const PLAIN_ENDING := {"name": "Fine, Thank You", "steps": [
	["n", "A year on. Nothing much happens, and all of it goes fine."],
	["s", "neutral", "I made a list of this year's highlights. Item one: everything was fine. Item two: see item one."],
	["n", "The Hall opens at nine and closes at six. The barley is warm. You both sleep about the right amount. The Pigeon stays disappointed, which is also about the right amount."],
	["s", "bright", "Same again next year? ...Good. I'll copy the list out. It's very short. It's a good list."],
]}

## Played after the story ending, for the need you gave least. She handled it her own contrary way, and it worked.
const CONTRARY_CODAS := {
	"rest": {"name": "Hostess on Break", "steps": [
		["n", "Nobody ever made Aria sit down. So, in the end, she booked herself in."],
		["n", "A new line appears on the Hall rota, in her neatest hand: 2:00 TO 2:20, HOSTESS ON BREAK. VERY OFFICIAL. DO NOT WELCOME."],
		["s", "bright", "Welcome to my nap! ...I welcome myself to it. It's the only way I'll go. I run it like an event. There's a sign-in sheet. I'm the only name on it."],
		["s", "flustered", "Zephir tried to book a pull during it. I pointed at the sign without opening my eyes. He read it out loud, nodded, and came back after. I've never felt so powerful."],
		["n", "Twenty minutes becomes forty. The Constellation's next review calls the Hall 'unusually calm'. Aria frames the line and hangs it over the bench she naps on."],
		["s", "dozing", "You can come to the next one. You have to sign in. ...I've already written your name. It's under mine."],
	]},
	"closeness": {"name": "The Annexe", "steps": [
		["n", "You were never much for sitting close and doing nothing. Aria noticed. Aria, being Aria, opened a branch office."],
		["n", "One morning there is a tiny desk outside your cabin door. A tiny banner. A cup of barley, still warm. A sign: SUMMONING HALL (ANNEXE). OPEN WHENEVER {name} IS."],
		["s", "bright", "Welcome! I'm the hostess here too. You don't have to do anything. You just have to walk past. I'm very good at walk-pasts."],
		["s", "flustered", "Every time you go in or out, I get a second of you. I counted. It's forty seconds a day. Some treaties get less."],
		["n", "The forty seconds add up. By spring you've stopped walking past. Most mornings you sit on the corner of the tiny desk, and she pretends to process your paperwork."],
		["s", "neutral", "Form one: how are you. The real answer. ...Stamped. Approved. Same time tomorrow."],
	]},
	"own": {"name": "Clause Zero", "steps": [
		["n", "Nobody ever carried half her pile, or helped her send a single no. So Aria found a loophole. She is, after all, a professional."],
		["s", "neutral", "Clause zero. I put it at the very top of every treaty, before anyone's awake enough to read. 'The parties agree the hostess is off on Sundays.'"],
		["s", "flustered", "Nobody reads clause zero. Eleven systems have signed it. Two of them gave their own staff Sundays too, by accident. I'm a menace."],
		["n", "Sundays become hers. Then, because she wrote the clause to be a little ambiguous, Sunday afternoons become yours as well."],
		["s", "bright", "I never said no once. I wrote it down very small and everyone said yes for me. ...It still counts. The goat's in clause nine, if you were wondering."],
	]},
	"intimacy": {"name": "RSVP", "steps": [
		["n", "You were always the one who said goodnight at the door. So one evening a card slides under it. Thick paper. Gold edge. Her very best handwriting."],
		["s", "flustered", "It's an invitation. To the little room. There's a dress code. The dress code is 'whatever'. I agonised over that word for an hour."],
		["n", "There are three boxes: YES, YES (LATER), and NO (BUT COME FOR BARLEY). You tick the first. She had already ticked it in pencil, very faintly, just in case."],
		["s", "bright", "You came! I mean, welcome. I mean... no. I'm not saying welcome. I'm closing the door now. That's the rest of the invitation."],
		["n", "What happens after is nobody's business. In the morning the sign on the door says CLOSED FOR A PRIVATE EVENT, and underneath, smaller: AGAIN."],
	]},
}
