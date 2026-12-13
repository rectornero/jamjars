extends RefCounted
## Nights that move her story (Nero 9 Dec 00:13, "implement all", idea 4): each night together opens the next chapter of
## her own story, so the ten nights become an arc. Chapter k unlocks after night k and plays once, at the start of the
## next date with her (after her hello). One chapter an evening at most; a chapter missed is simply next time's.
## Only Aria, Delia, Clem and Mara for now (Nero's directive). Warm, light, nothing heavy; Delia's grief is not reopened.
##
## API: Arcs.steps(save, id) -> Array (the next unlocked chapter, marked as seen) or [];  Arcs.count(id) -> int
## Save key "arc_seen": {id: chapters played}.

const N := preload("res://scripts/needs.gd")

const TITLES := {"aria": "A day off, in writing", "delia": "Let it ring", "clem": "The little sign", "mara": "Two straight lines", "charlotte": "Small, on purpose"}

const ARCS := {
	"aria": [
		{"t": "A postcard", "s": [
			["n", "A postcard is waiting at the front desk. Aria reads it three times, then holds it out to you as if it might bite."],
			["s", "flustered", "'Coming Thursday. Don't plan anything. Love.' It's my sister. She knows I'll plan everything. She's doing it on purpose."]]},
		{"t": "The itinerary", "s": [
			["n", "Aria has a clipboard. On the clipboard is a plan for her sister's visit. It is fourteen items long and has a contingency column."],
			["s", "neutral", "Item nine is 'unplanned fun'. I gave it forty minutes. Is forty minutes enough? Be honest."],
			["y", "Cross out thirteen of them."],
			["s", "flustered", "Thirteen?! ...Which thirteen. No, don't tell me. Hold my pencil hand. I'm going in."]]},
		{"t": "Thursday", "s": [
			["n", "Her sister arrives in a sun hat and sandals, carrying nothing but a paper bag of oranges. She looks at Aria, then at you, for a very long time."],
			["s", "bright", "This is {name}. They're... we're... I have a clipboard about this somewhere."],
			["n", "Her sister hands you an orange, very seriously, like a treaty seal. Then she says one word: 'Finally.'"]]},
		{"t": "The clipboard goes missing", "s": [
			["n", "Her sister catches your eye at breakfast and nods at the clipboard. You both know what has to happen."],
			["n", "By lunch it is under a pile of beach towels. Aria searches for it twice, then stops, and stands in the sun with empty hands."],
			["s", "neutral", "I don't know what to do with my hands. ...I'm going to put one in yours. That's a plan. That's allowed."]]},
		{"t": "A whole day", "s": [
			["s", "bright", "I found the clipboard. Under the towels. Where you two put it."],
			["n", "She isn't angry. She is laughing so hard she has to sit down on the boardwalk."],
			["s", "flustered", "I had a whole day off. A whole one. Nothing fell down. I want to do it again. Is that greedy? Say it isn't greedy."]]},
		{"t": "The top bunk", "s": [
			["n", "Her sister leaves on the morning ferry. On the pier she hugs Aria, then you, and whispers so only you can hear."],
			["n", "'When we were little she wrote treaties for everything. She never wrote one for herself. Make her.'"],
			["s", "neutral", "What did she say? ...You're smiling. That's a classified smile. I know that smile. I invented that smile."]]},
		{"t": "Clause one", "s": [
			["n", "A fresh sheet of paper on the window seat. At the top, in her best hand: A TREATY BETWEEN ARIA AND HER EVENINGS."],
			["s", "flustered", "Clause one. The hostess may be welcomed. By one person. Who has been specified. Don't read clause two yet, it's not finished."]]},
		{"t": "A letter from the Hall", "s": [
			["n", "A letter from the Hall: everything is running fine. The banners are up. The barley is hot. Nobody has cried."],
			["s", "neutral", "They're fine without me. I'm happy. I'm so happy. ...Why am I a little bit hurt? That's silly."],
			["y", "It's not silly. You built something that keeps going."],
			["s", "bright", "...I did, didn't I. It keeps going. So can I. Somewhere else for a bit."]]},
		{"t": "Closed on Sundays", "s": [
			["n", "She is painting a small sign at the window seat, tongue between her teeth. It says CLOSED SUNDAYS."],
			["s", "flustered", "For when I go back. The Hall can have six days. Sunday is mine. And whoever I choose. I've chosen. In case that wasn't clear."]]},
		{"t": "Signed", "s": [
			["n", "The treaty is finished. She reads it to you in her front-desk voice, every clause, every sub-clause, until she reaches the last line."],
			["s", "flustered", "The last clause is blank. It's yours. You write whatever you want. I'll sign it without reading it. That's the bravest thing I've ever done."],
			["n", "You write something. She signs it. She doesn't read it. She keeps her word, for almost a whole minute."]]},
	],
	"delia": [
		{"t": "Fourteen pages", "s": [
			["n", "A thick envelope from Sonnet. Fourteen pages from her apprentices. Page one says: Everything is fine."],
			["s", "neutral", "Pages two to fourteen say it isn't. The low E is tired. It's Tuesday. Of course it's tired. It's always tired on Tuesdays."]]},
		{"t": "Instructions", "s": [
			["n", "Delia has written a reply. It is eleven pages of instructions, numbered, with diagrams of forks."],
			["s", "flustered", "Too long? It's too long. They'll read it in a panic and strike the wrong fork. What would you write?"],
			["y", "One line."],
			["s", "neutral", "...One line. Strike, listen, let it ring. That's what I'd tell them if I were standing there. Fine. One line."]]},
		{"t": "Let it be tired", "s": [
			["n", "In the end the reply is four words, in her neatest hand: LET IT BE TIRED."],
			["s", "neutral", "Those were my father's words in the hall log. I used to cross them out and write FIX IT. ...I think he was right. Don't tell anyone."],
			["n", "She seals the envelope and lets you post it, because she isn't sure she could let go of it herself."]]},
		{"t": "Checking the post", "s": [
			["n", "No reply for days. Delia checks the post at the front desk twice every morning, and once more, casually, on the way past."],
			["s", "flustered", "I'm not waiting. I'm passing. Very often. ...Take me to the fork stall at the market. Distract me. Please."]]},
		{"t": "A shell from Sonnet", "s": [
			["n", "The reply is a speaking shell. Delia holds it to her ear, then to yours: two hundred forks, and under them a low E, tired, and lovely."],
			["s", "bright", "They let it be tired. Listen to it. It's never sounded so... comfortable. They did that without me. I'm so proud I could cry. I might."]]},
		{"t": "Listening without fixing", "s": [
			["n", "She sits beside you at the window bunk and closes her eyes."],
			["s", "neutral", "I'm practising listening to something without fixing it. I chose you. You're very slightly flat when you sigh. I'm not fixing it."],
			["s", "flustered", "...I like it flat. I'm keeping it. That's not practice, that's just true."]]},
		{"t": "The little brass fork", "s": [
			["n", "She has spent all afternoon with the little brass fork and a very fine file. When she strikes it, it hums a note you somehow know."],
			["s", "flustered", "It's your note. The one you hum when you think nobody's listening. I was listening. It's for you. Keep it near your bed."]]},
		{"t": "A quarter-tone higher", "s": [
			["n", "At breakfast the crew is puzzled: the Contrary's hull hums a quarter-tone higher than it has all year. Nobody touched it."],
			["s", "bright", "I didn't do it. I promise. The crew says the ship's happy. ...I think the ship heard about us. Ships talk."]]},
		{"t": "Tuesdays", "s": [
			["n", "Delia has drawn a calendar for when she goes home. Every Tuesday is circled."],
			["s", "neutral", "On Tuesdays the low E rests. So do I. The apprentices can have the hall. I'll be in the garden, or wherever you are. Both, ideally."]]},
		{"t": "The first one I didn't check", "s": [
			["n", "Dawn on the dock. Delia strikes her oldest fork and lets it ring out over the water, all the way to nothing."],
			["s", "flustered", "That's the first note in my whole life I didn't check. I just let it go. ...It was perfect. I think. I didn't check."]]},
	],
	"clem": [
		{"t": "For let", "s": [
			["n", "At the far end of the boardwalk there's a shuttered beach shack with a FOR LET card in the window. Clem walks past it three times and says nothing."],
			["s", "neutral", "What? I'm looking at the sea. The sea's behind it. Partly. ...Fine. I'm looking at the shack."]]},
		{"t": "What the sign says", "s": [
			["s", "flustered", "Everybody has a small dream. Mine's a bar. Little one. Little sign. Somewhere nobody forecasts anything."],
			["y", "What does the sign say?"],
			["s", "neutral", "Haven't decided. Can't put a name on a sign till you know you're staying. ...That's a joke. Mostly."]]},
		{"t": "A sun on the seal", "s": [
			["n", "A letter is waiting behind the bar, sealed with a small silver sun. Clem doesn't open it. She puts it under an upturned glass, like a spider."],
			["s", "neutral", "The Constellation. 'One more job.' It's always one more. I'll read it later. I'll read it never. I'll read it later."]]},
		{"t": "Everybody's somebody", "s": [
			["n", "Late, after closing, she reads the letter at last, then folds it very small."],
			["s", "neutral", "Ten years of being whoever the room needed. Barkeep, gossip, cousin, stranger. I was good at it. I'm tired of being good at it."],
			["s", "flustered", "With you I'm just... me. It's terrifying. Don't let me stop."]]},
		{"t": "Same thing, said early", "s": [
			["n", "Her reply to the Constellation is one line, chalked on a slate and photographed for the post: RETIRED. SAME THING, SAID EARLY."],
			["s", "bright", "They'll hate it. Laura will frame it. I'm going to have a drink about it. Barkeep's tax. You can have half."]]},
		{"t": "Practice prices", "s": [
			["n", "She has a slate on the bar of the shack's empty window, chalked with prices for a bar that doesn't exist yet."],
			["s", "bright", "Practice. First customer gets the house special. That's you. The house special is whatever you want, and also it's free, and also I'm blushing, don't look."]]},
		{"t": "One night only", "s": [
			["n", "The shack is only for let for the whole season. Clem rents it for a single night."],
			["s", "neutral", "Pop-up bar. Crew only. One night. If it's a disaster, it never happened. If it's not... we'll see. Help me carry the chairs?"]]},
		{"t": "The pop-up", "s": [
			["n", "The whole crew comes. Somebody brings a guitar. Laura sits at the end of the bar and frowns exactly the same way she always has."],
			["s", "bright", "Look at them. All in my bar. My bar! Little one! ...You're behind the counter with me. That's staff. That's not a guest. Get used to it."]]},
		{"t": "The little sign", "s": [
			["n", "She paints a little sign at last and hangs it on the shack for one evening. It has no name on it, only a line:"],
			["n", "NO FORECASTS. JUST TONIGHT."],
			["s", "flustered", "When I know where I'm staying, I'll name it. ...I think I know. I'm not saying it out loud. It'd be a jinx. Kiss me instead."]]},
		{"t": "The end of the joke", "s": [
			["s", "neutral", "You know the forecaster joke I never finish? 'A forecaster walks into a bar...' Everybody waits for the end."],
			["s", "flustered", "Here's the end. Only you get it. '...and for once, nobody asked her about tomorrow.'"],
			["n", "She looks at you to see if it's funny. It isn't, quite. It's better than funny. You tell her so, and she hides her face in your shoulder."]]},
	],
	"mara": [
		{"t": "Underline twice", "s": [
			["n", "A letter from Nadir. Two lines, perfectly straight. Mara reads them out at full volume."],
			["s", "bright", "'Who is {name}? Underline twice if serious.' TWICE! He wants TWICE! How many times do I underline?! There's no rule for this!"]]},
		{"t": "The reply", "s": [
			["n", "She has torn up four replies. The fifth is one word, underlined so hard the pen has gone through the paper."],
			["s", "flustered", "It says 'Yes.' It's underlined twice. Three times. The third one was an accident. ...It wasn't an accident."]]},
		{"t": "The strongman bell", "s": [
			["n", "There's a strongman bell at the Lantern Market. Mara looks at it, then at you, then at it."],
			["s", "neutral", "I want to ring it. I also want to stand here holding your hand. I can't do both. My arms are needed for both."],
			["y", "Go on. I'll be right here."],
			["s", "bright", "...You'll be RIGHT HERE. Okay! Okay!! Hold my ribbon! I mean, hold my— I'll win you a ribbon!"]]},
		{"t": "One line", "s": [
			["n", "Nadir again. 'Is {name} kind to you? One line.'"],
			["s", "flustered", "One line! I wrote a page. Both sides. In very small writing. He's going to underline the whole thing. I hope he does."]]},
		{"t": "Twenty-one minutes", "s": [
			["n", "The bench at the top of the cliff path. Mara sits. Mara stays sitting. You count, quietly, so she doesn't have to."],
			["s", "neutral", "...Twenty-one. A new record. It's not even hard with you. It's like the noise in me sits down too."]]},
		{"t": "Gerald the Fourth", "s": [
			["n", "On the beach she has built a sandbag out of actual sand. It has a face. It is called Gerald the Fourth."],
			["s", "neutral", "Nadir's out there with the hero's lot. Every letter I think: what if this is the last one. I hit Gerald when I think it."],
			["s", "flustered", "I didn't hit him today. I told you instead. That's better, right? Say that's better."]]},
		{"t": "Passing by", "s": [
			["s", "bright", "NADIR'S COMING! The hero's lot is passing the resort! One evening! He wants to meet you! He wants to meet YOU!"],
			["s", "flustered", "Wear something nice. Wear something normal. Wear what you're wearing. No, that. Yes. Help."]]},
		{"t": "Nadir", "s": [
			["n", "Nadir is tall and quiet and writes in a small notebook. He shakes your hand, and looks at your hands first, the way Mara does."],
			["n", "Mara talks for the whole evening. Nadir listens for the whole evening. Twice he writes something down and underlines it."],
			["s", "flustered", "What did he write? You saw. Did you see? I'll ask him. I won't ask him. I'll ask you later."]]},
		{"t": "A note on the pillow", "s": [
			["n", "Nadir leaves on the morning ferry. On Mara's pillow: a note in his straight hand. Two lines, underlined."],
			["n", "'She is still. Thank you.'"],
			["s", "flustered", "He's never written thank you. Not once. Not to anybody. ...I'm going to cry very loudly now. Then I'm going to laugh. Stay for both."]]},
		{"t": "The last line on THE LIST", "s": [
			["n", "THE LIST lies open on the bench. At the very bottom, a new line in her biggest letters: STAY STILL WITH {name}. FOREVER. UNDERLINED."],
			["s", "neutral", "Can I kiss you? I'm asking first. I always ask first. That's my rule. That one stays."]]},
	],
	"charlotte": [   # Nero 10 Dec 18:55: Charlotte joins the four. The academy letter, answered on her own terms.
		{"t": "A bookmark", "s": [
			["n", "The letter with the silver sun seal is still in Charlotte's pocket. She has been using it as a bookmark."],
			["s", "flustered", "I haven't answered it. I'm thinking. Thinking is an answer. A slow one. Don't look at the bookmark."]]},
		{"t": "One candle", "s": [
			["n", "At the Lantern Market the candle-seller has a single wick that won't take. She holds out the lantern to Charlotte, because everyone knows who the witch is."],
			["s", "neutral", "If I light that, her whole stall goes up. If I don't, I'm the witch who won't light a candle. Both are bad. One is on fire."],
			["y", "I'll hold the lantern. You just breathe."],
			["n", "She breathes. A spark the size of a seed jumps to the wick and sits there, small and yellow and completely ordinary."],
			["s", "bright", "It's a candle. I lit a candle. Don't clap. ...You can clap a bit."]]},
		{"t": "The jar", "s": [
			["n", "A jam jar on her windowsill, with a paper label in her blocky writing: MISTAKES, NICE ONES."],
			["s", "neutral", "First one in is the galley curtains. Second is the toaster. The toaster deserved it, but it goes in anyway. Fair is fair."],
			["s", "flustered", "Your turn. Give me one of yours. No, a real one. I'm not the only one with a jar now."]]},
		{"t": "Not looking", "s": [
			["n", "You make her laugh at something silly on the boardwalk. While she laughs, a small flame sits in her palm and stays there for a count of ten."],
			["s", "flustered", "Don't tell me. I felt it. If you tell me, I'll look at it, and if I look at it, it'll go out."],
			["s", "neutral", "...It works when I'm not watching myself. That's a terrible lesson to learn on holiday."]]},
		{"t": "A perfect coat", "s": [
			["n", "Prince Friedrich comes through the resort on his way somewhere important, in a coat with no creases at all. He bows to Charlotte, then, after a moment, to you."],
			["n", "Charlotte stands up very straight. Then she takes your hand in front of him, and keeps it."],
			["s", "neutral", "He said I looked well. I looked happy. There's a difference, and he heard it. Hmph."]]},
		{"t": "Lesson one", "s": [
			["n", "She has written a lesson on the back of a menu. Lesson one: being bad at it first is allowed."],
			["s", "neutral", "You're my first student. Sit. Hold out your hand. Now fail at something, nicely."],
			["y", "I'm failing at sitting still."],
			["s", "bright", "Excellent. Full marks. ...That was the whole lesson. I'll make it longer when I'm a real teacher."]]},
		{"t": "Her own answer", "s": [
			["n", "The reply to the academy is one page. She reads it to you on the pier before she seals it."],
			["s", "neutral", "One summer term. Small flames, nice mistakes, a jar on every desk. Then I come home. To the ship. That's in writing now."],
			["s", "flustered", "Witches don't underline. We singe. ...I singed it a bit. On purpose. Mostly."]]},
		{"t": "A flame in a cup", "s": [
			["n", "On the terrace after dark she makes a flame the size of a teacup, the one Friedrich makes while talking about the weather. She doesn't look at it. She looks at you."],
			["s", "neutral", "Hold out your hands. It's warm, not hot. I'm keeping it that way. For you I can keep it that way."]]},
		{"t": "Two notches", "s": [
			["n", "Her giant match has two new notches near the handle, cut neat and small."],
			["s", "neutral", "One for every time it went right. I'm not shrinking the match. It's still my size. It just keeps count now."],
			["s", "flustered", "The second notch is yours. Don't make a face. ...Fine. Make the face. I like the face."]]},
		{"t": "Still lit", "s": [
			["n", "The last lantern on the pier has gone out. Charlotte lights it again: one small, steady flame, and it stays."],
			["s", "neutral", "Don't make it a big moment. It's a lantern."],
			["s", "flustered", "...It's a big moment. Stand here with me until it's a normal one. That might take a while. I'm fine with a while."]]},
	],
}


static func count(id: String) -> int:
	return (ARCS.get(id, []) as Array).size()


## The next chapter she has unlocked (one per night together), marked as seen, or [] if none waits.
static func steps(save: Dictionary, id: String) -> Array:
	var arc: Array = ARCS.get(id, [])
	if arc.is_empty():
		return []
	if not (save.get("arc_seen") is Dictionary):
		save["arc_seen"] = {}
	var seen := int(save.arc_seen.get(id, 0))
	if seen >= arc.size() or N.nights(save, id) <= seen:
		return []
	var ch: Dictionary = arc[seen]
	save.arc_seen[id] = seen + 1
	var out: Array = [["n", "%s · chapter %d: %s" % [TITLES[id], seen + 1, ch.t]]]
	out.append_array((ch.s as Array).duplicate(true))
	return out
