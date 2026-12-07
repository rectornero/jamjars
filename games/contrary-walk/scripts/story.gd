extends RefCounted
## Contrary Walk: everything people say, every piece and every truth. Teen-rated: crime is implied, never shown.
## A "day" is one walk (a turn). Nothing here reads the real clock.

const STREET_LEN := 3400.0
const HOME_X := 170.0

## People on Linden Row. x is where they stand; Rafi the postman moves along the Row by day.
const PEOPLE := {
	"pell": {"name": "Mrs. Odile Pell", "x": 640.0, "role": "No. 2, roses"},
	"okafor": {"name": "Mr. Tunde Okafor", "x": 1230.0, "role": "the corner bakery"},
	"rafi": {"name": "Rafi", "x": 900.0, "role": "the postman"},
	"fairweather": {"name": "Mr. Gideon Fairweather", "x": 1720.0, "role": "chair of the Committee"},
	"bea": {"name": "Bea", "x": 2180.0, "role": "chalk artist, aged eleven"},
	"constance": {"name": "Constance", "x": 2560.0, "role": "walks Pudding"},
	"ruth": {"name": "Ruth Hollis", "x": 2770.0, "role": "Mr. Hollis's sister", "after": "never_went"},
}
const RAFI_X := [900.0, 1480.0, 2020.0, 1080.0, 2380.0, 1960.0, 760.0, 1400.0]

## Things Ned can look at. "after" = truth ids that must be known first.
const SPOTS := {
	"home": {"name": "Home (No. 1)", "x": HOME_X, "verb": "Go in"},
	"board": {"name": "Committee noticeboard", "x": 1560.0, "verb": "Read"},
	"no9": {"name": "No. 9's front window", "x": 2860.0, "verb": "Look"},
	"bench": {"name": "The bench by the pond", "x": 3220.0, "verb": "Sit"},
	"hedge": {"name": "No. 9's back hedge", "x": 3000.0, "verb": "Look", "after": ["hedge"]},
}

## Pieces go into Ned's notebook. who = whose words (or what he saw).
const PIECES := {
	"sister_moved": {"who": "Mrs. Pell", "text": "Mr. Hollis at No. 9 moved to his sister's in Saltby in March. Didn't say goodbye. Mr. Fairweather told everyone."},
	"sister_asking": {"who": "Mr. Okafor", "text": "Hollis's sister came into the bakery in May, asking after him. She hadn't heard from him since winter."},
	"fair_postcard": {"who": "Mr. Fairweather", "text": "\"Hollis? Sends his love from Saltby! A postcard every month, regular as rain.\""},
	"forwarding": {"who": "Rafi", "text": "No. 9's post is redirected to Mr. Fairweather. A Committee forwarding order, signed and stamped."},
	"donation": {"who": "Noticeboard", "text": "Committee accounts: \"Anonymous donation, £412.\" Every month since March."},
	"abara_letter": {"who": "Mrs. Pell", "text": "The Abaras at No. 4 left after an unsigned, typed letter. An offer for the house came the same week. A low one."},
	"homes_ltd": {"who": "Noticeboard", "text": "\"Linden Row Homes Ltd. has kindly bought Nos. 4, 7 and 11.\" Director: G. Fairweather."},
	"typewriter": {"who": "Mr. Okafor", "text": "Lent his old typewriter to Mr. Fairweather in March, for the newsletter. The 'e' sticks and leaves a smudge."},
	"smudged": {"who": "Mrs. Pell", "text": "Mrs. Pell got a letter too: \"LEAVE WHILE IT'S CHEAP.\" Every 'e' is smudged."},
	"pudding": {"who": "Constance", "text": "Pudding pulls to No. 9's back hedge every single day and digs like she's found treasure."},
	"carpet": {"who": "Bea", "text": "Bea's chalk: a man in a straw hat carrying a rolled-up carpet into No. 9's garden. \"In March. At night. I couldn't sleep.\""},
	# Pieces that lead nowhere (the Row is full of them).
	"ruth_pension": {"who": "Ruth Hollis", "text": "Arthur Hollis's pension is still paid out every month. Ruth rang the office. Someone is collecting it, and it isn't Arthur."},
	"marmalade": {"who": "Lamppost flyer", "text": "LOST: Marmalade, ginger, answers to nothing. Bea's Queen of No. 6 is black, so not her."},
	"gerald": {"who": "Mr. Okafor", "text": "His sourdough starter is called Gerald. Gerald is eleven years old."},
	"roses": {"who": "Mrs. Pell", "text": "Her roses won Best in Row for the fifth year running. The judge is Mr. Fairweather."},
	"newsletter": {"who": "Mr. Fairweather", "text": "\"The Linden Row Newsletter, every Friday! Typed by hand, the old way.\""},
	"queen": {"who": "Bea", "text": "Bea's chalk: a cat in a crown. \"Queen of No. 6. She doesn't know she's a queen.\""},
	"bite": {"who": "Rafi", "text": "Pudding bit Rafi's bag once. Only once. They're friends now."},
	"same_walk": {"who": "Constance", "text": "\"Same walk as you, Ned. Twice round the Row. Different speed.\""},
	"pond": {"who": "Ned", "text": "The ducks on the pond. Seven. Always seven. Is it the same seven?"},
}

## Truths: two pieces tied together. Any listed pair works.
const TRUTHS := [
	{"id": "never_went", "title": "He never went to Saltby",
		"pairs": [["sister_moved", "sister_asking"], ["fair_postcard", "sister_asking"]],
		"text": "Mr. Hollis's sister hasn't heard from him since winter. The only person who says he moved to Saltby is Mr. Fairweather."},
	{"id": "pension", "title": "The monthly donation",
		"pairs": [["forwarding", "donation"], ["ruth_pension", "donation"]],
		"text": "£412 a month is a pension. Mr. Hollis's money still arrives at No. 9, goes to Mr. Fairweather, and comes out the other side as an 'anonymous donation'."},
	{"id": "buying", "title": "Who buys the Row",
		"pairs": [["abara_letter", "homes_ltd"]],
		"text": "Every family that left got an unsigned letter first. Then Mr. Fairweather's company bought their house, cheap."},
	{"id": "typed", "title": "The sticking 'e'",
		"pairs": [["typewriter", "smudged"]],
		"text": "The letters were typed on Mr. Okafor's old typewriter. Mr. Fairweather has had it since March. Mrs. Pell is next."},
	{"id": "hedge", "title": "Behind the hedge",
		"pairs": [["pudding", "carpet"]],
		"text": "Something was carried into No. 9's garden one night in March, the week Mr. Hollis 'moved away'. Pudding knows where."},
]

## Lines. Each person says the first line they haven't said yet whose day and truths have come.
## piece = what goes into the notebook. Lines without a piece are said once, in order, too.
const LINES := {
	"pell": [
		{"day": 1, "piece": "sister_moved", "say": [
			["pell", "Morning, Ned. Lovely morning. They're always lovely on Linden Row."],
			["ned", "Morning, Mrs. Pell. Roses look well."],
			["pell", "Don't they. Shame Mr. Hollis isn't here to see them. He went off to his sister's in Saltby, back in March. Didn't even say goodbye."],
			["pell", "Mr. Fairweather told everyone. Very good about telling everyone, Mr. Fairweather."]]},
		{"day": 2, "piece": "roses", "say": [
			["pell", "Best in Row, Ned. Fifth year running."],
			["ned", "Congratulations."],
			["pell", "Mr. Fairweather judges it. He has an eye. He has two eyes, and he uses both."]]},
		{"day": 4, "after": ["never_went"], "piece": "abara_letter", "say": [
			["ned", "Mrs. Pell. The Abaras at No. 4. Why did they leave?"],
			["pell", "...Funny you should ask. A letter. Typed, no name. Nasty thing."],
			["pell", "Then an offer for the house the very same week. A low one. They took it. People take things when they're frightened."]]},
		{"day": 5, "after": ["buying"], "piece": "smudged", "say": [
			["pell", "Ned. Come here. Don't look at the roses, look at this."],
			["pell", "It came Tuesday. \"LEAVE WHILE IT'S CHEAP.\" No name."],
			["ned", "Every 'e' is smudged."],
			["pell", "I noticed that too. I notice things, Ned. I just don't say them."]]},
	],
	"okafor": [
		{"day": 1, "piece": "gerald", "say": [
			["okafor", "Ned! Bun's on the counter. Same as always."],
			["okafor", "Gerald's in a good mood today. Gerald is my sourdough starter. Eleven years old. Older than Bea."],
			["ned", "Morning, Gerald."]]},
		{"day": 3, "piece": "sister_asking", "say": [
			["okafor", "Strange thing, Ned. Mr. Hollis's sister came in, back in May. Bought a cottage loaf."],
			["okafor", "Asked if I'd seen him. She hadn't heard from him since winter. I told her he'd gone to her place. She went very quiet."],
			["ned", "Since winter?"],
			["okafor", "That's what she said. Then she bought a second loaf. Grief makes people hungry."]]},
		{"day": 4, "after": ["never_went"], "piece": "typewriter", "say": [
			["okafor", "You want to know about the newsletter? Funny. I lent him my old typewriter for it. March."],
			["okafor", "Never came back. The 'e' sticks, mind. Leaves a little smudge, like a thumbprint."]]},
	],
	"rafi": [
		{"day": 1, "piece": "bite", "say": [
			["rafi", "Morning, Mr. Lark. Nothing for you. There's never anything for you."],
			["rafi", "Mind Pudding. She bit my bag once. Only once. We're friends now."]]},
		{"day": 3, "piece": "forwarding", "say": [
			["ned", "Rafi. Does anything still come for No. 9?"],
			["rafi", "Every month. Brown envelopes, the official kind. But it's redirected. Goes to Mr. Fairweather's."],
			["rafi", "Committee forwarding order, signed, stamped. He was very kind about it. Saves me a walk."]]},
	],
	"fairweather": [
		{"day": 1, "piece": "newsletter", "say": [
			["fairweather", "Ned Lark! Out for the constitutional! Lovely, lovely day."],
			["fairweather", "Friday's newsletter is a corker. The Linden Row Newsletter, typed by hand, the old way. Standards, Ned!"]]},
		{"day": 2, "piece": "fair_postcard", "say": [
			["ned", "Heard from Mr. Hollis?"],
			["fairweather", "Hollis! Sends his love from Saltby. A postcard every month, regular as rain."],
			["fairweather", "Sea air. Does wonders for a man. You should try it, Ned. Lots of air. Somewhere else."]]},
		{"day": 1, "after": ["pension"], "say": [
			["fairweather", "Ned! Still walking! Good for the knees, walking. Up to a point."],
			["fairweather", "Past that point, walking is mostly for nosy people. Ha! Lovely day."]]},
		{"day": 1, "after": ["typed"], "say": [
			["fairweather", "You've been at the bakery a lot. And at Mrs. Pell's. And at my noticeboard."],
			["fairweather", "It's a small Row, Ned. Small Rows need quiet neighbours. Lovely. Day."]]},
	],
	"bea": [
		{"day": 1, "piece": "queen", "say": [
			["bea", "Don't step on her. That's the Queen of No. 6."],
			["ned", "The cat?"],
			["bea", "She doesn't know she's a queen. That's the best kind."]]},
		{"day": 3, "say": [
			["bea", "I'm drawing everything that happens on the Row. Mum says nothing happens on the Row."],
			["bea", "So it's a very short book."]]},
		{"day": 5, "after": ["pension"], "piece": "carpet", "say": [
			["bea", "This one's old. I keep drawing it over so it doesn't wash off."],
			["bea", "A man in a straw hat, carrying a rolled-up carpet into No. 9's garden. In March. At night. I couldn't sleep."],
			["ned", "A straw hat."],
			["bea", "A boater. Mum says it's called a boater. Only one man on the Row wears one."]]},
	],
	"ruth": [
		{"day": 1, "after": ["never_went"], "piece": "ruth_pension", "say": [
			["ruth", "You're Ned? Mr. Okafor said you'd been asking about my brother."],
			["ruth", "Ruth. Ruth Hollis. I came back because nobody on this street will give me a straight answer."],
			["ruth", "His pension still goes out every month. I rang the office. Someone is collecting it, and it isn't Arthur."]]},
		{"day": 1, "after": ["buying"], "say": [
			["ruth", "The man from the Committee offered to buy No. 9 off me. \"Arthur would want it kept lovely,\" he said."],
			["ruth", "Arthur hated that word. He said it was what people say when they've stopped looking."]]},
		{"day": 1, "after": ["typed"], "say": [
			["ruth", "Arthur wrote to me every Christmas. By hand, in green ink, very badly."],
			["ruth", "Mr. Fairweather says he gets postcards. Arthur never typed a word in his life."]]},
		{"day": 1, "after": ["hedge"], "say": [
			["ruth", "I'm staying until somebody digs. I've brought a flask. I've brought two."],
			["ned", "I'll bring a third."]]},
	],
	"constance": [
		{"day": 1, "piece": "same_walk", "say": [
			["constance", "Same walk as you, Ned. Twice round the Row. Different speed."],
			["constance", "Pudding sets the speed. Pudding sets everything."]]},
		{"day": 3, "piece": "pudding", "say": [
			["constance", "Sorry, sorry. She always pulls to No. 9's back hedge. Every single day."],
			["constance", "Digs like she's found treasure. Mr. Fairweather put chicken wire down. She digs round it."]]},
	],
}

## Once a truth is known, people react the next time Ned talks to them (said once, before the day's line,
## so it never costs anyone their daily piece).
const REACTIONS := {
	"pell": {
		"never_went": [["pell", "You've got a look on you, Ned. The look people get when they've stopped believing a postcard."]],
		"typed": [["pell", "I'm not leaving, Ned. Tell whoever you like. Seventy-one years on this Row and I'm not leaving because of a sticky 'e'."]],
		"hedge": [["pell", "I saw Pudding digging. I've been watering the roses with my back to No. 9 for a week."]]},
	"okafor": {
		"pension": [["okafor", "£412? That's a lot of buns, Ned. That's... that's somebody's whole month."]],
		"typed": [["okafor", "My typewriter. My typewriter wrote those letters. I'm going to need a minute. Gerald, I'm going to need a minute."]]},
	"rafi": {
		"pension": [["rafi", "Brown envelopes, every month. I carried them. I carried them right to him and said thank you."], ["ned", "You weren't to know, Rafi."], ["rafi", "I'm a postman, Mr. Lark. Knowing where things go is the whole job."]],
		"buying": [["rafi", "Funny thing. Linden Row Homes Ltd. gets a lot of post. All to the same door."]]},
	"fairweather": {
		"never_went": [["fairweather", "You were at the bakery a long time, Ned. Bread's bad for you, you know. In quantity."]],
		"hedge": [["fairweather", "I see you've been round the back of No. 9. Private garden, Ned. Committee rules."], ["fairweather", "...Lovely day."]]},
	"bea": {
		"buying": [["bea", "Mum got a letter. She cried and then she laughed and then she put it in the bin and then she took it out of the bin."]],
		"hedge": [["bea", "I washed the carpet drawing off. Mum said I should. I drew it again on paper. Just in case someone asks."]]},
	"ruth": {
		"pension": [["ruth", "A donation. My brother's money, pinned to a noticeboard as a donation."]]},
	"constance": {
		"buying": [["constance", "He offered for No. 8 on Tuesday. \"Before prices drop,\" he said. Prices of what, I said. He just smiled."]],
		"hedge": [["constance", "Pudding's been right all along, hasn't she. She usually is. I should listen to her more."]]},
}

## Said when a person has nothing new today. Picked by how dark the Row has become (0 light .. 2 dark).
const FILLERS := {
	"pell": [["Lovely morning.", "The aphids are back. Aphids always come back.", "If you see Mr. Fairweather, tell him the roses are perfectly straight, thank you."], ["Still walking, Ned?", "I'd keep to the front of the houses, if I were you.", "I've started locking the side gate. I never used to lock anything."], ["Go home, Ned.", "...No. Keep walking. Someone should."]],
	"okafor": [["Bun's on the counter.", "Gerald says hello.", "Tried a seeded loaf. The Row didn't like it. Back to plain."], ["Bun's on the counter. I didn't bake today. I baked yesterday.", "Lot of people buying bread and not eating it lately."], ["No buns today.", "I keep thinking about that typewriter."]],
	"rafi": [["Nothing for you, Mr. Lark.", "Lovely day for a round.", "Seven years on this round and I've never once been rained on. Not natural, is it?"], ["Nothing for you. Plenty for Mr. Fairweather.", "Heavy bag today."], ["I've stopped delivering to No. 9.", "I just leave it at the gate. Feels wrong to go in."]],
	"fairweather": [["Lovely day, Ned!", "Have you read Friday's newsletter?", "Hedges trimmed to regulation, Ned? Ha! Only joking. Mostly."], ["Lovely day, Ned. Lovely.", "You do walk past my house a great deal."], ["Lovely day.", "Lovely, lovely, lovely day."]],
	"bea": [["I'm drawing the clouds.", "That one's a duck.", "I drew you. You're the one walking. You're always walking."], ["I'm drawing the windows.", "Some of them watch back."], ["I'm not drawing today.", "Mum says to stay in the front garden."]],
	"ruth": [["Still waiting for the Committee to ring me back.", "They won't, will they."], ["I've left four messages at the Hall.", "Mr. Fairweather is always \"just out\"."], ["I'm not going home without him.", "Whatever \"him\" turns out to mean."]],
	"constance": [["Twice round, Ned.", "Pudding says hello. With her whole body.", "We met a squirrel. It went badly for the squirrel's dignity."], ["Once round today.", "Pudding won't settle."], ["We're not walking past No. 9 any more.", "Pudding won't. So I won't."]],
}

## What Ned sees at each spot (day and darkness decide).
const SPOT_LINES := {
	"board": [
		{"day": 2, "piece": "donation", "say": [["ned", "Committee accounts, pinned with four drawing pins. \"Anonymous donation, £412.\" March. April. May. Every month since March."], ["ned", "Generous anonymous person."]]},
		{"day": 4, "after": ["pension"], "piece": "homes_ltd", "say": [["ned", "A new notice. \"Linden Row Homes Ltd. has kindly bought Nos. 4, 7 and 11, to keep the Row lovely.\""], ["ned", "Small print: Director, G. Fairweather."]]},
	],
	"no9": [
		{"day": 1, "say": [["ned", "No. 9. Curtains half open. Same as yesterday. Same as always."]]},
		{"day": 2, "say": [["ned", "The calendar inside is still on March. A dentist's appointment, circled. The 14th."]]},
		{"day": 3, "after": ["never_went"], "say": [["ned", "A cup on the windowsill. A tea bag still in it, gone to leather."], ["ned", "You don't leave a tea bag in a cup when you move to your sister's."]]},
	],
	"bench": [
		{"day": 1, "piece": "pond", "say": [["ned", "The bench. The pond. Seven ducks. Always seven."], ["ned", "Is it the same seven?"]]},
	],
	"hedge": [],
}
const SPOT_FILLERS := {
	"board": [["Bring-and-buy sale. Lost cat (found). Newsletter on Friday."], ["The notices are pinned very straight. Someone measures."], ["Someone has taken down the accounts."]],
	"no9": [["Curtains half open. Nobody home."], ["Curtains half open. The dust on the sill has no fingerprints."], ["The curtains have been pulled shut. Since yesterday."]],
	"bench": [["Seven ducks."], ["Six ducks. No. Seven. One was behind the reeds."], ["Seven ducks. They all face No. 9."]],
}

## Ned's diary line for each morning, by darkness (0..5 truths known).
const MORNINGS := [
	"Knees say walk. Doctor says walk. So: left out of the gate, past the roses, past the bakery, to the pond and back. Same as always.",
	"Same walk. Same roses. But I keep thinking about Mr. Hollis's curtains.",
	"Slept badly. Walked anyway. The Row looks smaller from the inside.",
	"The pink in the sky looks painted on this morning. Like someone keeps touching it up.",
	"I used to like this walk because nothing happened on it.",
	"Last walk, I think. One way or another.",
]

## The two ways a walk ends (offered at the hedge once every truth is known).
const ENDINGS := {
	"tell": {"stamp": "THE ONE WHO KNEW", "lines": [
		"Ned wrote it all down in his best handwriting, every piece, every thread, and posted it to the police station in town. Not to the Committee.",
		"By Tuesday there was tape across No. 9's garden. Mr. Hollis was found, and his sister came to take him home properly.",
		"The Abaras sent a card. Mr. Okafor got his typewriter back and threw it in the canal. Mrs. Pell let the roses go wild.",
		"Ned still walks every day. The colours came back. Not pastel. Just true."]},
	"pin": {"stamp": "LINDEN ROW KNOWS", "lines": [
		"Ned took the Committee's drawing pins and put every piece on the noticeboard, string and all, in his best handwriting.",
		"Mrs. Pell read it first. Then Mr. Okafor, then Rafi, then Constance, then Pudding, who sniffed it. Bea copied it all in chalk, very large, outside the Hall.",
		"By evening the whole Row was standing at No. 9's back hedge, and somebody had called the police, and nobody was saying \"lovely day\".",
		"Mr. Fairweather's boater was found on the bench by the pond. The seven ducks had no comment. The colours came back, all at once, and stayed."]},
	"walk": {"stamp": "JUST A WALK", "lines": [
		"Ned put the notebook in a drawer, under the good tea towels.",
		"The next morning the sky was pink again. It was very pink. It stayed very pink.",
		"Mr. Fairweather waved from the noticeboard. \"Lovely day, Ned!\"",
		"It was a lovely day. Ned made sure of it, every day after."]},
}

## Ned's passing thoughts, once a walk each, by how dark the Row is (0 light .. 2 dark).
const THOUGHTS := [
	{"x": 600.0, "say": ["Roses. Red, pink, red, pink.", "Mrs. Pell watches the street more than the roses.", "Even the roses look like they're listening."]},
	{"x": 1010.0, "say": ["No. 4. Quiet since the Abaras left.", "No. 4. Who leaves a house that fast?", "No. 4. Bought cheap. Sold cheaper."]},
	{"x": 1300.0, "say": ["Smell of bread. Same as always.", "Smell of bread. Somehow less of it.", "The bakery smells of nothing today."]},
	{"x": 1600.0, "say": ["The noticeboard. Pinned very straight.", "Someone reads this board as closely as I do.", "I can feel the noticeboard looking back."]},
	{"x": 2860.0, "say": ["No. 9. Curtains half open.", "No. 9. Nobody's been in since March.", "Keep walking, Ned. Keep walking."]},
	{"x": 3150.0, "say": ["Seven ducks. Lovely.", "Seven ducks. Always seven.", "The ducks have stopped quacking."]},
]

## Ned's mutters when two pieces don't tie together.
const WRONG := [
	"Those two don't touch.", "I'm seeing shapes in clouds.", "Hm. No. That's just the Row being the Row.",
	"Bread and ducks. No.", "If I squint, maybe. I won't squint.", "The string won't hold that."]


## Something different on the Row each day (a turn, not a date). Day 1 is meant to be boring.
const EVENTS := {
	2: {"x": 870.0, "name": "A balloon in the tree", "verb": "Look", "kind": "balloon",
		"say": [["ned", "A red balloon caught in the tree. Somebody's birthday."], ["ned", "Somebody's not-birthday, now. It'll be there for weeks."]]},
	3: {"x": 760.0, "name": "A flyer on the lamppost", "verb": "Read", "kind": "flyer", "piece": "marmalade",
		"say": [["ned", "LOST: Marmalade. Ginger. Answers to nothing."], ["ned", "Bea's Queen of No. 6 is black. So not her. Probably not anything."]]},
	4: {"x": 1010.0, "name": "A van outside No. 4", "verb": "Look", "kind": "van",
		"say": [["ned", "A white van: LINDEN ROW HOMES LTD. Two men carry the Abaras' piano out of No. 4."], ["ned", "Nobody plays it on the way out. You'd think somebody would."]]},
	5: {"x": 1660.0, "name": "A banner on the Hall", "verb": "Read", "kind": "banner",
		"say": [["ned", "A new banner on the Hall: LINDEN ROW, LOVELIEST ROW SEVEN YEARS RUNNING."], ["ned", "Seven years. Seven ducks. I've started counting everything."]]},
	6: {"x": 2170.0, "name": "A skip outside No. 7", "verb": "Look", "kind": "skip",
		"say": [["ned", "A skip outside No. 7. Somebody's whole kitchen is in it."], ["ned", "On top, a shoebox of letters. All typed. I don't need to read them. I read one anyway."]]},
	7: {"x": 2940.0, "name": "Smoke behind No. 9", "verb": "Look", "kind": "smoke",
		"say": [["ned", "Smoke from behind No. 9. Someone's burning paper."], ["ned", "It smells of envelopes. Brown ones. The official kind."]]},
}


static func present(id: String, truths: Array) -> bool:
	var need: String = PEOPLE[id].get("after", "")
	return need == "" or truths.has(need)


## Name and verb for anything Ned can walk up to (a person, a spot or the day's event).
static func label(id: String, day: int) -> Dictionary:
	if PEOPLE.has(id):
		return {"name": PEOPLE[id].name, "verb": "talk to"}
	if id == "event":
		var e: Dictionary = EVENTS.get(day, {})
		return {"name": e.get("name", ""), "verb": e.get("verb", "Look")}
	return {"name": SPOTS[id].name, "verb": SPOTS[id].verb}


static func person_x(id: String, day: int, truths := 0) -> float:
	if id == "fairweather" and truths >= 4:
		return 2650.0  # he has started standing by No. 9, watching who walks past
	if id == "rafi":
		return RAFI_X[(day - 1) % RAFI_X.size()]
	return PEOPLE[id].x


static func truth(id: String) -> Dictionary:
	for t in TRUTHS:
		if t.id == id:
			return t
	return {}
