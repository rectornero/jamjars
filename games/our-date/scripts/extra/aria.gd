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
]

## Why tonight isn't the night, when a need is low (or the hearts aren't there yet).
const NOT_TONIGHT := {
	"rest": "Aria yawns so hard mid-sentence she has to start the sentence over. \"I want to. I'd fall asleep on you halfway through the asking. Tuck me in instead?\"",
	"closeness": "\"I've smiled at four hundred people today and I haven't really seen you once. Sit with me first. Tonight I just want to hold your hand like a person, not a contract.\"",
	"timeoff": "\"I'm on the early shift. If you stay, I'll lie awake doing the arithmetic. Ask me again on a night I said no to somebody else.\"",
	"notes": "She glances at the stack of treaty notes on her desk, then at you, with real regret. \"If I close that door with these out here, I'll be thinking about clause forty. You deserve all of me. Not most of me.\"",
	"hearts": "\"I like you. I like you a lot. But I want to know how you take your barley before I know how you take up a pillow. Next time. Ask again next time.\"",
}
