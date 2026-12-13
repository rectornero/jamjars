extends RefCounted
## Your guest card: all the words. The questions (seven short pages, 40 in all) and the personal lines the dates and
## the crew say back to you. Logic and the screen: scripts/features/profile.gd. Wiring: DECISIONS.md, "v1.4 guest card and resort".
##
## Questions follow the shape the crew evenings already use (scripts/place/data.gd QUESTIONS):
##   choice: {"q": text, "a": [[id, what you say, echo], ...]}   echo reads after "you" ("you packed one bag...")
##   text:   {"q": text, "kind": "text", "hint": placeholder, "max": letters, "fallback": used by Profile.fill when blank}
## Three questions are borrowed whole from the crew evenings (FROM_PLACE), so their ids are that mode's tags
## (lazy / plan / kind / bold), and a renamed answer there fails tests/profile_test.gd.
##
## Lines: {"key", "q", "is": [answer ids] (left out: any non-blank text answer), "at", "mood", "t"}
##   at: "date" (any date evening; "min" = earliest route step), "night" (before a night conversation),
##       "gift" (after a gift), "ending" (a story ending or the morning after a Stay)
##   t may use {name}, {fav_food}, {nickname}, {place_missed} and the pronoun tokens ({they}, {them}, {their}, ...).
## Nothing heavy is asked: no health, no family trouble, no history. A small fear is a spider or being late.

const PAGES := [
	{"id": "about", "title": "About you", "short": "About you", "intro": "The resort desk would like to know who's checking in. Answer what you like; the rest can wait.",
		"qs": ["pronouns", "nickname", "place_missed", "morning", "pack", "compliment", "first_thing"]},
	{"id": "food", "title": "Food and comfort", "short": "Food", "intro": "The kitchen asks so it can spoil you. Nobody will judge the answers. Clem may score them.",
		"qs": ["fav_food", "drink", "taste", "bread", "kitchen", "blanket"]},
	{"id": "sea", "title": "The sea and the springs", "short": "Sea and springs", "intro": "A beach, three hot pools and a pier with a boat on it. Tell the desk how you take your water.",
		"qs": ["water", "springs", "beach", "sun", "boat", "rain"]},
	{"id": "laugh", "title": "What makes you laugh", "short": "Laughing", "intro": "Clem asked for this page to be added. She says it's for research.",
		"qs": ["laugh", "joke_role", "animal", "games", "tease"]},
	{"id": "care", "title": "How you like to be cared for", "short": "Being cared for", "intro": "Everyone aboard looks after somebody. This page tells them how to look after you.",
		"qs": ["care", "gift", "tired", "praise", "touch", "plans"]},
	{"id": "small", "title": "Small fears and small joys", "short": "Small things", "intro": "Only the little ones. Nothing here goes in anyone's report, except possibly Laura's.",
		"qs": ["small_fear", "small_joy", "sound", "keepsake", "lost"]},
	{"id": "wish", "title": "A secret wish", "short": "A secret wish", "intro": "The last page. Write small: the crew are nosy, but kind.",
		"qs": ["wish", "stars", "postcard", "last_night", "wish_words"]},
]

## Q4 (13 Dec, preview of the recommended option): on a new game only this page opens. The card's other questions
## wait in the Ship's Log (the full seven pages still open from there). These six feed most of the personal lines.
const START := {"id": "start", "title": "Checking in", "short": "Checking in",
	"intro": "Six quick ones so the desk gets you right. The rest of the card waits in your Ship's Log, for whenever you like.",
	"qs": ["pronouns", "nickname", "fav_food", "place_missed", "first_thing", "sound"]}

## Borrowed from the crew evenings (scripts/place/data.gd QUESTIONS), with the question reworded for the card.
const FROM_PLACE := {
	"morning": "Are you a morning person, on holiday?",
	"drink": "Barley or chamomile, at breakfast?",
	"laugh": "What always makes you laugh?",
}

const PRONOUNS := {
	"she": {"they": "she", "them": "her", "their": "her", "theirs": "hers", "themself": "herself", "they're": "she's", "they've": "she's", "are": "is", "were": "was", "have": "has", "s": "s"},
	"he": {"they": "he", "them": "him", "their": "his", "theirs": "his", "themself": "himself", "they're": "he's", "they've": "he's", "are": "is", "were": "was", "have": "has", "s": "s"},
	"they": {"they": "they", "them": "them", "their": "their", "theirs": "theirs", "themself": "themself", "they're": "they're", "they've": "they've", "are": "are", "were": "were", "have": "have", "s": ""},
}

const QUESTIONS := {
	# --- About you
	"pronouns": {"q": "How should the crew refer to you?", "a": [
		["she", "She / her", "go by she/her"],
		["he", "He / him", "go by he/him"],
		["they", "They / them", "go by they/them"]]},
	"nickname": {"q": "A nickname you'd answer to, if someone fond of you used it", "kind": "text", "hint": "Sunny, Skipper, Bean...", "max": 16, "fallback": ""},
	"place_missed": {"q": "A place you miss while you're away", "kind": "text", "hint": "Gran's kitchen, the old pier, my window seat...", "max": 28, "fallback": "home"},
	"pack": {"q": "How did you pack for this holiday?", "a": [
		["everything", "Everything. Twice. Just in case.", "packed for every possible weather"],
		["light", "One bag. Rolled, not folded.", "packed one bag, rolled, not folded"],
		["forgot", "I've definitely forgotten something.", "have definitely forgotten something"],
		["borrow", "I'll borrow. People love lending.", "planned to borrow everything"]]},
	"compliment": {"q": "Which compliment would make your whole day?", "a": [
		["kind", "\"You're kind.\"", "like being told you're kind"],
		["clever", "\"That was clever.\"", "like being told that was clever"],
		["funny", "\"You're so funny.\"", "like being told you're funny"],
		["brave", "\"That was brave.\"", "like being told that was brave"]]},
	"first_thing": {"q": "The first thing you did when you got to the resort?", "a": [
		["unpack", "Unpacked. Every drawer.", "unpacked every drawer on the first day"],
		["water", "Straight down to the water.", "went straight down to the water"],
		["nap", "Lay on the bed 'for a second'. Woke up at dinner.", "lay down for a second and woke up at dinner"],
		["explore", "Walked every path to see where it went.", "walked every path to see where it went"]]},
	# --- Food and comfort
	"fav_food": {"q": "Your favourite food: the one that fixes things", "kind": "text", "hint": "Pea soup, plum cake, chips on a pier...", "max": 28, "fallback": "something warm"},
	"taste": {"q": "Sweet, salty or spicy?", "a": [
		["sweet", "Sweet. Pudding first.", "eat pudding first"],
		["salty", "Salty. Chips, pretzels, sea air.", "like everything salty"],
		["spicy", "Spicy enough to make me sweat.", "like food spicy enough to make you sweat"],
		["all", "Yes.", "said yes to sweet, salty and spicy"]]},
	"bread": {"q": "Which bit of the loaf is yours?", "a": [
		["crust", "The crust. The crunchy end.", "want the crust, the crunchy end"],
		["middle", "The soft middle.", "want the soft middle of the loaf"],
		["toast", "Whatever's toasted.", "like whatever's toasted"],
		["jam", "I'm only here for the jam.", "are only there for the jam"]]},
	"kitchen": {"q": "In someone else's kitchen, you're the one who...", "a": [
		["cook", "Cooks. Hand me the spoon.", "take over the cooking"],
		["wash", "Washes up without being asked.", "wash up without being asked"],
		["taste", "Tastes things. For quality.", "taste things, for quality"],
		["critic", "Sits on the counter and gives notes.", "sit on the counter and give notes"]]},
	"blanket": {"q": "How many blankets?", "a": [
		["one", "One. Tucked in at the corners.", "like one blanket, tucked in"],
		["pile", "All of them. A nest.", "build a nest of every blanket"],
		["kick", "I kick them off by midnight.", "kick the blankets off by midnight"],
		["steal", "Mine, then yours.", "take your blanket, then everyone else's"]]},
	# --- The sea and the springs
	"water": {"q": "The sea is right there. You...", "a": [
		["dive", "Dive straight in.", "dive straight in"],
		["toe", "Toe first, then a long negotiation.", "go in toe first, after a long negotiation"],
		["float", "Float on my back and think about nothing.", "float on your back and think about nothing"],
		["towel", "Stay on the towel with a book and guard the bags.", "stay on the towel and guard the bags"]]},
	"springs": {"q": "Which hot pool?", "a": [
		["hottest", "The hottest one. I want to be soup.", "take the hottest pool"],
		["warm", "The warm one, for hours.", "sit in the warm pool for hours"],
		["cool", "The cool one. I'm not a dumpling.", "take the cool pool"],
		["feet", "Feet only, sitting on the edge.", "sit on the edge with your feet in"]]},
	"beach": {"q": "On the sand you'd rather...", "a": [
		["shells", "Collect shells.", "collect shells"],
		["skip", "Skip stones.", "skip stones"],
		["castle", "Build a sandcastle with a moat.", "build sandcastles with moats"],
		["nap", "Nap with my hat over my face.", "nap on the sand with your hat over your face"]]},
	"sun": {"q": "Sunrise or sunset?", "a": [
		["rise", "Sunrise. The beach to myself.", "like sunrise with the beach to yourself"],
		["set", "Sunset. With everyone.", "like sunset with everyone"],
		["moons", "Neither. Moonrise, both moons.", "wait up for the two moons"],
		["either", "Whichever one I'm awake for.", "take whichever one you're awake for"]]},
	"boat": {"q": "A rowing boat out on the bay. You...", "a": [
		["row", "Row.", "row"],
		["steer", "Steer and give directions.", "steer and give directions"],
		["trail", "Trail a hand in the water.", "trail a hand in the water"],
		["snacks", "Bring the snacks.", "bring the snacks"]]},
	"rain": {"q": "Rain at the resort. Where are you?", "a": [
		["springs", "In the hot pool anyway. Rain on my head, warm everywhere else.", "sit in the hot pool in the rain"],
		["window", "At a window seat with something hot.", "take a window seat in the rain"],
		["puddles", "Out in it. Puddles are free.", "jump in puddles"],
		["nap", "Asleep. Rain is for naps.", "sleep through the rain"]]},
	# --- What makes you laugh ("laugh" is borrowed from the crew evenings)
	"joke_role": {"q": "When a joke goes round the table, you're the one who...", "a": [
		["teller", "Tells it.", "tell the jokes"],
		["audience", "Laughs hardest.", "laugh hardest"],
		["ruins", "Ruins the punchline. Lovingly.", "ruin punchlines, lovingly"],
		["early", "Laughs before the end of my own joke.", "laugh before the end of your own jokes"]]},
	"animal": {"q": "The funniest thing at the seaside?", "a": [
		["gull", "A gull stealing a whole sandwich.", "think gulls stealing sandwiches are the funniest thing"],
		["crab", "A crab walking sideways with purpose.", "love a crab walking sideways with purpose"],
		["dog", "A dog in a little raincoat.", "love a dog in a raincoat"],
		["cat", "The resort cat ignoring everyone.", "love the resort cat ignoring everyone"]]},
	"games": {"q": "Card games and board games: you're...", "a": [
		["win", "Here to win. Sorry in advance.", "play to win"],
		["rules", "The one who reads the rules out.", "read the rules out"],
		["lose", "A cheerful loser.", "lose cheerfully"],
		["cheat", "Openly cheating, badly.", "cheat openly, and badly"]]},
	"tease": {"q": "Teasing?", "a": [
		["love", "Tease me. I can take it.", "like being teased"],
		["gentle", "Gently, please.", "like being teased gently"],
		["first", "I tease first. It's a defence.", "tease first"],
		["blush", "I go pink and can't answer.", "go pink when you're teased"]]},
	# --- How you like to be cared for
	"care": {"q": "On a long day, what helps most?", "a": [
		["cup", "Someone bringing me a hot cup, unasked.", "like a hot cup brought unasked"],
		["sit", "Someone sitting with me, quietly.", "like someone to sit with you quietly"],
		["laugh", "Someone making me laugh.", "like being made to laugh"],
		["fix", "Someone quietly sorting the problem.", "like the problem quietly sorted"]]},
	"gift": {"q": "The best kind of present?", "a": [
		["made", "Something handmade. Wonky is fine.", "like handmade presents, wonky included"],
		["food", "Something to eat.", "like presents you can eat"],
		["note", "A note. Handwritten.", "like a handwritten note"],
		["story", "Anything, if there's a story about where it came from.", "like presents that come with a story"]]},
	"tired": {"q": "When you're tired and grumpy...", "a": [
		["alone", "Leave me be for an hour. I'll come back nice.", "like an hour alone"],
		["blanket", "Put a blanket on me.", "like a blanket put on you"],
		["distract", "Distract me with something silly.", "like being distracted with something silly"],
		["walk", "Take me for a walk.", "like being taken for a walk"]]},
	"praise": {"q": "When you've done something well...", "a": [
		["loud", "Say it out loud. In front of people.", "like praise out loud"],
		["quiet", "Tell me quietly, just us.", "like praise quietly"],
		["written", "Write it down. I keep notes.", "keep written praise"],
		["pink", "Don't. I'll go pink. ...Do, a bit.", "go pink at praise"]]},
	"touch": {"q": "Walking somewhere together, you'd rather...", "a": [
		["hands", "Hold hands.", "like holding hands"],
		["arm", "Link arms.", "like linking arms"],
		["bump", "Bump shoulders now and then.", "bump shoulders"],
		["close", "Walk close and pretend it's an accident.", "walk close and pretend it's an accident"]]},
	"plans": {"q": "Plans for a day out?", "a": [
		["surprise", "Surprise me.", "like surprises"],
		["plan", "Tell me the plan. I like knowing.", "like knowing the plan"],
		["wander", "No plan. Let's wander.", "like to wander"],
		["mine", "I'll plan. You just turn up.", "like to do the planning"]]},
	# --- Small fears and small joys
	"small_fear": {"q": "A small thing that gets you every time?", "a": [
		["spiders", "Spiders. Especially the confident ones.", "can't stand confident spiders"],
		["late", "Being late. Even a little.", "hate being late"],
		["seaweed", "Seaweed touching my foot.", "can't stand seaweed on your foot"],
		["gulls", "Gulls up close. They know things.", "don't trust gulls up close"],
		["biscuit", "The last biscuit going before I get there.", "dread the last biscuit going"]]},
	"small_joy": {"q": "A small thing that makes the day?", "a": [
		["sip", "The first sip of something hot.", "love the first sip of something hot"],
		["sheets", "Clean sheets.", "love clean sheets"],
		["coin", "Finding something good in an old pocket.", "love finding something in an old pocket"],
		["post", "A letter with my name on it.", "love a letter with your name on it"]]},
	"sound": {"q": "Favourite sound?", "a": [
		["rain", "Rain on a roof.", "love rain on a roof"],
		["waves", "Waves at night.", "love waves at night"],
		["kettle", "A kettle getting going.", "love a kettle getting going"],
		["humming", "Somebody humming in the next room.", "love somebody humming in the next room"]]},
	"keepsake": {"q": "What do you keep from a trip?", "a": [
		["pebble", "A pebble.", "keep a pebble from every trip"],
		["ticket", "Tickets and receipts.", "keep the tickets"],
		["flower", "A pressed flower.", "press a flower"],
		["nothing", "Nothing. I keep the memory.", "keep the memory and nothing else"]]},
	"lost": {"q": "You've lost something. You...", "a": [
		["calm", "Retrace my steps, calmly.", "retrace your steps calmly"],
		["tip", "Tip the whole bag out on the floor.", "tip the whole bag out"],
		["ask", "Ask everyone in earshot.", "ask everyone in earshot"],
		["pocket", "Find it in my other pocket an hour later.", "find it in your other pocket"]]},
	# --- A secret wish
	"wish": {"q": "One small wish for this holiday?", "a": [
		["dance", "To dance properly, once, without counting.", "wish to dance once without counting"],
		["creature", "To see something wonderful come up out of the sea.", "wish to see something wonderful come out of the sea"],
		["nothing", "A whole day nobody needs me for anything.", "wish for a day nobody needs you"],
		["favourite", "To be somebody's favourite person.", "wish to be somebody's favourite"],
		["bakery", "To find the best bakery in town.", "wish to find the best bakery in town"]]},
	"stars": {"q": "Out under the stars, you...", "a": [
		["wish", "Wish on the first one.", "wish on the first star"],
		["name", "Name them. Wrongly, with confidence.", "name the stars, wrongly"],
		["count", "Count them.", "count the stars"],
		["sleep", "Fall asleep halfway through.", "fall asleep under the stars"]]},
	"postcard": {"q": "One postcard. Who gets it?", "a": [
		["friend", "An old friend.", "send postcards to old friends"],
		["family", "Family. It'll go on the fridge.", "send postcards home for the fridge"],
		["self", "Me, next year. A message forward.", "send a postcard to yourself, next year"],
		["crew", "Someone aboard, slipped under their door.", "slip postcards under the crew's doors"]]},
	"last_night": {"q": "The last night of a holiday is for...", "a": [
		["dance", "Dancing until they put the lanterns out.", "dance until the lanterns go out"],
		["pier", "Sitting at the end of the pier.", "sit at the end of the pier"],
		["talk", "Staying up talking.", "stay up talking"],
		["pack", "Packing slowly, so it lasts.", "pack slowly so it lasts"]]},
	"wish_words": {"q": "And the real wish, in your own words. Only the card will know.", "kind": "text", "hint": "Something small...", "max": 40, "fallback": "", "private": true},
}

## The dates. Eight lines each, every one tied to one answer, in their own voice.
const LINES := {
	"aria": [
		{"key": "unpack", "q": "first_thing", "is": ["unpack"], "at": "date", "mood": "bright",
			"t": "You unpacked every drawer on the first day? I read that on your guest card and had to sit down. A fellow professional. Do you label them? ...Don't answer. I'll assume yes and be happy."},
		{"key": "fav_food", "q": "fav_food", "at": "date", "mood": "flustered",
			"t": "I asked the resort kitchen for {fav_food}. They said 'for who?' and I said 'for a guest of honour', and then I went very pink at the counter. It's on its way. Probably."},
		{"key": "kind", "q": "compliment", "is": ["kind"], "at": "date", "mood": "neutral",
			"t": "Your guest card says the compliment you'd like best is 'you're kind'. So, officially, from the Hostess of the Hall: you're kind. ...Unofficially too. That one isn't on any form."},
		{"key": "plan", "q": "plans", "is": ["plan"], "at": "date", "mood": "bright",
			"t": "You like knowing the plan, so I made one. Item one: sit down. Item two: there is no item two. I'm trying something new. It's terrifying."},
		{"key": "forgot", "q": "pack", "is": ["forgot"], "at": "date", "mood": "bright",
			"t": "Did you find the thing you forgot? I made a list of everything people forget on holiday and brought one of each. It's a very heavy bag. Pick one. Pick three."},
		{"key": "humming", "q": "sound", "is": ["humming"], "at": "night", "mood": "flustered",
			"t": "Your favourite sound is somebody humming in the next room. I've been practising. If you heard the Hall's welcome song through the wall this afternoon, that was on purpose. Mostly."},
		{"key": "note", "q": "gift", "is": ["note"], "at": "gift", "mood": "neutral",
			"t": "A present for me? Then you get one back. Your card says a handwritten note is the best kind, so: here. It says 'thank you' in green. Then it says it again, smaller, in case the first one was too loud."},
		{"key": "day_off", "q": "wish", "is": ["nothing"], "at": "ending", "mood": "neutral",
			"t": "You wished for a whole day nobody needs you for anything. I've cleared one. I've told everyone. I've drawn a line through it on every list I own. ...I might need you a little. Is that allowed?"},
	],
	"matilda": [
		{"key": "late", "q": "small_fear", "is": ["late"], "at": "date", "mood": "neutral",
			"t": "Your card says being late gets you. Noted. I now arrive four minutes early to anything you're at. Not for you. For the ratio."},
		{"key": "dive", "q": "water", "is": ["dive"], "at": "date", "mood": "bright",
			"t": "You dive straight in. Of course you do. I watched you do it this morning. From the towel. Facing the sea. Professionally."},
		{"key": "close", "q": "touch", "is": ["close"], "at": "date", "mood": "flustered",
			"t": "'Walk close and pretend it's an accident.' I read that on your card and I've been having accidents all evening. Report: they were not accidents."},
		{"key": "missed", "q": "place_missed", "at": "date", "mood": "neutral",
			"t": "You miss {place_missed}. I don't have one of those, not really. I've got a list of exits. ...Tell me about it. The long version. I'll keep watch while you do."},
		{"key": "tease_first", "q": "tease", "is": ["first"], "at": "date", "mood": "bright",
			"t": "You tease first. It's right there on your card, in your own hand. Fine. I'm forewarned. Go on, take your shot. I'll stand here and absorb it."},
		{"key": "steal", "q": "blanket", "is": ["steal"], "at": "night", "mood": "neutral",
			"t": "Your card says 'mine, then yours', about blankets. I've brought a second one. Tactical reserve. You'll still steal mine. I've planned for that too."},
		{"key": "pebble", "q": "keepsake", "is": ["pebble"], "at": "gift", "mood": "neutral",
			"t": "That's for me? ...Then this is for you. You keep a pebble from every trip. Flat. Grey. Good heft. It's not a present, it's an item for your collection. ...It's a present."},
		{"key": "pier", "q": "last_night", "is": ["pier"], "at": "ending", "mood": "neutral",
			"t": "You wrote that the last night of a holiday is for the end of the pier. I've walked it. Thirty-one boards. One loose. I know which. Sit on my left and you'll never find it."},
	],
	"wilhelm": [
		{"key": "feet", "q": "springs", "is": ["feet"], "at": "date", "mood": "bright",
			"t": "Feet only, your card says, sitting on the edge of the pool. Me too. If I get all the way in, the water gets out. The resort has asked me nicely."},
		{"key": "barley_nights", "q": "drink", "is": ["plan"], "at": "date", "mood": "neutral",
			"t": "Barley mornings, chamomile nights. That's what you put on your card. I've written it out for the kettle. The kettle respects it. So do I."},
		{"key": "gull", "q": "animal", "is": ["gull"], "at": "date", "mood": "flustered",
			"t": "You said the funniest thing at the seaside is a gull stealing a whole sandwich. One asked me very politely for my crust today, and then the rest. I gave it the rest. Please don't write that on a card."},
		{"key": "wash", "q": "kitchen", "is": ["wash"], "at": "date", "mood": "neutral",
			"t": "'Washes up without being asked.' I read it twice. Do you know how rare you are? I've known whole companies of soldiers who wouldn't wash a cup."},
		{"key": "spider", "q": "small_fear", "is": ["spiders"], "at": "date", "mood": "bright",
			"t": "There was a spider in the boathouse. A very confident one. I carried it out on a leaf, the long way round, because your card said spiders. It's on the far beach now. It's fine. I said goodbye."},
		{"key": "blanket", "q": "tired", "is": ["blanket"], "at": "night", "mood": "neutral",
			"t": "Your card says when you're tired you'd like a blanket put on you. I'm very good at that. I've practised on Delia, asleep over the hall log. She never woke. She did hum, though."},
		{"key": "wonky", "q": "gift", "is": ["made"], "at": "gift", "mood": "flustered",
			"t": "You brought me something. I made you something too, because your card says wonky handmade is best. It's very wonky. I was being careful, so I was being slow, and then I sneezed."},
		{"key": "cup", "q": "care", "is": ["cup"], "at": "ending", "mood": "neutral",
			"t": "A hot cup, unasked. That's what helps you. So I'll keep bringing them. For the rest of the holiday, and after, if there's an after. There's going to be an after."},
	],
	"martin": [
		{"key": "cheat", "q": "games", "is": ["cheat"], "at": "date", "mood": "bright",
			"t": "'Openly cheating, badly.' It's on your guest card, in ink. I've never been so charmed by a confession. I grew up behind a card table, you know. Shall I teach you to cheat well? Purely academic."},
		{"key": "win", "q": "games", "is": ["win"], "at": "date", "mood": "neutral",
			"t": "Here to win, sorry in advance. Good. I'd like to bet you lose to me at least once this holiday. Fifty-fifty. The worst odds I've taken all year, and I took them gladly."},
		{"key": "sunrise", "q": "sun", "is": ["rise"], "at": "date", "mood": "neutral",
			"t": "Sunrise, with the beach to yourself. I'm up then too, for prayers. So: the beach to yourself, plus one quiet priest at the far end. Odds you'd mind? Low. I checked your face."},
		{"key": "pocket", "q": "lost", "is": ["pocket"], "at": "date", "mood": "flustered",
			"t": "Your card says lost things turn up in your other pocket an hour later. I've started checking my other pocket. So far: a bell, two dice, and a note in my own hand that says 'ask them to dinner'. I appear to have planned this."},
		{"key": "self", "q": "postcard", "is": ["self"], "at": "date", "mood": "bright",
			"t": "A postcard to yourself, next year. Most people bet on the past. You bet forward. What will it say? I'd wager it mentions me. Small stake."},
		{"key": "quiet", "q": "praise", "is": ["quiet"], "at": "night", "mood": "neutral",
			"t": "You'd rather be told quietly, just us. So, quietly: you were wonderful today. That isn't a bet. It's the only sure thing I've got."},
		{"key": "story", "q": "gift", "is": ["story"], "at": "gift", "mood": "bright",
			"t": "A gift, and I've one for you, with the story your card asks for: I bought it at a stall and didn't haggle. Not once. The stallholder looked very worried for me."},
		{"key": "favourite", "q": "wish", "is": ["favourite"], "at": "ending", "mood": "neutral",
			"t": "You wished to be somebody's favourite person. I don't gamble on people any more, but I'll tell you how the book stands: you're the favourite. By a distance. They've stopped taking bets."},
	],
	"clem": [
		{"key": "pun", "q": "laugh", "is": ["plan"], "at": "date", "mood": "bright",
			"t": "Your card says you laugh at puns you see coming three lines early. Good. I've got one queued. It's been coming since breakfast. You'll see it on the horizon like a ship."},
		{"key": "ruins", "q": "joke_role", "is": ["ruins"], "at": "date", "mood": "bright",
			"t": "'Ruins the punchline. Lovingly.' I've given that its own column on the board. You've got three marks in it and I haven't told a single joke near you yet."},
		{"key": "missed", "q": "place_missed", "at": "date", "mood": "neutral",
			"t": "You miss {place_missed}. I spent three years two flights down with no window, so I'm short on places to miss. Tell me what it smells like. I'll write it on the board under 'places', so I've sort of been."},
		{"key": "fav_food", "q": "fav_food", "at": "date", "mood": "flustered",
			"t": "{fav_food}. That's your favourite, your card says. A good barkeep can tell everything about a person by what they'd order twice. I'd order you twice. ...That came out wrong. Or right. Mark it."},
		{"key": "crab", "q": "animal", "is": ["crab"], "at": "date", "mood": "bright",
			"t": "A crab walking sideways with purpose! Funniest thing at the seaside, according to you, and you're right. I've been doing the walk behind the counter all day. Wilhelm had to sit on the floor."},
		{"key": "nickname", "q": "nickname", "at": "night", "mood": "flustered",
			"t": "{nickname}. That's what your card says people fond of you call you. I've been saying it to myself to see if I'm allowed. ...Am I allowed, {nickname}?"},
		{"key": "critic", "q": "kitchen", "is": ["critic"], "at": "gift", "mood": "bright",
			"t": "A present! Right, you get one back, and since your card says you sit on the counter and give notes: notes, please. Out of ten. Be honest. I've got chalk."},
		{"key": "stars", "q": "stars", "is": ["name"], "at": "ending", "mood": "neutral",
			"t": "You name the stars, wrongly, with confidence. So do I, now. That one's 'Last Orders'. That one's 'The Forecaster', because it never finishes anything. That one's you. I didn't make that one up."},
	],
	"delia": [
		{"key": "crust", "q": "bread", "is": ["crust"], "at": "date", "mood": "bright",
			"t": "The crust, your card says. The crunchy end. I approve. It's the last note of the loaf, and the last note is the one you remember. I've started saving you the ends at breakfast."},
		{"key": "humming", "q": "sound", "is": ["humming"], "at": "date", "mood": "flustered",
			"t": "Somebody humming in the next room. That's your favourite sound, your card says. I hum when I tune. Through the wall. I thought everyone minded. ...You don't mind?"},
		{"key": "waves", "q": "sound", "is": ["waves"], "at": "date", "mood": "neutral",
			"t": "Waves at night, says your card. I listened last night to check. They're mostly in A, a little flat on the way out. I liked them anyway. That's new for me."},
		{"key": "fav_food", "q": "fav_food", "at": "date", "mood": "flustered",
			"t": "{fav_food}. That's yours, your card says. I asked the resort kitchen to make it and stood there while they did, purely in an advisory capacity. They asked me to leave. It's still warm. It's for you."},
		{"key": "early", "q": "morning", "is": ["plan"], "at": "date", "mood": "neutral",
			"t": "Up early for the quietest hour, it says on your card. Dawn is my round: nine forks on the dock, the springs steaming, nobody awake but me. ...You can come. Bring your ears. Strike gently."},
		{"key": "float", "q": "water", "is": ["float"], "at": "date", "mood": "bright",
			"t": "You float on your back and think about nothing. I read that and thought, I could never. Then I tried, in the shallow pool. I listened to the pipes the whole time. But I floated."},
		{"key": "sheets", "q": "small_joy", "is": ["sheets"], "at": "night", "mood": "flustered",
			"t": "Clean sheets is your small joy, your card says. I asked the resort. They're crisp. I ironed the pillowcase anyway. I iron things when I'm nervous."},
		{"key": "note", "q": "gift", "is": ["note"], "at": "gift", "mood": "bright",
			"t": "For me? Then here, swap. Your card says the best present is a handwritten note, so I wrote you one, on staff paper. It's mostly words. There's one bar of music at the bottom, in case the words weren't enough."},
		{"key": "day_off", "q": "wish", "is": ["nothing"], "at": "ending", "mood": "neutral",
			"t": "You wished for a whole day when nobody needs you for anything. I've never had one either. Shall we have one together? I'll leave the forks in their case. Mostly."},
	],
	"charlotte": [
		{"key": "soup", "q": "springs", "is": ["hottest"], "at": "date", "mood": "bright",
			"t": "The hottest pool, your card says. 'I want to be soup.' I could make any pool the hottest pool. I won't. The resort has a list, and my name is on it. But I could."},
		{"key": "spicy", "q": "taste", "is": ["spicy"], "at": "date", "mood": "bright",
			"t": "Spicy enough to make you sweat. Finally, someone with taste. I warmed your plate a little. Small. On purpose. Don't tell Laura."},
		{"key": "spider", "q": "small_fear", "is": ["spiders"], "at": "date", "mood": "flustered",
			"t": "There was a spider in my lantern this morning. I thought of your card and I didn't set it on fire. I carried it out. In a cup. Shaking. You owe me one ordinary, unremarkable day."},
		{"key": "pink", "q": "praise", "is": ["pink"], "at": "date", "mood": "flustered",
			"t": "Your card says don't praise you, you'll go pink. ...Do, a bit. So: you did well today. Look at that. Pink. We match. Mine's magical, though."},
		{"key": "brave", "q": "compliment", "is": ["brave"], "at": "date", "mood": "neutral",
			"t": "'That was brave.' That's the compliment you wanted. I've been saving one up. You sat down next to the fire witch on purpose. That was brave. Don't make it weird."},
		{"key": "kick", "q": "blanket", "is": ["kick"], "at": "night", "mood": "neutral",
			"t": "You kick the blankets off by midnight. I read that and thought, well, that's sorted, then. I run warm. Everyone says so. Usually while holding a bucket."},
		{"key": "flower", "q": "keepsake", "is": ["flower"], "at": "gift", "mood": "flustered",
			"t": "You got me something. ...Fine. I got you something. You press flowers, so I tried to dry one by holding it very gently. It's toasted. A toasted flower. It's the gentlest thing I've ever done, so you're keeping it."},
		{"key": "count", "q": "wish", "is": ["dance"], "at": "ending", "mood": "neutral",
			"t": "You wished to dance properly once without counting. So I counted for you. Quietly, in my head, the whole time. You didn't hear me. That's how it's supposed to work."},
	],
	"mara": [
		{"key": "water", "q": "first_thing", "is": ["water"], "at": "date", "mood": "bright",
			"t": "You went straight down to the water the minute we docked! I saw! I did too! Gerald stayed on the pier. He doesn't swim. He's a sandbag."},
		{"key": "silly", "q": "tired", "is": ["distract"], "at": "date", "mood": "bright",
			"t": "Your card says when you're grumpy, distract you with something silly. I can do silly! This is my seal. ...Is it working? You're making a face. Good face? Good face."},
		{"key": "fridge", "q": "postcard", "is": ["family"], "at": "date", "mood": "bright",
			"t": "A postcard home, for the fridge! I put you in my letter to Nadir. Four lines porridge, two lines you. He'll put it on his fridge. He doesn't have a fridge. He'll get one."},
		{"key": "tease", "q": "tease", "is": ["love"], "at": "date", "mood": "flustered",
			"t": "'Tease me, I can take it.' It's on your card! Brilliant. Okay. Your hat is silly. ...I love your hat. I'm bad at teasing. Gerald says I hit too soft with words."},
		{"key": "puddles", "q": "rain", "is": ["puddles"], "at": "date", "mood": "bright",
			"t": "Puddles are free! You wrote that! I jumped in one this afternoon in your honour and splashed a whole family. I apologised quietly. Mostly quietly."},
		{"key": "waves", "q": "sound", "is": ["waves"], "at": "night", "mood": "neutral",
			"t": "Waves at night is your favourite sound. So I'm going to be really, really quiet so you can hear them. ...This is me being quiet. I'm still talking. Starting now. Now."},
		{"key": "letter", "q": "small_joy", "is": ["post"], "at": "gift", "mood": "bright",
			"t": "A present! Okay, swap! Your small joy is a letter with your name on it, so I wrote you one. Mostly exclamation marks. Your name's on the front. Twice. In case."},
		{"key": "talk", "q": "last_night", "is": ["talk"], "at": "ending", "mood": "neutral",
			"t": "Staying up talking, that's what the last night is for, says your card. Good, because I've saved about nine hundred things. Sit. I'll sit too. I'll sit still. Watch me."},
	],
}

## Breakfast: the friendship crew (breakfast_data.gd FRIENDS) talk about you to the table, so these use your pronouns.
## Shape: {"key", "who", "q", "is", "t"}; Profile.lines(save, who_or_blank, "breakfast") returns [[who, text]].
const BREAKFAST := [
	{"key": "laura_pack", "who": "laura", "q": "pack", "is": ["everything"],
		"t": "Logged: {name} packed for every possible weather. I've asked {them} to lend me an umbrella, a scarf and, if possible, a spare ledger."},
	{"key": "laura_wash", "who": "laura", "q": "kitchen", "is": ["wash"],
		"t": "Ship's Log, kitchen duty. {name}'s card says 'washes up without being asked'. I've moved {them} to the top of the rota out of pure respect. That was a joke. Mostly."},
	{"key": "laura_late", "who": "laura", "q": "small_fear", "is": ["late"],
		"t": "{name}, your card says being late gets you. Breakfast here starts whenever Nero wakes up. You'll never be late. You'll always be early. Sit, have an egg."},
	{"key": "nero_nap", "who": "nero", "q": "first_thing", "is": ["nap"],
		"t": "{name} lay down 'for a second' on the first day and woke up at dinner. Captain's commendation. The robe is {theirs} whenever {they} want{s} it."},
	{"key": "nero_soup", "who": "nero", "q": "springs", "is": ["hottest"],
		"t": "{name} goes in the hottest pool. I tried. I lasted a minute. {They're} braver than the whole crew, and I'm writing that down so Laura can lose it."},
	{"key": "nero_wander", "who": "nero", "q": "plans", "is": ["wander"],
		"t": "'No plan, let's wander.' {name}'s card says it. Laura, put that on the schedule. Item one: wander. ...She's not putting it on the schedule."},
	{"key": "zephir_moons", "who": "zephir", "q": "sun", "is": ["moons"],
		"t": "{name} waits up for the two moons. I've seen tonight's moonrise already. It's a good one. A gull gets in the way of the second moon; tell {them} to look left."},
	{"key": "zephir_pocket", "who": "zephir", "q": "lost", "is": ["pocket"],
		"t": "{name} will find it in {their} other pocket. I've already seen this. The left one."},
	{"key": "zephir_lose", "who": "zephir", "q": "games", "is": ["lose"],
		"t": "Cards tonight. I know how it ends: {name} loses and laughs the hardest. Cheerful loser, says {their} card. It's worth losing to see."},
	{"key": "lucene_ticket", "who": "lucene", "q": "keepsake", "is": ["ticket"],
		"t": "{name} keeps the tickets! Me too! Could I borrow one of {theirs}? For research. For a scene where somebody keeps a ticket."},
	{"key": "lucene_nickname", "who": "lucene", "q": "nickname",
		"t": "There's a new character in chapter ten. Her name is {nickname}. It's not you, {name}. She's very nice. She mostly eats {fav_food}."},
	{"key": "lucene_star", "who": "lucene", "q": "stars", "is": ["wish"],
		"t": "{name} wishes on the first star, it says on {their} card. I put that in a scene and cried a bit at my own desk. Don't tell Zephir. He'll have seen it anyway."},
]
