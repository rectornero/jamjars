extends RefCounted
## Charlotte (25), the Contrary's Ember Witch. Age confirmed by Nero, 2026-12-07 18:49 UTC.
## Canon: rectornero/starchasers story/bond/charlotte_romance_1..8.txt, charlotte_friend_1..4.txt,
## story/talk/reach_hollow.txt (the empty academy jar), leech_empty.txt (casting on nothing), sn_st_charlotte.txt,
## scripts/parallels.gd (the witch on the hill). Our Place crew evenings: scripts/place/data.gd (Lucene, the match).
## Running jokes kept from canon: Ember or nothing, "small, on purpose", the giant match ("one that's your size"),
## the academy jar ("Charlotte, misc."), feelings that leak as heat, the disappointed toaster face, the bucket,
## the sun still wins, "it's not that I wanted to... I just did", the Halfway Club, Lantern Night's burning boat.
## Her own fire never burns her (it burns everything next to her); the sun does.

const DATES := [
	{"title": "Charlotte, misc.", "steps": [
		["n", "The galley, mid-morning. A parcel has come up in the post bag, addressed in old-fashioned copperplate, and Charlotte is staring at it the way other people stare at spiders."],
		["s", "flustered", "It's from the academy. They're clearing out the old storerooms. They've sent me something back."],
		["n", "Inside, packed in straw, is a big glass jar with a yellowed label: CHARLOTTE, MISC. It is full of little folded slips of paper."],
		["s", "neutral", "My mistakes jar. They kept a jar for me. A real one. My teacher wrote a slip every time I set something on fire. They needed a bigger jar by spring."],
		["s", "flustered", "I'm twenty-five. I have a job. I've fought things with too many teeth. And I'm about to be embarrassed by a jar."],
		["c", [
			["Read the slips out loud, doing the teacher's voice", 2, [
				["y", "'The bench. First week.' 'The east tower curtains.' 'The headmaster's eyebrows, partially.'"],
				["s", "bright", "That last one wasn't my fault! He leaned in! You don't lean in towards a first-year with a match!"],
				["n", "You read on. By the twentieth slip she's laughing so hard she has to sit on the floor, and the jar is just a jar again."]]],
			["Ask which one she's secretly proud of", 1, [
				["s", "neutral", "...'The practice hall, third year. Whole thing. Nobody hurt.' I lit every lamp in the building at once. I was aiming for one."],
				["s", "bright", "They had to cancel exams. I was a hero for a week. Nobody else knew it was me. That's my proudest moment and it's a crime."]]],
			["Suggest she throw the whole thing out", 0, [
				["s", "neutral", "You don't throw out a jar. It's evidence. ...Of what, I don't know yet. Give me a minute."]]]]],
		["n", "At the very bottom of the jar there's one slip that isn't folded like the others. It's newer, on better paper, in the same copperplate."],
		["s", "neutral", "'Kept these because they were the bravest tries in the building. Most students only ever do what they can already do. You never once did. I hope the match is still too big. Fondly.'"],
		["s", "flustered", "...She was fond. She was FOND of me. The match was a joke and she was fond. Do you know how many years I've been angry at a fond person?"],
		["c", [
			["Help her write back, tonight", 2, [
				["n", "You find paper. She writes three drafts. The first is furious, the second is polite, the third just says 'I can do the small flame now. Come and see.' She sends the third."],
				["s", "flustered", "Don't read it. You read it. Ugh. Fine. It's a good letter. You helped."]]],
			["Tell her the jar belongs on her shelf, not in a cupboard", 1, [
				["s", "bright", "On the shelf. Where people can see it. Like a trophy for being terrible. ...Yes. Obviously yes."]]],
			["Say the teacher sounds lovely", 0, [
				["s", "neutral", "She was horrible. She was lovely. Those are allowed to be the same person, apparently. Nobody told me."]]]]],
		["s", "neutral", "I'm putting a new slip in. Today's. Don't look."],
		["n", "She writes it with her back to you, folds it twice, and drops it into the jar. Then she looks at you, pink to the ears, and dares you to ask."],
		["s", "flustered", "Next week. Bring something I can't set on fire. Like a pebble. Or you."]]},
	{"title": "The sun still wins", "steps": [
		["n", "Halcyon Shore at midday. The sea is the colour of the inside of a shell. Charlotte has claimed the only shade on the beach, a single crooked palm, and is defending it from Mara with a towel."],
		["s", "flustered", "I burn. Not like that. Like a normal person. The sun burns me. I'm a fire witch and the sun still wins. It's humiliating."],
		["s", "neutral", "Everything else that's hot just slides off me. Ovens. Kettles. My own spells. The one fire in the sky I can't argue with, and it's the biggest one."],
		["c", [
			["Produce a straw beret you had Posy make", 2, [
				["s", "flustered", "That's... a straw beret. That's not a real thing. You asked the tailor to invent a hat. For me."],
				["s", "bright", "I'm not going to cry. Give it here. ...It fits. It doesn't fit. It fits. I'm wearing it all day and you can't stop me."]]],
			["Ask her to teach you to skip stones", 1, [
				["n", "She skips one seven times. Yours sinks at once. She laughs so hard she sits down in the surf and doesn't care about the sun for a full minute."],
				["s", "bright", "Seven! First thing I've ever done right on the first try! Write it down! Put it in the jar! The good jar!"]]],
			["Offer her your sun cream", 0, [
				["s", "neutral", "Thank you. I've already got three. Wilhelm brought one. Martin brought one and blessed it. Mara brought one and threw it."]]]]],
		["n", "In the late afternoon she lights a fire on the sand for the crew, small and steady, from nothing at all. Nobody notices that it's a miracle. She notices you noticing."],
		["s", "neutral", "I wrote back to the Seventh Star. Not yes. Not no. 'Not yet.' They can keep the robe. I'll set it on fire in my own time."],
		["s", "neutral", "But I keep thinking. After all this. The ship, the fights, all of it. What does a war witch do when there's no war? I'm a war witch badly. I'd be a peace witch worse."],
		["c", [
			["Say: teach. Children. Small flames at birthday parties", 2, [
				["s", "flustered", "Me? Teach? I'd set the school on fire."],
				["y", "You'd keep a bucket. And a jar for their mistakes, with nice labels."],
				["s", "neutral", "...Nice labels. 'Tilly, brave try.' 'Fen, nearly.' Oh no. I want to do that. I really want to do that."]]],
			["Say: nothing. For a whole year", 1, [
				["s", "bright", "A whole year of nothing. I'd need a timetable. Monday, nothing. Tuesday, nothing, but outside."],
				["s", "neutral", "...That's the first timetable I've ever wanted to follow. Don't tell Laura. She'll laminate it."]]],
			["Say there'll always be a war somewhere", 0, [
				["s", "neutral", "That's the least romantic thing anyone has said on this beach. And Mara just proposed to a crab."]]]]],
		["n", "The sun goes down at last. Charlotte takes off the hat, very carefully, and puts it on your head instead."],
		["s", "flustered", "Next week. Somewhere with a ceiling. I've had enough sky for one year."]]},
]

const EPILOGUE := {"title": "A bucket with a ribbon", "steps": [
	["n", "Weeks later. Charlotte's cabin has become your cabin by a slow process nobody announced. There's a bucket by the bunk with a red ribbon tied round the handle. The giant match hangs over the door like a horseshoe."],
	["s", "dozing", "Morning. Don't get up. Getting up is how mornings end. I've read about it."],
	["y", "You've got practice at nine."],
	["s", "dozing", "Practice can practise by itself. It's had enough of me watching it."],
	["n", "She rolls over, props her chin on your chest, and studies you the way she studies a page she's nearly got."],
	["s", "bright", "New cabin rules. One: the bucket stays, it's decorative now. Two: nobody mentions the scorch mark over the bunk, it's ours. Three: you get the warm side. Every side is the warm side. That's the point of me."],
	["c", [
		["Rule four: a kiss before the kettle", 2, [
			["n", "She does it slowly, and on purpose, and then once more, because the first one was practice."],
			["s", "flustered", "Passed. Unanimously. Write it down somewhere I won't set on fire."]]],
		["Point out the kettle is already boiling. She's in it", 1, [
			["s", "bright", "I boiled it from here. With my foot. Through the blanket. ...Don't look at me like that. I'm efficient."]]],
		["Ask for the rules in writing", 0, [
			["s", "neutral", "They're on the inside of the jar lid. Everything important is in the jar now."]]]]],
	["s", "neutral", "My teacher wrote back. She's coming through on the next supply run. She wants to see the small flame. She wants to meet 'whoever read you the page'. She underlined 'whoever'."],
	["s", "flustered", "I didn't tell her anything. She just knows. Teachers always know. It's a spell. It's a horrible spell."],
	["n", "At nine, practice starts without either of you. At half past, Charlotte gets there, beret on backwards, and lights every candle in the spell room at once, all of them small."]]}

const NOTES_NEW := [
	"New slip in the jar. You're not allowed to read it. It's about you. It's nice. That's all you're getting. — Ch.",
	"The hat is on my hook. The sunburn is on my nose. Both are your fault. I've decided I don't mind. — Ch.",
	"Gone to practise. The flame's on the shelf. I didn't check it before I left. Not once. — Ch.",
]

## Which way each 1-2 heart choice leans. Feeds the morning-after coda.
const TONES := {
	"Hold the page and read it out, slowly": "tender",
	"Tell her Ember has saved this ship more than once": "playful",
	"Say you heard the bangs and got worried": "tender",
	"Hold up two cups of barley": "playful",
	"Tell her the ship stays her home whatever she chooses": "tender",
	"Ask what she'd want to teach, if she could teach anything": "tender",
	"Tell her it suits her. Big and stubborn": "bold",
	"Ask if the laughing still stings": "tender",
	"Hand her the lanternkeeper's taper: 'Light the next one. Small.'": "bold",
	"Stand next to her: 'I'll be your firebreak'": "playful",
	"Ask what the wish was": "tender",
	"Write one of your own and let her light it on purpose": "playful",
	"Read the slips out loud, doing the teacher's voice": "playful",
	"Ask which one she's secretly proud of": "tender",
	"Help her write back, tonight": "tender",
	"Tell her the jar belongs on her shelf, not in a cupboard": "bold",
	"Produce a straw beret you had Posy make": "bold",
	"Ask her to teach you to skip stones": "playful",
	"Say: teach. Children. Small flames at birthday parties": "tender",
	"Say: nothing. For a whole year": "playful",
	"Rule four: a kiss before the kettle": "bold",
	"Point out the kettle is already boiling. She's in it": "playful",
}

## The last evening, when the hearts didn't add up to "Stay a while?".
const FRIENDS := {"title": "The Halfway Club", "steps": [
	["n", "The last night of shore leave. Halcyon Shore, two moons, and Charlotte sitting on an upturned crate beside a small, steady fire she lit from nothing an hour ago and hasn't checked once."],
	["s", "neutral", "Sit. It won't bite. It's a good fire. It's the best one I've ever made, actually. I made it for the crew. You're crew."],
	["s", "neutral", "I wondered, you know. If this was going to turn into something else. I turned it over a lot. It kept coming out the same shape. A friend who comes down when they hear the bangs."],
	["s", "flustered", "That's not a small thing. Don't make that face. For me that's a very big thing. Most people go the other way."],
	["c", [
		["Promise to keep coming down when you hear the bangs", 1, [
			["s", "bright", "You'd better. There'll be bangs. I'm teaching myself the teacup flame next. There'll be so many bangs."]]],
		["I wondered too. I think this is right", 1, [
			["s", "neutral", "Me too. It doesn't feel like losing anything. It feels like a door that's always open. I like doors that are always open."]]],
		["Ask her to light one more lantern, just for you", 0, [
			["n", "She lights it, small. It floats off over the water."],
			["s", "flustered", "Don't read anything into the lantern. It's a lantern. ...Read a little into it. As a friend."]]]]],
	["s", "neutral", "Here. Hold out your hand."],
	["n", "She presses something into your palm: one normal-sized match, in a little paper sleeve with HALFWAY CLUB written on it in her loud handwriting."],
	["s", "bright", "Aria and I started a club. For people who run out halfway. Motto: 'We'll finish tomorrow.' You're the third member. It's very exclusive. The match is your card."],
	["n", "You sit by the fire until it burns down on its own, which, she tells you, is the first time one of hers has ever done that."],
	["s", "bright", "Goodnight, member. Same time next leave. Bring the match. Don't light it. Okay, light it if it's an emergency. A small one."],
]}
const FRIENDS_NAME := "The Halfway Club"

## Kissed her goodnight at her door instead of staying.
const NOT_YET := "A Scorch Mark on Your Sleeve"

## The morning after, flavoured by how you played her all along. Follows the finale's "after".
const CODAS := {
	"tender": {"name": "Still Lit", "steps": [
		["n", "She doesn't get up. She pulls the blanket over both of you instead, and lies with her cheek on your shoulder, watching the little flame on the shelf."],
		["s", "neutral", "It's been going for eleven hours. I keep waiting to feel the urge to check on it. It hasn't come."],
		["s", "neutral", "My whole life, everything I lit, I had to hold up. Worry it up. Like a kite you can't let go of. Last night I just... didn't."],
		["y", "Maybe that's the trick."],
		["s", "flustered", "Not holding on so hard. My first teacher said that. I'm never telling her she was right. ...I'm telling you, though. That's different."],
		["n", "Out in the corridor the ship wakes up, one door at a time. In here nobody moves, and the flame doesn't either."]]},
	"bold": {"name": "Didn't Need the Bucket", "steps": [
		["n", "You take her cup out of her hands, put it on the shelf beside the flame, and pull her back down by the collar of her jumper."],
		["s", "flustered", "Oh. Right. Breakfast is... cancelled. Postponed. I'll warm it up later. I'm very good at warming things up later."],
		["s", "bright", "We didn't need the bucket. I want that written in the jar. 'Charlotte, misc.: did not need the bucket.' On its own slip. Underlined."],
		["n", "At some point the jar gets knocked off the shelf. It rolls under the bunk, unbroken. Nobody goes after it for quite a while."],
		["s", "dozing", "Next leave I want a cabin with a thicker door. And a sign. 'Practising. Do not disturb. Small fires only.'"],
		["n", "She turns up to practice at lunchtime and lights every lamp in the spell room at once, all of them the size of a teacup. She refuses to explain the good mood."]]},
	"playful": {"name": "Disappointed Toaster Face", "steps": [
		["n", "A sharp tap at the porthole. The Interstellar Pigeon is sitting on the outside ledge, looking in, deeply unimpressed."],
		["s", "flustered", "Why is it looking at me like that? It's looking at me like Laura looks at a receipt."],
		["y", "It's the ship's mascot. It looks at everyone like that."],
		["s", "bright", "No. That's judgement. That's a disappointed toaster face. You make it too. When my flames are small. Don't deny it. You're making it NOW."],
		["n", "You spend the morning trying to make each other laugh with the worst faces you can manage. She lights a candle every time she wins. By breakfast the shelf is full."],
		["s", "flustered", "Next leave: a whole day of this. No spells. No pages. Just faces. Loser explains the jar to Mara."],
		["n", "The Pigeon taps once more, decides it has seen enough, and leaves. Charlotte lights one last candle for it, very small, out of respect."]]},
}

## Needs shown on her card. The first two are shared by everyone; the last two are hers.
const NEEDS := [
	{"key": "rest", "label": "Rest", "shared": true, "blurb": "A night she doesn't practise. Not one page, not one spark, not one 'just one more'."},
	{"key": "closeness", "label": "Closeness", "shared": true, "blurb": "You on the floor of the spell room, among the scorched pages, reading out loud."},
	{"key": "mana", "label": "A bit of mana", "shared": false, "blurb": "Her academy jar measured nothing. She casts on nothing anyway. Food, barley and a quiet evening fill what there is."},
	{"key": "flame", "label": "The small flame", "shared": false, "blurb": "Small, on purpose. Practise it with her, page by page, and it stays lit a little longer every night."},
]

## Evening care scenes. "help" raises mana and the small flame; "rest" sends her to bed and you home early.
const CARE := {
	"help": {"title": "Page twelve", "steps": [
		["n", "The spell room, evening. Charlotte has the control spell open at page twelve, the giant match across her knees, and a scorch mark on the wall that wasn't there this morning."],
		["s", "flustered", "Don't look at the wall. The wall had it coming. Read it out. The bit about breathing. I always skip the bit about breathing."],
		["n", "You read. She breathes, more or less. A spark wakes in her palm, flares towards Ember, and then, slowly, settles. Small. It holds for a count of twenty."],
		["c", [
			["Keep reading, the same line, over and over", 1, [
				["s", "neutral", "You're very good at saying the same thing forty times. It's either patience or you've fallen asleep with your eyes open. ...Don't stop."]]],
			["Cheer at twenty, loudly", 1, [
				["n", "The flame startles at the cheer and jumps to the size of a cabbage. Then, astonishingly, it shrinks back."],
				["s", "bright", "Did you see that?! It came BACK! It's never come back! Cheer again! No, don't, I'll lose it. Cheer quietly."]]],
			["Just watch her face while she works", 0, [
				["n", "She catches you watching, loses the flame, and gets a lapful of smoke."],
				["s", "flustered", "Stop it. You're putting me off. ...Don't stop it."]]]]],
		["n", "Afterwards she sits back against the wall, very pale, and admits she's been running on nothing since breakfast. You go up to the galley and come back with bread, cheese and two big mugs of barley."],
		["s", "neutral", "Mana's mostly sandwiches, it turns out. Nobody at the academy ever said. They should put it in the first chapter."],
		["s", "bright", "Twenty. I'm writing twenty on a slip. In the good jar."]]},
	"rest": {"title": "Out of mana", "steps": [
		["n", "The training deck, late. Charlotte is sitting on the floor with her staff across her knees, completely drained. She's been at it since dawn, and she's trying to get up to go again."],
		["s", "dozing", "I ran out halfway through a fight. Again. Laura dragged me behind a crate. Again. So I'm practising. Obviously."],
		["y", "You're practising running out."],
		["s", "flustered", "I'm practising NOT running out! By running out! It's a method! ...It's not a method."],
		["c", [
			["Sit down beside her: 'We could run out together. Then rest'", 1, [
				["s", "bright", "The Halfway Club. Aria's already a member. Motto: 'We'll finish tomorrow.' ...You can join. Tonight. Starting now."]]],
			["Take the staff gently: 'Stop before you're empty'", 1, [
				["s", "neutral", "Stop before. On purpose. Like a small flame instead of a big one."],
				["s", "flustered", "Oh no. That's the whole lesson, isn't it. It was always that. I hate that it's you who said it."]]],
			["Let her lean on you and say nothing", 0, [
				["n", "She tips sideways onto your shoulder. Her hair smells faintly of smoke and of the lemon soap she pretends she doesn't use."],
				["s", "dozing", "Don't tell anyone I ran out of shouting. I'll get some more in the morning."]]]]],
		["s", "dozing", "You're bossy when you're kind. It's very annoying. Do it again sometime."],
		["n", "You walk her to her cabin. At the door she tries to look like someone who might go back to the training deck. She doesn't manage it."],
		["s", "flustered", "Going to bed early. For me. Hmph. ...Thank you. That's all. Go away. Goodnight."]]},
}

## When you both decide to stay the night. Repeatable.
const ASK_NIGHT := [
	["n", "Her cabin door is open a hand's width. Inside, her small flame is burning on the shelf, and Charlotte is pretending to read beside it."],
	["s", "flustered", "I wasn't waiting. I was reading. The book's upside down. That's a technique."],
	["y", "May I come in?"],
	["s", "neutral", "...Yes. Stay. I'm asking. I'm asking before I lose my nerve, and my nerve is very flammable."],
	["n", "She closes the door behind you. Not hurried. On purpose, like the flame."],
]

## Morning-after vignettes for repeated nights.
const NIGHTS := [
	[
		["n", "Morning. Charlotte is sitting up in bed with two mugs of barley that were cold when she poured them. They are steaming now. She looks smug about it."],
		["s", "bright", "Hand-warmed. Artisanal. You'll never go back to the kettle."],
		["s", "flustered", "...Also, you talk in your sleep. You said 'small'. Just 'small'. I didn't know whether to be flattered."],
	],
	[
		["n", "You wake to the scratch of a pencil. Charlotte is writing a slip for the jar, very small, with her tongue between her teeth."],
		["s", "neutral", "Don't look. It's a slip. It's private."],
		["y", "Is it about me?"],
		["s", "flustered", "It's about a mistake. ...It's about how it wasn't one. Go back to sleep. I'm not finished."],
	],
	[
		["n", "Grey early light. Charlotte is lying on her side, wide awake, watching the little flame on the shelf instead of you, which you suspect is a cover story."],
		["s", "neutral", "When I was small I used to sleep with a bucket by the bed. For me. In case I dreamed hot. I haven't dreamed hot since the ship."],
		["s", "bright", "Now the bucket's got a ribbon on it. It's an ornament. It's retired. Like a war horse. A wet one."],
	],
	[
		["n", "Her beret is on your head. Neither of you remembers how. She looks at it, deeply pleased with herself."],
		["s", "bright", "That's a claim. Witches do that. Anyone sees you in that, they know you're spoken for. By a witch. A dangerous one."],
		["s", "flustered", "That sounded better in my head. It sounded exactly right out loud. Kiss me before I set the pillow on fire."],
	],
	[
		["n", "You wake because she's laughing, very quietly, into the pillow, trying not to shake the bunk."],
		["s", "bright", "Sorry. Sorry. I just remembered you asking 'is this all right?' about everything. Every single thing. Like I'm a very nice candle you didn't want to blow out."],
		["y", "Was it all right?"],
		["s", "flustered", "It was so all right the flame on the shelf went blue. I've never seen it go blue. ...Come here. Practice can wait."],
	],
]

## Why tonight isn't the night, by whichever need is lowest (or hearts too few).
const NOT_TONIGHT := {
	"rest": "She yawns so wide her beret falls off. 'I'd fall asleep mid-sentence. Mid-kiss. I'd be insulted on your behalf. Make me go to bed early one night first.'",
	"closeness": "'I'd like to ask you in. I'd like a whole evening of you on the spell room floor first, though, reading out loud. I've missed the reading. I've missed you doing it.'",
	"mana": "She's pale and running on nothing, and her small flame keeps guttering. 'I'm empty. Properly empty. I'd be no fun and a fire risk. Feed me first. Barley. Sandwiches. Then ask me again.'",
	"flame": "'I haven't practised all week, and when I don't practise it leaks. Everywhere. If you kiss me tonight something will catch. Help me get it small again first?'",
	"hearts": "'I like you. More than is convenient. But I'm still at the stage where I yell at you to let the heat out. Give it a few more evenings, until I can just say things.'",
}

## The "very special" conversation before each night together: 1st, 2nd, 3rd, then they cycle.
const ASKS := [
	[
		["n", "Her cabin, late. The beret is on its hook. The giant match leans in the corner. Without them she looks smaller, and somehow more dangerous."],
		["s", "neutral", "I need to say something first, and I need you not to be nice about it, because nice makes me leak."],
		["s", "flustered", "I want you to stay tonight. Not on the floor reading. Stay. With me. And I'm scared, because when I want things too much, they catch fire."],
		["c", [
			["'Then we'll keep a bucket by the bed'", 0, [
				["s", "bright", "A bucket! That's so stupid. That's so stupid, {name}."],
				["n", "She's laughing, properly, the way she never does in front of anyone, and the fear goes out of her shoulders with it."],
				["s", "neutral", "Fine. A bucket. And you. That's the whole safety plan."]]],
			["'We stop the second you want to. Any time'", 0, [
				["s", "neutral", "Any time? Even a stupid time?"],
				["y", "Especially a stupid time."],
				["s", "flustered", "...Then I don't think I'll need to. That's the strange part. Knowing I can makes me not want to."]]]]],
		["n", "Her hands are warm, warmer than hands should be, and she apologises for it, and you tell her not to, and she apologises for apologising."],
		["s", "neutral", "Stay, {name}. Please. Not for anything big. Just stay."],
	],
	[
		["n", "Her cabin. She has the giant match across her lap and is turning it slowly, the way other people turn a ring."],
		["s", "neutral", "I told you the match was a joke. My teacher's. 'One that's your size.' I told you I carry it so nobody can say it first."],
		["s", "flustered", "That's true. It's also not all of it. The rest of it is that it was the only thing anyone ever gave me that was meant for me. Exactly me. Too big and a bit ridiculous."],
		["y", "And now?"],
		["c", [
			["'Now it's yours because you chose it'", 0, [
				["s", "neutral", "...Yes. That's it. I'd stopped being angry at it years ago and never noticed. I just kept holding it like I was."]]],
			["'Now you've got two things meant for you'", 0, [
				["s", "flustered", "Two? What's the... oh. Oh, you mean you. You can't just say that. You just did. Ugh."]]]]],
		["n", "She stands the match in the corner, carefully, the way you'd put a sleeping friend to bed."],
		["s", "neutral", "Stay. I'd like you to be the second thing in this room that's exactly my size."],
	],
	[
		["n", "Her bunk, the lamp low. She's lying on her back, looking at the ceiling, and her voice is quieter than you've ever heard it."],
		["s", "neutral", "Can I tell you something stupid? On the first day at the academy, they measured everyone's mana. Little glass jars. Everyone's glowed."],
		["s", "neutral", "Mine stayed empty. They tested it three times. They called it a defect and wrote it on my file. So I learned to cast anyway. On nothing. I've been running on 'not yet' ever since."],
		["c", [
			["'You've never once run out of nerve'", 0, [
				["s", "flustered", "Nerve isn't mana. ...Nerve is mana, a bit, isn't it. I've been running on nerve for ten years. No wonder I'm loud."]]],
			["'Nobody on this ship arrived full'", 0, [
				["s", "neutral", "Aria said that. Down in the Hollow. Word for word. Have you two been comparing notes on me?"],
				["s", "bright", "...Good. Keep comparing. I like the notes."]]]]],
		["s", "dozing", "I've never told anyone the 'not yet' part. Not even Lucene. You've got it now. Look after it."],
		["n", "She finds your hand in the dark and holds it, hot as a cup just poured. Neither of you lets go."],
	],
]

## The "very special" conversations for nights 4 to 10. #10 is the question, and leads into the ending.
const ASKS_MORE := [
	[
		["n", "Her cabin. Somewhere along the way you stopped knocking. She warms the kettle with one hand when she hears your step; you hang your coat on the hook that's been yours for weeks."],
		["s", "bright", "I've been keeping a list. Of you. You read with your finger under the line. You hum when you're pretending not to be tired. You put the bucket back exactly where it was, every time, like it's a sacred object."],
		["y", "You glare at books before you open them. And you warm my side of the bunk before I get in."],
		["c", [
			["'You do. Every night. I noticed'", 0, [
				["s", "flustered", "You NOTICED? Out loud? Oh no. Then I can't stop now. It's a tradition. You've made it a tradition."]]],
			["Add something to her list instead", 0, [
				["y", "And you smell of lemon soap you swear you don't use."],
				["s", "flustered", "I don't use it. It uses me. ...Fine. One point to you. I'm adding a column for points."]]]]],
		["s", "neutral", "People have watched me my whole life. Mostly to see what I'd set fire to next. Nobody ever watched to see what I'd do that was nice. You do."],
		["n", "You stay. The kettle sings on its own. Neither of you gets up to pour it."],
	],
	[
		["n", "The galley after hours. A new chapter of Lucene's serial is going round the ship. It's about two wizards who keep a bucket with a ribbon on it. Charlotte has read it three times and is pretending she hasn't."],
		["s", "flustered", "It's not about us. It's about two completely fictional wizards. Who happen to have a bucket. And a ribbon. And a match."],
		["y", "Mara's already asked me if the bucket's real."],
		["c", [
			["'Tell her yes. Tell everyone'", 0, [
				["s", "bright", "Everyone? The whole ship? ...Mara will make a banner. Mara will make a banner and set it up in the galley and it will say BUCKET."],
				["s", "flustered", "Fine. Let her. I'll light it. Small."]]],
			["Write Lucene a fan letter, together", 0, [
				["n", "You write it together, very formally. Charlotte signs it 'A Reader Who Is Not Involved'. She adds a tiny scorch mark in the corner, as a seal."],
				["s", "bright", "She'll know. She'll absolutely know. Good."]]]]],
		["s", "neutral", "I've spent my whole life being the one people talk about when something's on fire. It's very strange to be the one people talk about because something's nice."],
		["n", "She takes your hand on the way back to her cabin and doesn't let go of it in the corridor, where anyone could see. Everyone does. You stay."],
	],
	[
		["n", "Her cabin, very late. There's a new scorch mark on the bulkhead the size of a dinner plate, and Charlotte is sitting under it with her knees up, glaring at the floor."],
		["s", "flustered", "I was trying the teacup flame. The pretty one. Friedrich's one. I can do small now, so I thought I could do small and pretty."],
		["s", "neutral", "I can't. It's still Ember or small. There's no pretty. And I yelled at the wall. I yell when I'm scared. You know that. You know everything about me now. It's horrible."],
		["c", [
			["Sit down under the scorch mark beside her", 0, [
				["n", "The wall is still warm. You don't mention it. After a while she leans her shoulder into yours."],
				["s", "neutral", "...We're keeping that mark. It's ours now. A mark for the night I didn't do pretty and it didn't matter."]]],
			["'I like Ember. I like small. I like you. In that order'", 0, [
				["s", "flustered", "In THAT order?"],
				["y", "Ember's saved my life five times. You've only managed four."],
				["s", "bright", "The fifth was the toaster! The toaster doesn't count! ...Fine. Third. I'll take third."]]]]],
		["s", "dozing", "I'm going to keep being too much. Too loud, too hot, too much of everything. You're going to keep being too calm. We even out. That's the trick, isn't it."],
		["n", "You stay, and the scorch mark cools above you, and she falls asleep first, which she will deny."],
	],
	[
		["n", "The spell room. All the scorched pages have been gathered up and pinned to a board in rows, like a lesson plan. Charlotte is standing in front of it with a pointer and her best teacher face."],
		["s", "bright", "I've been thinking about the Seventh Star. Not their academy. Mine. When we're done out here, I want to teach. Small flames. Birthday candles. Children who set the bench on fire in the first week."],
		["s", "neutral", "And I'll keep a jar for each of them. With nice labels. 'Tilly, brave try.' 'Fen, nearly.' And on the last day of term, I'll give the jars back with a slip at the bottom."],
		["c", [
			["'I'll read the pages out loud. Forty times each'", 0, [
				["s", "flustered", "You'd be my assistant? In front of children? You'd fall asleep on page twelve in front of children."],
				["s", "bright", "...They'd love you. That's the worst part. They'd love you more than me."]]],
			["Ask what she'd write on her own slip, the last day", 0, [
				["s", "neutral", "'Charlotte, misc. Bravest tries in the building. Kept going.' ...And then, very small, underneath: 'Had help.'"]]]]],
		["n", "She pins one more page to the board: the control spell, page twelve, with your thumbprint in soot on the corner. You stay."],
	],
	[
		["n", "Her cabin. On your pillow there's a small glass lantern, the kind that hangs in the Summoning Hall, with a tiny steady flame inside it."],
		["s", "flustered", "Before you say anything: it's not much. Witches mostly own hats and grudges."],
		["s", "neutral", "That's the flame from the Bridge steps. The first one. I've kept it lit. Every day. This one's yours. Don't lose it. It doesn't need me to stay lit any more. I checked. I didn't check. I checked once."],
		["c", [
			["Hang it over the bunk, right now", 0, [
				["s", "flustered", "Oh. It looks like it was always there. That's unfair. That's very unfair."]]],
			["Give her the thing you brought for her", 0, [
				["n", "You give her a small paper matchbox with CHARLOTTE written on it in your worst handwriting. Inside is one ordinary match. Normal size."],
				["s", "neutral", "...I haven't lit a normal match since the bench. Since the first week. Ten years."],
				["n", "She strikes it. The flame on the end is small, and it stays small, and she watches it burn all the way down to her fingers, which it doesn't hurt."],
				["s", "flustered", "Thank you. I mean it. No yelling. Look at me not yelling."]]]]],
		["n", "She puts the burnt match in the jar. It's the first thing in the jar that isn't a mistake. You stay."],
	],
	[
		["n", "The galley before supper. A letter has come up in the post bag, from a village on a hill Charlotte hasn't been back to since she left for the academy. She's reading it out loud, doing the voice."],
		["s", "bright", "'Dear Charlotte. The festival bonfire is in six weeks. The old witch who used to light it has retired to her garden and says it's your turn, since you're the only one who ever managed to set the whole hill on fire.'"],
		["s", "flustered", "'Bring a friend. Or more than a friend. We hear things.' ...They HEAR things. It's a hill. How do they hear things on a hill?"],
		["y", "Are you going?"],
		["c", [
			["'Only if I can carry the bucket'", 0, [
				["s", "bright", "The bucket's coming. The bucket's family now. Everyone on the hill will ask about the bucket and I'll tell them the truth."]]],
			["Ask what she's worried they'll see", 0, [
				["s", "neutral", "The girl who left. Loud, on fire, out of mana, glaring at everyone. ...Then I'll stand next to you and light the bonfire small. On purpose. And let them see that instead."]]]]],
		["s", "neutral", "I've never taken anyone home. Not once. I didn't think I'd ever want them to see where I started. I want them to see where I've got to."],
		["n", "She folds the letter into her pocket, right next to the matchbox. That night you stay, and she reads it once more by the light of the lantern before she falls asleep."],
	],
	[
		["n", "Her cabin, one lamp, and the jar on the shelf, much fuller now: old slips at the bottom, new ones on top, all of them yours or about you. Charlotte isn't yelling or glaring at anything. She's just looking at you."],
		["s", "neutral", "I've never asked anyone what I am to them. I always assumed the answer was 'a fire risk'. So I have to ask, before I lose my nerve: what are we, {name}?"],
		["y", "What do you want us to be?"],
		["s", "flustered", "Not a flame I have to hold up by worrying. One that stays lit when I look away. Somewhere I'm exactly the right size. I don't have the word for it. I'd like us to find it together."],
		["c", [
			["'Small. On purpose. That's the word'", 0, [
				["s", "flustered", "...You're using my own spell against me. Keep it. Keep all of it."]]],
			["'Home. Wherever the bucket is'", 0, [
				["s", "neutral", "Home. I've been lighting other people's lamps since I was eight, and I never thought anyone would light one for me. You did. On a Bridge step. With a page."]]]]],
		["n", "She writes one last slip, folds it twice, and drops it in the jar without hiding it. It says 'Stayed.' You stay. You were always going to stay."],
	],
]

## Endings after the 10th night, by the need you cared for most.
const FOCUS_ENDINGS := {
	"rest": {"name": "Tuesday: Nothing, but Outside", "steps": [
		["n", "A year on. There's a timetable pinned to the spell room door, laminated by Laura without permission. Monday: nothing. Tuesday: nothing, but outside. Wednesday: practise, a bit. Thursday: nothing, with cake."],
		["s", "dozing", "Morning. I didn't practise anything. Not a spark. I just lay here like a normal person. Is this what everyone's been doing all along? Is this legal?"],
		["n", "The galley kettle is warmed by whoever's nearest now. Mara's hit it with a hammer twice. It works better."],
		["y", "You used to be up at dawn, setting fire to pages."],
		["s", "neutral", "I used to think if I stopped, the flame would go out. It turns out the flame was fine. I was the one who needed holding up. You did that. Tea first. Kiss second. Then, maybe, a page."],
		["n", "You share slow mornings now: two mugs she warms with her hands, the beret on whichever head is nearest, and the little lantern burning steady over the bunk."],
		["s", "dozing", "Five more minutes. Don't argue. It's Tuesday. Tuesday is nothing, but outside, and the bunk is outside of the corridor, technically."]]},
	"closeness": {"name": "Third, I'll Take Third", "steps": [
		["n", "A year on. Wherever Charlotte is practising, the spell room, the Bridge steps, a beach, there's a second cushion on the floor beside her and a page open at the right place."],
		["s", "bright", "That's yours. Anyone else sits there, they get a look. My teacher's look. It clears a cushion in two seconds."],
		["y", "Which evening was your favourite?"],
		["s", "flustered", "All of them. That's a cheat answer. ...The first one. You on the floor with the barley, reading a children's page like it was worth reading."],
		["n", "She holds your hand while she practises now, flame in the other palm. It used to make the flame jump. Now it makes it steadier. Lucene has written a whole chapter about this and denies it."],
		["s", "neutral", "I spent my whole life with everybody standing back from me. It turns out the best thing in the world is someone who stands close on purpose."],
		["s", "bright", "Same cushion tomorrow, {name}? And the day after. Ember, small, you. In that order. ...Fine. Not in that order."]]},
	"intimacy": {"name": "Lit All Night", "steps": [
		["n", "A year on. The little lantern over the bunk has never gone out. Not once. Not in storms, not in jumps, not on the night the ship's lights failed and the whole corridor came to sit by it."],
		["s", "flustered", "Wilhelm asked why our cabin's always warm. I said 'insulation'. He nodded very slowly and went away. He knows. He's always known."],
		["n", "Nights are her favourite part of the day now: the lamp low, the beret on its hook, the door shut on the ship, and nothing she has to hold up until morning."],
		["y", "You don't check the flame any more."],
		["s", "neutral", "I don't. I used to lie awake making sure it was still there. Now I lie awake for other reasons. Better ones. I'm not listing them."],
		["s", "dozing", "Mornings are my second favourite. You, warm. Me, warmer. The bucket with its ribbon, retired with honours."],
		["n", "She still goes pink to the ears when you kiss her. She has stopped apologising for the heat."],
		["s", "flustered", "Cabin rule three still stands: every side is the warm side. Every rule I've written since says the same thing. It just says 'stay', {name}."]]},
	"own": {"name": "Bravest Tries in the Building", "steps": [
		["n", "A year on. When the Contrary is in port, Charlotte teaches a class of nine children in a borrowed hall. Small flames. Birthday candles. Every child has a jar with a nice label."],
		["s", "bright", "Tilly lit the curtains on Tuesday. I gave her a slip. 'Tilly, brave try. Curtains: ambitious.' She's framed it. Her mother is less thrilled."],
		["y", "And the small flame?"],
		["s", "flustered", "Every morning. Teacup size, finally. Not pretty. Mine. I lit the bonfire on the hill at the festival. Small. The whole village clapped for small. My old teacher cried. With envy, she says. She's lying."],
		["n", "You read the pages out loud in class while she walks between the desks. The children think you're the assistant. You are the assistant. You fall asleep on page twelve about once a term, and they love it."],
		["s", "neutral", "I thought I'd spend my life setting things on fire by accident and apologising. It turns out I can light other people's first flames, and that's the best spell there is."],
		["s", "bright", "Partners, {name}. In the classroom, on the ship, and in the jar, on the very last slip. That's not a joke. That's just how it is."]]},
}

## Story needs: the care activity that also raises intimacy for her, and by how much. Charlotte, through gentle evenings.
const INTIMACY_WAY := {"rest": 8, "date": 4}

## The balanced ending: every need cared for about equally. On purpose the smallest ending. No coda follows it.
const PLAIN_ENDING := {"name": "A Sensible Size", "steps": [
	["n", "A year on. The flame is a sensible size. Charlotte practises a sensible amount and sleeps a sensible amount. Nothing has caught fire since spring, which the crew find slightly eerie."],
	["s", "flustered", "It was a good year. A balanced year. I hate it a bit. Nobody writes songs about a witch who got the right amount of sleep."],
	["y", "I'd write one."],
	["s", "neutral", "It would be very short. ...Leave it short. Short's fine. Come and sit on the cushion."],
	["n", "The bucket by the bunk has been dry all year. Somebody has started keeping umbrellas in it."]]}

## After the story ending: the need you gave least, which she handled her own contrary way. Never guilt, always a payoff.
const CONTRARY_CODAS := {
	"rest": {"name": "Advanced Napping", "steps": [
		["n", "One more thing. Nobody ever made Charlotte go to bed early. So she did what she always does with things she's bad at. She started practising."],
		["s", "bright", "Page one of resting: lie down. I've done page one. Page two: stay lying down. Page two is a nightmare. I've been on page two for a month."],
		["n", "She keeps a log. NAP, SIX MINUTES, LEAKED. NAP, ELEVEN MINUTES, PILLOW CAUGHT (SMALL). NAP, FORTY MINUTES, NOTHING HAPPENED AT ALL."],
		["y", "Forty minutes is good."],
		["s", "flustered", "Forty minutes is a RECORD. Aria's furious. She founded the Halfway Club and she's never done forty. I'm club captain now. There was a vote. I voted."],
		["n", "In the end she sleeps through a whole Tuesday with the giant match for a pillow. The small flame stays lit beside her all day, steady, and never needs watching once."],
		["s", "dozing", "Turns out resting is just practising not practising. I'm very good at it now. I've got slips. Wake me for supper. Not before."]]},
	"closeness": {"name": "The Ember Stove", "steps": [
		["n", "One more thing. You never did spend many evenings on the spell room floor with her. So Charlotte found a loophole."],
		["s", "neutral", "The ship's heating is terrible. Everybody says so. I run hot. It's a public service. I'm being useful."],
		["n", "From then on, wherever you sit, the Bridge, the galley, a crate on the dock, Charlotte arrives a minute later and sits right beside you, shoulder to shoulder, because you look cold."],
		["y", "I'm not cold."],
		["s", "flustered", "You're not cold because I'm HERE. That's how it works. That's the whole spell. Move up."],
		["n", "By winter the crew are calling her the Ember Stove. She hates it. She also keeps sitting a little closer, and your side of everything is always the warm side."],
		["s", "bright", "I'm reading to you, by the way. Out loud. Page twelve. You don't have to do anything. Just sit there and be warmed."]]},
	"own": {"name": "Toast, On Purpose", "steps": [
		["n", "One more thing. You never sat with her through page twelve, or brought her a sandwich at the right moment. So Charlotte stopped practising the small flame. She started making toast with it."],
		["s", "bright", "It's practice! It's practice you can eat! Too big and it's charcoal. Too small and it's warm bread, which is an insult. It has to be exactly small. On purpose."],
		["n", "The first week is a great deal of charcoal. The galley toaster, retired, watches from the shelf with what Mara swears is a disappointed face."],
		["y", "And the mana?"],
		["s", "neutral", "That's the clever part. Every slice I don't burn, I eat. I've never been this full, and the flame's never been this steady. The academy should put it in the first chapter. Toast."],
		["n", "By spring she can toast one side of a slice and leave the other soft, and there's a queue at breakfast. Every perfect slice gets a slip in the good jar."],
		["s", "flustered", "Yours is the one with the scorch mark shaped like a heart. ...It's an accident. It happens every morning. It's an accident every morning."]]},
	"intimacy": {"name": "Bring the Bucket", "steps": [
		["n", "One more thing. The two of you never had many quiet evenings. Charlotte, who has never once waited for anything, got tired of waiting."],
		["n", "A slip of paper comes under your door one night, folded small and scorched at one corner. It's one of hers, from the good jar. It says: CHARLOTTE. BRAVE TRY. Underneath, smaller and shakier: Bring the bucket."],
		["n", "You bring the bucket. She opens the door before you knock, already pink to the ears."],
		["s", "flustered", "Don't say anything nice. Nice makes me leak. Just come in and put the bucket down and... that was nice. You were nice. Ugh. Come in."],
		["n", "The door shuts. The bucket stays outside it till morning, unused, which Charlotte later describes, loudly and to everyone, as a complete success."],
		["s", "bright", "New slip for the jar. CHARLOTTE. BRAVE TRY. WORKED."]]},
}
