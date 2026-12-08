extends RefCounted
## Clem (23), barkeeper of the back rooms in Chestra (Sonnet): two flights down behind the concert hall, a bar for the
## people who keep the music running. She was secretly the Constellation's spy on "one last job", the gala on The Fermata.
## After the tour the masks have dropped; she is on holiday with the crew, warm, funny, guarded, quick.
## Canon (side story, its own continuity): starchasers story/sonnet/s3_clem.txt, n06_clem_1..3, n06_invite, n08_deck,
## n09_masks, n12_pre; story/talk/sn_clem_idle, sn_fm_clem. Age 23 (unchanged).
## Running jokes: the chalk board and its marks (her specials board used to spell coded reports, first letters down the
## side; now it only says what it says), barkeep's tax, "same thing, said early", remembering every ship's name, the
## forecaster joke she never finishes, the silver sun pin she no longer wears, the small dream (a bar of her own with a
## little sign, somewhere nobody forecasts anything), Laura who "still frowns the same way", the band, lost-property socks.

const DATES := [
	{"title": "Behind somebody else's bar", "steps": [
		["n", "Halcyon boardwalk, late afternoon. Clem has been on the beach for forty minutes and is already behind somebody else's bar, pouring, while the owner watches with his mouth open."],
		["s", "bright", "He was doing it wrong! You can't pour like that! You'll hurt the drink's feelings!"],
		["s", "flustered", "...I'm on holiday. I know. I'm getting out. I'm getting out now."],
		["n", "She does not get out. She pours three more, tells the owner the first half of the forecaster joke, and chalks him a mark on his own menu board."],
		["c", [
			["Lift her bodily over the counter", 2, [
				["n", "You hoist her over the bar. Half the boardwalk cheers. Clem shrieks, laughs, and kicks her sandals off on the way down."],
				["s", "bright", "Kidnapped! On holiday! Best service I've ever had!"]]],
			["Order a drink and let her pour it", 1, [
				["s", "neutral", "A real order. From you. At a real bar. ...What'll it be?"],
				["n", "She pours it like it's the most important drink on Halcyon, comes round the counter, and drinks half of it. Barkeep's tax."]]],
			["Wait for her to finish", 0, [
				["s", "neutral", "Finish? There's no finish. There's only the next order. ...All right. I hear it. I'm stopping. Mostly."]]]]],
		["n", "Later you sit on the end of the jetty, feet over the water, her sandals between you."],
		["s", "neutral", "Three years down two flights of stairs. I could tell you every ship in Sonnet's harbour by her bell, and I'd never once been on a beach for fun. For work, twice. Doesn't count."],
		["s", "bright", "Now I've got a beach. And a ship. And a boardwalk I've already got a column on. You're going to give me a terrible taste for going places."],
		["n", "She takes a stub of chalk from her apron and, very seriously, taps it on the end of your nose. It leaves a little white mark."],
		["s", "bright", "There. Now you've got one of mine. Don't wash it off till we're past the moons."],
		["c", [
			["Lean the rest of the way in", 2, [
				["n", "The jetty is exactly as narrow as it needs to be. She meets you halfway, and the chalk goes everywhere, and she laughs into the kiss, and then she isn't laughing."],
				["s", "flustered", "...That doesn't go on the board. That one's mine."]]],
			["Tell her the worst joke you've got, to make her laugh first", 2, [
				["y", "What did the bar say to the ship? Stay a while."],
				["n", "Clem laughs so hard she has to put her forehead on your shoulder. When she looks up you're right there, and she kisses you with chalk on both your faces."],
				["s", "bright", "Three marks. Three. That's a record. That was the worst joke ever told and I'll remember it forever."]]],
			["Wipe the chalk off", 0, [
				["s", "neutral", "Oh, don't you dare. ...Fine. It's your nose. I'll just draw a smaller one somewhere you won't notice. I'm very good at somewhere you won't notice."]]]]],
		["s", "bright", "Same stool next week. The one on the ship. I've decided I like having two stools."]]},
	{"title": "Ordinary days", "steps": [
		["n", "A wet evening in harbour. The galley is full, and you've been helping behind the counter, badly. You've broken one mug and been given three marks, all of them for apologies."],
		["s", "neutral", "The back rooms were never mine, you know. It was a bar with a job stapled to it. One day I want one that's only a bar. Mine. A little sign. Somewhere nobody forecasts anything."],
		["s", "flustered", "And this ship's going to go where ships go, and I'm going to be twenty-five behind a counter somewhere, wondering where you've got to."],
		["c", [
			["Say the real thing: you don't want to be a visitor in her life", 2, [
				["s", "neutral", "...A visitor. You've got a box on the board. Visitors don't get a box. Visitors get a line in the bottom corner, and I rub them off at New Year."],
				["s", "flustered", "You're furniture. You're the stool at the end. You stay in the room even when you're not in the room."]]],
			["Ask what she's really worried about", 1, [
				["s", "neutral", "Being one of those people who watches a door. I spent three years watching doors for a living. I don't want to end up watching one for you."],
				["y", "Then don't watch. Live. I'll catch up."],
				["s", "bright", "...That's annoyingly good. One mark. Grudging."]]],
			["Make a joke of it", 0, [
				["s", "neutral", "Don't. I make the jokes. When you make one, it's because you don't want to say the real thing. I'd know."]]]]],
		["n", "After closing you sit on the counter together and fix the galley's one dripping pipe with a bucket and an argument."],
		["s", "neutral", "Here's my plan. You listening? A column on the board for you. Every time this ship comes into Sonnet, a mark. And when the board's full, I come out there. Once. To see the station with the bad coffee."],
		["s", "bright", "And the band minds the bar, and I write a poem about the coffee, and it's better than Laura's."],
		["c", [
			["Tell her you'll fill the board fast", 2, [
				["s", "flustered", "It's a big board. It's a really big board. ...Good."]]],
			["Tell her Laura will want a rematch", 1, [
				["s", "bright", "She can have one. Laura's poems scan. That's her weakness. Real coffee poetry has to hurt."]]],
			["Ask how big the board is", 0, [
				["s", "neutral", "Big. The back rooms bought it. The back rooms were optimists."]]]]],
		["n", "She hops down off the counter and is suddenly very close, closer than across a bar, and for a moment neither of you says anything clever."],
		["s", "flustered", "Next week I'd like to ask you something. Properly. Without a joke in front of it. I'll need the whole week to work out how."]]},
]

const EPILOGUE := {"title": "Two columns", "steps": [
	["n", "Weeks later. Clem's bunk has a patchwork quilt made from the back rooms' old curtains, and a little chalkboard on the wall with two columns: HERS and YOURS. Neither column is winning. Both are full."],
	["s", "dozing", "Morning. I've made a decision. We're not getting up before the bread does. And there's no bread on a ship. So."],
	["y", "You open the galley at seven."],
	["s", "dozing", "The galley can open itself. It's a galley. It's got doors. Mara's got a key and no shame."],
	["n", "She rolls over, props her chin on your chest, and looks at you the way she looks at the board when she's deciding whether something counts."],
	["s", "bright", "New house rules. One: you pour on Thursdays. Two: no telling the forecaster joke before noon, it's bad luck. Three: you get the warm side of the bunk. Forever. That's not a joke."],
	["c", [
		["Rule four: a kiss before the kettle", 2, [
			["n", "She does it with enormous ceremony, and then once more, because the first one was practice."],
			["s", "flustered", "Passed. Unanimously. I'll chalk it up. On the HERS side, because I'm the one who'll remember it."]]],
		["Tell her a joke while we wait for the bread", 1, [
			["s", "bright", "There's no bread. ...That's the joke, isn't it. You've made the bread the joke. Two marks. I hate you. I don't."]]],
		["I'll need that in writing", 0, [
			["s", "neutral", "It's on the board. It's always on the board. That's the whole point of the board."]]]]],
	["s", "neutral", "The band wrote. To Laura, not me, to ask about you. She frowned at the letter for a full minute. That's Laura for delighted."],
	["s", "flustered", "I didn't tell anyone anything. They just know. Bars always know. I should know. I used to be the one who knew."],
	["n", "At seven the galley opens itself. At half past, Clem opens it again, properly, still in a pair of odd lost-property socks."]]}

const NOTES_NEW := [
	"The chalk on your nose: gone. The chalk on mine: I'm leaving it. The boardwalk man has your joke on his menu now. You're famous on two worlds. — C.",
	"The pipe still drips. I'm not fixing it till you're back to hold the bucket. Next week. That's not a joke either. — C.",
	"Gone to open the galley. Your mug's on the shelf, half full. You know why. The band says hello, and 'about time'. — C.",
]

## Which way each 1-2 heart choice leans. Feeds the morning-after coda.
const TONES := {
	"Tell her a worse one, on purpose": "playful",
	"Ask what the winner gets": "tender",
	"Ask what the specials used to spell": "playful",
	"Ask why she came along": "tender",
	"Take hers and drink half of it back": "bold",
	"Let her have it. 'Fair's fair'": "playful",
	"Tell her she kept the room awake": "tender",
	"Ask for the best heckle she ever got": "playful",
	"Tell her to start a new column, just for us": "tender",
	"Ask her to score the stars": "playful",
	"'Best of three?'": "tender",
	"Catch the pin before it lands": "bold",
	"Lift her bodily over the counter": "bold",
	"Order a drink and let her pour it": "tender",
	"Lean the rest of the way in": "bold",
	"Tell her the worst joke you've got, to make her laugh first": "playful",
	"Say the real thing: you don't want to be a visitor in her life": "tender",
	"Ask what she's really worried about": "tender",
	"Tell her you'll fill the board fast": "bold",
	"Tell her Laura will want a rematch": "playful",
	"Rule four: a kiss before the kettle": "bold",
	"Tell her a joke while we wait for the bread": "playful",
}

## The last evening, when the hearts didn't add up to "Stay a while?".
const FRIENDS := {"title": "Your tab's open", "steps": [
	["n", "The last night of shore leave. Halcyon Shore, two moons, and Clem sitting on a borrowed crate with a bucket of drinks and the galley chalkboard propped against her knees."],
	["s", "bright", "I brought the board. Of course I brought the board. Final scores tonight. Nobody's allowed to leave without knowing where they stand."],
	["n", "She turns it round. Your column is long. Very long. Most of the marks are for apologies and one of them is for the Pigeon."],
	["s", "neutral", "I wondered, you know. If this was going to turn into something else. I counted the marks a lot of different ways. They kept coming out the same. Good company. The best a barkeep gets."],
	["c", [
		["Promise to come back with the worst joke in the galaxy", 1, [
			["s", "bright", "Deal. I'll keep your column clean. Mostly. The band will try to rub it off. I'll bar them."]]],
		["I wondered too. I think this is right", 1, [
			["s", "neutral", "Me too. It doesn't feel like last orders. It feels like a regular. That's the best thing anyone can be, two flights down."]]],
		["Ask for a recount", 0, [
			["s", "flustered", "I've done three. The Pigeon did a fourth. It walked off, which I'm taking as a yes."]]]]],
	["s", "neutral", "Here. Hold out your hand."],
	["n", "She presses something into your palm: a coaster from the back rooms. On the front, a little sun, crossed out in chalk. On the back, in quick block capitals: ONE DRINK. ANY BAR. ANY FORECAST. C."],
	["s", "bright", "Good at any bar I'm ever behind. Bring it down two flights of stairs one day with a worse joke, and we're square. Same thing, said early: come back."],
	["n", "You play one last round of terrible jokes until the tide steals the bottom corner of the board. She gives the tide a mark."],
	["s", "bright", "Your tab's open. Come back and settle it. Never settle it."],
]}
const FRIENDS_NAME := "Worst Joke in the Galaxy"

## Kissed her goodnight across the counter instead of staying.
const NOT_YET := "Chalk on Both Noses"

## The morning after, flavoured by how you played her all along. Follows the finale's "after".
const CODAS := {
	"tender": {"name": "One Mark", "steps": [
		["n", "She doesn't get up. She pulls the quilt over both of you instead and leans her head against your shoulder, mug and all."],
		["s", "neutral", "Up before the bread. Somebody write it on the board. ...Don't. Don't move. I'll remember it."],
		["n", "On the little chalkboard above the bunk there's one mark, and nothing else. She wiped it clean last night before you came in. She hasn't added another."],
		["s", "neutral", "That board used to say two things at once. Jokes on the front, and other things, in columns nobody else could read. I wiped it anyway, last night. Fresh start. Don't read into that."],
		["y", "I'm reading into it."],
		["s", "flustered", "Good. Read all of it. There's only one thing on it now. ...One mark. The only one that counts."],
		["n", "Somewhere down the corridor the kettle starts to whistle for no one. Neither of you goes. The galley can open late, for once."]]},
	"bold": {"name": "Kidnapped Twice", "steps": [
		["n", "You take her mug, put it on the shelf, and pull her back down by the front of her nightshirt."],
		["s", "flustered", "Oh. Right. Breakfast is... postponed. Indefinitely. On the house."],
		["s", "bright", "You know you've kidnapped me twice now. Once off a bar. Once off a mug. I'm putting it on the board. I'm putting it in a box."],
		["n", "At some point the little chalkboard gets knocked off its nail. It lands face down. Nobody picks it up for quite a while."],
		["s", "dozing", "Next shore leave I want a room with a lock and a sign on the door. 'Closed. Nothing to report.' The band can paint it. The band will die."],
		["n", "The galley opens at lunchtime. Clem pours the first round humming and drinks half of yours in front of everyone. The crew decides not to ask."]]},
	"playful": {"name": "Agent Pigeon", "steps": [
		["n", "A sharp tap at the porthole. The Interstellar Pigeon is sitting on the outside ledge, looking in, deeply unimpressed."],
		["s", "bright", "Who let a forecaster on this ship? Look at it. It's got the face. It looks like it already knows what I'm going to do next."],
		["y", "That's the Pigeon. It's the ship's mascot."],
		["s", "bright", "That's what it wants you to think. That's Agent Pigeon. I'm writing it down. Agent Pigeon: one mark, for general surveillance."],
		["n", "You end up writing jokes on each other's hands in chalk and scoring them out loud. Yours are worse. She says so. She gives them more marks anyway."],
		["s", "flustered", "Next shore leave: we take the board to the beach and score the tourists. You heckle, I keep count. Loser tells the forecaster joke to the whole boardwalk. All of it. Even the end."],
		["n", "The Pigeon taps once more, decides it has seen enough, and leaves. Clem gives its departure two marks. It's the best exit she's seen all year, and she has seen some exits."]]},
}

## Needs shown on her card. The first two are shared by everyone; the last two are hers.
const NEEDS := [
	{"key": "rest", "label": "Rest", "shared": true, "blurb": "A morning she doesn't open anything. Not a bar, not a galley, not one ear on the stairs."},
	{"key": "closeness", "label": "Closeness", "shared": true, "blurb": "You on the stool across the counter, and then on her side of it."},
	{"key": "board", "label": "The board", "shared": false, "blurb": "The bar's chalk board, and a room that heckles back. It only says what it says now: bad jokes, fresh chalk, marks going up."},
	{"key": "job", "label": "The last job", "shared": false, "blurb": "It's over. She keeps checking that it is: a silver pin in her pocket, a report she never sent, the next small dream."},
]

## Evening care scenes. "help" raises the board and puts the last job down; "rest" sends her to bed and you home early.
const CARE := {
	"help": {"title": "The galley rush", "steps": [
		["n", "The galley at supper, all hands at once. Clem is pouring with both hands, taking orders with her eyebrows, and keeping score on the board with the chalk behind her ear."],
		["s", "bright", "Grab a cloth! You're on cups! If Wilhelm says 'just a small one', give him a large one, he means a large one!"],
		["n", "You collect cups. You deliver cups. Charlotte tells a joke so bad the whole table groans, and Clem gives it two marks to a round of applause."],
		["c", [
			["Heckle Charlotte's joke, loudly", 1, [
				["s", "bright", "Yes! That's it! A heckler! On this ship! I could cry. One mark for you. One for her, for taking it."]]],
			["Keep the cups coming so she can keep the board", 1, [
				["s", "neutral", "You're good at this. Quiet good. The kind nobody notices till it stops. I notice. Noticing was my whole job."]]],
			["Just watch her work for a minute", 0, [
				["n", "She catches you watching, loses count, and has to ask Mara what the score was. Mara makes one up."],
				["s", "flustered", "Stop it. You're putting me off. ...Don't stop it."]]]]],
		["n", "When the rush is over she takes your hand and pulls you out onto the dock, where a long plank has been leaning against a crate all week, sanded smooth, with a pot of paint beside it."],
		["s", "bright", "Hold the other end. It's a sign. For a bar. Mine, one day. Somewhere nobody forecasts anything. I haven't picked the name. I've got a column for names."],
		["n", "You hold the plank while she paints a border, very carefully, and no words at all. The resort lights spread out on the water behind her."],
		["s", "neutral", "Three years I wrote every board so it said two things. This is the first one that only has to say one. ...You're in that column, you know. The names one. You're in all of it."]]},
	"rest": {"title": "Chairs up", "steps": [
		["n", "The galley, late. Clem is wiping a counter that's already clean, in long slow circles, and her eyes keep closing halfway through a circle."],
		["s", "neutral", "I'm fine. I'm on holiday. On holiday you open the galley at seven and close it at midnight. That's what holiday means."],
		["y", "That's not what holiday means."],
		["n", "You take the cloth out of her hand. She lets you. That's how you know."],
		["c", [
			["Put the chairs up yourself. 'Go to bed'", 1, [
				["s", "flustered", "You're putting the chairs up. In my galley. Correctly. Who taught you that? ...I taught you that. Fine. Bed."]]],
			["'I'll open up tomorrow. You sleep in'", 1, [
				["s", "bright", "You'd open my counter? For me? Nobody's ever opened my counter for me. ...Mind the kettle. It sulks."]]],
			["Sit beside her on the bench and let her lean", 0, [
				["n", "She tips sideways onto your shoulder with the cloth still in her hand, and for a whole minute she doesn't say anything funny."],
				["s", "dozing", "Don't tell anyone I ran out of jokes. I'll get some more in the morning. I know a man."]]]]],
		["s", "dozing", "You're very bossy when you're kind. Laura's like that. I seem to collect you."],
		["n", "You walk her to her bunk. She stops at the door and tries to look like someone who'd stay up another hour. She does not manage it."],
		["s", "flustered", "Going home early? For me? ...Your column's getting a mark for that. A good one. On the back."]]},
}

## When you both decide to stay the night. Repeatable.
const ASK_NIGHT := [
	["n", "Her bunk door. She has her hand on the latch and the little stub of chalk in her other hand, and she isn't opening the door or writing anything."],
	["s", "flustered", "I was going to do a joke here. I had one. It's gone. It's never gone."],
	["y", "You don't need one."],
	["s", "flustered", "No joke. No board. No mask. Just me. ...That's terrifying. Stay anyway. I'm asking."],
	["n", "She opens the door, and then remembers she meant to be cool about it, and then forgets again."],
]

## Morning-after vignettes for repeated nights.
const NIGHTS := [
	[
		["n", "Morning. Clem is sitting up in the patchwork quilt with two mugs, and she has already drunk half of yours."],
		["s", "bright", "Barkeep's tax. You knew the rules when you stayed."],
		["s", "flustered", "...Also, you talk in your sleep. You said 'one more mark'. I gave you one. It seemed rude not to."],
	],
	[
		["n", "You wake to the squeak of chalk. Clem is writing on the little board above the bunk, very small, with her tongue between her teeth."],
		["s", "neutral", "Don't look. It's a joke for later. It's not ready."],
		["y", "Is it about me?"],
		["s", "flustered", "It's about a forecaster. ...The forecaster is you. Go back to sleep, I'm not finished."],
	],
	[
		["n", "Grey early light through the porthole. Clem is lying on her side, wide awake, watching the gulls on the pier rail instead of you, which you suspect is a lie."],
		["s", "neutral", "I sleep better up here. Three years I slept with one ear on the stairs, in case somebody came down them who shouldn't."],
		["s", "bright", "Up here there's nothing under the bunk but stars. ...And your socks. Which are under the bunk. Somehow."],
	],
	[
		["n", "Clem's ponytail ribbon is tied round your wrist. Neither of you remembers how. She looks at it, very pleased with herself."],
		["s", "bright", "That's a reservation. Means the stool's taken. Anyone tries to sit on you, they'll have me to answer to."],
		["s", "flustered", "That came out wrong. That came out exactly right. Kiss me before I give it a mark."],
	],
	[
		["n", "You wake because she's laughing, very quietly, into the pillow, trying not to shake the bunk."],
		["s", "bright", "Sorry. Sorry. I just remembered you asking 'is this all right?' about everything. Every single thing. Like I'm a very nice glass you didn't want to chip."],
		["y", "Was it all right?"],
		["s", "flustered", "It was the best service I've ever had. Five marks. I've never given five. I don't have a column for five. ...Come here. The galley can wait."],
	],
]

## Why tonight isn't the night, by whichever need is lowest (or hearts too few).
const NOT_TONIGHT := {
	"rest": "She yawns in the middle of a punchline and doesn't notice. 'I'd fall asleep on you. Lovingly. Mid-sentence. Let me close up early one night first.'",
	"closeness": "'I'd like to ask you in. I'd like a whole evening of you on that stool first, though. I've missed the stool. I've missed you on it.'",
	"board": "'The galley's been so quiet this week. Nobody's heckled me since Tuesday. I'd be telling you jokes all night just to hear someone laugh. Help me wake the room up first?'",
	"job": "She's been turning the silver pin over in her pocket all week. 'The old job's still sitting on my shoulder. I'd lie there listening for the stairs. Help me put it down first, then ask me.'",
	"hearts": "'I like you. A lot. You're on, what, nine marks? I'd like a few more on the board before I give you a box. Tell me some more bad ones first.'",
}

## The "very special" conversation before each night together: 1st, 2nd, 3rd, then they cycle.
const ASKS := [
	[
		["n", "Her bunk, over the galley. A patchwork quilt, a little chalkboard by the pillow, and Clem sitting on the very end of the bunk, then standing up, then sitting again, further along."],
		["s", "neutral", "Right. I'm going to do a joke, because that's what I do when I'm nervous, and then I'm going to stop doing jokes. Ready?"],
		["s", "flustered", "...I can't think of one. That's never happened. Not once, behind any bar, under any name."],
		["c", [
			["Tell her she doesn't need one tonight", 0, [
				["s", "neutral", "No joke. No board. Just me. ...That's terrifying. I'm asking anyway. I don't ask for things. I take orders. This is me asking."]]],
			["Tell her the forecaster joke, badly", 0, [
				["n", "You get the forecaster joke wrong in three places. She starts laughing at the first mistake and can't stop, and it isn't nerves any more, it's just laughing, and then it's just breathing."],
				["s", "bright", "Worst version anyone's ever told. You're on the little board. You're the first thing ever on the little board."]]]]],
		["n", "She writes a single mark on the little board, then puts the chalk down, and doesn't pick it up again."],
		["s", "flustered", "Stay, {name}. Tonight. Please. And don't look at the socks."],
	],
	[
		["n", "The galley after closing, chairs up, one lamp. Clem is sitting on the counter, turning a little silver pin shaped like a sun over and over in her fingers."],
		["s", "neutral", "The Constellation found me young. I was good at remembering names and better at not saying them. One more job, they said. Then one more. Then the last one. The gala."],
		["y", "What was it like?"],
		["s", "bright", "Lonely, mostly. Funny, sometimes. I kept a very good bar. That part was real. Every drink was real. Every joke. I just kept a second column nobody saw."],
		["c", [
			["'Then tell me what the second column said'", 0, [
				["s", "flustered", "Mostly weather. Who came down, who left early. Once, 'the pirates are lovely, please don't make me'. I crossed it out. ...I'm not crossing it out now."]]],
			["Ask what she'll do with the pin", 0, [
				["s", "neutral", "Keep it in a drawer, I think. Not to wear. Just so I know where it is. You don't throw away the key to a door you've walked out of. You just stop using the door."]]]]],
		["s", "neutral", "I don't tell people about the job. Not because it's sad. Because it was the only part of me with a mask on. ...You've seen it now. Stay? I'd like nothing hidden in the room tonight."],
		["n", "She hops down, drops the pin into the cutlery drawer with a small, definite clink, and takes your hand on the way upstairs."],
	],
	[
		["n", "Her bunk. The little chalkboard has been taken off its nail and is lying on the quilt, freshly wiped, with a new stub of chalk beside it."],
		["s", "neutral", "I've been thinking about the board. The big one keeps score. This one, I want to keep something else."],
		["y", "What's it for?"],
		["s", "flustered", "Us. One mark a night. Just one. I'll never count them out loud and I'll never rub them off. Not at New Year. Not ever. That's the rule. I made it up just now."],
		["c", [
			["Take the chalk and make tonight's mark yourself", 0, [
				["n", "You draw one small, careful mark in the top corner. She looks at it like it's the best joke she's ever heard."],
				["s", "flustered", "Neat. Very neat. Mine are all wobbly. Yours is going to make mine look bad for years. Good."]]],
			["'Then I promise something back'", 0, [
				["y", "I'll never ask you what the number is. Even when the board's full."],
				["s", "flustered", "...That's a vow, you know. In a bar, if you say it over the counter, it counts. This is a bunk. It counts double."]]]]],
		["s", "dozing", "Then it's settled. Stay, {name}. Tonight and all the nights I'm not counting."],
		["n", "She hangs the little board back on its nail, straight, for once, and turns the lamp down."],
	],
]

## The "very special" conversations for nights 4 to 10. #10 is the question, and leads into the ending.
const ASKS_MORE := [
	[
		["n", "Her bunk, late. Somewhere along the way you stopped knocking. She puts the kettle on when she hears your step; you hang your jacket on the hook that's been yours for weeks."],
		["s", "bright", "I've started a column. Not marks. A list. Of you. You laugh at the forecaster before the punchline. You stack mugs by colour. You steal the blanket and then tell me I'm cold."],
		["y", "You hum when you wipe the counter. And you give the kettle marks."],
		["c", [
			["'You do. Every night. I love it'", 0, [
				["s", "flustered", "Every night? Out loud? Oh no. Then I'll never stop. The kettle and I have an understanding now."]]],
			["Give her a mark for the list", 0, [
				["n", "You make a tiny mark on the back of her hand with your finger. She looks at it like it's chalk."],
				["s", "bright", "Two marks. One for the list, one for nerve. Don't tell the board."]]]]],
		["s", "neutral", "I've watched people across a bar my whole life. For a living, twice over. Nobody's ever watched me back. Kept a list. I didn't know I'd been waiting for one."],
		["n", "You stay. The kettle clicks off on its own. Nobody gives it a mark; nobody needs to."],
	],
	[
		["n", "The galley after hours. Mara has left two buns on the counter with a note: 'FOR THE TWO OF YOU. STOP BEING LOUD ABOUT IT.' The Pigeon is guarding them from the top of the cupboard."],
		["s", "bright", "Half the ship heckles now. Charlotte told a pun to the engineer yesterday and then waited for me to score it. I gave her two. She glowed."],
		["y", "Wilhelm asked me which stool was mine, so he wouldn't sit on it by mistake."],
		["c", [
			["Split the buns and give the Pigeon a crumb", 0, [
				["n", "The Pigeon takes the crumb, looks at you both for a long moment, and leaves without comment."],
				["s", "flustered", "That wasn't approval. That was a down payment. We'll be paying that bird in crumbs for the rest of our lives."]]],
			["Write both your names on the big board, in one box", 0, [
				["s", "bright", "One box. Two names. That's against every rule I've got. ...Leave it. Let them see. Let Laura frown about it."]]]]],
		["s", "neutral", "I've belonged to a whole room for as long as I can remember. To everyone who came down the stairs, and to people behind them, too. I've just never been one person's before. Out loud. In front of Mara."],
		["n", "She takes your hand on the way out and doesn't let go of it in the corridor, where anyone could see. Everyone does. You stay."],
	],
	[
		["n", "Her bunk, very late. Clem is lying on her back with the chalk in her fingers, and she hasn't said anything funny in ten whole minutes. That's how you know."],
		["s", "neutral", "Can I tell you a small, silly thing? Promise you won't give it a mark."],
		["y", "I promise. Tell me."],
		["s", "flustered", "Sometimes I think I'm only the funny one. The barkeep with the board. Or the other one, who was always listening. And one day I'll run out of both, and the whole room will just sit there, waiting for the punchline."],
		["c", [
			["'Then I'll tell the bad ones. You can heckle'", 0, [
				["s", "bright", "You would. You'd stand on a chair and tell the forecaster joke wrong on purpose till I laughed. ...That's a very good plan."]]],
			["'You were never just the jokes. You were the one who kept the room awake'", 0, [
				["s", "neutral", "...Say it once more. Quieter. ...Yeah. That one's going on the back. Where the good ones go."]]]]],
		["n", "The silly worry goes out of her like a lamp turned down. You stay, and for once she falls asleep first, the chalk still in her hand."],
	],
	[
		["n", "Halcyon Shore at the last of the light. Clem has the galley board under one arm and is writing on the back of it with great concentration."],
		["s", "bright", "Hear me out. Names. For the bar. Mine, one day. Look: The Back Room. Off the Chart. Last Orders. The Small Sign. Noise. Noise is on there twice. I'm not explaining that."],
		["y", "That's a lot of names for one small bar."],
		["s", "flustered", "I know. It's a small dream. Small dreams need lots of names, so they can't get away. Small dreams are the ones that come true, you know. I read that on a sign. I'm going to write it on mine."],
		["c", [
			["Write 'here' at the bottom of the column", 0, [
				["s", "flustered", "'Here.' Just 'here'? ...A bar called Here. 'Where are you?' 'Here.' That's the best one. That's the one I'll go back to."]]],
			["'Next leave, we pick one together'", 0, [
				["s", "bright", "Deal. I'll pack the board. You pack the jokes. We'll leave Laura a very long note."]]]]],
		["n", "The tide takes the bottom corner of the board, and with it half of 'Last Orders'. She gives the tide a mark. You walk back to her bunk together, and you stay."],
	],
	[
		["n", "Her bunk. On your pillow sits a small parcel, wrapped in a bar towel with a red stripe and tied with her hair ribbon."],
		["s", "flustered", "Before you open it: it's not much. Barkeeps mostly own aprons and opinions."],
		["n", "Inside is a little brass key on a thin chain, worn smooth, with a musical note stamped into the bow."],
		["s", "neutral", "The front door of the back rooms. Three years I made everyone come in by the staff entrance. This is the door I never let anybody use. I'm lending it to you. Indefinitely. That's a bar word. It means 'forever, but I'll pretend there's a limit'."],
		["c", [
			["Put it on, right now", 0, [
				["s", "flustered", "Oh. It suits you. It's a door key and it suits you. That's unfair. That's very unfair."]]],
			["Give her the thing you brought for her", 0, [
				["n", "You give her a small brass chalk holder, the kind teachers use, with CLEM scratched along the side in your worst handwriting. She holds it like it's gold."],
				["s", "flustered", "No more chalk on my fingers. ...I'm going to use it all the time and still get chalk on my fingers. Thank you. I mean it. No joke."]]]]],
		["n", "She ties the ribbon back in her hair, makes tonight's mark with the new holder, and turns the lamp down. You stay."],
	],
	[
		["n", "The galley before supper. A letter has come up in the post bag, on concert-hall paper, in five different handwritings, and Clem is reading it out loud, doing all the voices."],
		["s", "bright", "'Dear Clem. The bar is fine. We drank the good stuff first, as a precaution. A trumpeter told the forecaster joke and we gave him no marks. You would have been proud.'"],
		["s", "flustered", "'Bring your person down the two flights when you're next home. We'll play something. We will pretend not to look. Love, the band.' ...They underlined 'pretend'. That means they'll stare."],
		["y", "They called me your person."],
		["c", [
			["'Tell them yes. I'll bring the worst joke I've got'", 0, [
				["s", "bright", "They'll pretend they didn't laugh and then play it as a march for a year. That's the highest honour the back rooms have."]]],
			["Ask what you should know before meeting the band", 0, [
				["s", "neutral", "Take the stool at the end. Not the one by the stairs, that's the cellist's. Drink what I pour. Never request anything, they'll play it for four hours. ...And hold my hand. They'll pretend not to look."]]]]],
		["s", "neutral", "They're the nearest thing to family I've got. And they've asked to meet you. I've never brought anyone down the front stairs. Not once."],
		["n", "She folds the letter into her apron pocket, right next to the chalk. That night you stay, and she reads it once more under the lamp before she falls asleep."],
	],
	[
		["n", "Her bunk, one lamp, the little chalkboard on the wall. It's nearly full now, all single marks, none of them counted. Clem isn't joking, or wiping anything. She's just looking at you."],
		["s", "neutral", "I haven't counted the marks. I promised. But I know the board's nearly full. So I have to ask, because I've spent my whole life asking everyone else what they're having: what are we, {name}?"],
		["y", "What do you want us to be?"],
		["s", "flustered", "Not a tab I settle. A tab that stays open. A stool that's always yours, at whichever bar I'm behind. I don't have the word for that. I'd like us to find it together."],
		["c", [
			["'A box on the board. That's the word'", 0, [
				["s", "flustered", "...You're using my own board against me. Keep it. Keep all of it."]]],
			["'Home. Wherever the stool is'", 0, [
				["s", "neutral", "Home. I've kept a room for half of Sonnet and never thought I'd get one carried round for me. Turns out it fits on a ship, as long as you're on it."]]]]],
		["n", "She makes one last mark in the last corner of the little board, then sets the chalk down, and doesn't pick it up again. You stay. You were always going to stay."],
	],
]

## Endings after the 10th night, by the need you cared for most.
const FOCUS_ENDINGS := {
	"rest": {"name": "Nothing to Report", "steps": [
		["n", "A year on. The galley opens at nine now, not seven, and nobody on the Contrary has ever been happier about anything."],
		["s", "dozing", "Morning. I didn't open anything. Not a bar, not a galley, not a jar of pickles. I didn't listen at a single door. I just lay here like a normal person. Is this what everyone's been doing all along?"],
		["n", "Mara runs the early kettle. Wilhelm brings the cups. Laura has declared it 'about time' and written it in the ship's log, twice."],
		["y", "You used to be up before the bread."],
		["s", "neutral", "I used to think if I stopped, the room would go quiet. Or somebody'd come down the stairs. You showed me the room's fine. It can look after itself for an hour. Tea first. Kiss second. Then, maybe, the counter."],
		["n", "You share slow mornings now: two mugs, the patchwork quilt, and one joke each before anyone gets up. Hers are better. Yours get more marks."],
		["s", "dozing", "Five more minutes. I'm not counting them. I'm giving them a mark each instead. ...That's counting. Shh. Don't tell me."]]},
	"closeness": {"name": "Your Seat's Always Free", "steps": [
		["n", "A year on. Whichever bar Clem is behind, the galley, the boardwalk, the back rooms when the ship's in Sonnet, there's a stool at the end with a little chalk box drawn on it."],
		["s", "bright", "That's yours. Anyone else sits there, I give them a look. The look I used to save for people in black and gold. It clears a stool in two seconds."],
		["y", "Which evening was your favourite?"],
		["s", "flustered", "All of them. That's a cheat answer. ...The rainy one, with the pipe and the bucket. We fixed nothing and I've never been happier."],
		["n", "She holds your hand behind the bar now, while she pours with the other one. The crew have stopped noticing. Laura, the first time she saw it, frowned exactly the way she always frowns, and then smiled for a week."],
		["s", "neutral", "I've spent my whole life on one side of a counter, looking at people on the other. Now there's someone on my side. It's a much better view."],
		["s", "bright", "Same stool tomorrow, {name}? And the day after, and every one after that. Never settle the tab. That's an order."]]},
	"intimacy": {"name": "One Mark Every Night", "steps": [
		["n", "A year on. The little chalkboard over the bunk filled up long ago. There's a second one now, and a third, all of them single marks, none of them ever counted."],
		["s", "flustered", "Wilhelm asked what all the boards were for. I said 'inventory'. He nodded very slowly and walked away. He knows. He's always known."],
		["n", "Nights are her favourite part of the day now: the lamp low, the chalk set down, the door shut on the galley noise, and nobody keeping score of anything until morning."],
		["y", "You still make the mark every night."],
		["s", "neutral", "Every night. One mark. The only one that counts. I've never once added them up. I couldn't tell you how many. Only that I'd give every one of them five."],
		["s", "dozing", "Mornings are my second favourite. You, warm, the board knocked off its nail again, and somebody's lost-property socks somewhere at the bottom of the bunk."],
		["n", "She still runs out of jokes when you kiss her. She has stopped pretending to look for one."],
		["s", "flustered", "House rule three still stands: you get the warm side forever. Every rule I've written since says the same thing. It just says 'stay', {name}."]]},
	"own": {"name": "Noise", "steps": [
		["n", "A year on. Clem has a bar of her own. It's small, at the end of the pier on Halcyon, where nobody forecasts anything, and it has a little sign with one word on it: NOISE. When the Contrary is in, she keeps it. When it's out, she keeps the galley counter. Both have a board. Both have your name in a box."],
		["s", "bright", "Half the ship heckles. Charlotte's on forty marks. Martin's on thirty and claims he's not counting. Wilhelm's on two, both for apologising to a door."],
		["y", "And the specials board?"],
		["s", "flustered", "Only says what it says. LEMON means lemon. I check it every morning and it's still only lemon. Best feeling in the world. Laura checks it too, when she thinks I'm not looking. Same frown."],
		["n", "You keep the second board, the one with the column of names she didn't pick, and the list of who needs a laugh this week. She keeps the jokes. The band comes up from Sonnet once a season and plays far too long."],
		["s", "neutral", "I thought I'd spend my life keeping someone else's room and listening for someone else. Turns out I can keep my own, and go places in between, as long as someone's carrying the chalk."],
		["s", "bright", "Partners, {name}. Behind the bar, on the ship, and on the board, in the one box. That's not a joke. That's just how it is."]]},
}

## Story needs: the care activity that also raises intimacy for her, and by how much. Clem, through laughter.
const INTIMACY_WAY := {"game": 8, "date": 4}

## The balanced ending: every need cared for about equally. On purpose the smallest ending. No coda follows it.
const PLAIN_ENDING := {"name": "A Solid Three", "steps": [
	["n", "A year on. The galley opens at eight, which is neither early nor late. The board has a fair number of marks on it. Nobody's column is winning by much."],
	["s", "neutral", "It was a good year. I'd give it three marks. A solid three. Not a five. Nothing went wrong enough to be a story."],
	["y", "Is that bad?"],
	["s", "bright", "It's the best kind of bad. The band's written asking for news all year and I've written back 'fine' eleven times. No codes. Just fine. They're furious. ...Same stool tomorrow?"],
	["n", "Same stool tomorrow. Nothing else happens. Clem gives that a mark too."]]}

## After the story ending: the need you gave least, which she handled her own contrary way. Never guilt, always a payoff.
const CONTRARY_CODAS := {
	"rest": {"name": "Back in Ten Minutes", "steps": [
		["n", "One more thing. Nobody ever sent Clem to bed, so she found her own way round it. Every afternoon at three, a sign goes up on the galley counter: BACK IN TEN MINUTES."],
		["n", "The sign stays up for an hour. Behind the counter, on two sacks of barley and a folded apron, Clem is asleep with the chalk still in her hand."],
		["s", "dozing", "I'm not napping. I'm off duty. Properly off. I used to be on duty even asleep. This is different. This is a professional nap."],
		["y", "It's been an hour."],
		["s", "dozing", "It's been ten minutes, bar time. Bar time's different. I ran on it for three years."],
		["n", "The crew have learned to pour their own and chalk their own marks while she sleeps. They chalk them honestly. Mostly. Martin gives himself one extra every day, and Clem, waking, lets him keep it."],
		["s", "bright", "Best hour of the day. I wake up and the room's still awake without me. I've put the sign on the board. It's got more marks than you."]]},
	"closeness": {"name": "The Back Rooms, Mobile Branch", "steps": [
		["n", "One more thing. You were never much for the stool across the counter. So one morning the counter came to you."],
		["n", "Clem has a tray on a strap round her neck, like an usher at the interval: two mugs, a kettle in a cosy, and a chalkboard the size of a biscuit."],
		["s", "bright", "The back rooms, mobile branch. Opening hours: wherever you're standing. Table service, corridor service, engine-room service if you insist, but it's very hot down there and I'll complain."],
		["y", "You followed me to the airlock."],
		["s", "neutral", "The back rooms always said if they won't come down the stairs, take the bar up to them. They meant the interval. It works for this."],
		["n", "The crew get used to it. Wherever you go, Clem turns up a minute later with the tray, pours you something, and stands right there, telling you the forecaster joke in instalments."],
		["s", "flustered", "It's better, actually. A stool's a whole counter away. This is a tray away. ...Don't tell me you planned that."]]},
	"own": {"name": "The Lost Room", "steps": [
		["n", "One more thing. You never did help with the board, or with putting the old job down. So Clem went exploring on her own, with a stub of chalk and no sense of direction at all."],
		["n", "She was lost for most of an afternoon. When she turned up again she had cobwebs in her ponytail and a look of enormous triumph."],
		["s", "bright", "There's a room! Behind the laundry! Nobody's been in it for years! It's got a counter! A whole counter! The ship was hiding a bar from me!"],
		["y", "That's the old officers' mess."],
		["s", "bright", "It was. Now it's the Lost Room. You can only find it if you get lost. No forecast in the galaxy can find it. I've checked. Charlotte's found it twice. Wilhelm's been looking for a week."],
		["n", "The Lost Room has a board, a drip over table two that she refuses to let anyone fix because it sounds like the back rooms when it rained, and a crowd of hecklers who wander in by accident and stay out of pride."],
		["s", "flustered", "I made you a column anyway. You're on no marks. You've never found it. ...I'll draw you a map. A bad one. Get lost properly."]]},
	"intimacy": {"name": "The Punchline's Upstairs", "steps": [
		["n", "One more thing. You were always slow to ask, and for a long while so was she. Then one evening at supper Clem leans over the counter and tells you the first half of a joke."],
		["s", "neutral", "A forecaster walks into a bar. Orders a drink. The barkeep looks at her and says..."],
		["s", "flustered", "...The punchline's upstairs. In my bunk. It's not coming down. You'll have to go and get it."],
		["n", "The whole galley goes very quiet. Mara whistles. Martin hands Wilhelm a coin he has clearly owed him for some time."],
		["y", "What does the barkeep say?"],
		["s", "bright", "Ten minutes, then the stairs. You'll find out. It's the best one I've got. I've been saving it a year."],
		["n", "Nobody else ever hears how the forecaster joke ends. The next morning there's one small mark on the little board over the bunk, and Clem is humming."]]},
}
