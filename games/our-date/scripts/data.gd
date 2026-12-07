extends RefCounted
## Contrary Quest: Our Date. All words and numbers live here.
## Step shapes inside a scene:
##   ["n", "text"]                 narration
##   ["s", "mood", "text"]         the date speaks (mood: neutral, bright, dozing, flustered)
##   ["y", "text"]                 you speak
##   ["c", [[label, hearts, [steps...]], ...]]   a choice; hearts 0..2, then its own reaction steps
## {name} is replaced by the player's chosen name.

const WEEK_NIGHTS := 7
const FINALE_HEARTS := 18         # hearts needed before the last route evening is "Stay a while?"
const FAV_BONUS := 1              # a date at their favourite place
const POSTCARDS_BASE := 2         # gacha resource per finished date (play only, never per day)
const PULL_COST := 5

## Only characters with canon evidence of adulthood are here. Evidence: DECISIONS.md, "Who can be dated".
const CAST := {
	"aria": {"name": "Aria", "title": "Hostess of the Hall", "fav": "shore", "color": "#c9a0dc", "age": 24,
		"pitch": "24, a new worker for the Constellation. Runs the Summoning Hall and writes treaty notes. Never takes a day off.",
		"banner": "res://assets/art/banner_aria.jpg"},
	"matilda": {"name": "Matilda", "title": "Off Duty", "fav": "shore", "color": "#7fb49a",
		"pitch": "Seven years in the Empire's colours, then she walked out. Always sits facing the door.",
		"banner": "res://assets/art/banner_matilda.jpg"},
	"wilhelm": {"name": "Wilhelm", "title": "Gentle Steel", "fav": "dock", "color": "#d98a5f",
		"pitch": "Twenty years a mercenary. Makes chamomile for everyone. Afraid of his own strength.",
		"banner": "res://assets/art/banner_wilhelm.jpg"},
	"martin": {"name": "Martin", "title": "Sure Thing", "fav": "shore", "color": "#a98bd6",
		"pitch": "A priest who grew up behind a card table. Only ever bets on sure things.",
		"banner": "res://assets/art/banner_martin.jpg"},
	"clem": {"name": "Clem", "title": "Keeper of the Board", "fav": "galley", "color": "#c0584a", "age": 23,
		"pitch": "23. Keeps The Long Sit, the inn in Dimwick. Aboard for shore leave; scores your jokes on a chalkboard.",
		"banner": "res://assets/art/banner_clem.jpg"},
}
const ORDER := ["aria", "matilda", "wilhelm", "martin", "clem"]

const PLACES := {
	"bridge": {"name": "The Bridge", "bg": "res://assets/bg/bridge.jpg", "line": "Night shift on autopilot. The stars do all the work."},
	"dock": {"name": "The Dock", "bg": "res://assets/bg/dock.jpg", "line": "Cargo lights on their night setting. Somebody left barley on a crate."},
	"shore": {"name": "Halcyon Shore", "bg": "res://assets/bg/beach_night.jpg", "line": "Two moons, warm sand, no shifts."},
	"hall": {"name": "The Summoning Hall", "bg": "res://assets/bg/hall.jpg", "line": "After hours. The banners hum low."},
	"galley": {"name": "The Galley", "bg": "res://assets/bg/galley.jpg", "line": "One lamp on. The kettle is still warm."},
}
const PLACE_ORDER := ["galley", "bridge", "dock", "hall", "shore"]

## What each date says when you bring them to a place (first line of the evening).
const PLACE_LINES := {
	"aria": {"bridge": "Nobody asks me for anything up here. I don't know what to do with my face.",
		"dock": "The dock smells like the planet. I keep forgetting there's a planet.",
		"shore": "Sand! Real sand. I'm taking my shoes off. Don't look. ...You can look a bit.",
		"hall": "The Hall? On a date? You know I'll start straightening banners.",
		"galley": "If anyone comes in for a snack, I'm going to greet them. I can't help it."},
	"matilda": {"bridge": "Two doors, one hatch, a window with no way out. Fine. I can work with this.",
		"dock": "Loading doors are open. Good. I like knowing where the outside is.",
		"shore": "Open sky. Nobody behind me but the sea. ...This is the best seat on the planet.",
		"hall": "Too many banners. Something could hide behind every one. Stay close.",
		"galley": "Back to the wall, eye on the door. Don't take it personally. Take the other chair."},
	"wilhelm": {"bridge": "I brought two cups. Chamomile tastes better with a view.",
		"dock": "Something in here always needs fixing. Want to fix something with me? It's my idea of romance.",
		"shore": "I carried the blanket. And the basket. And, ah, a small table. Was the table too much?",
		"hall": "I'm too big for the Hall. I keep worrying I'll knock a banner down. Hold my arm so I behave.",
		"galley": "Sit. I'll make chamomile. It's what my hands do when they're nervous."},
	"martin": {"bridge": "No odds up here. Just the sky, being sure of itself. I envy it a little.",
		"dock": "Crates, nets, a forklift. Nothing here wants my blessing. Relaxing.",
		"shore": "The tide comes in, the tide goes out. Finally, a sure thing that isn't me.",
		"hall": "I preach in rooms like this. Tonight I'd like to just sit in one. With you.",
		"galley": "Card night. Just us. I'll deal. I promise I'll only cheat a little."},
	"clem": {"bridge": "So this is where you steer. It's a bar with no drinks and a very big window. I'd sort that out in a week.",
		"dock": "Crates! I know crates. Barley in that one, apples in that one, and that one's lying about being apples.",
		"shore": "Sand. Hedda said bring sandals. Hedda was right. Don't ever tell Hedda.",
		"hall": "All these banners and not one chalkboard. How does anybody in here keep score?",
		"galley": "A counter, a kettle and a stool on the right side of it. Sit. I'm on holiday. I'm also working. Sit."},
}

## Four evenings per route: three dates, then the finale (needs FINALE_HEARTS).
const ROUTES := {
	"aria": [
		{"title": "Off the clock", "steps": [
			["n", "Aria arrives exactly on time, in her Hall uniform, with a clipboard."],
			["s", "bright", "Welcome! Welcome to your date. I have prepared a short schedule of—"],
			["s", "flustered", "Oh no. I said welcome. I said it to you. On a date."],
			["c", [
				["Take the clipboard. Gently. Hide it behind your back", 2, [
					["s", "flustered", "Hey! That has... nothing on it. It just says 'be normal' twelve times."],
					["s", "bright", "...Fine. Keep it. I feel lighter already. It's a very heavy clipboard."]]],
				["Say welcome back. Make it a game", 1, [
					["s", "bright", "Welcome! — Welcome. — Welcome! ...We could do this all night. I'd win."]]],
				["Ask what's first on the schedule", 0, [
					["s", "neutral", "Item one: small talk, four minutes. Item two... oh. I really did schedule this."]]]]],
			["n", "She sits. She doesn't straighten anything. It visibly costs her."],
			["s", "neutral", "Twelve hours of smiling at people who come in for pulls, then four hours of treaty notes. Nobody comes in for me."],
			["c", [
				["Tonight somebody did", 2, [
					["s", "flustered", "That's... a very efficient sentence. You can't just say efficient sentences at me."]]],
				["You must be tired", 1, [
					["s", "dozing", "I'm always tired. I'm very good at it. Look at this smile. Not tired at all. Totally tired."]]],
				["The Hall's lucky to have you", 0, [
					["s", "neutral", "The Hall has me. That's sort of the problem."]]]]],
			["s", "bright", "Same time next week? No, wait. Same time... whenever you want. Look at me, being spontaneous."]]},
		{"title": "The practice smile", "steps": [
			["n", "Aria is waiting with two cups of barley and a determined expression."],
			["s", "bright", "I want to know something. Do you like my work smile, or my real one?"],
			["y", "There's a difference?"],
			["s", "neutral", "The work smile is this one. It goes all the way to the back row. The real one is smaller. It doesn't come out on command."],
			["c", [
				["Then I'll wait for it. No rush", 2, [
					["n", "You drink your barley. She watches you not watching her. Then, very small, there it is."],
					["s", "flustered", "That's not fair. You did that on purpose. By doing nothing."]]],
				["Make a terrible face to set it off", 1, [
					["s", "bright", "Pff! Stop! That's not the real one, that's the laughing one, it's a third one!"]]],
				["The work smile is lovely too", 0, [
					["s", "neutral", "Thank you. Everyone says that. It's sort of why I keep it on."]]]]],
			["s", "neutral", "Can I tell you a secret? I practised this date. In the mirror. Both sides."],
			["s", "flustered", "I was you, too. You were very charming. You kept saying I had nice hands."],
			["c", [
				["Hold out your hand. 'Show me'", 2, [
					["n", "She puts her hand in yours like she's signing something important."],
					["s", "flustered", "...Mirror you was right. Mirror you is never wrong."]]],
				["How did mirror-me do?", 1, [
					["s", "bright", "Better than mirror-me. I tripped over the rug twice."]]],
				["That's a little intense", 0, [
					["s", "neutral", "It is. I know. I'm a little intense. It comes in the uniform."]]]]],
			["s", "bright", "Goodnight! ...That was my real voice. Did you hear the difference?"]]},
		{"title": "Two moons", "steps": [
			["n", "Halcyon at night. Aria walks barefoot along the waterline, shoes hooked on two fingers."],
			["s", "bright", "Two moons. Somebody up there over-ordered."],
			["s", "neutral", "When I'm with people I think about what they need. Welcome, water, a seat, the good banner. With you I keep forgetting to think."],
			["c", [
				["Good. Stop thinking. Walk with me", 2, [
					["n", "She takes your arm. For a while neither of you says anything. The sea says plenty."],
					["s", "dozing", "This is the longest I've ever gone without saying welcome. Write it down."]]],
				["What do you need, then?", 1, [
					["s", "flustered", "Me? Nobody's asked me that since hostess school. ...A day off. With somebody in it."]]],
				["I need a seat, actually", 0, [
					["s", "bright", "Ha! See? I've got you. There's a rock. It's a good rock."]]]]],
			["s", "flustered", "Can I hold your hand? Properly, this time. Not like a contract."],
			["c", [
				["Lace your fingers with hers", 2, [
					["s", "flustered", "Oh. Oh, that's... different. That's a very different kind of contract."]]],
				["Kiss her knuckles instead", 2, [
					["s", "flustered", "You can't— that's— the moons are WATCHING."]]],
				["Shake it, very formally", 0, [
					["s", "bright", "Pleasure doing business. ...You're terrible. Do it properly next time."]]]]],
			["s", "neutral", "I'm closing the Hall early next time. Don't tell the Captain. Actually, tell him. Let him complain."]]},
		{"title": "Closed for a private event", "finale": true, "steps": [
			["n", "The Summoning Hall, after hours. On the door, in Aria's neatest handwriting: CLOSED FOR A PRIVATE EVENT."],
			["s", "flustered", "I've never closed it. Not once. The banners are very confused."],
			["s", "neutral", "I keep a little cabin behind the Hall. It used to hold banner poles. It's got a rug now. And two cups that don't match."],
			["s", "flustered", "I'm not good at asking for things for me. So I'm asking very fast. Will you stay tonight?"],
			["stay", "Stay", "Kiss her goodnight at the door"],
		], "after": [
			["n", "Morning. The cabin smells like barley and the rug is in completely the wrong place."],
			["s", "dozing", "I didn't straighten anything. Not one thing. Look at me. Look at this rug."],
			["s", "bright", "Good morning. ...That's my real voice. You've heard it all night, so you'd know."]],
		"door": [
			["n", "You kiss her at the door of the Hall, under the CLOSED sign. Slowly. She forgets to say goodnight."],
			["s", "flustered", "...That counts as a private event. I'm writing it in the log. Just the date. And a heart. A small one."]]},
	],
	"matilda": [
		{"title": "Exits", "steps": [
			["n", "Matilda arrives early. She's already counted the exits. Twice."],
			["s", "neutral", "Three ways out. One window that'd hurt. I've picked your escape route too. You're welcome."],
			["c", [
				["I'll watch the door tonight. You watch me", 2, [
					["s", "flustered", "That's... a stupid amount of trust for one door."],
					["n", "She sits with her back to the room for the first time. It lasts four whole minutes."]]],
				["Which exit is mine?", 1, [
					["s", "bright", "Left. It's the slow one. If you're running, I want to catch you."]]],
				["You don't have to do that here", 0, [
					["s", "neutral", "I know. That's never stopped me."]]]]],
			["s", "neutral", "Seven years in the Empire's colours. I still stand at attention when someone says my name nicely."],
			["y", "Matilda."],
			["n", "Her spine snaps straight. Then she realises, and glares at you."],
			["c", [
				["Say it again, softer", 2, [
					["s", "flustered", "Stop it. ...Don't stop it. Just warn me."]]],
				["At ease, soldier", 1, [
					["s", "bright", "Ha! Insubordinate. I like it."]]],
				["Sorry, I didn't mean to", 0, [
					["s", "neutral", "It's fine. It's my spine's problem, not yours."]]]]],
			["s", "neutral", "I didn't leave early. Mark it down. Nobody's going to believe you."]]},
		{"title": "Hold still", "steps": [
			["n", "Matilda has a ring of keys on her belt and a lock on the table between you."],
			["s", "bright", "Lesson one. Every lock's just a door that hasn't been asked nicely."],
			["s", "neutral", "Give me your hands. Pick goes here. Tension wrench here. Hold still."],
			["n", "She's very close. She smells like gun oil and sea salt. You do not hold still."],
			["c", [
				["'I'm holding still. You're the one shaking'", 2, [
					["s", "flustered", "I'm not— that's the lock. The lock is shaking. Old Empire lock. Very nervous lock."]]],
				["Focus very hard on the lock", 1, [
					["n", "Click. It opens. She whistles low."],
					["s", "bright", "Natural thief. I've stolen worse crewmates."]]],
				["Ask why she knows this", 0, [
					["s", "neutral", "Seven years. You learn which doors the Empire doesn't want opened. Then you open them."]]]]],
			["s", "neutral", "I keep a pack ready. Always. Food, rope, picks, a coat. Habit."],
			["c", [
				["If you ever go, take me with you", 2, [
					["s", "flustered", "You'd hate it. It's all walking. ...You'd really come?"],
					["y", "I'd complain the whole way."],
					["s", "bright", "Perfect. I'd always know where you were."]]],
				["Maybe unpack one thing?", 1, [
					["s", "neutral", "One thing. Let's not go crazy. ...Maybe the coat."]]],
				["Smart. I'd do the same", 0, [
					["s", "neutral", "Would you? Huh. Most people say I don't need to."]]]]],
			["s", "bright", "Keep the pick. You'll need it to get into my good books."]]},
		{"title": "Nobody behind me", "steps": [
			["n", "The shore at night. Matilda sits on the sand with her back to the sea, which is the most open thing you've seen her do."],
			["s", "neutral", "I've never stayed for the end of a date. I always go before they can decide I should."],
			["s", "dozing", "This one's going long. I'm counting. We're past the bit where I usually leave."],
			["c", [
				["Then let's see what comes after", 2, [
					["s", "flustered", "That's terrifying. Say it again."]]],
				["I'd have followed you anyway", 1, [
					["s", "bright", "I know. I saw you clock the exits too. You're learning."]]],
				["Do you want to go?", 0, [
					["s", "neutral", "No. That's the problem. I'm out of practice at wanting to stay."]]]]],
			["s", "flustered", "Can I... lean on you? It's tactical. Shared warmth. Field manual says so."],
			["c", [
				["Open your arm for her", 2, [
					["n", "She leans in, stiff as a sentry, then all at once she isn't."],
					["s", "dozing", "...Field manual never said it'd feel like this. Bad manual."]]],
				["Which field manual?", 1, [
					["s", "bright", "Mine. I'm writing it now. Chapter one: you."]]],
				["Isn't it a bit cold for tactics?", 0, [
					["s", "neutral", "That's... why it's tactical. Never mind."]]]]],
			["s", "neutral", "Same beach. Next time. I'll even bring a blanket. Don't make it weird. It's tactical."]]},
		{"title": "The pack", "finale": true, "steps": [
			["n", "Your cabin, late. Matilda comes in with her pack on her shoulder, and for a second you think she's saying goodbye."],
			["n", "She puts it down. She unpacks it. Food, rope, picks. The coat, on your hook."],
			["s", "flustered", "I'm not checking the exits tonight. I counted them on the way in and then I stopped. That's a first."],
			["s", "neutral", "Empire rules: never stay where you're wanted. I've decided I'm breaking that one. With you. If you'll have me."],
			["stay", "Ask her to stay", "Walk her to her cabin instead"],
		], "after": [
			["n", "Morning. Matilda is asleep with her back to the door. She has never done that in her life."],
			["s", "dozing", "Don't say anything. I know where I'm lying. I'm aware. It's fine. It's great."],
			["s", "bright", "Breakfast. I'll make it. Empire rations, but with love. Mostly with love."]],
		"door": [
			["n", "You walk her to her cabin. At the door she kisses you like it's a raid: fast, certain, gone."],
			["s", "flustered", "...Tactical withdrawal. I'll be back. Leave the coat on the hook."]]},
	],
	"wilhelm": [
		{"title": "Too much table", "steps": [
			["n", "Wilhelm has brought a picnic. And a blanket. And a full-sized table, which he is holding with one hand."],
			["s", "flustered", "Was the table too much? It's too much. I'll take it back. It's fine. It's light."],
			["c", [
				["The table's perfect. Leave it", 2, [
					["s", "bright", "Really? Ha! I told Charlotte it was romantic. She set the tablecloth on fire."]]],
				["Can you carry me back like that too?", 2, [
					["s", "flustered", "I— yes. Probably. Easily. That isn't the point. Is it the point?"]]],
				["Maybe just the blanket next time", 0, [
					["s", "neutral", "Right. Smaller gestures. I'm learning. Twenty years of big ones."]]]]],
			["s", "neutral", "Twenty years of mercenary work. I'm good at lifting things. Less good at putting them down gently."],
			["n", "He pours you chamomile. His hands are huge around the little cup."],
			["c", [
				["Wrap your hands around his on the cup", 2, [
					["s", "flustered", "Oh. Warm. That's... the cup. The cup is warm. You're also warm."]]],
				["You're gentle with the cup", 1, [
					["s", "bright", "I practise on cups. Cups are very forgiving."]]],
				["Do you have any coffee?", 0, [
					["s", "neutral", "...I'll make a note. Coffee. For you. I'll learn."]]]]],
			["s", "bright", "Next time I'll bring a smaller table. A medium table. A brave medium table."]]},
		{"title": "Fix something together", "steps": [
			["n", "A cargo valve on the dock has been groaning for days. Wilhelm hands you his wrench. It's heavier than it looks."],
			["s", "neutral", "Here. Both hands. I'll guide. Don't force it. Most things open if you're patient."],
			["n", "He stands behind you, hands over yours on the handle. The valve turns. So does your stomach."],
			["c", [
				["'Are we still talking about the valve?'", 2, [
					["s", "flustered", "I— yes! Mostly. Seventy percent valve."]]],
				["Lean back against him, just a little", 2, [
					["n", "He goes very still, the way big animals do when something small trusts them."],
					["s", "flustered", "...Don't move. I mean move. If you want. I'm not going anywhere."]]],
				["Turn it yourself, show off a bit", 1, [
					["s", "bright", "Ha! Strong. I'm useless now. Retired. You can carry the table."]]]]],
			["s", "neutral", "I'd like the other half of what I'm good at to be fixing things. Not breaking them."],
			["c", [
				["You fixed my week, if that counts", 2, [
					["s", "flustered", "That counts. That's going on the list. I have a list now."]]],
				["Then fix the galley door next", 1, [
					["s", "bright", "That door is beyond saving. Like my dancing."]]],
				["Breaking things pays better", 0, [
					["s", "neutral", "It does. That's why I stopped doing it."]]]]],
			["s", "neutral", "Thank you for the valve. I'll name it after you. Quietly. Valve {name}."]]},
		{"title": "One dance, badly", "steps": [
			["n", "Music drifts down from somewhere. Wilhelm offers his hand like a man asking a horse to trust him."],
			["s", "flustered", "I dance like a cupboard falling down stairs. I'll try not to step on you. I can't promise."],
			["c", [
				["Stand on his boots. Let him lead", 2, [
					["s", "bright", "Oh, that's clever! Now I can't step on you! You're very clever."],
					["n", "You sway. He laughs into your hair."]]],
				["I'll lead, then", 1, [
					["s", "bright", "Yes. Please. Steer the cupboard."]]],
				["Let's just watch the sea", 0, [
					["s", "neutral", "That's... fine. I'm relieved. Slightly sad. Relieved."]]]]],
			["s", "neutral", "I'm afraid of my hands. Of being too big, too much. Twenty years of breaking things."],
			["c", [
				["Put his hand on your waist. 'This is fine'", 2, [
					["s", "flustered", "...This is fine. This is very fine. I'm going to need chamomile."]]],
				["You've never been too much for me", 2, [
					["s", "flustered", "You can't say that. I'll believe it. I'm very gullible about you."]]],
				["Just be careful", 0, [
					["s", "neutral", "I'm always careful. That's the tired part."]]]]],
			["s", "bright", "Same time next week? I'll practise on a broom. Gently. The broom deserves it."]]},
		{"title": "Two cups", "finale": true, "steps": [
			["n", "Late. Wilhelm knocks on your door with two cups of chamomile and no table at all."],
			["s", "flustered", "No table. I'm learning. Just two cups. That's a small gesture. Is it small enough?"],
			["s", "neutral", "I want to stay tonight. And I'm afraid of my own hands."],
			["s", "flustered", "Tell me if I'm too much. Tell me and I'll stop. You'd have to tell me, though. I'm not good at guessing."],
			["stay", "Take his hands. 'Stay'", "Kiss him goodnight, cups and all"],
		], "after": [
			["n", "Morning. Wilhelm is awake, very still, so you don't wake. He has been very still for some time."],
			["s", "flustered", "My arm fell asleep around an hour ago. I didn't move it. Worth it. Deeply worth it."],
			["s", "bright", "I'll make chamomile. Just two. Just us."]],
		"door": [
			["n", "You kiss him in the doorway. He holds both cups out to the sides so he doesn't spill on you, and it's the sweetest thing you've ever seen."],
			["s", "flustered", "...I'll be thinking about that for a week. I'll make eleven cups. Goodnight."]]},
	],
	"martin": [
		{"title": "Sure things", "steps": [
			["n", "The galley. Martin is shuffling a deck with frightening calm, watching every card fall."],
			["s", "bright", "I don't believe in luck. I believe in counting. And in sure things. The sun comes up. Barley goes cold."],
			["s", "neutral", "So: one hand. If I win, you come back next week. If you win, you come back next week."],
			["c", [
				["Those are the same bet", 2, [
					["s", "bright", "I know. That's why I made it. I only bet on sure things."]]],
				["Deal me in", 1, [
					["n", "He wins. Of course he wins. He looks a little sorry about it."]]],
				["I don't gamble", 0, [
					["s", "neutral", "Very wise. My father ran the tables. I'd rather you were wise than my father."]]]]],
			["s", "neutral", "I grew up in a gambling house. I learned that the house always wins and people come anyway."],
			["c", [
				["What did you want, back then?", 2, [
					["s", "flustered", "For someone to tell them to go home. ...For someone to tell me, too. Nobody did."]]],
				["Is that why you became a priest?", 1, [
					["s", "bright", "Priests are welcome everywhere. Safest bet I could find."]]],
				["The house always wins. Good to know", 0, [
					["s", "neutral", "Mm. It's not a comforting fact. It's just a true one."]]]]],
			["s", "bright", "See you next week. Told you. Sure thing."]]},
		{"title": "The Open Ear", "steps": [
			["n", "Martin's in the Hall, off duty, without the hat. He looks younger without it and much more nervous."],
			["s", "flustered", "People tell priests things. Real things. Twenty years of hearing everyone, and nobody's ever asked to hear me."],
			["c", [
				["Then confess something. I'm listening", 2, [
					["s", "flustered", "Bless me, for I have... cheated at cards. Tonight. To keep you here. For an extra hand."]]],
				["Do you want to?", 1, [
					["s", "neutral", "I don't know. Nobody's ever asked. That's my answer, I think."]]],
				["You don't have to tell me anything", 0, [
					["s", "neutral", "Mm. That's kind. It's also how I got so good at not telling anyone."]]]]],
			["s", "neutral", "The charming priest. The one with the jokes. That's the face. Underneath there's a boy behind a card table, counting."],
			["c", [
				["I like the boy. Tell him I said so", 2, [
					["s", "flustered", "...He heard you. He's very embarrassed. He's hiding behind the face."]]],
				["Both are nice", 1, [
					["s", "bright", "Two for the price of one. Excellent odds."]]],
				["Keep the face, it's a good one", 0, [
					["s", "neutral", "It is a good one. I paid a lot for it."]]]]],
			["s", "bright", "The Order of the Open Ear. Membership: you and me. Excellent snacks."]]},
		{"title": "Can't count you", "steps": [
			["n", "Halcyon shore. Martin watches the tide like it might cheat."],
			["s", "neutral", "The tide comes in. The tide goes out. I could set my bell by it."],
			["s", "flustered", "You, though. I can't count you. I tried. You do the opposite of what I expect about forty percent of the time."],
			["c", [
				["Kiss his cheek. Sixty percent he didn't see it coming", 2, [
					["s", "flustered", "...Fifty-eight. I'd have said fifty-eight. I'm revising everything."]]],
				["Is that bad?", 1, [
					["s", "bright", "Terrible! I love it. It's the first thing in years I didn't see coming."]]],
				["I'm very predictable, honestly", 0, [
					["s", "neutral", "You say that. Then you laugh at the wrong joke. The right wrong joke."]]]]],
			["s", "neutral", "I only bet on sure things. I'm starting to think you're one. Which is unfair. You weren't on the table."],
			["c", [
				["Put your hand in his. 'Bet on me'", 2, [
					["s", "flustered", "All in. ...Don't tell anyone I said that. I have a reputation for odds."]]],
				["What would you bet?", 1, [
					["s", "bright", "Everything. And then I'd count it twice."]]],
				["Don't bet on anyone", 0, [
					["s", "neutral", "Wise. Annoying. Wise."]]]]],
			["s", "bright", "Next week. I'll bring the deck. You bring the forty percent."]]},
		{"title": "The sure thing", "finale": true, "steps": [
			["n", "Martin's cabin. One lamp, a deck of cards, and no hat. He's been rehearsing; you can tell."],
			["s", "flustered", "I worked out the odds of asking you this. They were very good. I still nearly didn't."],
			["s", "neutral", "Faith? I prefer odds I can see. And I can see you. Right here. That's the surest thing I know."],
			["s", "flustered", "Would you stay with me tonight? You can say no. I'll still deal you in next week."],
			["stay", "Stay", "Kiss him goodnight. 'Next week, sure thing'"],
		], "after": [
			["n", "Morning. The deck of cards is all over the floor. Nobody remembers how."],
			["s", "dozing", "I counted something last night. I lost count. First time in my life. Don't tell my father."],
			["s", "bright", "Breakfast? I'll bless it. Briefly. I'm hungry."]],
		"door": [
			["n", "You kiss him goodnight at his door. He doesn't count anything. You can tell, because he's smiling like a man who's lost track."],
			["s", "flustered", "Next week. Sure thing. ...Very sure. Goodnight."]]},
	],
	"clem": [
		{"title": "On the board", "steps": [
			["n", "The galley, after supper. Somebody has hung a small chalkboard over the serving hatch. Clem is behind the counter like she was born there, which, she says, she very nearly was."],
			["s", "bright", "Welcome aboard my counter. It's not mine. It's the ship's. It's mine tonight. Sit, drink, tell me a joke. Bad ones go on the board."],
			["n", "She chalks your name onto the board: {name}. Then, after thinking about it, one mark."],
			["y", "I haven't told a joke yet."],
			["s", "bright", "You sat down and asked if the stool was taken. On a ship where everyone's on shore leave. That's a joke. It's a bad one. One mark."],
			["c", [
				["Tell her a worse one, on purpose", 2, [
					["y", "Why did the Pigeon join the crew? It heard there were crumbs all over the galaxy."],
					["n", "Clem stares at you for a long moment. Then she draws two marks, very slowly, and underlines them."],
					["s", "bright", "That's the worst thing anyone has said on this ship. Come back tomorrow."]]],
				["Ask what the winner gets", 1, [
					["s", "neutral", "Nothing. The winner has to keep coming back so I can keep the score going. That's the whole trick of it."],
					["s", "bright", "Everybody thinks it's about winning. It's about coming back. Write that down. Don't write it down, it's mine."]]],
				["I don't really do jokes", 0, [
					["s", "neutral", "Everybody does jokes. Some people just do them by accident. You're on one mark already. Accidentally."]]]]],
			["n", "Under your name the board has a second line, in older chalk she must have copied out from memory: MUM, forty-one."],
			["s", "neutral", "Mum kept the board at The Long Sit before me. Forty-one marks. Most of them for the same joke about a goose. I've never caught her up."],
			["c", [
				["Ask how the goose joke goes", 2, [
					["s", "flustered", "Nobody gets the goose on the first night. ...You can have the first line. 'A goose walks into an inn.' The rest you earn."]]],
				["Ask why she came aboard", 1, [
					["s", "bright", "Hedda told me to take some shore leave. I said I haven't got a shore. She said borrow theirs, dear. So here I am. Borrowing."]]],
				["Ask who's minding the inn", 0, [
					["s", "neutral", "Hedda. With a teapot. She'll have moved all the chairs by the time I'm back. Out of love. Also spite. Both."]]]]],
			["s", "bright", "Same stool tomorrow? It's your stool now. I've decided. Never argue with the barmaid."]]},
		{"title": "Innkeeper's tax", "steps": [
			["n", "Clem arrives with two drinks, sets one in front of you, then picks it up again and drinks half of it."],
			["s", "neutral", "Innkeeper's tax. Standard practice. It's on the board under 'rules'. You can't see that column. It's a very good column."],
			["c", [
				["Take hers and drink half of it back", 2, [
					["s", "flustered", "Customer's tax? That's not a thing. ...That's a thing now. You've invented a thing. I'll have to make a new column."]]],
				["Let her have it. 'Fair's fair'", 1, [
					["s", "bright", "See, you understand. Nobody understands. Hedda tried to tax me back once and I barred her for a whole afternoon."]]],
				["Ask for a refund", 0, [
					["s", "neutral", "Refunds are on the board too. Under 'never'."]]]]],
			["s", "neutral", "Can I tell you a secret? The board's not really about the jokes."],
			["s", "neutral", "There were a couple of years when the whole town was tired. People came in and just sat, staring at their cups. Like a waiting room where nobody was waiting for anything."],
			["s", "bright", "So I started heckling. Badly. Got them heckling back. If you're arguing with the barmaid about whether a pun counts, you're not just sitting there."],
			["c", [
				["Tell her she kept the town awake", 2, [
					["s", "flustered", "Don't make it a speech. ...Say it once more. Quieter. So it's not a speech."],
					["n", "You say it again, quieter. She looks at the counter as if she's deciding whether it counts. It counts."]]],
				["Ask for the best heckle she ever got", 1, [
					["s", "bright", "Hedda. 'That's not a joke, dear, that's a confession.' Took the whole room out. Three marks. I've never forgiven her."]]],
				["Sounds exhausting", 0, [
					["s", "neutral", "It was. It was also the best job in Dimwick. Those two go together more often than people say."]]]]],
			["s", "bright", "Same time next week. Bring a joke. A bad one. You've got a reputation now."]]},
		{"title": "A column for good ones", "steps": [
			["n", "The Bridge, after the night shift has gone to bed. Clem sits with her knees up on the navigator's chair, looking at the stars like they're lamps in a town she used to count."],
			["s", "neutral", "I used to go up on the inn roof and count lamps. There's a hatch over the storeroom. Don't tell Hedda."],
			["s", "bright", "Tonight I tried the stars. Got to two hundred and gave up. Giving up. That's new. I quite liked it."],
			["c", [
				["Tell her to start a new column, just for us", 2, [
					["s", "flustered", "A column for good ones. On the back of the board, where nobody looks."],
					["s", "bright", "Fine. One mark. Your first good one. Don't get used to it."]]],
				["Ask her to score the stars", 1, [
					["s", "bright", "That one's a two. That one's showing off: one. That faint little one by the edge gets three. It isn't even trying. Those are always the best."]]],
				["Stars are just stars", 0, [
					["s", "neutral", "Spoken like someone who's never had to count them for company."]]]]],
			["n", "She takes a bottle cap out of her apron pocket and flips it like a coin, over and over, not looking at you."],
			["s", "neutral", "Heads, you're real. Tails, I made you up because the bar was too quiet."],
			["n", "Heads. She looks at it for a long time."],
			["c", [
				["'Best of three?'", 2, [
					["n", "Heads. Heads. She puts the cap back in her pocket, very carefully, so it can't change its mind."],
					["s", "flustered", "Right. That's settled, then. Don't say anything clever. I won't cope."]]],
				["Catch the cap before it lands", 1, [
					["s", "bright", "Cheat! ...Good cheat. One mark for nerve. Give it back. That's my first tip."]]],
				["It's only a coin", 0, [
					["s", "neutral", "It's a bottle cap. First tip I ever got. A man gave it to me and said 'keep the change'. Worst joke on the board. Eleven years I've kept it."]]]]],
			["s", "bright", "Next week. I'll keep your stool warm. I'll sit on it. That's how you keep a seat warm."]]},
		{"title": "Last orders", "finale": true, "steps": [
			["n", "The galley, long after closing. The chairs are up on the tables because Clem put them there; she can't help it. At the very top of the board, above Mum, above everyone, is your name, with a box drawn round it."],
			["s", "neutral", "Permanent column. Nobody else gets a box. Not even Mum, and Mum's got forty-one."],
			["s", "flustered", "I've been wiping this counter for ten minutes. It was clean when I started. That's how you can tell."],
			["s", "flustered", "Last orders, {name}. ...Stay? With me, tonight. I'm asking. I don't ask for things. I take orders. This is me asking."],
			["stay", "Stay", "Kiss her goodnight across the counter"],
		], "after": [
			["n", "Morning. Clem is sitting cross-legged on the bunk in an oversized nightshirt and thick knitted socks, two mugs on the shelf above her."],
			["s", "bright", "Morning. That's your mug. I've had half. Innkeeper's tax."],
			["s", "flustered", "Don't look at the socks. They were Mum's. They're warm. ...You're smiling. Stop it. Don't stop it."]],
		"door": [
			["n", "You lean across the counter and kiss her goodnight. The counter is exactly as wide as it needs to be. She laughs into it, and somehow there's chalk on both your noses after."],
			["s", "flustered", "...That doesn't go on the board. Goodnight. Go on. Before I start a third column."]]},
	],
}

## A filler evening, when the finale needs more hearts.
const QUIET_EVENING := {"title": "A quiet evening", "steps": [
	["n", "Nothing big tonight. Just company, and the kind of quiet that is easy to share."],
	["s", "neutral", "I like this. Not doing anything, with you. Is that strange?"],
	["c", [
		["Not strange. Nice", 1, [["s", "bright", "Nice. I'll take nice."]]],
		["Tell me about your day", 1, [["s", "neutral", "It was long. It's better now."]]]]],
]}

## The parody gacha (cosmetic keepsakes for your cabin shelf). Odds printed by the kit.
static func banners() -> Array:
	return [{
		"id": "keepsakes", "title": "The Keepsake Capsule",
		"tagline": "Little things from little moments. Shelf decoration only: nothing in here changes a date.",
		"cost": {"postcards": PULL_COST, "lumens": 1},
		"pool": [
			{"id": "k_clip", "name": "Aria's blank clipboard", "rarity": "common", "blurb": "Says 'be normal' twelve times."},
			{"id": "k_tin", "name": "Chamomile tin", "rarity": "common", "blurb": "Always half full. Wilhelm refills it in his sleep."},
			{"id": "k_pick", "name": "Spare lock pick", "rarity": "common", "blurb": "Bent at the tip. 'Character,' Matilda says."},
			{"id": "k_card", "name": "Creased playing card", "rarity": "common", "blurb": "The four of hearts. Martin swears it isn't marked."},
			{"id": "k_shell", "name": "Halcyon seashell", "rarity": "common", "blurb": "Holds the sound of two moons."},
			{"id": "k_banner", "name": "Upside-down banner", "rarity": "rare", "blurb": "A limited-time orientation."},
			{"id": "k_button", "name": "Empire coat button", "rarity": "rare", "blurb": "Cut off a uniform, the day she left."},
			{"id": "k_cup", "name": "Lopsided cup", "rarity": "rare", "blurb": "Leaks a little. Neither of you says so."},
			{"id": "k_bell", "name": "Tiny brass bell", "rarity": "epic", "blurb": "Rings once for sure things."},
			{"id": "k_valve", "name": "Valve {name}", "rarity": "epic", "blurb": "Named after you. Quietly."},
			{"id": "k_feather", "name": "A feather from the Interstellar Pigeon", "rarity": "legend", "blurb": "Majestic. Smug. Useless. Yours."},
		]}]

## A note under your door after each evening of a route (index = evenings finished - 1). Handwritten on screen.
const NOTES := {
	"aria": [
		"I wrote 'be normal' on a new clipboard and then I crossed it out. Thank you for tonight. I didn't say welcome once after the first time. Well. Twice. — A.",
		"Mirror-you was right about my hands. Real-you was better about everything else. Same time? Not a schedule. A wish. — A.",
		"The moons are still up. I'm sitting on my bed with sand in my shoes, smiling the small one. You can't see it. It's there. — A.",
		"The rug is still in the wrong place. I'm leaving it there forever. Come and see it. — A.",
	],
	"matilda": [
		"Four minutes with my back to the room. A personal record. Don't make it a big deal. (It's a big deal.) — M.",
		"You held still about as well as a cat in a bath. Keep the pick. Practise on my door. ...That came out wrong. Or right. — M.",
		"Field manual, chapter two: you. Chapter three: also you. It's a short manual. I'm fine with that. — M.",
		"The coat's still on your hook. So am I, apparently. — M.",
	],
	"wilhelm": [
		"I took the table back. Charlotte asked how it went. I said 'perfect' and walked into the door frame. Thank you. — W.",
		"Valve {name} has not groaned once since. It's very happy. So am I. That's the note. — W.",
		"I practised with a broom. The broom says I'm improving. The broom is very kind. You were kinder. — W.",
		"Two cups this morning. Just two. I keep looking at them. — W.",
	],
	"martin": [
		"I said 'sure thing' and you came back. I've never been so pleased to be right. — M.",
		"The Order of the Open Ear met tonight. Attendance: two. Snacks: excellent. Minutes: I said things. You listened. Motion carried. — M.",
		"Revised odds of you surprising me: forty-two percent and rising. Revised odds of me minding: zero. — M.",
		"Still picking cards up off the floor. Found the four of hearts under your side. Keeping it. — M.",
	],
	"clem": [
		"Your column: one mark. The goose joke: still mine. The stool: still yours. Come back and argue about it. — C.",
		"Customer's tax is on the board now, under 'things {name} invented'. It's a short list. It's my favourite list. — C.",
		"The back of the board has a new column. One mark in it. I've re-chalked it twice. Don't read into that. Read into that. — C.",
		"The chairs are still up on the tables. I'm leaving them there. Nobody's having a long sit in here today except us. — C.",
	],
}

## Longer routes (v0.3): three first dates, two more (scripts/extra/<id>.gd), then the finale; one epilogue after it.
const EXTRA := {
	"aria": preload("res://scripts/extra/aria.gd"),
	"matilda": preload("res://scripts/extra/matilda.gd"),
	"wilhelm": preload("res://scripts/extra/wilhelm.gd"),
	"martin": preload("res://scripts/extra/martin.gd"),
	"clem": preload("res://scripts/extra/clem.gd"),
}

static func route(id: String) -> Array:
	var base: Array = ROUTES[id]
	var r: Array = base.slice(0, 3)
	r.append_array(EXTRA[id].DATES)
	r.append(base[3])
	return r

static func epilogue(id: String) -> Dictionary:
	return EXTRA[id].EPILOGUE

## One note per finished evening: route evenings in order, then the epilogue's.
static func notes(id: String) -> Array:
	var base: Array = NOTES[id]
	var extra: Array = EXTRA[id].NOTES_NEW
	return base.slice(0, 3) + extra.slice(0, 2) + [base[3], extra[2]]
