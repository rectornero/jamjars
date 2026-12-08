extends RefCounted
## Delia (24), warden-conductor of Sonnet: she tends the resonance hall's two hundred tuning forks and the sphere under it,
## and can hear a wrong note from the other side of the city. Her spot at home is the Gardens of Chestra, rings of beds
## round a fountain that plays music instead of water. After the tour she is on holiday with the crew, learning to be off duty.
## Canon (side story, its own continuity): starchasers story/sonnet/s1_delia.txt, n06_delia_1..3, n08_deck, n09_masks,
## n10_*, n12_pre, n13_*, n15_dawn, e_leave; story/talk/sn_delia_idle, sn_fm_delia. Age 24 (unchanged).
## Running jokes: the low E is tired on Tuesdays (her father wrote LET IT BE TIRED in the hall log, she wrote FIX IT),
## checking things twice, the Contrary hums a quarter-tone flat, the kettle sings in B flat, the velvet case of nine forks she
## brought "just in case", the apprentices and their fourteen-page list, "strike, listen, let it ring", saying good morning to
## the sea, the little brass fork tuned to the ship's hum, the dock garden of pots and chimes (the Little Gardens).
## Her father is a warm memory; the grief is said once, gently (ASKS #2). The governor built on his data is at most a hint.

const DATES := [
	{"title": "No round today", "steps": [
		["n", "Halcyon Shore, a whole afternoon. Delia has never had a whole afternoon off. She has a straw hat she holds on with one hand, and with the other she is holding a tuning fork out over the waves."],
		["s", "bright", "The sea's in D. Mostly. Every seventh wave goes a little sharp. I'm not fixing it. I'm only noticing it. Noticing is allowed on holiday."],
		["s", "neutral", "The apprentices gave me a list for this trip. It says 'rest' fourteen times. Both sides. I've done the first one. I think."],
		["c", [
			["Offer to teach her to float", 2, [
				["s", "neutral", "Float. On purpose. In the sea. Which moves. In D."],
				["n", "Waist-deep, she grips your arms like the rail of a ship, then lets go finger by finger, lies back, and the sea holds her up."],
				["s", "bright", "It's humming! Under the water! The whole sea's humming and I'm lying on the note!"]]],
			["Lie down on the towel beside her and say nothing", 1, [
				["n", "You lie side by side, her hat over her face, and let the sea do all the work."],
				["s", "neutral", "This is the longest I've gone without listening for something since I was nine. ...I've just listened for something. Never mind."]]],
			["Ask if she'd rather go back to the ship and tune something", 0, [
				["s", "neutral", "Yes. No. ...No. Ask me again in an hour. Don't ask me again in an hour."]]]]],
		["n", "Late afternoon. She is asleep on her front on the towel, completely and gloriously asleep. She has never slept in the afternoon in her life."],
		["s", "dozing", "...Is it the hour? It's the hour. The round."],
		["y", "There's no round. You're on holiday."],
		["s", "dozing", "No round. ...Say it again. It's the nicest thing anyone's ever said to me."],
		["c", [
			["Say it again, slowly", 2, [
				["y", "No. Round. Today."],
				["s", "flustered", "...Oh, you're good at this. You're much better at this than at holding a fork."],
				["n", "She pulls you down onto the towel by your sleeve and goes straight back to sleep, holding on."]]],
			["Tip her hat back over her face and let her sleep", 1, [
				["s", "dozing", "Mm. Thank you. Wake me for the sunset. Don't wake me for the sunset."]]],
			["Tell her she's burning", 0, [
				["s", "neutral", "I'm going sharp. I can feel it. ...Fine. Shade."]]]]],
		["s", "bright", "I'm pink. I'm completely pink. Next week I want another evening where nothing at all needs tuning."]]},
	{"title": "The Tuesday E", "steps": [
		["n", "A wet evening in harbour. Delia is at the galley table with the hall's old tuning log open and a fresh notebook, copying the pages out in her own hand and arguing with every line."],
		["s", "neutral", "I'm writing it all down. Every fork, every year. And the arguments. The arguments are the best part. Look."],
		["n", "She holds up the page for the low E. Two hands have written on it: a big loopy one, and a small careful one that has written FIX IT in the margin. The big hand has crossed that out and written LET IT BE TIRED."],
		["s", "bright", "My father's, and mine at twelve. The low E goes a little flat every Tuesday. I thought I knew better. We had that argument every Tuesday after. You're going to have to pick a side."],
		["c", [
			["Take her father's side: let it be tired", 2, [
				["s", "flustered", "Traitor! Twelve years, and the first person I show it to votes for the margin!"],
				["s", "bright", "...He'd have liked you. He'd have made you tea and let you win and then hummed at you until you lost."]]],
			["Take Delia's side: fix it", 1, [
				["s", "bright", "Thank you. Finally. I've been outvoted by a page since I was twelve."]]],
			["Say you don't mind either way", 0, [
				["s", "neutral", "Everybody minds about the low E. They just haven't been asked properly. Pick a side."]]]]],
		["s", "neutral", "After the argument we'd make up by playing something ridiculous on the forks. That was the rule. One year it was the fish-market song on all two hundred. The fishmongers came to complain and stayed to sing."],
		["c", [
			["Play the Contrary's bell on the forks", 2, [
				["n", "You find the notes of the ship's four o'clock bell between you: three, then two more, bright, a little too bright. It comes out exactly as wrong as the real one."],
				["s", "bright", "It's perfect. It's the four o'clock bell having a nice day for once. We're keeping it. We're never playing it at four."]]],
			["Play a theme for the Interstellar Pigeon", 1, [
				["s", "bright", "It sounds furious. That's accurate. That's a very accurate pigeon."]]],
			["Strike every fork at once", 0, [
				["s", "neutral", "That's a crime in four districts. ...Give me the big one."]]]]],
		["n", "She writes something new at the bottom of the Tuesday page, small and careful, and covers it with her hand when you lean over."],
		["s", "flustered", "Next week. The dock, after everyone's gone to bed. I've got a whole garden to tune, and I don't want to do it by myself."]]},
]

const EPILOGUE := {"title": "Again tomorrow", "steps": [
	["n", "Weeks later. Delia's bunk has the velvet case of nine forks on the shelf, a pot of shore moss on the sill, and her pale coat on the hook beside your jacket. She has stopped taking it everywhere."],
	["s", "dozing", "It's five. I'm not getting up. I've decided. The sea can stay in tune on its own. The sea is a grown-up."],
	["y", "You said that yesterday."],
	["s", "dozing", "Don't be clever at five. ...All right. I'm getting up. Then I'm coming back. That's the new rule. Up at five, back by six."],
	["c", [
		["Hold on to her for one more minute", 2, [
			["n", "One minute becomes four. She counts them out loud against your shoulder, in time, and gets the beats wrong on purpose."],
			["s", "flustered", "Four minutes. The sea won't notice. The sea will absolutely notice. Don't let go."]]],
		["Get up with her and put the kettle on", 1, [
			["s", "bright", "The kettle sang flat. It always sings flat when you fill it. It's my favourite cup of the day."]]],
		["Ask what she's tuning today", 0, [
			["s", "neutral", "The chimes on the dock. With one of them a little sharp, on purpose. You'll know which."]]]]],
	["s", "neutral", "The apprentices wrote. The hall's fine, the low E sulked on Tuesday, and they've only rung me twice, which they think is very restrained."],
	["s", "bright", "The governor added a line at the bottom. 'Rest.' Just that. He left a little pause before it. You can hear a pause in a letter, you know, if you've grown up listening for them."],
	["n", "At five she goes out to the dock to say good morning to the sea. At six, as promised, she comes back with two cups and moss on her sleeve, and hums one low note into your shoulder that means she's home."]]}

const NOTES_NEW := [
	"Still finding sand in the fork case. Still pink. Still hearing 'no round today'. Say it again some time. — D.",
	"The Tuesday page has a new line at the bottom. You're not allowed to read it yet. It's about the low E. It isn't about the low E. — D.",
	"Up at five. Back by six. Your cup's the one that sings flat. Don't let Mara take it. — D.",
]

## Which way each 1-2 heart choice leans. Feeds the morning-after coda.
const TONES := {
	"Pick up a fork and offer to help": "bold",
	"Ask why she's up before dawn on her holiday": "tender",
	"Ask what he sounded like": "tender",
	"Ask who's minding the forks": "playful",
	"Ask her to tune one alone, so you can watch her hands": "bold",
	"Ask why the note dies if you grip it": "tender",
	"Tell her it's wobbly, but it's yours, and you want it kept": "playful",
	"Ask if it'll be all right": "tender",
	"Point, carefully, at one small warm star": "tender",
	"Admit you've no idea": "playful",
	"Take it, and tell her you know what it means": "bold",
	"Strike it and hold it to her ear": "tender",
	"Offer to teach her to float": "bold",
	"Lie down on the towel beside her and say nothing": "tender",
	"Say it again, slowly": "tender",
	"Tip her hat back over her face and let her sleep": "playful",
	"Take her father's side: let it be tired": "playful",
	"Take Delia's side: fix it": "tender",
	"Play the Contrary's bell on the forks": "playful",
	"Play a theme for the Interstellar Pigeon": "playful",
	"Hold on to her for one more minute": "bold",
	"Get up with her and put the kettle on": "tender",
}

## The last evening, when the hearts didn't add up to "Stay a while?".
const FRIENDS := {"title": "The fortieth chime", "steps": [
	["n", "The last night of shore leave. Halcyon Shore, two moons, and Delia sitting on a crate with a basket of little shell chimes she has tuned all week, giving them out to anyone who passes."],
	["s", "bright", "Laura! ...No, that's not Laura. That's Martin. One for you anyway, Martin. It's in G. Don't bless it, just hang it up."],
	["n", "She runs out before the end of the jetty, and laughs about it."],
	["s", "bright", "The Gardens always run out of seeds on festival days. The hall says it means you brought the right amount."],
	["s", "neutral", "I wondered, you know. If this was going to be something else. I kept checking it, like the fountain. Twice. It kept coming out the same. Warm, and good, and a friend at five in the morning."],
	["c", [
		["Tell her you wondered too, and this feels right", 1, [
			["s", "neutral", "It does, doesn't it. Not half of a chord. A whole note. Just a different one."]]],
		["Promise to come to Sonnet and hear the Gardens in the morning", 1, [
			["s", "bright", "Deal. They play differently in the morning. I'll show you the bench nobody knows about. It's a bit flat. It's perfect."]]],
		["Ask for one more lesson", 0, [
			["s", "flustered", "You've had nine. You still grip. ...Come to the hall and grip there. That's the lesson."]]]]],
	["s", "neutral", "Here. Hold out your hand."],
	["n", "She presses something into your palm: a little brass tuning fork, worn smooth at the stem, with a tiny wrong notch filed near the top."],
	["s", "bright", "My first fork. I filed it myself at nine and got it wrong. It's been a quarter-tone sharp ever since. It's the only fork in the world that sounds exactly like me. Promise me something. Listen to people properly. Even the flat ones. Especially them."],
	["n", "You promise. She gives the very last chime to the Interstellar Pigeon, who accepts it as tribute and leaves without a word."],
	["s", "bright", "Strike, listen, let it ring, {name}. And come and hear the fountain."],
]}
const FRIENDS_NAME := "The Sharp Fork"

## Kissed her goodnight among the chimes instead of staying.
const NOT_YET := "Goodnight Among the Chimes"

## The morning after, flavoured by how you played her all along. Follows the finale's "after".
const CODAS := {
	"tender": {"name": "The First Note", "steps": [
		["n", "Dawn comes and goes. Delia doesn't get up for the round. She lies on her side, wide awake, listening to the ship hum and not fixing it."],
		["s", "neutral", "Years I've been the first ear awake in a whole city. Every morning. I wanted to know what this was like. Just once."],
		["y", "And?"],
		["s", "flustered", "It's warm. It's very quiet. There's somebody breathing in four-four. ...I don't know what to do with my hands."],
		["n", "She solves that by putting one of them in yours, and leaving it there."],
		["s", "neutral", "When we get up, the first note's yours. The first fork I strike, every morning, from now on. That's not a joke. Wardens never joke about the first note."]]},
	"bold": {"name": "Out of Tune", "steps": [
		["n", "At five she reaches for her coat. You pull her back down by the sleeve."],
		["s", "flustered", "Oh. Right. The chimes. ...The chimes can drift. The chimes will drift. I don't care. I have never in my life let anything drift."],
		["s", "bright", "Look at me not caring. The hall would be scandalised. The hall would be delighted. Both."],
		["n", "When you finally get out to the dock, every chime has wandered off its note and the whole little garden is playing something that sounds like a brass band after a wedding."],
		["s", "bright", "It's improvising! It's never improvised before! I'm leaving it. I'm calling it modern."],
		["n", "Mara comes out for breakfast, listens, looks at the two of you, and says, very kindly, that nobody is going to ask."]]},
	"playful": {"name": "A Quarter-Tone of Cat", "steps": [
		["n", "You wake at seven to music. Delia has tuned the galley. Every cup, every pan, every spoon, one to each of the crew."],
		["s", "bright", "That's Wilhelm, the big pot, low and kind. That's Clem, the cocktail shaker, always in two keys at once. That's the Captain, he's on duty, so he's a teaspoon."],
		["y", "Why do they all sound like a cat?"],
		["s", "flustered", "I don't know! Everything I tune on this ship comes out sounding like a cat! It's the hull! It runs a quarter-tone of cat!"],
		["n", "You play Wilhelm. She plays you, or a ladle that is meant to be you, which also sounds like a cat, and she says it's the best likeness yet."],
		["s", "bright", "New rule. Every morning after, something ridiculous. The hall's rule, my forks. ...Our forks. Pass the butter, cat."]]},
}

## Needs shown on her card. The first two are shared by everyone; the last two are hers.
const NEEDS := [
	{"key": "rest", "label": "Rest", "shared": true, "blurb": "One morning she isn't the first ear awake. In all her years at the hall there hasn't been one."},
	{"key": "closeness", "label": "Closeness", "shared": true, "blurb": "You beside her at the fountain, then your hands under hers on the fork."},
	{"key": "forks", "label": "The forks", "shared": false, "blurb": "Something to keep in tune. She brought nine forks on holiday 'just in case', and the ship hums a quarter-tone flat."},
	{"key": "gardens", "label": "The Gardens", "shared": false, "blurb": "Somewhere green that listens back. At home the Gardens play in rings; here she's growing a small one on the dock."},
]

## Evening care scenes. "help" raises the forks and the Gardens; "rest" sends her to bed and you home early.
const CARE := {
	"help": {"title": "The tuning round", "steps": [
		["n", "The Contrary, mid-morning. Delia has promised to tune the whole ship before supper, and the whole crew has turned up to help, which is worse."],
		["s", "bright", "Laura, you're writing the notes down. Zephir, you're on the engine hum. Charlotte, you're... Charlotte's asleep on the rope. Fine. Charlotte's a mute."],
		["n", "Zephir calculates the engine's pitch and is wrong by a whole tone. Laura writes everything down twice. Charlotte, asleep, is used to stop a rattling pipe and doesn't notice."],
		["c", [
			["Take the other end of the corridor and listen with her", 1, [
				["s", "neutral", "Ear to the wall. ...Look at you. That's nearly right. That's very nearly right."],
				["n", "From either end of the corridor the two of you fall into the same listening without trying, and Delia stops calling out instructions and starts humming."]]],
			["Carry the fork case so she never has to put one down", 1, [
				["s", "bright", "You're good at this. Quiet good. The hall always says a warden is two pairs of hands, and one of them carries the case."]]],
			["Strike the big fork when she isn't looking", 0, [
				["s", "flustered", "Thief! ...That's the low E. The low E is for people you like. Keep it. Don't tell Mara."]]]]],
		["n", "By supper the hull hums true and the kettle sings in tune. Out on the dock, forty pots of shore flowers stand in rings round an old bucket that plays one clear note when you pour water through it. The Gardens, small. Every crate has somebody sitting on it."],
		["s", "neutral", "This is what a garden's for. Not one person checking it twice at night. A whole lot of people arguing about which pot is flat."],
		["s", "flustered", "...Thank you for filling it. Sit down. Not there, that's Mara's pot. There."]]},
	"rest": {"title": "Off duty, warden", "steps": [
		["n", "Early evening. Delia is standing in the corridor with her ear against a pipe and a fork in her hand, fast asleep. On her feet. Like a very determined heron."],
		["s", "dozing", "I'm awake. I'm listening. I'm doing the evening round. ...Is it evening?"],
		["y", "It's nine. Wardens go to bed at nine. You told me."],
		["c", [
			["Take the fork out of her hands", 1, [
				["s", "flustered", "That's my... fine. You can have it. Don't strike it. You'll strike it cross."]]],
			["Tell her you'll do the evening round", 1, [
				["s", "bright", "You'd do my round? Ear to the wall. Gently. Say goodnight to the kettle like it's a person. ...Thank you."]]],
			["Let her lean on you for a minute", 0, [
				["n", "She tips sideways onto your shoulder, fork and all, and is asleep before she's finished tipping."],
				["s", "dozing", "Two minutes. Then the round. Then bed. ...Then bed."]]]]],
		["s", "neutral", "At home the apprentices send me up at nine. They say 'go', out loud, like I'm a fork that won't stop ringing. I'd forgotten anybody could say it to me."],
		["n", "You walk her to her bunk. At the door she turns round and says it back to you, very seriously, as if you were the one asleep on your feet."],
		["s", "flustered", "Go. ...You gave up a whole evening so a warden could sleep. That's going in the hall log. Under 'kept'."]]},
}

## When you both decide to stay the night. Repeatable.
const ASK_NIGHT := [
	["n", "Her bunk door. Through the gap you can see one lamp, which she has clearly moved three times, and a velvet case of forks in a very particular order."],
	["s", "flustered", "I tidied. I put the forks in order of pitch. Then I put them back in the order they came, because pitch felt like showing off."],
	["y", "You don't have to tidy for me."],
	["s", "flustered", "I know. I needed something to do with my hands. ...Come in. Mind the creaky bit. It creaks in F. It's a ship. Everything creaks in F."],
	["n", "She holds the door open, and then remembers she's allowed to let go of it."],
]

## Morning-after vignettes for repeated nights.
const NIGHTS := [
	[
		["n", "You hear her slip out at five to say good morning to the sea. At six Delia comes back, in your cardigan, with two cups of tea, and climbs back under the blanket."],
		["s", "bright", "The sea's in tune. I checked. Once. Only once. I'm spending the rest of the round here."],
		["s", "flustered", "...There's moss on your pillow. I don't know how. I washed. I always wash. Moss finds a way."],
	],
	[
		["n", "There is a small, perfect fork-shaped dent on your arm where you slept on the edge of her case. Delia is looking at it with enormous professional pride."],
		["s", "bright", "That's an A. Even pressure. The hall would frame it."],
		["s", "flustered", "Don't wear short sleeves to breakfast. Do wear short sleeves to breakfast. No. Yes. I can't decide. Kiss me while I decide."],
	],
	[
		["n", "Grey early light through the porthole. Delia fell asleep last night halfway through a sentence about the low E, and has woken up to finish it."],
		["s", "dozing", "...and that's why you never tune a fork in the cold. Where was I?"],
		["y", "About eight hours ago."],
		["s", "dozing", "Oh. Good. I didn't miss anything, then. ...Did I? Did I miss anything? Don't tell me. Tell me later."],
	],
	[
		["n", "Delia is sitting up, patting the shelf, the pillow, the blanket, her own coat. The little brass fork is missing."],
		["s", "flustered", "I put it on the shelf. I always put it on the shelf. I put it there like it might mind. Where is it?"],
		["n", "It's in your shirt pocket. Nobody remembers how. She takes it back very slowly, and doesn't move her hand away afterwards."],
		["s", "bright", "Keep it there a minute longer. It suits you. Everything of mine suits you. That's very unfair."],
	],
	[
		["n", "You wake because Delia has sat bolt upright. It is light. Properly light. The clock says half past seven."],
		["s", "flustered", "I slept through the round. I've never slept through the round. Not once! The forks! The hall! The..."],
		["s", "neutral", "...The apprentices have the hall. Clem has the kettle. Nobody needs me till... nobody needs me."],
		["s", "bright", "Nobody needs me! Come here. Don't tell the apprentices. They'll put it on a plaque."],
	],
]

## Why tonight isn't the night, by whichever need is lowest (or hearts too few).
const NOT_TONIGHT := {
	"rest": "She yawns into her cup and apologises to it. 'I'd fall asleep at nine, mid-sentence, about the low E. Let me have one early night first.'",
	"closeness": "'I'd like to ask you in. I'd like a whole evening of you listening beside me first, though. Ear to the wall. I've missed your terrible ears.'",
	"forks": "'The ship's been going flat all week and I've been pretending I can't hear it. I'd lie awake listening to the hull. Help me tune it first?'",
	"gardens": "'I haven't been near anything green all week. Just pipes. I need somewhere that listens back. Help me grow one first, then ask me again.'",
	"hearts": "'I like you. A lot. We're only on the first note, though. Let it ring a bit longer. Good things don't hurry, and the forks can tell.'",
}

## The "very special" conversation before each night together: 1st, 2nd, 3rd, then they cycle.
const ASKS := [
	[
		["n", "Her bunk. A narrow bed, the velvet case of forks, and Delia sitting on the very edge of it with her hands in her lap, because there is nothing left in the room to tidy."],
		["s", "neutral", "I'm not good at this part. The asking. I can start a whole orchestra with one hand. I can ask a city to be quiet. This is different."],
		["s", "flustered", "This is asking for something I can't tune back if I've got it wrong."],
		["c", [
			["Tell her she doesn't have to ask. You're staying", 0, [
				["s", "neutral", "...Oh. Oh, good. I had a whole speech. It had a bit about resonance."],
				["s", "bright", "I'll save it for the morning. You'll love the bit about resonance."]]],
			["Ask what she wants, in her own words", 0, [
				["s", "neutral", "I want you to stay tonight. Here. Not for a cup of chamomile. For us."],
				["s", "flustered", "I want to wake up and not be the first ear awake, for once. I want to know what that's like. With you."]]]]],
		["n", "She takes the little brass fork out of her coat pocket and sets it on the shelf by the case, very carefully, as if it might mind."],
		["s", "flustered", "Stay, {name}. Strike, listen... I always forget the last bit when it matters. Let it ring. Stay."],
	],
	[
		["n", "The dock at night, among her pots. The chimes are barely moving. Delia is sitting on an upturned crate with a cup in both hands and her shoes beside her."],
		["s", "neutral", "Can I tell you about my father? Not the sad bit. There's only a small sad bit. Mostly there's all the rest."],
		["s", "bright", "He was the warden before me. He said good morning to the hall every day, out loud, like it was a sleepy friend. I thought it was silly. Now I can't start a day without it. That's why I say it to the sea."],
		["s", "neutral", "He's been gone a long time now. The city kept a great deal of him, in its way. Most days that's a comfort. Some days I check the fountain twice."],
		["c", [
			["Ask what he'd have made of the Contrary", 0, [
				["s", "bright", "He'd have said it hums flat on purpose and that he liked it better that way. He'd have liked you a lot. He'd have shown you the low E."]]],
			["Sit with her a while, and say nothing", 0, [
				["n", "You sit with her. The chimes turn. After a while she leans on you, and laughs, very quietly. It isn't a sad laugh. It's the laugh of someone setting something heavy down for a minute."]]]]],
		["s", "neutral", "So I'm not checking anything twice tonight. Stay, {name}? I'd like the garden to hear it."],
		["n", "She sets the last chime swinging, and takes your hand on the way in, still warm from the cup."],
	],
	[
		["n", "Her bunk. On the shelf by the case, the little brass fork, laid on a folded cloth."],
		["s", "neutral", "I want to start something. A small thing. Every morning after you stay, I strike the little fork once, at the porthole, and let it ring until it stops. Just one."],
		["y", "What's it for?"],
		["s", "flustered", "So the morning knows. And so I know it was a morning after. I'll never count them. Wardens count everything. Every fork, every hour. I won't count these."],
		["c", [
			["Strike tonight's note yourself", 0, [
				["n", "You strike it on the bunk rail. It comes out a little wobbly. She listens to it as if it's the best note she has ever heard."],
				["s", "flustered", "Wobbly. Warm. ...Oh, that one's going to be mine. You can have tomorrow's."]]],
			["Promise something back", 0, [
				["y", "I'll listen. Every morning. Even to the flat ones."],
				["s", "flustered", "...That's a vow, you know. In the hall, if you say it in front of the forks, it counts. In a bunk it counts double."]]]]],
		["s", "dozing", "Then it's settled. Stay, {name}. Tonight, and all the mornings I'm not counting."],
		["n", "She lays the fork back on its cloth the way you'd tuck in a person, and turns the lamp down."],
	],
]

## The "very special" conversations for nights 4 to 10. #10 is the question, and leads into the ending.
const ASKS_MORE := [
	[
		["n", "Her bunk, late. Somewhere along the way you stopped knocking. She puts the kettle on when she hears your step; you hang your jacket on the hook next to her pale coat."],
		["s", "bright", "I've started a log. Of you. Listen. 'One {name}. Hums flat in corridors. Takes tea wrong. Steals the blanket, then says I'm cold.'"],
		["s", "flustered", "'Tired on Tuesdays.' ...That last line was the low E's. It fits you, though."],
		["c", [
			["Ask to write one of her", 0, [
				["y", "'One Delia. Up before the sea. Hums at the kettle. Says sorry to her cup.'"],
				["s", "flustered", "I do not say sorry to my cup. ...I said sorry to my cup this morning. I'll stop. I won't stop."]]],
			["Ask where she keeps the log", 0, [
				["s", "bright", "In the fork case. Under the low E. That's the best place in the case. Nobody gets that place."]]]]],
		["s", "neutral", "I've listened to a whole city my whole life. Nobody ever listened back. You did, the first week. I didn't know I'd been waiting."],
		["n", "You stay. The kettle sings on its own, in tune for once. Nobody gets up for it; nobody needs to."],
	],
	[
		["n", "The galley before breakfast. On top of the fork case someone has left a note: 'FOR THE TWO OF YOU. WE CAN HEAR THE HUMMING FROM THE ENGINE ROOM. — M.'"],
		["s", "bright", "Mara. Of course Mara. And Clem's put a little mark on her board with both our initials under it. And Wilhelm asked me which cup was yours, so he wouldn't take it by mistake."],
		["y", "What did you tell him?"],
		["c", [
			["Tune two chimes to the same note and hang them side by side", 0, [
				["s", "flustered", "The same note. Where everyone can hear. That's what it means in the Gardens, you know. Two bells in one ring."],
				["s", "bright", "...Leave them up. Let them ring. Let the whole dock hear about it."]]],
			["Leave Mara a chime tuned to her laugh", 0, [
				["s", "bright", "She'll know exactly what it means. She'll tell the whole ship. With hand gestures. ...Good."]]]]],
		["s", "neutral", "I've belonged to a whole city's song since I was small. I never minded. I've just never been one person's before. Out loud. In front of Mara."],
		["n", "She takes your hand on the way out of the galley and doesn't let go of it in the corridor, where anyone could see. Everyone does. You stay."],
	],
	[
		["n", "Her bunk, very late. Delia is lying on her back looking at the ceiling, and she hasn't mentioned a single note for ten whole minutes. That's how you know."],
		["s", "neutral", "Can I tell you a small, silly thing? Promise you won't laugh. You can smile. Smiling's allowed."],
		["y", "I promise. Tell me."],
		["s", "flustered", "Sometimes I think people only like the warden. The gown and the baton and the hand the orchestra follows. That if I put the baton down I'd just be a woman kneeling by a fountain, and everybody would politely go somewhere else."],
		["c", [
			["'I came for a glass of water. I stayed for you'", 0, [
				["s", "neutral", "...You did, didn't you. You never even got your water. I gave you a fork to hold instead and you forgot all about it."]]],
			["'Then put the baton down for a day and see who still sits with you'", 0, [
				["s", "bright", "You would. You'd sit by a silent fountain all day, wouldn't you. ...That's a very good plan. That's a terrible plan. I'd last till noon."]]]]],
		["n", "The silly worry goes out of her like the end of a note. You stay, and for once she falls asleep before the lamp is out."],
	],
	[
		["n", "The Bridge, in the quiet before the dawn round. Delia has a parcel in her lap, wrapped in a cloth, then in paper, then in another cloth, tied with a string she has clearly measured."],
		["s", "neutral", "You asked me once what I'd give you to take with you. I said a pitch pipe. The cheap kind. Never breaks. Nobody loves it, everybody's glad of it."],
		["s", "bright", "Then I thought: no. A fork tuned to my voice. The low note I hum when I'm thinking. So you'd know who it was, even in the dark. The first nine came out sharp. A very worried A."],
		["c", [
			["Ask why she's thinking about the ship leaving", 0, [
				["s", "neutral", "Because I'm a warden. Every note I tune goes out into the city and never comes back. That's the point of tuning it. It doesn't mean it wasn't mine."],
				["s", "flustered", "And I'm not scared of you going places. I'm scared of being the kind of person who doesn't let you. ...I'm not. I'm just checking. Twice. Out loud."]]],
			["Open it now and strike it", 0, [
				["s", "bright", "It's for later! It's for the journey! ...Fine. Once. Listen. ...That's me. That's what I sound like. Oh."]]]]],
		["n", "She leans against your shoulder, the way a note settles. You stay, and the fork keeps its pitch, and so does she."],
	],
	[
		["n", "Her bunk. On your pillow lies a page from the hall's old log: the low E, in two hands. FIX IT, crossed out. LET IT BE TIRED."],
		["s", "flustered", "Before you say anything: I know it by heart. I've known it by heart since I was twelve. I just needed someone to keep it who'd argue with it properly."],
		["s", "neutral", "It's not a present. It's a loan. Indefinitely. That's a warden's word. It means 'forever, but I'll pretend I might want it back'."],
		["c", [
			["Put it in your breast pocket, right now", 0, [
				["s", "flustered", "Next to your heart. That's... that's very soppy. I'm not crying. It's the chimes. There are no chimes in here. It's the idea of chimes."]]],
			["Give her the thing you brought for her", 0, [
				["n", "You give her a small brass pocket watch with the chime taken out. On the back, in your worst handwriting, you've scratched two words: OFF DUTY."],
				["s", "flustered", "...Oh. Oh, that's not fair. A watch that won't ring. I'm going to look at it every hour and think of you every single time. That's the point, isn't it. Thank you."]]]]],
		["n", "She sets the watch on the shelf next to the fork case, where her own things live, and turns the lamp down. You stay."],
	],
	[
		["n", "The galley after supper. A letter has come up in the post bag in small, careful handwriting, and Delia is reading it out loud, doing the voices."],
		["s", "bright", "'Dear Warden. The hall is fine. The low E sulked on Tuesday and we let it. We hope that's all right. The fountain is perfect, so we only checked it twice.'"],
		["s", "flustered", "'P.S. Bring your person to the Gardens one morning. We will pretend not to look. Love, the apprentices. P.P.S. All three of us.' ...They underlined 'all three'."],
		["y", "They called me your person."],
		["c", [
			["'Tell them yes. I'll come for the dawn round'", 0, [
				["s", "bright", "You'll be useless at dawn. Everyone's useless at dawn. I'll put you on the low E. It'll like you. The apprentices will watch you hold it wrong and giggle into the forks."]]],
			["Ask what you should know before visiting the hall", 0, [
				["s", "neutral", "Wipe your boots. Don't touch the big forks, they're older than the street. And hold my hand in the Gardens. Everyone will pretend not to look. They'll look."]]]]],
		["s", "neutral", "I've never brought anyone to the Gardens in the morning. Not to the fountain. Not to my bench. Not once."],
		["n", "She tucks the letter into her coat pocket, next to the little brass fork. That night you stay, and she reads it once more under the lamp before she sleeps."],
	],
	[
		["n", "Her bunk, one lamp. The fork case, the watch that won't ring, the Tuesday page on the shelf. Delia isn't tidying, or tuning anything. She's just looking at you."],
		["s", "neutral", "I told you once I hadn't asked what this is. I've been putting it off, like a chord I didn't want to get wrong."],
		["s", "flustered", "So I'm asking. Properly. Out loud, so it rings. What are we, {name}?"],
		["y", "What do you want us to be?"],
		["s", "neutral", "Not one note. A chord. Somebody beside me every morning, wherever the sea is. I don't have a word for that. I'd like us to find one together."],
		["c", [
			["'Strike, listen, let it ring. Again tomorrow'", 0, [
				["s", "flustered", "...You're using my own tuning against me. That's cheating. Keep it. Keep all of it."]]],
			["'Home. Wherever you can hear the sea'", 0, [
				["s", "neutral", "Home. I've kept a whole city's song and never thought somebody would carry one round for me. Turns out it fits on a ship. As long as you're on it."]]]]],
		["n", "She strikes the little fork once, lets it ring, and doesn't count it. You stay. You were always going to stay."],
	],
]

## Endings after the 10th night, by the need you cared for most.
const FOCUS_ENDINGS := {
	"rest": {"name": "No Round Today", "steps": [
		["n", "A year on. The dawn round in the hall belongs to the apprentices three days a week now, and they have had a badge made."],
		["s", "dozing", "Morning. I didn't get up. I heard the hour go past and I said 'go' to it, out loud, like it was a fork. It went."],
		["n", "Mara runs the early kettle. Wilhelm brings the cups. The apprentices, by letter, have declared it 'about time' and underlined it twice."],
		["y", "You used to be up before the sea."],
		["s", "neutral", "I used to think if I stopped listening, the whole city would drift. You showed me it can wait an hour. Tea first. Kiss second. Then, maybe, the forks."],
		["n", "You share slow mornings now: two cups, one blanket, and the little fork struck once, lazily, from the pillow."],
		["s", "dozing", "Five more minutes. No round. ...Say it again. It's still the nicest thing anyone's ever said to me."]]},
	"closeness": {"name": "Beside Me, Always", "steps": [
		["n", "A year on. Wherever Delia is listening, the hall, the Contrary's corridors, the dock garden, the bench by the fountain, there's a place beside her that is always yours."],
		["s", "bright", "That's your side. Anyone else stands there, I give them a look. The conductor's look. It stops a whole orchestra in two seconds."],
		["y", "Which morning was your favourite?"],
		["s", "flustered", "All of them. That's a cheat answer. ...The first one. You came for water and I made you hold a fork and you forgot what you came for."],
		["n", "She tunes with your hands under hers now, still, a year on, though yours have got rather good. She pretends they haven't, so she can keep doing it."],
		["s", "neutral", "All those years I thought being happy would be a big thing. Like the gala. It isn't. It's somebody beside you at the fountain. Every morning. Not saying anything."],
		["s", "bright", "The first note's yours, {name}. Every morning. Forever. Wardens never joke about the first note, and neither do I."]]},
	"intimacy": {"name": "A Note Every Morning", "steps": [
		["n", "A year on. Every morning after a night together, the first thing Delia does is strike the little brass fork once at the porthole and let it ring. Nobody has ever counted them. The crew have stopped asking what the note is for."],
		["s", "flustered", "Wilhelm asked why I strike a fork every morning. I said 'calibration'. He nodded very slowly and walked away. He knows. He's always known."],
		["n", "Nights are her favourite part of the day now: the lamp she leaves lit, the fork case shut for once, the watch that won't ring, and nobody listening for anything until dawn."],
		["y", "You've never counted the notes."],
		["s", "neutral", "Never once. Wardens count everything. Forks, hours, beats, breaths. Not these. I couldn't tell you how many. Only that I'd strike every one again."],
		["s", "dozing", "Mornings are my second favourite. The sea, then back by six, and you, warm, and moss on the pillow again somehow."],
		["n", "She still forgets to breathe when you kiss her. She has stopped pretending it's anything to do with the forks."],
		["s", "flustered", "Strike, listen, let it ring, {name}. Every page I write in the log now ends the same way. It just says 'stay'."]]},
	"own": {"name": "Two Gardens, One Song", "steps": [
		["n", "A year on. When the Contrary is in port at Sonnet, Delia keeps the hall with the apprentices. When it's out, she keeps the ship, which hums true now, and the dock garden, which the crew call the Little Gardens, out of love. Both play at dawn. Both are always full."],
		["s", "bright", "Full rings, every evening! I've had a sign made. It just says LISTEN. The apprentices are jealous of the sign."],
		["y", "And the forks?"],
		["s", "flustered", "All logged. Every one. And every argument in the margins, both hands. Charlotte can hear a flat pipe now. Mara can hear one and has broken it. Laura's copied the whole log, twice."],
		["n", "You keep the Tuesday page in your breast pocket. Every Tuesday the two of you have the argument about the low E, and then play something ridiculous on the forks."],
		["s", "neutral", "I thought I'd spend my life alone in a hall before sunrise. Turns out I can keep two songs, and people in both of them, as long as somebody's carrying the case."],
		["s", "bright", "Partners, {name}. In the hall, on the ship, and in the Gardens, side by side. That's not a score. That's just how it is."]]},
}

## Story needs: the care activity that also raises intimacy for her, and by how much. Delia, over tuning and her gardens.
const INTIMACY_WAY := {"help": 8, "date": 4}

## The balanced ending: every need cared for about equally. On purpose the smallest ending. No coda follows it.
const PLAIN_ENDING := {"name": "Let It Be Tired", "steps": [
	["n", "A year on. The round starts at six, a compromise nobody wanted and everybody likes. The ship hums mostly true. The dock garden is mostly full. Delia gets mostly enough sleep."],
	["s", "neutral", "It was a good year. Not a gala year. A Tuesday-E year. A little tired, perfectly fine."],
	["y", "What would the hall say?"],
	["s", "bright", "'Let it be tired.' That's what we write in the log about the Tuesday E. It's nearly the highest praise we have. ...Pass the tea."],
	["n", "You pass the tea. It is a perfectly good cup of tea, very slightly flat."]]}

## After the story ending: the need you gave least, which she handled her own contrary way. Never guilt, always a payoff.
const CONTRARY_CODAS := {
	"rest": {"name": "Resting Pitch", "steps": [
		["n", "One more thing. Nobody ever sent Delia to bed at nine, so she worked out her own arrangement with the forks."],
		["s", "neutral", "A fork has to rest after it's struck, or it rings wrong. Everybody knows that. And you can't leave a fork resting on its own. That's just rude."],
		["n", "So every afternoon, when the forks go back in the case to settle, Delia lies down on the dock under the chimes, for exactly as long as they take."],
		["s", "dozing", "Shh. We're settling. Both of us. Come back in forty minutes."],
		["n", "It turns out the forks ring truer when nobody lifts the lid every five minutes to check on them. So does Delia. Mara has written SETTLING, DO NOT DISTURB on a card and propped it against her boots."],
		["s", "bright", "Best tuning I've done in years. The hall always said a warden should rest between rounds. I thought it meant the forks. It meant the warden."]]},
	"closeness": {"name": "Special Delivery", "steps": [
		["n", "One more thing. You never did spend many mornings beside her. So Delia started bringing the mornings to you instead."],
		["n", "Day one: a little shell chime hung outside your door. Day two: on your bunk rail. Day three: in your coat pocket, still ringing faintly, which raises questions."],
		["y", "Delia. How did you get into my coat?"],
		["s", "flustered", "Wardens are up at five. Everyone else is asleep at five. It isn't a skill. It's just timing."],
		["n", "By the second week the chime comes with tea. By the third it comes with Delia, sitting on the end of your bunk with two cups, saying she was just passing."],
		["s", "bright", "The first note's for people you like. I like you. You're very hard to give a note to, so I kept getting closer. ...Budge up."]]},
	"own": {"name": "One Fork, On Purpose", "steps": [
		["n", "One more thing. You never once helped her tune the ship or grow the garden. So Delia stopped trying. She has taken one fork out of the case, on purpose, and put a sign on the dock: ONE NOTE. HUM ALONG, OR ELSE."],
		["s", "bright", "One fork. A whole crew. I'm a warden, not a choir. Zephir says one note isn't a chord. Zephir's been wrong about it twice."],
		["n", "Nobody can hum along to one note alone for long. You have to find someone to hum the harmony, and sit down, and argue about who's flat. By evening the dock is full every night, and louder than it has ever been."],
		["y", "So one fork filled the garden."],
		["s", "neutral", "Maybe that's what the Gardens always were. I never asked. I've decided it is."],
		["s", "flustered", "Wobbly, warm. You get the harmony. The better half. Don't tell Mara."]]},
	"intimacy": {"name": "Overnight Rest", "steps": [
		["n", "One more thing. You never quite stayed the night as often as either of you meant to. Delia, who plans every round a day ahead, decided to plan this too."],
		["n", "One evening there's a single tuning fork on your plate at supper, wrapped in velvet."],
		["s", "neutral", "That's tomorrow's first note. It needs to rest overnight. In my bunk. Where it's warm."],
		["y", "The fork does?"],
		["s", "flustered", "The fork. Yes. Obviously the fork. ...And you. Wardens plan ahead, {name}. Rest tonight, ring in the morning. That's the whole job."],
		["n", "Mara chokes on her tea. Wilhelm pats her on the back and studies the ceiling with great interest."],
		["n", "The next morning the first note rings out over the dock, clear as anything. Delia hums along with it, and doesn't go flat once."]]},
}
