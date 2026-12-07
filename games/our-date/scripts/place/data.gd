extends RefCounted
## Contrary Quest: Our Place. All words and tables. JJ-only lore: nothing here is Starchasers canon
## unless Starchasers already says it (barley over coffee, Laura's ledger, Charlotte's match and
## empty mana, Lucene's secret serial, Zephir's rewinds, Aria's Hall, the Leech asleep in the engine).

const TITLE := "Contrary Quest: Our Place"
const PITCH := [
	"Sit with the crew of the Contrary between voyages and talk about their lives, and yours.",
	"They ask you questions, remember your answers, and tell each other about you.",
	"Bonds only grow. Nothing fades while you're away, and every evening ends when you say so.",
]

const ROOMS := {
	"ourplace": {"name": "Our Place", "blurb": "The old cargo hold. The crew cleared it for you.", "tex": "res://assets/place/rooms/ourplace.jpg"},
	"galley": {"name": "The Galley", "blurb": "Barley on the stove. Never coffee.", "tex": "res://assets/place/rooms/galley.jpg"},
	"bridge": {"name": "The Bridge", "blurb": "The stars go by slower than you'd think.", "tex": "res://assets/place/rooms/bridge.jpg"},
	"engine": {"name": "Engine Room", "blurb": "The Leech is asleep under its blanket. Speak softly.", "tex": "res://assets/place/rooms/engine.jpg"},
	"beach": {"name": "Shore Leave: the Beach", "blurb": "Lanterns over the water.", "tex": "res://assets/place/rooms/beach.jpg"},
	"gardens": {"name": "Shore Leave: Sonnet", "blurb": "The lemon gardens. Everybody here drinks chamomile.", "tex": "res://assets/place/rooms/gardens.jpg"},
}
const ROOM_ORDER := ["ourplace", "galley", "bridge", "engine", "beach", "gardens"]

## Where each crew member spends an evening: a turn count, never the real clock.
const SCHEDULE := {
	"nero": ["bridge", "beach", "ourplace", "galley", "gardens"],
	"laura": ["galley", "bridge", "gardens", "ourplace", "bridge"],
	"charlotte": ["engine", "gardens", "galley", "beach", "ourplace"],
	"aria": ["ourplace", "galley", "beach", "gardens", "bridge"],
	"zephir": ["bridge", "engine", "engine", "ourplace", "beach"],
	"lucene": ["engine", "ourplace", "gardens", "bridge", "galley"],
	"mara": ["galley", "engine", "beach", "gardens", "ourplace"],
	"matilda": ["beach", "ourplace", "bridge", "galley", "engine"],
}

const CREW_ORDER := ["nero", "laura", "charlotte", "aria", "zephir", "lucene", "mara", "matilda"]

## listen: how much each way of listening warms them (3 = loves it, 1 = fine, never a loss).
## taste: how much each kind of answer warms them.
const CREW := {
	"nero": {
		"name": "Nero", "role": "The captain", "color": "#e2a72e",
		"listen": {"ask": 1, "share": 2, "tease": 3, "quiet": 2},
		"taste": {"lazy": 3, "plan": 1, "kind": 2, "bold": 2},
		"react": {
			"lazy": "Finally. Someone on this ship who gets it.",
			"plan": "Laura's going to adopt you. I'm warning you now.",
			"kind": "That's a good answer. Annoyingly good.",
			"bold": "Ha! Don't say that near the helm, I might listen.",
		},
		"recall": "You told me you %s. I've been stealing that idea.",
		"gossip": "Nero says you %s. He sounded impressed, which is rare.",
		"hello": ["Oh, it's you. Sit. The chair's warm, I've been in it for hours.", "Captain's orders: sit down and do nothing with me.", "You found me. Don't tell Laura where I am."],
		"keepsake": {"id": "ks_nero", "name": "Nero's folded star map", "tex": "res://assets/place/decor/gear_folded_starmap.png",
			"blurb": "Every route he never took, folded small. He says you can pick the next one."},
	},
	"laura": {
		"name": "Laura", "role": "Keeper of the ship's log", "color": "#c95a54",
		"listen": {"ask": 3, "share": 2, "tease": 1, "quiet": 1},
		"taste": {"lazy": 1, "plan": 3, "kind": 2, "bold": 1},
		"react": {
			"lazy": "I'll write that down as 'resting, scheduled'. It's the only way I can bear it.",
			"plan": "Oh. Oh, that's lovely. Can I see the list sometime?",
			"kind": "You're the reason ships hold together. Not the engines.",
			"bold": "I'm going to pretend I didn't hear that, for the log's sake.",
		},
		"recall": "I noted that you %s. Page forty-one. I underlined it.",
		"gossip": "Laura mentioned you %s. She'd already written it in the log.",
		"hello": ["You're right on time. I mean that as the highest compliment.", "Sit, sit. I've just finished balancing the ledger and I need a witness.", "Mind the pages. Actually, no, sit on them, I'll redo them."],
		"keepsake": {"id": "ks_laura", "name": "Laura's spare ledger quill", "tex": "res://assets/place/decor/wish_ledger_quill.png",
			"blurb": "She bought two, in case. You are now the in case."},
	},
	"charlotte": {
		"name": "Charlotte", "role": "The summoner", "color": "#e0a03a",
		"listen": {"ask": 1, "share": 1, "tease": 2, "quiet": 3},
		"taste": {"lazy": 2, "plan": 1, "kind": 2, "bold": 3},
		"react": {
			"lazy": "Hmph. Fine. That's... not a terrible answer.",
			"plan": "Lists. Of course. You and Laura can be boring together.",
			"kind": "D-don't look at me like that when you say nice things.",
			"bold": "Now THAT is an answer. You'd make a decent summoner.",
		},
		"recall": "You said you %s. I wasn't listening. I just remember it. By accident.",
		"gossip": "Charlotte claims you %s. She said it like she didn't care. She cared.",
		"hello": ["What. I'm not waiting for anyone. Sit if you want.", "My match is out. Don't ask. Sit.", "Oh. It's you. Good. I mean. Whatever."],
		"keepsake": {"id": "ks_charlotte", "name": "A crumb of Charlotte's mana", "tex": "res://assets/place/decor/wish_mana_crumb.png",
			"blurb": "She swears she has plenty. She gave you the last crumb anyway."},
	},
	"aria": {
		"name": "Aria", "role": "Hostess and diplomat", "color": "#9c7fd6",
		"listen": {"ask": 2, "share": 3, "tease": 2, "quiet": 1},
		"taste": {"lazy": 2, "plan": 1, "kind": 3, "bold": 2},
		"react": {
			"lazy": "That sounds wonderful. Can I come?",
			"plan": "You'd do so well at the Hall. That's a compliment, I think.",
			"kind": "Oh, you. Come here, you deserve a flower.",
			"bold": "Ooh. I'd follow you. Not too far. A medium distance.",
		},
		"recall": "Remember when you told me you %s? I told the flowers. They agreed.",
		"gossip": "Aria told everyone you %s. Warmly. At length.",
		"hello": ["Welcome, welcome! Ah, sorry, Hall habit. Hi. Sit with me?", "I saved you a seat. I save everyone a seat, but yours is the good one.", "You came! Tonight I'm off duty, so I'm all yours."],
		"keepsake": {"id": "ks_aria", "name": "Aria's pressed flower", "tex": "res://assets/place/decor/keepsake_pressed_flower.png",
			"blurb": "From the basket she carries to the Hall. Not for sale, she says, and laughs."},
	},
	"zephir": {
		"name": "Zephir", "role": "The chronomancer", "color": "#7f6bd0",
		"listen": {"ask": 2, "share": 1, "tease": 1, "quiet": 3},
		"taste": {"lazy": 3, "plan": 2, "kind": 1, "bold": 1},
		"react": {
			"lazy": "Correct.",
			"plan": "Efficient. I'd only rewind it twice.",
			"kind": "Mm. Noted. Kindly.",
			"bold": "I've seen how that ends. Twice. You'll be fine.",
		},
		"recall": "You said you %s. I rewound to hear it again. Don't be flattered.",
		"gossip": "Zephir reported, flatly, that you %s. From him that's a sonnet.",
		"hello": ["...", "You're here. Good. I didn't have to rewind to find you.", "Sit. Don't talk yet. Okay. Now."],
		"keepsake": {"id": "ks_zephir", "name": "Zephir's pocket hourglass", "tex": "res://assets/place/decor/wish_pocket_hourglass.png",
			"blurb": "He doesn't need it. That's why he can give it away."},
	},
	"lucene": {
		"name": "Lucene", "role": "Apprentice wizard", "color": "#e98fa6",
		"listen": {"ask": 3, "share": 2, "tease": 1, "quiet": 1},
		"taste": {"lazy": 1, "plan": 2, "kind": 3, "bold": 2},
		"react": {
			"lazy": "Ha! You sound like Charlotte. Don't tell her I said that.",
			"plan": "I like that. Stories need a plan, even the messy ones.",
			"kind": "Oh. That's going in a chapter. Not with your name! Probably.",
			"bold": "That's a heroine line. Or a hero line. A very good line.",
		},
		"recall": "You said you %s. I may have given that to a character. A nice one!",
		"gossip": "Lucene says you %s. Then she wrote something down very fast.",
		"hello": ["Oh! Hi! I wasn't writing. I was... studying. Literarily. No. Studying.", "Come in, the lantern's bright enough for two.", "You came at the perfect moment. I'm stuck on a sentence."],
		"keepsake": {"id": "ks_lucene", "name": "A signed first chapter", "tex": "res://assets/place/decor/keepsake_letter.png",
			"blurb": "Signed with a pen name. You know whose. You won't tell."},
	},
	"mara": {
		"name": "Mara", "role": "The bruiser", "color": "#6f9a5c",
		"listen": {"ask": 2, "share": 3, "tease": 2, "quiet": 1},
		"taste": {"lazy": 1, "plan": 1, "kind": 3, "bold": 3},
		"react": {
			"lazy": "Naps are good! I can't do them. I tried once. I fixed the bed instead.",
			"plan": "Ooh, organised. You and Laura should start a club. I'll bring snacks.",
			"kind": "C'mere. No, really, come here, I'm hugging you. Too late, I'm hugging you.",
			"bold": "YES. That's the spirit! Let's go right now! ...Or after dinner.",
		},
		"recall": "You told me you %s! I told the hammer. The hammer approves.",
		"gossip": "Mara told the whole galley you %s. Loudly. With hand gestures.",
		"hello": ["There you are! Sit! Mind the hammer, it's napping.", "Hi hi hi! I saved you the good stool. I fixed it this morning.", "You came! Okay, I'm calm. I'm very calm. Sit!"],
		"keepsake": {"id": "ks_mara", "name": "Mara's patched gloves", "tex": "res://assets/place/decor/keepsake_mara_gloves.png",
			"blurb": "Her first pair. Mended so many times there's hardly any of the first pair left."},
	},
	"matilda": {
		"name": "Matilda", "role": "The ex-guard", "color": "#b0412e",
		"listen": {"ask": 2, "share": 2, "tease": 1, "quiet": 3},
		"taste": {"lazy": 1, "plan": 2, "kind": 3, "bold": 2},
		"react": {
			"lazy": "Ha. Guards dream about that answer, you know.",
			"plan": "Good. Someone who plans is someone who comes home.",
			"kind": "That's the right answer. The one nobody trains you for.",
			"bold": "Brave. Just tell someone where you're going first. Me, ideally.",
		},
		"recall": "You said you %s. I keep it on the ring with the keys. Figuratively.",
		"gossip": "Matilda mentioned you %s. She says it like a report, but she smiled.",
		"hello": ["Evening. I checked the locks. We're safe. Sit.", "There you are. I'd saved a spot facing the door. For me. Yours is the comfy side.", "Sit, sit. My shift's over. I keep forgetting that I don't have shifts anymore."],
		"keepsake": {"id": "ks_matilda", "name": "Matilda's old guard badge", "tex": "res://assets/place/decor/wish_old_guard_badge.png",
			"blurb": "From the empire she left. She doesn't need it to know who she guards now."},
	},
}

## Ways to listen. The button shows the label; the crew member's reply comes from the talk.
const LISTEN := {
	"ask": "Ask more",
	"share": "Share something of yours",
	"tease": "Tease them a little",
	"quiet": "Just stay with them",
}
const LISTEN_ORDER := ["ask", "share", "tease", "quiet"]

## Questions the crew ask you. Each answer: [tag, what you say, what they remember (after "you")].
const QUESTIONS := {
	"sleep": {"q": "What do you do when you can't sleep?", "a": [
		["lazy", "Stay in bed and wait it out.", "wait out sleepless nights in bed"],
		["plan", "Write tomorrow's list.", "write lists when you can't sleep"],
		["kind", "Check if anyone else is awake.", "check on whoever's awake at night"],
		["bold", "Go for a walk. Anywhere.", "go walking when you can't sleep"]]},
	"home": {"q": "What's the place you come from like?", "a": [
		["lazy", "Quiet. Nothing happened, and I liked it.", "come from a quiet place you liked"],
		["plan", "Tidy streets. Trains on time.", "come from a place where trains run on time"],
		["kind", "Small. Everyone knew my name.", "come from a place where everyone knew your name"],
		["bold", "Loud. I left the first chance I got.", "left home the first chance you got"]]},
	"drink": {"q": "Barley or chamomile?", "a": [
		["lazy", "Whatever's already made.", "drink whatever's already made"],
		["plan", "Barley mornings, chamomile nights.", "keep barley for mornings and chamomile for nights"],
		["kind", "Whatever you're having.", "drink whatever your company drinks"],
		["bold", "Both. Same cup.", "mix barley and chamomile in one cup"]]},
	"wish": {"q": "If a pull granted you one small wish, what would it be?", "a": [
		["lazy", "A day with nothing in it.", "would wish for a day with nothing in it"],
		["plan", "A map that's always right.", "would wish for a map that's always right"],
		["kind", "A letter from someone I miss.", "would wish for a letter from someone you miss"],
		["bold", "A ticket to the edge of the chart.", "would wish for a ticket to the edge of the chart"]]},
	"rain": {"q": "Rainy day aboard. What's the plan?", "a": [
		["lazy", "A blanket and a window.", "spend rainy days with a blanket and a window"],
		["plan", "Finally sort my bag.", "sort your bag on rainy days"],
		["kind", "Cook something for everyone.", "cook for everyone when it rains"],
		["bold", "Ask the captain to fly into the storm.", "want to fly into storms"]]},
	"proud": {"q": "What's something you're quietly proud of?", "a": [
		["lazy", "I've never once rushed a nap.", "have never rushed a nap"],
		["plan", "I've never missed a deadline.", "have never missed a deadline"],
		["kind", "I kept a promise for years.", "kept a promise for years"],
		["bold", "I said yes to this ship.", "said yes to this ship"]]},
	"fear": {"q": "What scares you, honestly?", "a": [
		["lazy", "Being busy forever.", "are scared of being busy forever"],
		["plan", "Not knowing what comes next.", "are scared of not knowing what's next"],
		["kind", "People I love being lonely.", "are scared of the people you love being lonely"],
		["bold", "Standing still.", "are scared of standing still"]]},
	"song": {"q": "What song would you play to the whole ship?", "a": [
		["lazy", "Something slow enough to sleep to.", "would play the ship a lullaby"],
		["plan", "Something with a steady beat.", "like songs with a steady beat"],
		["kind", "Something everyone can sing.", "would pick a song everyone can sing"],
		["bold", "Something loud. Very loud.", "would play the ship something very loud"]]},
	"friend": {"q": "What makes someone a friend, to you?", "a": [
		["lazy", "They don't mind silence.", "think friends are people who don't mind silence"],
		["plan", "They show up when they said.", "think friends show up when they said"],
		["kind", "They notice when you're off.", "think friends notice when you're off"],
		["bold", "They'd jump with you.", "think friends are people who'd jump with you"]]},
	"keep": {"q": "If you could keep one thing from today, what would it be?", "a": [
		["lazy", "The nap.", "would keep today's nap"],
		["plan", "The list I finished.", "would keep the list you finished"],
		["kind", "This conversation.", "would keep a long talk with the crew"],
		["bold", "The view from the bridge.", "would keep the view from the bridge"]]},
	"morning": {"q": "Are you a morning person?", "a": [
		["lazy", "Mornings are a rumour.", "think mornings are a rumour"],
		["plan", "Up early. It's the quietest hour.", "get up early for the quietest hour"],
		["kind", "I'm whatever the person next to me needs.", "become a morning person for whoever needs one"],
		["bold", "I've never been to bed early enough to find out.", "have never gone to bed early enough to find out"]]},
	"comfort": {"q": "What do you eat on a bad day?", "a": [
		["lazy", "Toast. Standing up.", "eat toast standing up on bad days"],
		["plan", "Soup I made on a good day, for exactly this.", "freeze soup on good days for the bad ones"],
		["kind", "Whatever someone cooks for me. That's the point.", "let someone cook for you on bad days"],
		["bold", "Something spicy enough to forget the day.", "eat something spicy enough to forget the day"]]},
	"laugh": {"q": "What always makes you laugh?", "a": [
		["lazy", "Someone falling asleep mid-sentence.", "laugh when someone falls asleep mid-sentence"],
		["plan", "A pun I saw coming three lines early.", "laugh at puns you saw coming three lines early"],
		["kind", "Other people laughing. It's catching.", "laugh because other people are laughing"],
		["bold", "My own mistakes. Loudly.", "laugh at your own mistakes, loudly"]]},
	"spot": {"q": "Where's your favourite spot on the Contrary?", "a": [
		["lazy", "Anywhere with a cushion.", "like any spot with a cushion"],
		["plan", "The galley. You know where everything is.", "like the galley because you know where everything is"],
		["kind", "Wherever the most people are.", "like wherever the most people are"],
		["bold", "The very front of the bridge, nose to the glass.", "like the front of the bridge, nose to the glass"]]},
	"learn": {"q": "What would you like to learn while you're with us?", "a": [
		["lazy", "How to nap anywhere. From the expert.", "want to learn to nap anywhere"],
		["plan", "How the accounts work. Properly.", "want to learn how the accounts work"],
		["kind", "Everyone's birthday. Without a list.", "want to learn everyone's birthday without a list"],
		["bold", "How to steer. Just once. Briefly.", "want to steer the ship, just once"]]},
	"gift": {"q": "What's the best present anyone ever gave you?", "a": [
		["lazy", "A whole afternoon with nothing in it.", "once got a whole empty afternoon as a present"],
		["plan", "A notebook with my name already on the first page.", "once got a notebook with your name on the first page"],
		["kind", "Someone remembering a thing I said once.", "count being remembered as the best present"],
		["bold", "A map with one place circled and no explanation.", "once got a map with one place circled and no explanation"]]},
}
const QUESTION_ORDER := ["drink", "home", "sleep", "wish", "rain", "song", "friend", "proud", "fear", "keep", "morning", "comfort", "laugh", "spot", "learn", "gift"]

## Warmth needed to open each story talk (index 0..3) and the last visit to Our Place (4).
const THRESHOLDS := [0, 5, 11, 18, 26]
const LANTERNS := 5

## Story talks. lines: [mood, text] (mood: neutral, happy, shy). listen: one reply per way of listening.
const TALKS := {
	"nero": [
		{"title": "Two coats", "lines": [
			["neutral", "People ask why I have two coats. The black one is the captain's. It came with the job."],
			["happy", "The olive one is mine. I was wearing it when I got summoned. I'd been napping in it."],
			["neutral", "So the first thing the galaxy ever saw of me was a man who'd just woken up. Fair, honestly."]],
		 "listen": {"ask": ["neutral", "Which one do I like more? The one I'm not supposed to be wearing. Always."],
			"share": ["happy", "See, that's a good story. Better than mine. Mine's just a nap with consequences."],
			"tease": ["happy", "Are you mocking the captain's fashion? Good. Somebody has to."],
			"quiet": ["neutral", "...Yeah. It's nice, just sitting. Nobody does this on the Hall's ships."]},
		 "ask": "drink"},
		{"title": "Lazy, on purpose", "lines": [
			["neutral", "Everyone thinks I'm lazy. They're right. But it's a strategy."],
			["neutral", "If I rush, I make the obvious plan. If I wait, the obvious plan falls apart by itself, and the good one shows up."],
			["shy", "Okay, sometimes I just wait. And nothing shows up. And Laura has to save us."]],
		 "listen": {"ask": ["neutral", "How do I know when to stop waiting? I don't. Laura tells me. Usually by shouting."],
			"share": ["happy", "So you've got a strategy too. We should form a union of people who sit down."],
			"tease": ["happy", "Hey. A captain who naps is a captain who's rested. Write that down."],
			"quiet": ["neutral", "You get it. You don't have to say anything, you just get it."]},
		 "ask": "wish"},
		{"title": "The first pull", "lines": [
			["neutral", "The first time Aria's Hall pulled us, everyone was hoping for Alfred's party. The shiny ones."],
			["shy", "And out comes us. Four people nobody advertised. You could hear the disappointment. Literally, someone said 'oh'."],
			["happy", "Best 'oh' of my life. That 'oh' gave me a ship. And a crew. And now, apparently, you."]],
		 "listen": {"ask": ["neutral", "Did it hurt? A little. For about a day. Then Laura made a schedule and I forgot to be sad."],
			"share": ["happy", "Nobody advertised you either, huh. Good. The unadvertised ones are the best ones."],
			"tease": ["shy", "Hey, I heard that 'oh' in your voice just now. Rude. Accurate. Rude."],
			"quiet": ["neutral", "Thanks for not saying anything clever. It's nicer like this."]},
		 "ask": "proud"},
		{"title": "What a captain is for", "lines": [
			["neutral", "Can I tell you a secret? I don't know how to captain. Nobody taught me."],
			["neutral", "So I just make sure everyone gets to sleep, eats something, and has somebody to talk to."],
			["shy", "That last one I couldn't always do. There's only one of me. And then you came aboard."]],
		 "listen": {"ask": ["neutral", "Who talks to me? Lately? You. I didn't plan that. It's my best unplanned thing."],
			"share": ["happy", "Then we've both been doing it right. Without a manual. Look at us."],
			"tease": ["happy", "Yes, yes, I'm sentimental. Don't tell anyone. Captain's orders."],
			"quiet": ["shy", "...Thanks for staying. That's all. That's the whole thing."]},
		 "ask": "fear"},
	],
	"laura": [
		{"title": "The log", "lines": [
			["neutral", "This is the ship's log. And the accounts. And a list of everyone's birthdays."],
			["happy", "If something happens on the Contrary, it goes in here. Including you, now. Page thirty-nine."],
			["shy", "I hope that's alright. I wrote you down in my nicest handwriting."]],
		 "listen": {"ask": ["happy", "What's on page thirty-nine? 'Arrived. Polite. Didn't touch the ledger.' Top marks."],
			"share": ["happy", "You keep notes too? Oh, we're going to get along terribly well."],
			"tease": ["shy", "It is NOT a diary. It's a log. With feelings in the margins. Different thing."],
			"quiet": ["neutral", "Mm. You can sit while I write. It's nice to have someone in the room."]},
		 "ask": "home"},
		{"title": "Round numbers", "lines": [
			["neutral", "Do you know what a wish costs at the Hall? A hundred and sixty Terasparks."],
			["shy", "A hundred and sixty! Who picks that? It's not round, it's not anything. It itches."],
			["happy", "I'm going to fix it. One day it'll be a hundred and fifty, and I'll know I did that."]],
		 "listen": {"ask": ["neutral", "How? Paperwork. Persistence. And possibly yelling, politely, at a very large machine."],
			"share": ["happy", "You have one of those itches too? Then you understand. Nobody understands."],
			"tease": ["shy", "Yes, I know it's ten Terasparks. It's the PRINCIPLE."],
			"quiet": ["neutral", "...Thank you for not telling me it doesn't matter. It matters to me."]},
		 "ask": "rain"},
		{"title": "When the plan breaks", "lines": [
			["neutral", "I'm very good while the plan holds. Unbeatable, Nero says."],
			["shy", "When it breaks, I freeze. Everyone else is improvising and I'm still on step four."],
			["neutral", "Nero is good at the breaking part. That's why it works. But I wish I were too."]],
		 "listen": {"ask": ["neutral", "What helps? Someone saying, out loud, 'new step four'. Then I can go again."],
			"share": ["happy", "So it happens to you too. Somehow that makes it less frightening."],
			"tease": ["happy", "Step four: be teased by a passenger. Fine. Noted. Breathing again."],
			"quiet": ["neutral", "You didn't try to fix it. I think that's what I needed."]},
		 "ask": "fear"},
		{"title": "A page for you", "lines": [
			["neutral", "I counted. You have more pages in the log than the engine does."],
			["happy", "Not because you broke anything. Because things kept happening when you were around."],
			["shy", "Good things. Crew things. I've started a new section. I didn't title it yet. I'm saving the title."]],
		 "listen": {"ask": ["shy", "What would I title it? ...Maybe 'Ours'. As in, the whole crew's. Is that too much? It's too much."],
			"share": ["happy", "You'd write a page about me? In your nicest handwriting? Oh. Okay. Okay."],
			"tease": ["shy", "I am not getting sentimental, it's the lamp. The lamp is very warm."],
			"quiet": ["happy", "We can just sit with the new page. It's blank. I like it blank, for now."]},
		 "ask": "keep"},
	],
	"charlotte": [
		{"title": "The match", "lines": [
			["neutral", "Yes, my wand is a match. A big one. No, it's not a joke. Stop smiling."],
			["shy", "It's out most of the time. My mana's always empty. It's fine. I'm fine."],
			["happy", "Anyway, a wand that's out can't run out. Think about that."]],
		 "listen": {"ask": ["shy", "Why a match? ...Because it's the only thing that ever lit for me. Don't make it weird."],
			"share": ["neutral", "Hm. So you run on empty too. Fine. We can be empty together. Quietly."],
			"tease": ["happy", "Oh, you think you're funny? You ARE funny. Ugh."],
			"quiet": ["happy", "...Good. You didn't ask. People always ask. Thanks."]},
		 "ask": "drink"},
		{"title": "About Lucene", "lines": [
			["neutral", "I'm a summoner. I can't cast without my implement. My implement is a person. Lucene."],
			["shy", "She's better at magic than me. More careful. She reads the whole book before she tries the spell."],
			["shy", "I'm, um. Nicer to her than to other people. She's my best friend. Don't mention it. Ever."]],
		 "listen": {"ask": ["shy", "Why nicer? Because she's... she makes it easy. Best friends are like that."],
			"share": ["neutral", "You've got someone like that? Then you know. You don't say it. You just know."],
			"tease": ["shy", "I am NOT going soft! It's the match! It just lit! Look, it's lit!"],
			"quiet": ["happy", "Yeah. Just... yeah. You're alright, you know that?"]},
		 "ask": "friend"},
		{"title": "The Leech", "lines": [
			["neutral", "You know the thing asleep in the engine room? The Leech? I beat it."],
			["happy", "It tried to drink my strength and found nothing there. Ha! Empty mana, best defence in the galaxy."],
			["shy", "...Sometimes I come down and sit with it. It was hungry for so long. I get that."]],
		 "listen": {"ask": ["neutral", "Does it remember me? It purrs. I think. Leeches might not purr. It purrs."],
			"share": ["neutral", "You've been that hungry too, huh. Then you can sit with it with me. Sometimes."],
			"tease": ["happy", "Yes, the great Charlotte visits her defeated enemy to pat it. So what."],
			"quiet": ["happy", "Shh. It's sleeping. ...Thanks for whispering. Most people don't."]},
		 "ask": "sleep"},
		{"title": "Plenty", "lines": [
			["neutral", "Lucene says I should say nice things out loud. As practice."],
			["shy", "So. Um. I like it when you sit here. The engine room's less loud with you in it."],
			["happy", "There. Said it. Practice over. Forever. Don't make me do that again."]],
		 "listen": {"ask": ["shy", "Did I mean it? Obviously I meant it. Why would I practice a lie?"],
			"share": ["happy", "You... like sitting with me too? Hm. Good. That's mutual. Practice over."],
			"tease": ["shy", "I will light this match. I WILL. ...It's out. Never mind."],
			"quiet": ["happy", "Yeah. Let's just sit. That's the best kind of nice, anyway."]},
		 "ask": "keep"},
	],
	"aria": [
		{"title": "Hostess", "lines": [
			["happy", "At the Hall, I welcome every new Commander. Every single one. I mean it every time."],
			["neutral", "I sell the banners too. I believe in them. I think. I believe in the people pulling, anyway."],
			["shy", "Out here on the ship, nobody needs to buy anything from me. It's strange. It's nice."]],
		 "listen": {"ask": ["neutral", "What's the hardest part? Smiling when I can see someone's tired. I want to send them to bed."],
			"share": ["happy", "You've worked a counter too? Then you know the smile that's real and the one that's paid."],
			"tease": ["happy", "Welcome, welcome! Ah, see, I can't turn it off. You're doomed now."],
			"quiet": ["neutral", "This is lovely. Nobody's asking me for anything. Just this."]},
		 "ask": "home"},
		{"title": "The double shift", "lines": [
			["neutral", "Once I worked the Hall's big campaign and got the Contrary through customs on the same day."],
			["happy", "I talked the officers into a contract they never quite read. It was a very nice contract!"],
			["shy", "Then I fell asleep mid-sentence on the bridge. Nobody woke me. I found a blanket on me."]],
		 "listen": {"ask": ["shy", "Who put the blanket there? Nobody admits it. I think it was everyone, one corner each."],
			"share": ["happy", "You've done a double shift too? Then here. This cushion is yours. Official."],
			"tease": ["happy", "I did NOT snore. Laura has it in the log. She's wrong. ...She's never wrong."],
			"quiet": ["neutral", "You'd have let me sleep too, wouldn't you? I can tell."]},
		 "ask": "rain"},
		{"title": "Flowers", "lines": [
			["neutral", "I carry flowers everywhere. People think it's decoration."],
			["happy", "It's for giving. If someone looks lost, a flower is easier than a speech."],
			["shy", "I ran out once, in the Weary Reach. I gave someone a leaf. They cried. Good crying!"]],
		 "listen": {"ask": ["neutral", "Who gets the last one? Whoever needs it. Sometimes that's me. I'm allowed."],
			"share": ["happy", "You leave little things for people too? Oh, we'd be dangerous at a market."],
			"tease": ["happy", "A leaf IS a flower. Just early. Very early."],
			"quiet": ["neutral", "Here. No reason. Just a flower. Take it."]},
		 "ask": "song"},
		{"title": "Off duty", "lines": [
			["neutral", "Can I tell you something I don't say at the Hall? I don't always know who I am off duty."],
			["shy", "The hostess knows exactly what to say. Me? I'm still finding out."],
			["happy", "But in here, with you, I think I'm someone who laughs at bad jokes. That's a start!"]],
		 "listen": {"ask": ["neutral", "What else? I like pressing flowers. I hate cold tea. I sing when I think nobody's listening."],
			"share": ["happy", "You're still finding out too? Then let's find out together. Slowly."],
			"tease": ["happy", "Bad jokes, yes. Yours, mostly. I'm a fan."],
			"quiet": ["shy", "Thank you for not deciding who I am for me. People do that a lot."]},
		 "ask": "proud"},
	],
	"zephir": [
		{"title": "Rewind", "lines": [
			["neutral", "I don't prepare spells. Too much work."],
			["neutral", "I cast, see how it goes wrong, and rewind to just before. Then I cast the right one."],
			["neutral", "Everyone thinks it's genius. It's laziness with extra steps backwards."]],
		 "listen": {"ask": ["neutral", "How far back? A few breaths. Further gives me a headache and a strong opinion about soup."],
			"share": ["happy", "You also skip the boring part. Mm. Respect."],
			"tease": ["shy", "Yes, I rewound this conversation once already. No, I won't tell you what you said."],
			"quiet": ["happy", "Good silence. I'd keep this one."]},
		 "ask": "sleep"},
		{"title": "The ancients", "lines": [
			["neutral", "I study the ancients. They left very little. Mostly lists."],
			["neutral", "Shopping lists. Chore lists. One list of names, all crossed out except one."],
			["shy", "I think about that one name a lot. Somebody was the last thing on someone's mind."]],
		 "listen": {"ask": ["neutral", "What was the name? Unreadable. I prefer it that way. It could be anyone's."],
			"share": ["neutral", "You keep things like that too. Small, unfinished things. Hm."],
			"tease": ["neutral", "No, it wasn't 'Zephir'. I checked. Twice."],
			"quiet": ["happy", "...Yes. Exactly that. You understand without words. Efficient."]},
		 "ask": "keep"},
		{"title": "The one I don't rewind", "lines": [
			["neutral", "There's one evening I never rewind. Our first night on the Contrary."],
			["neutral", "Nero fell asleep at the helm. Laura cried at the accounts. Charlotte set the galley curtains on fire."],
			["happy", "It was terrible. I wouldn't change a breath of it."]],
		 "listen": {"ask": ["happy", "Why not fix it? Because then it would be fine. Fine is forgettable."],
			"share": ["neutral", "You have a night like that. Mm. Keep it. Don't let anyone fix it."],
			"tease": ["shy", "I did not help with the curtains. I watched. Professionally."],
			"quiet": ["happy", "Mm. That's two evenings I won't rewind now."]},
		 "ask": "friend"},
		{"title": "No headache", "lines": [
			["neutral", "Observation: when you're here, I don't rewind anything."],
			["shy", "Either nothing goes wrong, or I don't mind when it does. Unclear which. Studying it."],
			["happy", "Hypothesis: good company. Further study required. Many evenings, with everyone."]],
		 "listen": {"ask": ["shy", "Is that a nice thing to say? I rewound it three times. It was the friendliest version."],
			"share": ["happy", "You feel the same. Data confirmed. Science is wonderful."],
			"tease": ["shy", "Stop grinning, I'm being scientific. ...Fine. Grin."],
			"quiet": ["happy", "This. This is the evening I'd keep."]},
		 "ask": "fear"},
	],
	"lucene": [
		{"title": "The lantern staff", "lines": [
			["happy", "This is my lantern staff! I study by its light. Every night."],
			["neutral", "Charlotte is the summoner and I'm her implement. It means she needs me to cast."],
			["shy", "I'm the more careful one. Someone has to read the instructions."]],
		 "listen": {"ask": ["happy", "What do I study? Light spells, mostly. And... other things. Literary things."],
			"share": ["happy", "You read the instructions too? Finally! An ally!"],
			"tease": ["shy", "I don't ALWAYS read the instructions. Just ninety-five percent of the time."],
			"quiet": ["neutral", "It's peaceful when the lantern's the only noise. Lanterns are very quiet."]},
		 "ask": "song"},
		{"title": "A secret", "lines": [
			["shy", "Can you keep a secret? Promise? Okay."],
			["shy", "There's a serial going around the ship. Very sappy. Everyone reads it. Even Zephir."],
			["happy", "I write it. Under a pen name. Please don't tell anyone. Especially Charlotte."]],
		 "listen": {"ask": ["shy", "What's it about? Two mages, best friends, who argue a lot. Definitely NOT based on anyone."],
			"share": ["happy", "You write things too? Oh, we have to trade pages. Secret pages. Secretly."],
			"tease": ["shy", "Don't look at me like that, I can see you guessing! Stop guessing!"],
			"quiet": ["happy", "Thank you for not making a big thing of it. It's my one secret thing."]},
		 "ask": "wish"},
		{"title": "Writer's block", "lines": [
			["neutral", "I'm stuck. The two heroes finally make up after a big fight, on a balcony, and I don't know what they say."],
			["shy", "Everything I write sounds like a poster. 'I find my strength when I'm with you.' Ugh."],
			["neutral", "Real people don't talk like that. Do they? Do you, with your friends?"]],
		 "listen": {"ask": ["neutral", "What would they say? Maybe nothing. Maybe one of them just sits down closer."],
			"share": ["happy", "Oh! That's better than anything I wrote. Can I steal it? I'm stealing it."],
			"tease": ["shy", "Those two mages are NOT based on anyone on this ship. Stop looking at the engine room."],
			"quiet": ["happy", "...Oh. They don't talk. They just stay, like friends do. That's it. That's the chapter."]},
		 "ask": "friend"},
		{"title": "A new character", "lines": [
			["neutral", "I added a new character to the serial. Not one of the two mages. A friend. A passenger with one bag."],
			["happy", "Everyone in the story trusts them. They listen. They ask good questions. They make the ship feel like home."],
			["shy", "Readers keep writing in asking for more of the passenger. I don't know where I got the idea."]],
		 "listen": {"ask": ["shy", "Is it you? ...Is it? I don't know! Maybe! Fiction is complicated!"],
			"share": ["happy", "You'd read it? Even knowing? Oh no. Oh, I'm so happy. Oh no."],
			"tease": ["shy", "The passenger is VERY different from you. Their bag is a different colour."],
			"quiet": ["happy", "You're smiling. I'm going to write that down. The smile, I mean."]},
		 "ask": "proud"},
	],
	"mara": [
		{"title": "The hammer", "lines": [
			["happy", "This is my hammer! I didn't name it. Everyone thinks I named it. I didn't."],
			["neutral", "I fix things with it. Doors, pipes, Wilhelm's wrench once. Mostly I fix things."],
			["shy", "Sometimes I hit things that weren't broken. Because I got excited. That's a separate list."]],
		 "listen": {"ask": ["happy", "What's the best thing I ever fixed? The galley stove. Barley for everyone. A hero's work."],
			"share": ["happy", "You fix things too? Oh, we have to fix something together. Anything. Is anything broken?"],
			"tease": ["shy", "I don't hit things THAT often. Okay. Medium often."],
			"quiet": ["neutral", "...Oh, this is nice. I don't usually sit still. You make it easy."]},
		 "ask": "drink"},
		{"title": "Too much", "lines": [
			["neutral", "People say I'm too much. Too loud, too fast, too many hugs."],
			["shy", "I try to turn it down. I count to three before I hug. I get to two."],
			["happy", "But on this ship nobody's asked me to turn it down. Not once. Not even Zephir."]],
		 "listen": {"ask": ["neutral", "Does it hurt when they say it? A bit. Then I go fix a pipe and feel better."],
			"share": ["happy", "Someone said that to you too? Then you're just the right amount. Officially."],
			"tease": ["happy", "One, two... I'm hugging you. I said I'd get to two."],
			"quiet": ["shy", "You let me be loud and you're still here. Thanks. That's big."]},
		 "ask": "friend"},
		{"title": "Family", "lines": [
			["neutral", "Nadir is family. Very precise. Every move exact. Our family dinners are very... calm. On one side of the table."],
			["shy", "I used to think I should be more like that. I practised being precise for a whole week."],
			["happy", "I broke three spoons. Precise spoons. It was a very precise week."]],
		 "listen": {"ask": ["neutral", "Do we get along? We do! We just get along at different speeds."],
			"share": ["happy", "You've got a family like that too? Then we can sit on the loud side of the table together."],
			"tease": ["happy", "Yes, I'm the fun one. Don't tell Nadir I said that. Nadir knows."],
			"quiet": ["neutral", "Mm. Families are big. It's nice to just think about it with someone."]},
		 "ask": "home"},
		{"title": "Quiet hugs", "lines": [
			["neutral", "I've been practising something. A quiet hug. For people who don't like big ones."],
			["shy", "You just sit next to someone. Close. Shoulders touching a little. That's the whole hug."],
			["happy", "Can I try it on you? I'm doing it. I'm sitting closer. This is the hug. Is it working?"]],
		 "listen": {"ask": ["shy", "How do I know if it worked? You're still here. That means it worked."],
			"share": ["happy", "You do quiet hugs too? We've been hugging this whole time! Ha!"],
			"tease": ["happy", "That's not a quiet laugh. That's a loud laugh. I'm proud of you."],
			"quiet": ["happy", "...Yep. It's working. It's definitely working."]},
		 "ask": "keep"},
	],
	"matilda": [
		{"title": "The keys", "lines": [
			["neutral", "People ask about the keys. There are thirty-one. They open almost everything."],
			["happy", "I collected them on duty. Doors that were locked on people who needed to get out."],
			["neutral", "I don't use them to get in. Only out. That's the rule I made for myself."]],
		 "listen": {"ask": ["neutral", "Which one's my favourite? The small one. It opened a nursery door in a flood."],
			"share": ["happy", "You have a rule like that? Good. Rules you make yourself are the ones you keep."],
			"tease": ["neutral", "No, none of them opens Laura's ledger drawer. I checked. For science."],
			"quiet": ["happy", "Mm. They're quieter when someone's listening. Strange, that."]},
		 "ask": "proud"},
		{"title": "Leaving the empire", "lines": [
			["neutral", "I guarded the empire for years. Good pay. Shiny boots. A very loud anthem."],
			["shy", "One day I realised I was guarding the doors, not the people. So I walked out. Through the staff door."],
			["happy", "Best door I ever used. Didn't even need a key."]],
		 "listen": {"ask": ["neutral", "Do I miss it? The boots. Only the boots."],
			"share": ["happy", "You walked out of something too? Then we're both good at doors."],
			"tease": ["happy", "Yes, the anthem was very loud. I can still hum it. I won't."],
			"quiet": ["neutral", "...Thanks for not asking if I regret it. I don't. But people ask."]},
		 "ask": "fear"},
		{"title": "Night watch", "lines": [
			["neutral", "I still do a night walk around the Contrary. Nobody asked me to."],
			["happy", "Nero snores at the helm. Lucene's lantern is always on. The Leech mumbles."],
			["shy", "And lately there's a light on in Our Place. Yours. I check that one twice."]],
		 "listen": {"ask": ["neutral", "Why twice? Once to see you're safe. Once because I like that the light's there."],
			"share": ["happy", "You're up at night too? Then next walk, come with me. It's better with two."],
			"tease": ["shy", "I am NOT checking on you specifically. I'm checking on the room. The room is you. Fine."],
			"quiet": ["happy", "Mm. This is what the night walk is for, really. This."]},
		 "ask": "sleep"},
		{"title": "Who I guard", "lines": [
			["neutral", "Here's what I've worked out. I don't guard doors any more. I guard evenings."],
			["neutral", "Evenings like this one. Barley on the stove, somebody laughing in the galley, nobody hurrying."],
			["happy", "You're part of the evening now. So I guard you too. You don't get a say in that, sorry."]],
		 "listen": {"ask": ["neutral", "What does that mean in practice? Mostly I make sure there's a blanket where you sit."],
			"share": ["happy", "You'd guard my evenings too? Hm. Then we're on watch together. Good."],
			"tease": ["happy", "Yes, it's a very soft job for an ex-guard. I've earned soft."],
			"quiet": ["happy", "...There. That's a good evening. Noted, guarded."]},
		 "ask": "keep"},
	],
}

## The last visit: each crew member brings something to Our Place.
const FINALE := {
	"nero": [["neutral", "Hey. I brought something down here. For our place."], ["happy", "My star map. Every route I never took. You pick the next one. I'll nap on the way."]],
	"laura": [["shy", "I brought you something. And I titled the section. 'Ours'."], ["happy", "Here. My spare quill. Now there are two people on this ship who can write in the log."]],
	"charlotte": [["shy", "Don't make a thing of it. Here."], ["happy", "My last crumb of mana. I have plenty. I don't. Keep it anyway."]],
	"aria": [["happy", "Our place needed one more flower, so I pressed one. It'll last forever this way."], ["shy", "Off duty, on purpose. With you. That's who I am, I think."]],
	"zephir": [["neutral", "Here. My pocket hourglass. I don't need it."], ["happy", "I won't rewind anything here. So you keep the time. Carefully."]],
	"lucene": [["shy", "This is the first chapter. Signed. With the pen name."], ["happy", "You're the only one who knows both names. That makes you part of the story now."]],
	"mara": [["happy", "I brought my first gloves! They're more patch than glove now."], ["shy", "Every patch is something I fixed. This one's for you. I haven't sewn it yet. You choose where."]],
	"matilda": [["neutral", "My old badge. From the empire. I kept it in a drawer for years."], ["happy", "It belongs here now. In our place. I've got a new post, and it's this room."]],
}

## Small talk when no story talk is open yet: one hello, then a question.
const SMALL_TALK_WARMTH := 1

## The guide cat (Starchasers' black cat) on every room: tips, never pressure.
const CAT_TIPS := [
	"The cat blinks slowly. You can sit with up to three people each evening, and take as long as you like.",
	"The cat stretches. Nothing here fades while you're gone. Bonds only grow.",
	"The cat sits on your answer. The crew remember what you tell them, and they talk to each other.",
	"The cat yawns at the Little Contract stall. Everything there is decoration. The odds are on the sign.",
	"The cat walks ahead. Each crew member moves between rooms from evening to evening, not by the real clock.",
	"The cat sits between two chairs. When two of the crew share a room, you can sit with both.",
	"The cat tilts its head. On ordinary visits, you can ask them something first.",
	"The cat paws at the Bonds book. Open someone's card to read their stories again.",
]

## Room music (Starchasers soundtrack, in-house).
const ROOM_MUSIC := {"ourplace": "music_home", "galley": "music_home", "bridge": "music_bridge", "engine": "music_bridge",
	"beach": "music_break", "gardens": "music_halcyon"}

## Laura shows you around on the first evening (once; Settings can show it again).
const GUIDE := [
	["laura", "happy", "Welcome to Our Place! I've written you into the log already. Page thirty-nine."],
	["laura", "neutral", "Here's how evenings work. The list on the left shows every room and who's in it tonight. People move around from one evening to the next."],
	["laura", "neutral", "Click someone to sit with them. You've got three seats a night. A lantern under their name lights up each time they tell you a story."],
	["laura", "happy", "When you're ready, turn in for the night. Nothing goes stale while you're gone, not even the barley. I checked."],
]

## When everyone has brought something to Our Place: one evening with the whole crew.
const GATHERING := [
	["nero", "happy", "Okay. Everyone's here. Nobody's on watch. This is the laziest the Contrary has ever been. I'm so proud."],
	["laura", "happy", "I've titled the section. It's called 'Ours'. All of us. Yes, Nero, you too."],
	["aria", "happy", "No banners, no counter, no pitch. Just us. I didn't know I could sit this still."],
	["charlotte", "shy", "I lit the match. For the room. Not for anyone. ...For everyone. Fine."],
	["lucene", "happy", "This is going in the serial. The last chapter of the season: everybody, one room, nobody leaving."],
	["zephir", "neutral", "I won't rewind tonight."],
	["mara", "happy", "Group quiet hug! Everybody shuffle in a little. Shoulders. Perfect."],
	["matilda", "happy", "I checked the locks. Then I came back, because this is the room I'm guarding."],
	["nero", "neutral", "So, {name}. Our place. Stay as long as you like. That's an order. The only one I give."],
]

const INTRO := [
	"You came aboard the Contrary at Sonnet, with one bag and no plan.",
	"The crew cleared out the old cargo hold and told you to make it yours.",
	"\"Ours,\" Laura corrected, and wrote it in the log.",
]


## Duo scenes (JJ-only): when two of the crew share a room, you can sit with both.
## One scene per pair, shown once; after that the pair just makes room for you.
## Key = the two ids in CREW_ORDER order joined by "+". Lines are [id, mood, text].
const DUOS := {
	"nero+zephir": [
		["nero", "neutral", "Zephir, how long have we been sitting here?"],
		["zephir", "neutral", "Two hours. Or four minutes, twice. Depends how you count."],
		["nero", "happy", "Perfect. Nobody's found us. {name}, you're the only one who knows. Sit."],
		["zephir", "neutral", "Observation: the captain hides on the bridge, which is the first place anyone looks."],
		["nero", "happy", "Exactly. Nobody believes it's that easy. Strategy."],
		["zephir", "happy", "I rewound once to watch Laura find him. She walked straight past. Twice."],
		["nero", "happy", "See? Lazy, on purpose. Stay, {name}. The stars are doing all the work tonight."],
	],
	"laura+mara": [
		["mara", "happy", "Laura! I fixed the galley hinge! It only took one hit!"],
		["laura", "neutral", "It took three. I was listening. I've logged three."],
		["mara", "shy", "Two of them were for luck."],
		["laura", "happy", "Then I'll add a column. 'Hits for luck.' {name}, you're my witness, it's official now."],
		["mara", "happy", "A column just for me? Laura, that's the nicest thing anyone's ever written down!"],
		["laura", "shy", "It's a column. It's... fine, it's a nice column. Don't hug the ledger."],
		["mara", "happy", "I'm hugging {name} instead. Quietly. Shoulders only. See? Practice."],
	],
	"charlotte+lucene": [
		["lucene", "happy", "Charlotte, say hello to {name}. Out loud. Like we practised."],
		["charlotte", "shy", "I said it in my head. That counts."],
		["lucene", "neutral", "It doesn't count. I read the whole rulebook. Twice."],
		["charlotte", "neutral", "Fine. Hello. There. Happy? Lucene, why are you writing that down?"],
		["lucene", "shy", "Notes! Study notes! For... magic. Definitely not for anything else."],
		["charlotte", "neutral", "You're always writing. One day I'll find out what."],
		["lucene", "happy", "One day. Not today. {name}, help me change the subject. Please. Quickly."],
	],
	"zephir+mara": [
		["mara", "happy", "Zephir! Can you rewind the pipe I hit? It wasn't broken. Now it is."],
		["zephir", "neutral", "I could. Or you could fix it. Then it's better than before."],
		["mara", "neutral", "Oh. Oh! That's true! That's the best kind of mistake!"],
		["zephir", "happy", "Hypothesis: most of the ship is held together by things you broke and then fixed better."],
		["mara", "happy", "Is that a compliment? {name}, was that a compliment?"],
		["zephir", "neutral", "It's an observation. The compliment is implied. ...It's a compliment."],
		["mara", "happy", "I'm counting to three before I hug him. One. Two. Sorry, Zephir."],
	],
	"lucene+matilda": [
		["matilda", "neutral", "Your lantern's on again, Lucene. Third night in a row. I do check."],
		["lucene", "shy", "Studying! Very late studying. Very important. Nothing else."],
		["matilda", "happy", "I didn't ask. A guard notices; a friend doesn't ask. I'm trying to be the second one."],
		["lucene", "happy", "That's a good line. Can I... borrow it? For my studies?"],
		["matilda", "neutral", "Studies need a lot of lines, do they."],
		["lucene", "shy", "{name}, you didn't hear any of this."],
		["matilda", "happy", "{name} heard everything. {name} is also my friend. So nobody tells anyone. That's the rule."],
	],
	"laura+lucene": [
		["laura", "neutral", "Lucene, you've borrowed nine pens this month. I keep a list."],
		["lucene", "shy", "Ten. One's in my hair. I write a lot of... notes."],
		["laura", "happy", "I'm not cross. I'm impressed. Nobody on this ship writes as much as I do. Except you."],
		["lucene", "happy", "Then we're the two writers! A society! {name} can be our reader."],
		["laura", "neutral", "A society needs minutes. I'll take them. Item one: return the pen in your hair."],
		["lucene", "happy", "Seconded."],
		["laura", "happy", "Motion carried. {name}, you're on page thirty-nine and now page forty. You're doing very well."],
	],
	"aria+mara": [
		["aria", "happy", "Mara! I brought you a flower. For the hammer, this time."],
		["mara", "happy", "For the hammer? It's never had a flower! It's going to be so happy!"],
		["aria", "neutral", "At the Hall I always have the right words. With you two I just hand out flowers and hope."],
		["mara", "shy", "That's what I do with hugs. Hand them out and hope."],
		["aria", "happy", "Then we're the same! Off duty, at least. {name}, do you want a flower or a hug?"],
		["mara", "happy", "Both! It's allowed! I'll do the quiet kind of hug."],
		["aria", "happy", "And a flower for you, {name}. Not for sale. Never for sale, out here."],
	],
	"nero+matilda": [
		["matilda", "neutral", "Captain. You're in the galley, not asleep. Is something wrong?"],
		["nero", "neutral", "I'm hungry. That's a captain thing. Making sure everyone eats includes me."],
		["matilda", "happy", "Fair. I've checked the locks twice tonight. Galley's the warmest room. I'm staying."],
		["nero", "happy", "You don't have shifts any more, you know. You can just... sit."],
		["matilda", "neutral", "I am sitting. Facing the door. That's sitting, for me."],
		["nero", "happy", "{name}, take the comfy side. She saved it. She always saves it."],
		["matilda", "happy", "I save it for whoever needs it most. Tonight that's {name}. Barley?"],
	],
	"laura+zephir": [
		["laura", "neutral", "Zephir, you rewound the accounts again. The numbers moved."],
		["zephir", "neutral", "They were wrong. Now they're round."],
		["laura", "shy", "...They are round. They're beautifully round. I hate that I love it."],
		["zephir", "happy", "I did it for you. Also because the old number gave me a headache."],
		["laura", "happy", "{name}, look at this. A hundred and fifty. Exactly. That never happens."],
		["zephir", "neutral", "It'll happen more now. I've decided."],
		["laura", "happy", "I'm logging it. 'Zephir made the numbers kind.' Page forty-one. You can sign it too, {name}."],
	],
	"laura+aria": [
		["aria", "happy", "Laura! I read the contract you drew up for the Hall. It's lovely. Nobody will ever read it."],
		["laura", "neutral", "That's why it has to be perfect. The unread parts are where the mistakes hide."],
		["aria", "happy", "And this is why we're friends. You read the small print, I smile at the people."],
		["laura", "shy", "You do the hard part. Talking. I'd rather count."],
		["aria", "neutral", "Talking's easy at work. It's off duty that's hard. Isn't it, {name}?"],
		["laura", "happy", "Then let's be off duty properly. No contracts. No counting. Five minutes."],
		["aria", "happy", "She'll last two. I'll time it. {name}, you hold her quill."],
	],
	"charlotte+mara": [
		["mara", "happy", "Charlotte! Your match is out again! Want me to hit it?"],
		["charlotte", "neutral", "No. Never. Why would that help."],
		["mara", "neutral", "I don't know! It helps with pipes!"],
		["charlotte", "shy", "...It's fine. It's out. Out is fine. A match that's out can't run out."],
		["mara", "happy", "That's so wise! {name}, she's so wise!"],
		["charlotte", "shy", "Stop. Don't. ...Thanks, Mara. You're loud, but it's a good loud."],
		["mara", "happy", "Good loud! I'm writing that on the hammer. {name}, hold her still, I'm doing a quiet hug."],
	],
}


## Chatter (JJ-only): a little thing each person mentions on an ordinary visit,
## one per small talk, in order, then round again.
const CHATTER := {
	"nero": [
		["neutral", "I've decided the next planet can wait a day. It doesn't know it's waiting. It's fine."],
		["happy", "Laura found me in the supply cupboard today. I was not hiding. I was inventorying. Lying down."],
		["neutral", "Do you ever look at the chart and pick a star just because the name sounds lazy? No? Just me."],
		["happy", "Matilda put a blanket on me at the helm again. I pretend I don't notice. She pretends she didn't do it."],
		["neutral", "Mara fixed my chair. It reclines further now. Dangerous. Wonderful."],
		["happy", "I like evenings with nothing on the log. Laura hates them. We take turns being happy."],
	],
	"laura": [
		["neutral", "Today's totals came out to two hundred exactly. I had to sit down."],
		["happy", "I've started a list of things that went right. It's shorter than the other list. It's growing."],
		["neutral", "Aria brought receipts back from the Hall. Folded into flowers. I can't file a flower, Aria."],
		["shy", "I wrote 'nothing happened' in the log yesterday. Then I crossed it out and wrote 'a nice day'."],
		["neutral", "The galley ran out of barley for one whole hour. I logged it as an incident. A small one."],
		["happy", "Zephir asked me to teach him to balance the accounts. He fell asleep at column two. Progress."],
	],
	"charlotte": [
		["neutral", "My match lit for three whole seconds today. Nobody saw. You'll have to believe me."],
		["shy", "Lucene's lantern was on all night again. I left her some barley. She doesn't know it was me."],
		["neutral", "Mara tried to hug the Leech. It mumbled. I think it liked it. Don't tell Mara."],
		["neutral", "I burned the toast on purpose. To practise. It's fine. It was practice toast."],
		["shy", "Someone left a note on my door saying 'good loud'. I know it was Mara. I kept it."],
		["neutral", "Zephir says if I rewound my match it would be lit. I said if he rewound his mouth it would be quiet."],
	],
	"aria": [
		["happy", "I forgot to say 'welcome' to the galley door today. I think I'm getting the hang of off duty."],
		["neutral", "I counted my flowers. Eleven. I gave away nine. So I have, um. More friends than flowers."],
		["happy", "Laura folded my flower receipts back into receipts. Then she kept one flower. I saw!"],
		["neutral", "A Commander at the Hall asked if I was happy. I said yes before I thought. Then I thought. Still yes."],
		["happy", "Matilda let me braid her hair. She stood guard the whole time. Facing the door."],
		["shy", "I practised talking about myself in the mirror. The mirror was very polite about it."],
	],
	"zephir": [
		["neutral", "I almost rewound breakfast. Then I didn't. The toast was burnt. It was also fine."],
		["neutral", "New ancient list today. 'Water plants. Call sister. Be kind to the new one.' Good list."],
		["happy", "Mara asked me to rewind a hug. I said no. You don't rewind those."],
		["neutral", "Observation: Nero has been asleep for exactly as long as Laura has been looking for him."],
		["happy", "Charlotte called me 'insufferable' today. It's her nicest word. I've been promoted."],
		["neutral", "I'm keeping a list too now. Things I didn't rewind. It's longer every week."],
	],
	"lucene": [
		["happy", "Chapter twelve is done! The passenger in it made soup. Everyone cried. Over soup!"],
		["neutral", "Charlotte left barley outside my door again. She thinks I don't know. I know."],
		["shy", "A reader sent a letter: 'More passenger, please.' I hid it in a book. A big book."],
		["neutral", "I read the whole manual for the galley stove. Nobody else has. It has a secret setting. Warm."],
		["happy", "Matilda says my lantern is 'reassuring'. I'm putting that on a cushion. Mentally."],
		["neutral", "I've decided my two mages need a cat. The guide cat looked at me when I said that. Approval?"],
	],
	"mara": [
		["happy", "I fixed the stove, the chair, the door AND a spoon today! The spoon wasn't broken. Now it's better!"],
		["neutral", "I'm working on a whisper. Listen. HI. That was the whisper. I'm still working on it."],
		["happy", "Charlotte said I'm a good loud. I've told everyone. Is that too much? I'm doing it anyway."],
		["shy", "I sent Nadir a letter. Very precise. Three lines. Then I added eleven drawings."],
		["happy", "Zephir didn't rewind my hug! He said you don't rewind those! I hugged him again! Quietly!"],
		["neutral", "The hammer's napping. Everyone deserves a nap. Even tools. Especially tools."],
	],
	"matilda": [
		["neutral", "Thirty-one keys still. I checked. I check every evening. None of them lock anyone in."],
		["happy", "Nero snored in rhythm tonight. Three short, one long. I've decided it's a song."],
		["neutral", "Aria braided my hair. I faced the door. It's a nice braid. Don't touch it. You can look."],
		["neutral", "I walked the ship twice. Everything's where it should be. Including you. Good."],
		["happy", "Lucene's lantern was on again. Charlotte left barley by her door again. I see everything. I say nothing."],
		["shy", "I forgot my night walk yesterday. I just slept. First time in years. Felt strange. Felt nice."],
	],
}


## Ask them (JJ-only): on an ordinary visit you can ask first. One answer per topic per person.
const ASK_TOPICS := {
	"day": "What was the best part of your day?",
	"forward": "What are you looking forward to?",
	"surprise": "Who on the ship surprised you lately?",
	"miss": "Is there anything you miss?",
	"try": "What should I try while I'm aboard?",
}
const ASK_ORDER := ["day", "forward", "surprise", "miss", "try"]
const ASK_ANSWERS := {
	"nero": {
		"day": ["happy", "Right now. Sitting. Nobody needs a captain for ten whole minutes."],
		"forward": ["neutral", "The next time nothing goes wrong. It's rare. I want to be awake for it. Maybe."],
		"surprise": ["happy", "Matilda. She laughed at one of my jokes. Out loud. I'm framing the moment."],
		"miss": ["neutral", "My old couch. The one I was napping on when I got summoned. It had a dent shaped like me."],
		"try": ["happy", "The captain's chair. When I'm not in it. It's the best nap on the ship. Don't tell Laura."],
	},
	"laura": {
		"day": ["happy", "The accounts balanced on the first try. I checked four times. They still balanced."],
		"forward": ["neutral", "Filling the new section of the log. I still haven't titled it. I want to get it right."],
		"surprise": ["shy", "Nero. He remembered everyone's birthday this month. Without looking at my list. I checked."],
		"miss": ["neutral", "Nothing yet. Ask me again after we've left somewhere I liked. I'll have it written down."],
		"try": ["happy", "Writing down one good thing a day. Just one. It adds up. I have the numbers."],
	},
	"charlotte": {
		"day": ["shy", "...Nothing. Fine. Lucene laughed at something I said. That one."],
		"forward": ["neutral", "A day my match stays lit from morning to night. I'm not holding my breath. Much."],
		"surprise": ["neutral", "Mara. She can be quiet. For four whole seconds. I timed it."],
		"miss": ["shy", "Having mana, maybe. Just a bit. Enough to light a candle. Don't make it a thing."],
		"try": ["neutral", "Sit in the engine room when the Leech mumbles. It's... calming. Shut up, it is."],
	},
	"aria": {
		"day": ["happy", "This. Sitting without a script. Also the galley smelled like barley all afternoon."],
		"forward": ["happy", "Finding out what off-duty me likes. So far: bad jokes, warm cups, you lot."],
		"surprise": ["neutral", "Zephir. He brought me barley without being asked. I didn't know he noticed when I'm tired. Good crying!"],
		"miss": ["shy", "The noise of the Hall, a little. All those hellos. Then I remember I can visit, and I'm fine."],
		"try": ["happy", "Giving someone a flower for no reason. Take one from my basket. Go on!"],
	},
	"zephir": {
		"day": ["neutral", "An hour where I wanted to rewind nothing. I wrote down the time. Purely for science."],
		"forward": ["neutral", "The next ancient list. I hope it's a recipe. I'd make it. Once. Correctly."],
		"surprise": ["happy", "Laura. She told a joke on purpose. It was about rounding. It was good."],
		"miss": ["neutral", "People I never met. The ones who wrote the lists. Strange thing to miss. I miss them."],
		"try": ["neutral", "Doing one thing slowly. No rewinds, no hurry. Tea, ideally. See what happens."],
	},
	"lucene": {
		"day": ["happy", "I wrote a whole page without crossing anything out. A whole page!"],
		"forward": ["shy", "Finishing the serial. And also never finishing it. Both. Writing is confusing."],
		"surprise": ["happy", "Charlotte. She said 'thank you' to me. Unprompted. I've recorded the date."],
		"miss": ["neutral", "Libraries. Big quiet ones. The Contrary has a shelf. I've read the shelf. Twice."],
		"try": ["happy", "Reading something out loud to someone. Not my writing! Something. Anything. It's lovely."],
	},
	"mara": {
		"day": ["happy", "I fixed something nobody knew was broken! Then I told everyone! Twice!"],
		"forward": ["happy", "The next hug! And the next repair! And dinner! In that order. Or any order!"],
		"surprise": ["neutral", "Charlotte! She let me sit next to her for a whole chapter of Lucene's serial. Quiet hug achieved."],
		"miss": ["shy", "Family dinners with Nadir. They were so calm. I was the only loud thing. I miss being the loud thing there."],
		"try": ["happy", "Hitting something with the hammer! Something broken. I'll find you something broken."],
	},
	"matilda": {
		"day": ["neutral", "Nobody needed me to stand guard. I sat. With barley. For an hour."],
		"forward": ["happy", "The night walk. It's not a duty now. It's a walk. That's the best kind."],
		"surprise": ["happy", "Aria. She saluted me as a joke. Perfect form. Better than mine. I'm still thinking about it."],
		"miss": ["neutral", "Not the empire. The boots, a bit. They were very good boots."],
		"try": ["neutral", "Walking the whole ship once at night with me. You'll see. Everyone sleeps differently."],
	},
}


## A second reaction per answer style, so long friendships don't repeat themselves (alternates).
const REACT2 := {
	"nero": {"lazy": "See, this is why I like you. Zero urgency.", "plan": "You've thought about it. I'm impressed and a bit tired.", "kind": "You'd make a better captain than me. Please don't.", "bold": "Okay, you're steering one day. I've decided. Lightly."},
	"laura": {"lazy": "I'm logging that as 'restorative'. It sounds better.", "plan": "That's exactly how I'd do it. We should compare notebooks.", "kind": "That goes in the good section. With a star.", "bold": "My quill is shaking. In a good way. Mostly."},
	"charlotte": {"lazy": "Okay. Same. Don't make it weird.", "plan": "Fine. That's smart. I'm not saying it twice.", "kind": "...You're too nice. It's suspicious. Keep doing it.", "bold": "Ha! Yes! Finally someone with fire. Unlike my match."},
	"aria": {"lazy": "Off duty me loves that answer. On duty me is taking notes.", "plan": "Ooh, organised! The Hall would give you your own desk.", "kind": "Stop, you'll make me give away my whole basket.", "bold": "I'd sell tickets to watch you do that. Free ones!"},
	"zephir": {"lazy": "Efficient laziness. My favourite kind.", "plan": "That plan works first try. I checked. Mentally.", "kind": "Observation: that was kind. Logging it.", "bold": "I wouldn't rewind that. Rare praise."},
	"lucene": {"lazy": "That's so restful. I'm writing a scene where someone does exactly that.", "plan": "A plan! I love a plan. Plans are just outlines for life.", "kind": "Oh, that's a passenger line. I mean. A nice line. In general.", "bold": "Gasp. Okay. That's a cliffhanger answer."},
	"mara": {"lazy": "Ooh, cosy! I'll fix you a pillow. A better pillow!", "plan": "Organised AND nice! You're like Laura but with snacks!", "kind": "Quiet hug incoming. Shoulders. Done. Did you feel it?", "bold": "LOUD answer! I love it! I'm being quiet about how much I love it!"},
	"matilda": {"lazy": "Rest is part of the watch. Good.", "plan": "Somebody who plans is somebody I don't worry about. Much.", "kind": "That's the answer of someone people come home to.", "bold": "Brave. I'll walk you there. Facing the right way."},
}


## The toast (JJ-only): gathering everyone again. Each person raises a cup to something you told the crew.
const TOAST := {
	"nero": "Cups up. Lazily. To you, {name}, because you %s. Best passenger the Contrary never advertised for.",
	"laura": "To you, {name}, because you %s. It's in the log. Underlined twice. That's my highest honour.",
	"charlotte": "...Fine. To you, {name}. You %s. Don't look at me. I'm toasting. It's normal.",
	"aria": "To you, {name}, because you %s! No banner, no pitch. Just true.",
	"zephir": "To you, {name}. You %s. I won't rewind this. Any of it.",
	"lucene": "To you, {name}, because you %s. That's going in the last chapter. With your permission. Probably.",
	"mara": "TO {name}! You %s! Sorry. Quiet toast. To {name}. You %s.",
	"matilda": "To you, {name}, because you %s. Door's locked, watch is off. We're all here. Good.",
}
const TOAST_FALLBACK := "keep turning up when it matters"
const TOAST_END := [
	["nero", "happy", "Okay. That's every cup. Nobody's on watch. Stay as long as you like. That's an order, the lazy kind."],
	["laura", "happy", "Page forty-two: 'The toast.' I'm not writing anything else on it. It doesn't need anything else."],
]
