extends RefCounted
## They ask about you: all the words. Twelve small questions per date (96 in all), three answers each, and the line
## the same person says weeks later when it comes back to them. Logic: scripts/features/asks.gd.
##
## A question: [key, mood, question, [[id, what you say, their reply, echo] x3], back mood, back line]
##   echo reads inside the back line where {a} sits ("rain on a roof while you're inside").
##   back lines may also use the guest-card tokens ({name}, {they}, {them}, {their}...), filled by Profile.fill.
## Nothing heavy is asked: no health, no family, no money, no history. Haircuts, boats, kettles and pigeons.
## The answers are stored as guest-card answers under "ask_<id>_<key>", so the guest card's own lines can read them too.

const QUESTIONS := {
	"aria": [
		["sound", "neutral", "Quick question, for my files. Purely professional. What's your favourite sound?", [
			["rain", "Rain on a roof, while I'm inside", "Inside, dry, listening. That's a very sensible favourite. Approved and stamped.", "rain on a roof while you're inside"],
			["kettle", "A kettle just starting to sing", "That's the sound of somebody about to be looked after. I'll make sure there's always one going.", "a kettle just starting to sing"],
			["laugh", "Somebody laughing in the next room", "Even when you don't know the joke? ...Yes. Especially then. Good answer.", "somebody laughing in the next room"]],
			"bright", "You told me your favourite sound is {a}. I've been listening out for it ever since. I hear it everywhere now. I think that's your fault."],
		["haircut", "flustered", "I need this for the record. Your worst haircut. Be honest; I'll file it under 'confidential'.", [
			["fringe", "A fringe I cut myself. Kitchen scissors", "Self-service. Bold. I have a picture in my head now and I'm keeping it.", "a fringe you cut yourself with kitchen scissors"],
			["bowl", "The bowl. There was an actual bowl", "A real bowl? On your head? I need to sit down. I'm sitting down. I need to sit down more.", "a haircut done round an actual bowl"],
			["dare", "Half of it shaved, on a dare", "Only half? Who stopped the dare halfway? I hope they got a stern letter.", "half a head shaved on a dare"]],
			"bright", "I found the confidential file. Worst haircut: {a}. I'm not laughing. I'm smiling in a filing-cabinet way. It's very different."],
		["boat", "neutral", "If you had a boat, what would you name it? I name everything. My stapler is called Bernard.", [
			["breakfast", "The Second Breakfast", "A boat that always comes back for lunch. I'd sail on it.", "the Second Breakfast"],
			["nope", "The Absolutely Not", "So when somebody asks you for a favour you can just point at the boat. I need one of those.", "the Absolutely Not"],
			["bernard", "Bernard. In solidarity", "...Bernard would be so proud. I'm going to tell him tonight.", "Bernard, in solidarity"]],
			"bright", "You'd call a boat {a}. I asked at the harbour office if the name was taken. It isn't. I didn't book it. I only asked. Twice."],
		["greeting", "neutral", "When you walk into a room, how would you like to be welcomed? I welcome people for a living, so I'm asking as an expert.", [
			["wave", "A wave from across the room", "Small and warm. The best welcomes are the ones that don't make you stop walking.", "a wave from across the room"],
			["name", "Somebody saying my name like they're glad", "Oh, that's the good one. That's the one I practise.", "somebody saying your name like they're glad"],
			["tea", "A cup put in my hand. No speech", "No speech? From a Hostess? ...I'll try. It will be very difficult.", "a cup put in your hand, no speech"]],
			"neutral", "You said the welcome you like best is {a}. I've been doing it all week on purpose. Did you notice? ...Welcome, {name}."],
		["ink", "bright", "Every list I keep has its own ink colour. If you were a list, which colour would you be written in?", [
			["green", "Green. Like yours", "Green is my 'good things' ink. You picked it without knowing. That's a little bit spooky.", "green, like mine"],
			["gold", "Gold, obviously", "Gold is for treaties signed by kings. You have the confidence of a king. Noted.", "gold"],
			["pencil", "Pencil, so I can be rubbed out and changed", "No. Not pencil. You're going in pen. I've decided.", "pencil"]],
			"flustered", "You wanted to be written in {a}. I've started a list in it. It's about you. It's three pages. I'm not showing you."],
		["list", "neutral", "First thing on your holiday to-do list? Mine is 'make a holiday to-do list'. I've done it four times.", [
			["nothing", "There is no list. That's the holiday", "No list? How do you know when you've finished? ...Oh. You don't. That's the point. Oh.", "no list at all"],
			["sea", "Get in the sea, then think about it", "Sea first, thinking later. I'm writing that down. Then I'm crossing out 'write it down'.", "get in the sea, then think about it"],
			["eat", "Eat something I can't pronounce", "Brave. The resort kitchen has a pudding nobody can say. I'll point at it for you.", "eat something you can't pronounce"]],
			"bright", "Your holiday list says {a}. I copied it into mine. It's the only item I've managed to keep. The others are all crossed out and sulking."],
		["drawer", "neutral", "Tell me honestly. Your top drawer at home. Tidy, or a drawer of mysteries?", [
			["tidy", "Tidy. Little boxes inside", "Little boxes inside the drawer. You're a friend of the Hall. You're family now. I mean, you're welcome.", "tidy, with little boxes inside"],
			["mystery", "Mysteries. String. A key to nothing", "A key to nothing. Every house has one. Somewhere there's a lock that misses it.", "full of string and a key to nothing"],
			["shut", "I don't open it. It doesn't want to be opened", "Respect the drawer. Some drawers have earned their peace.", "a drawer you don't open"]],
			"neutral", "I still think about your top drawer: {a}. I made a drawer just like it in my desk at the Hall. I don't let anyone file anything in it."],
		["queue", "bright", "Do you talk to people in queues? I need to know which kind of person you are before I fall... before I file you.", [
			["chat", "Always. I come out with three new friends", "Three! I come out with a complaint form filled in. You're better at queues than me.", "come out of queues with three new friends"],
			["nod", "One nod. Maybe a remark about the weather", "The nod-and-weather. Classic. Efficient. Kind. I approve.", "give one nod and a remark about the weather"],
			["book", "I bring a book and vanish", "Oh, a book-vanisher. I'll stand behind you and read over your shoulder.", "bring a book and vanish"]],
			"flustered", "There was a queue at the springs desk today. I thought: {name} would {a}. So I tried it. I'm still blushing. It went well."],
		["stamp", "neutral", "If you had your own rubber stamp, the kind I use for forms, what would it say?", [
			["lovely", "LOVELY, THANKS", "LOVELY, THANKS. I'd stamp everything with it. Even the complaints.", "LOVELY, THANKS"],
			["later", "LATER, PROBABLY", "LATER, PROBABLY. That's dangerous. That's the most powerful stamp there is.", "LATER, PROBABLY"],
			["snack", "THIS CALLS FOR A SNACK", "I would accept any form with that stamp on it. Any form at all.", "THIS CALLS FOR A SNACK"]],
			"bright", "I had a stamp made. It says {a}. It's yours. ...I used it once on a form first. Just to see. It was very satisfying."],
		["umbrella", "neutral", "It starts to rain. Do you share your umbrella, or do you keep it?", [
			["share", "Share it, and we both get a bit wet", "Both a bit wet. That's the right amount of wet. That's teamwork.", "share it and both get a bit wet"],
			["give", "Give it away and run", "Give it away! You're a terrible umbrella owner. You're a wonderful person.", "give it away and run"],
			["none", "I never have one. I just get rained on", "Then I'll carry two. That's settled. I like it when things are settled.", "never have one at all"]],
			"neutral", "It rained this morning and I thought of you. You'd {a}. I carried a second umbrella all day. Nobody needed it. It's for you, anyway."],
		["lost", "bright", "What's the strangest thing you've ever lost? The Hall's lost property has a ladder. Nobody's come for it.", [
			["shoe", "One shoe. Just one", "One shoe. Where did the other one go? Did it go on without you?", "one shoe, just the one"],
			["glasses", "My glasses, while I was wearing them", "On your face! The whole time! That's my favourite kind of lost.", "your glasses, while you were wearing them"],
			["day", "A whole afternoon. No idea where it went", "A whole afternoon. That's not lost. That's a nap with ambitions.", "a whole afternoon"]],
			"bright", "The lost property man asked me what I was smiling about. I told him about the time you lost {a}. He's put up a notice. It says 'Be more like {name}.'"],
		["sing", "flustered", "Last one, I promise. Do you sing in the bath? I'm asking for... a survey. A very small survey.", [
			["loud", "Loudly. Badly. With feeling", "With feeling is the only way. The neighbours can file a complaint. I'll lose it.", "sing loudly, badly, with feeling"],
			["hum", "Hum, quietly, in case anyone hears", "In case anyone hears. ...I hum in case nobody does.", "hum quietly in case anyone hears"],
			["never", "Never. The bath is for thinking", "A thinking bath. Very serious. I'll bring you a notebook.", "never sing, because the bath is for thinking"]],
			"neutral", "Survey results are in. One person asked, and the answer was: you {a}. I've thought about that more than I've thought about any treaty this year."],
	],
	"matilda": [
		["seat", "neutral", "Intelligence-gathering. You walk into a café. Where do you sit?", [
			["window", "By the window. I like to watch the street", "Good sight lines. I'd have put you there anyway.", "by the window, watching the street"],
			["door", "Facing the door. Like you", "...Don't make fun. Fine. Make a little fun. You can have the second chair facing it.", "facing the door, like me"],
			["corner", "In the corner, with my back to the wall", "Back to the wall. You've been doing this longer than you said.", "in the corner, back to the wall"]],
			"neutral", "Briefing. You sit {a}. I've been choosing tables by that rule all week. My rule used to be the exits. Now it's two rules."],
		["skip", "bright", "Serious question. How many skips can you get out of a flat stone?", [
			["none", "None. It goes straight down", "Straight down. Commitment. The stone had a plan and followed it.", "none, the stone goes straight down"],
			["three", "Three, on a good day", "Three is respectable. Three is a stone with a career.", "three on a good day"],
			["claim", "Twelve. Nobody saw it, but twelve", "Twelve. Unwitnessed. That's how all the best records are kept.", "twelve, unwitnessed"]],
			"bright", "You told me your best is {a}. I've been out on the shore practising. I'm not going to beat it. I'm going to match it exactly. That's tactics."],
		["early", "neutral", "For the schedule. Are you early, late, or exactly on time?", [
			["early", "Early. I hate making people wait", "Early. Same. We'll meet at the door ten minutes before the door opens.", "early, because you hate making people wait"],
			["late", "A bit late, but I bring snacks", "Late with snacks is a valid strategy. Most armies would accept it.", "a bit late, but with snacks"],
			["exact", "Exactly on the minute. It's a gift", "On the minute. That's frightening. Teach me.", "exactly on the minute"]],
			"neutral", "Noted in my manual, weeks ago: {a}. I've adjusted my watch to match. Don't ask which way."],
		["pocket", "neutral", "What's always in your pocket? Mine: string, a pencil stub, and something I can throw.", [
			["sweets", "A sweet. Always one sweet", "One sweet. For emergencies. I respect a person with rations.", "one sweet"],
			["receipt", "Receipts. Hundreds of receipts", "Hundreds. You're carrying a paper trail. Very traceable. I'll have to talk to you about that.", "hundreds of receipts"],
			["empty", "Nothing. I like light pockets", "Light pockets. Fast. You'd be a terrible soldier and a wonderful runaway.", "nothing at all"]],
			"bright", "You keep {a} in your pocket. I've put the same in mine. If we ever get separated, we'll have matching supplies. That's not romance. That's logistics. It's both."],
		["sun", "neutral", "Sunrise or sunset? You can only stay up for one.", [
			["rise", "Sunrise. Nobody else is awake", "Nobody else awake. Just you and the sky, both pretending you meant to be up.", "sunrise, because nobody else is awake"],
			["set", "Sunset. Then dinner", "Sunset, then dinner. A plan with a reward at the end. Good.", "sunset, then dinner"],
			["both", "Both. I just don't sleep", "Both? That's not an answer. That's a cry for a nap.", "both, because you just don't sleep"]],
			"neutral", "You said {a}. So this morning I set the watch for it and went out on the pier. It was good. It would've been better with the person who picked it."],
		["map", "flustered", "Can you fold a map back the way it came?", [
			["yes", "Yes. Along the old creases", "Along the old creases. You're dangerous.", "yes, along the old creases"],
			["ball", "No. It goes in a ball", "A ball. A map ball. I'm going to have to lie down.", "no, it goes in a ball"],
			["never", "I don't unfold maps. I ask someone", "You ask someone. Out loud. To a stranger. That's braver than anything I've done.", "you never unfold maps, you ask someone"]],
			"bright", "I keep thinking about your answer about maps: {a}. Here. I've folded you one of the resort. Badly. On purpose. So you'd feel at home."],
		["manual", "neutral", "If you wrote a field manual, what would chapter one be called?", [
			["snacks", "Chapter One: Snacks", "Snacks first. Then strategy. You've understood war better than most generals.", "'Chapter One: Snacks'"],
			["nap", "Chapter One: When to Lie Down", "When to Lie Down. I'd read that one. I'd underline it.", "'Chapter One: When to Lie Down'"],
			["kind", "Chapter One: Be Nice to the Cook", "Be nice to the cook. Clem would make that the only chapter.", "'Chapter One: Be Nice to the Cook'"]],
			"neutral", "I started a new manual. Mine was all exits. This one is yours. It opens with {a}. Page two is blank. I'm waiting to see what you do."],
		["whistle", "bright", "Can you whistle? Proper whistle. Two fingers.", [
			["loud", "Two fingers. Stops a cart", "Stops a cart! Teach me. I can only stop people with a look.", "whistle with two fingers, loud enough to stop a cart"],
			["tune", "Only tunes. Quiet ones", "A quiet tune. That's harder. That's a whistle with manners.", "whistle quiet tunes only"],
			["spit", "No. I just sort of spit", "Just spit. Honest answer. Most of the army was the same.", "can't whistle, you just sort of spit"]],
			"bright", "You {a}. I've been practising on the pier. The gulls are concerned. One of them has started following me. I think it's a fan."],
		["game", "neutral", "Cards or board games? This tells me how much to watch you.", [
			["cards", "Cards. Quick ones", "Quick cards. Don't play with Martin. Or do. I want to watch.", "quick card games"],
			["board", "Board games. The long ones", "The long ones. You'll sit for three hours over one little wooden road. I like that in a person.", "the long board games"],
			["word", "Word games. I'm unbearable at them", "Unbearable. Good. I'll be unbearable back. It'll be a war.", "word games, which you're unbearable at"]],
			"bright", "I borrowed a box from the resort lounge. It's for you. You like {a}. I've read the rules twice. I'm going to lose and pretend I meant to."],
		["rank", "flustered", "If you had a made-up rank, what would it be?", [
			["admiral", "Admiral of the Bath", "Admiral of the Bath. I'll salute you every time you go near the springs.", "Admiral of the Bath"],
			["captain", "Captain of Snacks", "Captain of Snacks outranks most of the Empire. Correctly.", "Captain of Snacks"],
			["private", "Private. Off duty. Forever", "Off duty forever. That's the best rank there is. I'm trying for it.", "Private, off duty, forever"]],
			"flustered", "Your rank is {a}. I made you a badge. It's a button with a drawing on it. Wear it or don't. ...Wear it."],
		["shoes", "neutral", "Last one. On holiday: sandals, boots, or barefoot?", [
			["sandals", "Sandals. With socks. Fight me", "Socks with sandals. I'm not going to fight you. I'm going to report you.", "sandals with socks"],
			["boots", "Boots. Always ready", "Always ready. Good. Me too. We'll be the only two people at the beach in boots.", "boots, always ready"],
			["bare", "Barefoot. Sand everywhere", "Sand everywhere. In the bed. In the tea. I don't mind. Much.", "barefoot, sand everywhere"]],
			"bright", "I took my boots off today. On the sand. You said on holiday it's {a}. I lasted nine minutes. That's nine more than last year."],
		["animal", "neutral", "What animal would you be? Don't think about it. Report.", [
			["otter", "An otter. Floating", "An otter. On its back, holding a stone. Yes. That's you.", "an otter, floating"],
			["cat", "A cat in a patch of sun", "A cat in a sunbeam. Moves twice a day. I'm jealous.", "a cat in a patch of sun"],
			["goose", "A goose. Mostly honking", "A goose. Don't tell Clem. She'll write it on the board.", "a goose, mostly honking"]],
			"bright", "Report: down by the springs there's {a}. I've been watching it. It reminded me of you. I sat with it for an hour. Don't tell anyone I sat for an hour."],
	],
	"wilhelm": [
		["tea", "neutral", "How do you take your tea? I like to get it right.", [
			["honey", "With honey. A lot of honey", "A lot of honey. I'll keep a jar in my pocket.", "with a lot of honey"],
			["plain", "Plain. Hot. Now", "Plain and hot. That I can do quickly.", "plain and hot"],
			["cold", "I forget it and drink it cold", "Then I'll bring you a second one before the first gets cold.", "forgotten until it's cold"]],
			"neutral", "Here. Tea, {a}. I didn't ask this time. I remembered."],
		["flower", "bright", "Which flower do you like? A small one. I make small things.", [
			["daisy", "A daisy", "A daisy. The flower that grows in cracks. Good choice.", "a daisy"],
			["clover", "Clover. The lucky kind", "Four leaves is hard. I'll make one with three and you can pretend.", "clover"],
			["weed", "Whatever's growing out of a wall", "Out of a wall. Stubborn. I like stubborn flowers.", "whatever's growing out of a wall"]],
			"bright", "I made you a flower. Out of thread. You said you like {a}. It took four evenings. My hands shook on the last petal. It's a bit crooked. So am I."],
		["cup", "neutral", "Big cup or small cup?", [
			["big", "Big. A bowl with a handle", "A bowl with a handle. I'll find you the biggest one on the ship.", "a big cup, a bowl with a handle"],
			["small", "Small. Then a refill", "Small, then a refill. More visits to the kettle. More talking.", "a small cup, then a refill"],
			["any", "Any cup someone else made", "Any cup someone else made. ...Then mine is fine.", "any cup someone else made"]],
			"neutral", "I found a cup in the resort market. You like {a}. This one's right. I carried it all the way back with both hands."],
		["pigeon", "bright", "Would you feed a pigeon? The Pigeon? It's a thief.", [
			["yes", "Of course. Thieves get hungry", "Thieves get hungry. You'd be good to it. That's the trouble.", "feed it, because thieves get hungry"],
			["crumb", "One crumb. Then we talk", "One crumb, then negotiations. That's how I got it to give back my hook.", "give it one crumb, then negotiate"],
			["no", "No. It knows what it did", "It does know what it did. It's not sorry.", "refuse, because it knows what it did"]],
			"bright", "The Pigeon came to my window again. I thought of you. You'd {a}. I did what you'd do. It stayed for an hour. It took my button."],
		["knot", "neutral", "Do you double-knot your laces?", [
			["double", "Always. Twice", "Twice. Safe. I like that.", "double-knot them, always"],
			["single", "Single, and they come undone", "Then I'll kneel down and do them. I don't mind kneeling.", "single-knot them and they come undone"],
			["slip", "No laces. Slip-ons", "No laces. Clever. Fewer things to go wrong.", "wear slip-ons, no laces"]],
			"neutral", "Your lace is undone. ...You said you {a}. I still look. Every time. Just in case."],
		["made", "neutral", "What's the smallest thing you've ever made?", [
			["boat", "A paper boat", "Did it float? ...It doesn't matter. It was a boat.", "a paper boat"],
			["ring", "A ring out of a sweet wrapper", "A sweet-wrapper ring. That's real craft. I mean it.", "a ring out of a sweet wrapper"],
			["joke", "A very small joke", "A very small joke. Those are the hardest to make.", "a very small joke"]],
			"bright", "You told me the smallest thing you ever made was {a}. I've been trying to make one. Mine is bigger. It's still the smallest thing I've made this week."],
		["nap", "dozing", "Where's the best place for a nap?", [
			["hammock", "A hammock, in shade", "A hammock in shade. I'd sit underneath it and keep watch.", "a hammock in the shade"],
			["sofa", "The sofa, with the telly talking", "With someone talking. Good. It means you're not alone.", "the sofa, with something talking"],
			["sand", "On the sand, hat over my face", "Hat over the face. Good. The sun can't find you.", "on the sand, hat over your face"]],
			"neutral", "I found a spot for you. You said the best nap is {a}. It's down past the springs. I've checked it twice. It's quiet. Go."],
		["mend", "neutral", "Are you good at mending things?", [
			["good", "Yes. Give me a needle", "Give you a needle. Then we're two of us. That's a workshop.", "good with a needle"],
			["tape", "Everything can be fixed with tape", "Tape. Fair. Some of my best repairs were tape.", "sure everything can be fixed with tape"],
			["bad", "No. I make it worse, lovingly", "Lovingly worse. That's still mending. That's the important part.", "bad at it, but loving about it"]],
			"bright", "Your sleeve's coming loose. I fixed it while you slept on my shoulder. You said you're {a}. I wanted to save you the trouble."],
		["hum", "neutral", "Do you hum when you work?", [
			["yes", "All the time. I don't notice", "You don't notice. Everyone else does. They like it. I would.", "hum all the time without noticing"],
			["whistle", "No. I whistle. Badly", "Badly is fine. Birds whistle badly too.", "whistle badly instead"],
			["quiet", "No. I go very quiet", "Very quiet. Me too. We can work quiet together.", "go very quiet"]],
			"neutral", "I was mending the dock rope. I caught myself working like you. You said you {a}. It helped. The rope's fixed."],
		["grow", "bright", "If you had a little garden, what would you grow?", [
			["herbs", "Herbs. For tea", "Herbs for tea. We'd never need to buy chamomile again.", "herbs for tea"],
			["tomato", "Tomatoes. Too many tomatoes", "Too many tomatoes. Then you give them to everyone. Good.", "far too many tomatoes"],
			["flowers", "Flowers. Just to look at", "Just to look at. That's a good reason for anything.", "flowers, just to look at"]],
			"bright", "I asked the resort gardener for a pot. You'd grow {a}. I planted some. It's on the dock. It needs watering. We could both do that."],
		["carry", "neutral", "What do you always carry?", [
			["bag", "A bag with a snack in it", "A snack bag. Very wise. Soldiers forget that.", "a bag with a snack in it"],
			["coat", "A coat, in case", "In case. Yes. The weather changes its mind.", "a coat, in case"],
			["nothing", "Nothing. Hands free", "Hands free. Then you can hold things. Or people.", "nothing, hands free"]],
			"flustered", "You said you always carry {a}. I'm going to carry it for you today. My hands are big. They might as well be useful."],
		["rain", "neutral", "What do you do on a rainy day?", [
			["read", "Read under a blanket", "Under a blanket. I'll make the tea.", "read under a blanket"],
			["walk", "Go out in it anyway", "Anyway. Then come in and dry off. I'll have a towel.", "go out in it anyway"],
			["sleep", "Sleep until it stops", "Until it stops. The best plan.", "sleep until it stops"]],
			"neutral", "It's raining. You {a}. I've made it ready for you. That's all. Come in."],
	],
	"martin": [
		["coin", "neutral", "Call it. Heads or tails? No, really. I want to know which kind of person you are.", [
			["heads", "Heads. Always heads", "Always heads. A loyalist. The coin will learn to love you.", "heads, always heads"],
			["tails", "Tails. Underdog", "Tails, the underdog. Half the time you're right, and you're thrilled about it.", "tails, the underdog"],
			["edge", "It lands on its edge", "The edge. Oh, you're a chaos player. I'm going to have to pray for you.", "the edge"]],
			"bright", "I flipped a coin this morning and called {a}, the way you would. I won. I've decided it was you that won. I'm keeping the coin anyway."],
		["sure", "neutral", "What's a sure thing, for you? I only bet on sure things, so this is research.", [
			["tea", "Tea fixes most things", "Tea fixes most things. That's a sure thing. Ninety-four percent.", "that tea fixes most things"],
			["dog", "A dog will always say hello", "A dog will always say hello. One hundred percent. I've never lost on dogs.", "that a dog will always say hello"],
			["sea", "The tide comes back", "The tide comes back. Odds: certain. Comforting, isn't it?", "that the tide comes back"]],
			"neutral", "You told me your sure thing is {a}. I've added it to my list. It's a short list. You're on it too, now. Don't let it go to your head."],
		["eggs", "bright", "Breakfast bet. How many eggs could you eat?", [
			["two", "Two. Like a reasonable person", "Two. Reasonable. I'd never bet against reasonable.", "two, like a reasonable person"],
			["four", "Four. Don't make me prove it", "Four! I'm absolutely going to make you prove it.", "four"],
			["none", "None. I'm a toast person", "A toast person. Fine. I'll bet on toast. How many slices?", "none, you're a toast person"]],
			"bright", "You said {a}, about eggs. I've told the resort kitchen. They've opened a book on it. The odds are good. I put my money on you."],
		["card", "neutral", "Favourite playing card? Everybody has one. Mine is the three of hearts. Nobody wants it, which is why I do.", [
			["queen", "The queen of hearts", "Popular choice. Dangerous card. You'd hold her till the end.", "the queen of hearts"],
			["joker", "The joker", "The joker. Wild. Never quite in the game. I like it.", "the joker"],
			["two", "The two of spades. Poor thing", "Poor thing. I like you for that. Nobody else does.", "the two of spades"]],
			"bright", "I found {a} in the lounge deck. I took it. Don't tell the resort. It's in my breast pocket. Next to the three of hearts. They're getting on."],
		["confess", "flustered", "Confession time. Small one. What's the most biscuits you've eaten in one go?", [
			["packet", "A whole packet", "A whole packet. Absolved. Go in peace. Bring biscuits.", "a whole packet"],
			["three", "Three. I have discipline", "Three. Discipline. I don't believe you, but you're forgiven.", "three, with discipline"],
			["tin", "I don't count. I just look at the tin later", "You just look at the tin later. That's not a confession. That's a lifestyle.", "you don't count, you look at the tin later"]],
			"neutral", "I've been carrying your confession around. Biscuits: {a}. I've told no one. I'm a priest. I've also bought you a tin."],
		["charm", "neutral", "Do you carry a lucky charm? I don't believe in luck. I believe in asking.", [
			["coin", "A foreign coin", "A coin from somewhere else. Lucky because it's lost. I like that.", "a foreign coin"],
			["nothing", "No. Luck is for people without snacks", "Luck is for people without snacks. I'm quoting you on that. In a sermon.", "nothing, because luck is for people without snacks"],
			["sock", "My lucky socks", "Lucky socks. How lucky? Do they work in the springs?", "lucky socks"]],
			"bright", "You carry {a}. I don't believe in luck. I've been carrying something too, now. It's the ferry ticket you dropped. I found it. It's been very lucky."],
		["dice", "neutral", "Roll a die in your head. What number did you get?", [
			["six", "Six. Obviously", "Six. Confident. Very confident. Suspiciously.", "six"],
			["one", "One. Of course", "One. Honest. I trust a person who rolls one in their head.", "one"],
			["four", "Four. Nobody picks four", "Nobody picks four. That's why you did. I see you.", "four, because nobody picks four"]],
			"bright", "Remember the die in your head? You rolled {a}. I've been rolling yours ever since. Mine always lands on you. Statistically impossible. I've stopped checking."],
		["rain", "neutral", "Odds on rain tomorrow. Give me a number.", [
			["half", "Fifty-fifty", "Fifty-fifty. The coward's number. The right number.", "fifty-fifty"],
			["none", "None. Not on my holiday", "Not on your holiday. Bold. I'm going to pray very hard for you.", "none, not on your holiday"],
			["all", "Certain. Bring a coat", "Certain. Pessimist. I like your preparedness.", "certain"]],
			"neutral", "You put rain at {a}, weeks ago. Look at that sky. You'd have been right. I owe you a coat. Or the other way round."],
		["sing", "flustered", "Hymn in the bath. Do you? Not hymns. Songs. Anything.", [
			["loud", "Every time, top of my voice", "Top of your voice. Wonderful. That's how hymns should be sung too.", "singing every time, at the top of your voice"],
			["one", "Only one song. Always the same one", "Only one. Faithful. I respect it.", "singing the same one song every time"],
			["no", "No. I make speeches", "Speeches! In the bath! To who?", "making speeches instead"]],
			"bright", "Someone in the springs this morning was doing what you do: {a}. I thought it was you. It was a large man from Pool Two. I listened anyway."],
		["cheat", "neutral", "Which game do you cheat at? Everyone cheats at one. It's fine. I'm a professional.", [
			["snap", "Snap. I'm fast and unrepentant", "Unrepentant. I'll have to work on you. Slowly.", "Snap, unrepentantly"],
			["monopoly", "Board games. I hide money under the board", "Under the board! I knew someone did that! It was you!", "board games, money under the board"],
			["none", "Never. I'm a saint", "A saint. I've met saints. They cheat at cards.", "nothing, because you're a saint"]],
			"bright", "We're playing tonight. I've checked under the board. You said you cheat at {a}. I'm watching. I'm also letting you."],
		["queue", "neutral", "Shortest queue or the one that's moving?", [
			["short", "Shortest. Always", "Shortest. Which never moves. A classic mistake. I love it.", "the shortest one, always"],
			["moving", "The moving one. Maths", "The moving one. You understand odds. We'll be fine together.", "the one that's moving"],
			["skip", "I find something else to do", "Something else! Revolutionary. Teach me.", "neither, you find something else to do"]],
			"neutral", "There's a queue at the springs. You'd pick {a}. I picked yours. I'm in it. Come and stand with me."],
		["bet", "bright", "What's the silliest bet you ever won?", [
			["walk", "That I could walk backwards a mile", "A mile backwards. Did you see anything you liked behind you?", "walking a mile backwards"],
			["egg", "That I could balance an egg on a spoon", "An egg on a spoon. That's a skill. That's real.", "balancing an egg on a spoon"],
			["lost", "I've never won a bet", "Never? Then I'll bet you that you'll win one. You can win it now.", "you've never won one"]],
			"bright", "I thought about your silliest bet: {a}. I've got a new one for you. I bet you'll let me buy you breakfast. Sure thing."],
	],
	"clem": [
		["joke", "bright", "Market research for the board. What's the worst kind of joke?", [
			["pun", "Puns. I love them. That's the problem", "You love the worst kind. Perfect. You'll never get a mark from me. You'll get two.", "puns, which you love"],
			["long", "The long ones that end on a pun", "The long ones! A cellist told one for forty-one minutes once. The band stood up at the end. Out of relief.", "the long ones that end on a pun"],
			["knock", "Knock-knock jokes", "Knock-knock. Who's there? A mark on the board. For honesty.", "knock-knock jokes"]],
			"bright", "I've started a new column on the board: '{name}'s favourite worst'. You said {a}. It's already the busiest column. Laura keeps adding to it."],
		["laugh", "neutral", "How do you laugh? Snort, cackle, or wheeze? I need to know what I'm aiming for.", [
			["snort", "Snort. Unfortunately", "A snort! That's the jackpot. One snort's worth three laughs.", "snort"],
			["silent", "Silent shake", "The silent shake. Hard to score. I'll watch your shoulders.", "do the silent shake"],
			["loud", "Loud. Whole-room loud", "Whole-room loud. You're good for business.", "laugh loud, whole-room loud"]],
			"bright", "I've been working on a joke for weeks. It's aimed at the way you {a}. I'm testing it tonight. Don't hold back."],
		["mark", "neutral", "What earns a mark on the board, in your book?", [
			["groan", "A good groan", "A good groan. Proper. You get the job.", "a good groan"],
			["surprise", "One that surprises me", "Surprises you. Hard. Fine. I'll aim higher.", "one that surprises you"],
			["mine", "Any of mine", "Any of yours? That's not how marks work. ...Fine, one mark.", "any of yours"]],
			"neutral", "You said a mark goes for {a}. I've changed the rules on the board. Laura's frowning. The board's never been so honest."],
		["drink", "neutral", "Barkeep's question. Walk in out of the rain: what do you order?", [
			["cocoa", "Hot chocolate, cream on top", "Cream on top. You're a customer I'd keep.", "hot chocolate with cream on top"],
			["usual", "'The usual,' even on my first visit", "'The usual,' first time. Bold. I'd give you the usual. I'd make one up.", "'the usual', even on your first visit"],
			["tea", "A pot of tea for one, and a second cup in case", "A second cup in case. In case of who? ...I'll sit with you.", "a pot of tea for one, and a second cup in case"]],
			"bright", "There's a cup on your end of the galley counter. You said when you come in out of the rain you'd want {a}. It's not raining. I made it anyway. Your tab's open."],
		["stool", "neutral", "Two flights down, in my old bar. Which stool's yours?", [
			["stairs", "The one facing the stairs", "Facing the stairs. That was my habit. You'd have made a good... never mind. Good stool.", "the one facing the stairs"],
			["end", "The end one. Even with the wobble", "The end one, with the wobble. You've been talking to the cellist.", "the end stool, even with the wobble"],
			["bar", "Right at the bar. I like to watch you work", "Watching me work. ...Fine. Sit there. Don't watch too closely. I used to be the one watching.", "right at the bar, to watch the barkeep work"]],
			"flustered", "I've been thinking about when you come down the two flights. You'll sit at {a}. I've already chalked a reserved sign. It's been up all week. Nobody's argued."],
		["board", "neutral", "If you got one line on my chalkboard, what would you write?", [
			["hello", "'Hello, Clem'", "'Hello, Clem.' That's the best line the board's ever had. Don't tell the regulars.", "'Hello, Clem'"],
			["score", "The score. Always the score", "The score. A serious person. Good.", "the score"],
			["code", "Something in a code only we can read", "A code. ...Laura told you about the specials board. Fine. I'll teach you one letter. One.", "a line in a code only we can read"]],
			"bright", "There's something new on the board: {a}. Done the way you'd do it. I copied your handwriting off the crew list. Old skills. Your l's are very strange."],
		["tip", "neutral", "What would you leave as a tip, two flights down?", [
			["coin", "One coin, polished till it shines", "A polished coin. Somebody cares. I'd keep it.", "one coin, polished till it shines"],
			["joke", "A joke on a napkin", "A joke on a napkin. That's real money in the back rooms.", "a joke on a napkin"],
			["sock", "One odd sock, for lost property", "An odd sock! For the box! You've heard about the lost-property box. Nobody beats that box.", "one odd sock, for lost property"]],
			"bright", "I found {a} on the galley counter this morning. Was that you? ...It was you. It's going on the shelf, next to the chalk."],
		["song", "neutral", "Closing time song. What do you play to empty a room nicely?", [
			["slow", "Something slow, so everyone sways out", "Sways out. Gentle. They'd leave smiling.", "something slow, so everyone sways out"],
			["loud", "Something loud, so they're glad to go", "Glad to go! Wicked. I love it.", "something loud, so they're glad to go"],
			["hum", "No song. Just hum and turn the lights down", "Hum and lights down. That's how the band did it, every night. Exactly that.", "no song, just a hum and the lights going down"]],
			"neutral", "Last night I closed up the galley the way you said: {a}. It worked. Delia went to bed and Mara stayed and swayed. Even she was nice about it."],
		["first", "bright", "I've never been anywhere just for fun. If you'd never been anywhere either, where would you go first?", [
			["sea", "The sea. Just to see it", "The sea. We're on it. ...I keep looking at it. You're right.", "the sea, just to see it"],
			["mountain", "Up a mountain, to see everything", "Up a mountain. Everything all at once. I'd need a sit-down at the top.", "up a mountain, to see everything"],
			["market", "A market in a town I can't spell", "A market in a town I can't spell. That's every town for me.", "a market in a town you can't spell"]],
			"bright", "I've started a places column. Places I've been for fun. You said the first place you'd go is {a}. I've written it first on mine too. Above Sonnet. Laura says that's disloyal."],
		["heckle", "neutral", "Somebody heckles you. What do you do?", [
			["back", "Heckle back, louder", "Louder! A natural. You'd run the room in a week.", "heckle back, louder"],
			["laugh", "Laugh. They might be right", "They might be right. Honest. Bad for business. Good for you.", "laugh, because they might be right"],
			["leave", "Leave. With dignity. And a pudding", "Leave with a pudding. That's the best exit. I know exits.", "leave with dignity and a pudding"]],
			"bright", "Somebody heckled me tonight. I did what you'd do: {a}. It worked. They bought a round. I'm crediting you."],
		["name", "neutral", "If you had a bar, what would you call it?", [
			["sit", "The Long Lie-Down", "The Long Lie-Down. Next door to mine. We'd do a deal.", "The Long Lie-Down"],
			["kettle", "The Kettle and Crumpet", "The Kettle and Crumpet. Cosy. You'd be booked out.", "The Kettle and Crumpet"],
			["noise", "Noise", "Noise. ...How did you know? That one's on my list. Twice. I might cry. I won't.", "Noise"]],
			"flustered", "I drew you a sign. For your bar. {a}. It's chalk on a bit of board. It's leaning against my door. ...Not my door. The galley door."],
		["morning", "dozing", "Up early or sleeping in? I need to know when to put the kettle on.", [
			["early", "Early. I like the quiet", "Early. You and Delia. You'll be friends.", "up early, for the quiet"],
			["late", "Late. Very late", "Very late. Good. More time for jokes.", "very late"],
			["depends", "Depends who's making breakfast", "Depends who's making breakfast. Clever. It's me. Get up.", "up depending on who's making breakfast"]],
			"bright", "Kettle's on. You said you're {a}. I timed it to you. Then I timed it again. I'm a professional."],
	],
	"delia": [
		["note", "bright", "Warden's question. What's your note? Everyone has one. Hum something. I'll know.", [
			["low", "Something low and steady", "Low and steady. Like a cello. Like the ship. I'll tune a fork to you.", "something low and steady"],
			["high", "Something high and a bit wobbly", "High and wobbly. That's a happy note. I mean that kindly.", "something high and a bit wobbly"],
			["flat", "Something flat, on purpose", "Flat on purpose. ...That's a very old trick. I like you a lot for knowing it.", "something flat, on purpose"]],
			"bright", "There's a fork in the case for you now, tuned to {a}. You hummed it once. I remembered. I'm a warden. I remember notes."],
		["quiet", "neutral", "What's the best kind of quiet there is?", [
			["snow", "Snow falling", "Snow falling. It hums, you know. Very low. Nobody believes me.", "snow falling"],
			["after", "The second after a concert ends", "Right after, before the clapping. That's the best second in the world. You've been listening.", "the second after a concert ends"],
			["kettle", "A kettle, just before it sings", "Just before it sings. Oh. That's my favourite one too. Don't tell the kettle.", "a kettle just before it sings"]],
			"neutral", "Last night the ship went quiet, like {a}. I stood in the corridor and thought about you for a whole minute. Nothing needed tuning."],
		["sound", "neutral", "Which sound would you keep in a jar, if you could?", [
			["rain", "Rain on a roof, while I'm inside", "Rain on a roof. Lovely. You can't tune rain. I've tried.", "rain on a roof while you're inside"],
			["laugh", "Somebody laughing in the next room", "In the next room. So you hear the laugh and not the joke. Oh. That's a good one.", "somebody laughing in the next room"],
			["sea", "The sea in the morning", "The sea in the morning. It's in D. I say good morning to it. That's my secret.", "the sea in the morning"]],
			"neutral", "I was up at five, and I heard {a}. I stood on the dock and thought about you for a whole minute. The sea didn't mind."],
		["early", "dozing", "Could you get up at five? Honestly.", [
			["yes", "Yes, if there's something to hear at the end of it", "Something to hear at the end of it. That's why I do it. Same reason.", "yes, if there's something to hear at the end of it"],
			["no", "Absolutely not. Never", "Never. Good. Somebody has to sleep for both of us.", "absolutely not, never"],
			["once", "Once. To see what it's like", "Once. Then you'll know. It's dark and quiet and the whole sea hums.", "once, to see what it's like"]],
			"bright", "I thought about you at five this morning. You said {a}. I didn't wake you. I kept the tea warm instead."],
		["grip", "neutral", "How do you hold a tuning fork? Some people hold it like a bird. Some like a hammer.", [
			["bird", "Like a bird. Very gently", "Like a bird. Oh. That's how the hall teaches it, and nobody ever listens. That's exactly it.", "hold it like a bird"],
			["hammer", "Like a hammer. It started it", "It started it. That's Mara's method. The fork's never been the same.", "hold it like a hammer, because it started it"],
			["watch", "I watch someone else do it", "Watch. Fine. Watch my hands. I'll be slower.", "watch someone else do it"]],
			"flustered", "I gave you a fork today. You {a}. It rang beautifully. I'll tell everyone it was me. It was you."],
		["play", "neutral", "If you could play anything tomorrow, without learning, what would it be?", [
			["cello", "The cello", "The cello. You'd sit like someone hugging a very tall friend.", "the cello"],
			["drum", "A big drum", "A big drum! Mara will want it. You'll have to fight her.", "a big drum"],
			["kazoo", "A kazoo", "A kazoo. Honest. Underrated. Nobody can play a kazoo sadly.", "a kazoo"]],
			"bright", "I found {a} at the resort market. Well. A picture of one. I bought the picture. You'll learn. I'll tune it."],
		["grow", "neutral", "Garden question. What should grow by a fountain?", [
			["roses", "Roses. Too many roses", "Too many roses. Is there another amount?", "too many roses"],
			["moss", "Moss. Soft, quiet moss", "Moss. Oh. Moss listens. Most people don't know that.", "soft, quiet moss"],
			["herbs", "Herbs, so it smells nice when you sit", "Herbs. Clever. You'd sit longer. Everybody would.", "herbs, so it smells nice when you sit"]],
			"bright", "There's a new pot on the dock: {a}. You said that's what grows by a fountain. I've put it nearest the bucket. It's the best spot."],
		["tea", "neutral", "Tea question. How do you take it?", [
			["milk", "Milk, no sugar", "Milk, no sugar. Steady. A very in-tune cup.", "milk, no sugar"],
			["sweet", "Very sweet", "Very sweet. A cheerful cup. I'll stop judging. I'm not judging.", "very sweet"],
			["black", "Black, and strong", "Black and strong. A serious person. I'll put the kettle on early.", "black and strong"]],
			"bright", "Tea, done your way: {a}. I made it on purpose. The kettle sang flat the whole time. I didn't fix it."],
		["fork", "bright", "If you had your own fork, what would you call it? My low E is called Tuesday.", [
			["hum", "Hum", "Hum! Hum and Tuesday. They'd get on.", "Hum"],
			["bob", "Bob", "Bob. Cheerful. Tuesday's very serious. She needs a friend.", "Bob"],
			["tues2", "Tuesday Two", "Tuesday Two. Respectful. A tribute fork.", "Tuesday Two"]],
			"bright", "I tuned you a fork. It's in the case. I've labelled it {a}, like you said. It's ringing already. It likes you."],
		["hum", "neutral", "What do you hum when nobody's listening?", [
			["nothing", "Nothing. I'm not a hummer", "Everybody's a hummer. You just haven't caught yourself. I'll catch you.", "nothing at all"],
			["shanty", "Something from the ship. A shanty", "A shanty. In what key? ...Never mind. Don't tell me. I'll find out.", "a sea shanty"],
			["made", "Something I made up", "Something you made up. Oh. Hum it to me one day. I won't fix it.", "something you made up"]],
			"flustered", "Somebody hummed {a} in the corridor last night. I knew it was you before I knew I knew. I didn't fix a single note."],
		["morning", "dozing", "How should a morning start?", [
			["slow", "Slowly. Nobody talks", "Slowly. Nobody talks. You'd like the hall at dawn.", "slowly, with nobody talking"],
			["loud", "With music, loud", "Loud! I'll warn the sea.", "with loud music"],
			["hello", "By saying good morning to something", "Saying good morning to something. ...You've seen me at the rail. Haven't you. Don't tell anyone.", "by saying good morning to something"]],
			"bright", "This morning started the way you said: {a}. I tried it on the dock. I'm trying it again tomorrow."],
		["shape", "neutral", "Best shape for a garden?", [
			["rings", "Rings, round a fountain", "Rings. Like home. Oh. You'd love the Gardens.", "rings round a fountain"],
			["wild", "No shape. Let it go wild", "Wild. ...I'd have to stop checking it. I could try. I could try.", "no shape at all, just wild"],
			["path", "A path that goes somewhere secret", "A secret path. I know a bench at the end of one. I'll show you.", "a path that goes somewhere secret"]],
			"flustered", "You said the best shape for a garden is {a}. I've moved every pot on the dock. People are starting to ask. I've told them it's a secret."],
	],
	"charlotte": [
		["light", "neutral", "What's the nicest light? Not fire. I mean, not just fire. Any light.", [
			["candle", "One candle in a dark room", "One candle. Small. On purpose. ...That's what I'm trying to do.", "one candle in a dark room"],
			["sun", "Sun through leaves", "Sun through leaves. Pretty. Not something I can set fire to. Good.", "sun through leaves"],
			["lamp", "A lamp left on for me", "A lamp left on for you. Oh. That's the warmest one.", "a lamp left on for you"]],
			"flustered", "I practised the small flame again. I thought about {a}, the way you said. It came up small. First go. Don't read into it. Read into it a little."],
		["slip", "neutral", "If you wrote one slip for my jar, what would it say? I won't read it. I'll read it.", [
			["good", "'You did a good job today'", "'You did a good job today.' ...I'll keep that one on top.", "'You did a good job today'"],
			["small", "'Small is brave too'", "'Small is brave too.' Don't. Don't make me cry in a spell room.", "'Small is brave too'"],
			["snack", "'Have a snack'", "'Have a snack.' Practical. I'll obey.", "'Have a snack'"]],
			"neutral", "I wrote your slip and put it in the jar. {a}. I read it every morning. Every single one. It's working."],
		["hat", "bright", "Hats: are you a hat person?", [
			["big", "A big floppy one", "Big and floppy. I'll steal it. I need the shade.", "a big floppy one"],
			["cap", "A cap, backwards", "Backwards. Bold. Very bold.", "a cap, backwards"],
			["none", "No hat. I burn", "No hat and you burn. We're doomed. Let's share mine.", "no hat, and you burn"]],
			"neutral", "I bought you a hat at the resort shop. You said {a}. It's the right sort. I didn't set it on fire. I was very careful."],
		["burn", "flustered", "Do you burn in the sun? I go pink. Then pinker. Then orange.", [
			["pink", "Pink, then peeling", "Pink, then peeling. Same. We'll peel together.", "pink, then peeling"],
			["tan", "I just go brown", "You just go brown. Unfair. Deeply unfair.", "just brown"],
			["freckle", "Freckles. Hundreds", "Hundreds! I'll count them. That's a joke. Maybe.", "freckles, hundreds"]],
			"flustered", "My nose is pink. I thought of you. You said you go {a}. I've brought you cream. And a cold flannel. And another flannel for me."],
		["smoke", "neutral", "Do you like the smell of a campfire? Some people hate it. I need to know.", [
			["love", "Love it. Like a hug", "Like a hug. A smoky hug. Good.", "you love it, like a hug"],
			["hate", "No. It gets in my clothes", "Gets in your clothes. Sorry. ...I'll stand downwind.", "you hate it getting in your clothes"],
			["mixed", "Only if there are marshmallows", "Only with marshmallows. Fair. I'm good at marshmallows.", "only if there are marshmallows"]],
			"bright", "There's a fire on the beach tonight. Small. Mine. You said {a}, so I brought marshmallows and a spare jumper. All the marshmallows. I've been toasting since sunset."],
		["spell", "bright", "If you had one small spell, just one, what would it do?", [
			["warm", "Warm up cold tea", "Warm up cold tea. I can do that! I can actually do that.", "warm up cold tea"],
			["find", "Find lost keys", "Lost keys. Practical. Very practical.", "find lost keys"],
			["toast", "Make perfect toast", "Perfect toast. Small flame. I'm going to try. Get the bread.", "make perfect toast"]],
			"bright", "I learned your spell. You said it'd {a}. I did it. It worked. I did it four times. Don't tell the spell room. It isn't in the book."],
		["warm", "neutral", "Hot-blooded or cold-blooded? Are you always warm or always cold?", [
			["cold", "Always cold. Cold feet", "Cold feet. I can help. I'm a walking hot-water bottle.", "always cold, with cold feet"],
			["warm", "Always warm. Too warm", "Too warm. Same. We'll sit apart. No. We won't.", "always too warm"],
			["middle", "Just right", "Just right. Of course you are.", "just right"]],
			"flustered", "You're {a}. I've been thinking about that. I'm a fire witch. I can be helpful. I can be very helpful."],
		["toast", "neutral", "How do you like your toast?", [
			["light", "Barely toasted", "Barely. Gentle. I'll try.", "barely toasted"],
			["dark", "Very dark. Nearly charcoal", "Nearly charcoal. I'm your witch.", "very dark, nearly charcoal"],
			["butter", "Doesn't matter as long as there's butter", "As long as there's butter. Practical. Good.", "any way at all, as long as there's butter"]],
			"bright", "I made toast, {a}. Exactly. I've been practising. I only burned three. That's my best ever."],
		["firework", "bright", "Which colour firework is the best one?", [
			["gold", "Gold. The ones that hang", "The ones that hang. They wait before they fall. Lovely.", "gold, the ones that hang"],
			["red", "Red. Loud and red", "Loud and red. Like me. ...That came out wrong. Right. It came out right.", "red, loud and red"],
			["blue", "Blue. Hard to make", "Hard to make. You like a challenge.", "blue, because it's hard to make"]],
			"flustered", "For the festival, I'm doing one spark. One. It's {a}. It's for you. Don't tell Mara. She'll want a big one."],
		["book", "neutral", "What do you read on holiday?", [
			["thick", "Something very thick", "Very thick. A brick. Brave.", "something very thick"],
			["mystery", "A mystery. I guess the end", "You guess the end. Annoying. Lovely. Annoying.", "a mystery, and you guess the end"],
			["none", "Nothing. I look at the sea", "Look at the sea. Better than most books.", "nothing, you look at the sea"]],
			"neutral", "I've been reading. You said on holiday you'd go for {a}. I tried it. I fell asleep. I woke up happy. I'm counting that."],
		["plunge", "flustered", "Cold plunge pool: in or out?", [
			["in", "In. Scream. Out", "In, scream, out. A plan. A good plan.", "in, scream, out"],
			["toe", "One toe. Then no", "One toe. Then no. Sensible.", "one toe, then no"],
			["never", "Never. I'm staying warm", "Never. Staying warm. Good. Stay near me.", "never, you're staying warm"]],
			"bright", "I went in the cold plunge today. You said you'd go {a}. I did it your way. I steamed. The attendant wrote it in her log."],
		["jar", "neutral", "If you kept a jar, what would go in it?", [
			["shells", "Shells", "Shells. Pretty. Easy to find.", "shells"],
			["buttons", "Buttons", "Buttons. Every button a story.", "buttons"],
			["notes", "Little notes, like yours", "Like mine. ...Oh. I'll give you a slip to start.", "little notes, like mine"]],
			"bright", "I started you a jar. It's on the bridge. It's for {a}, like you said. There's one in it already. I'm not saying which."],
	],
	"mara": [
		["bear", "bright", "If you had a bear like Gerald, what would you call it?", [
			["kevin", "Kevin", "KEVIN. Oh, that's good. Gerald and Kevin. A team.", "Kevin"],
			["sir", "Sir Fluff", "Sir Fluff! A knight! Gerald's jealous.", "Sir Fluff"],
			["gerald", "Gerald. There's only one name", "There's only one name. You get it. You really get it.", "Gerald, because there's only one name"]],
			"bright", "I told Gerald about your bear. You'd call him {a}. Gerald says hello. He wants to meet him. I said I'd ask. I'm asking."],
		["sugar", "neutral", "How many sugars? I take four. Don't look at me like that.", [
			["none", "None", "NONE? How do you live? I'm worried about you.", "none"],
			["two", "Two, like a normal person", "Two. Coward. I love you anyway.", "two, like a normal person"],
			["five", "Five. I win", "FIVE! You win. I've never been beaten. I'm proud of you.", "five"]],
			"bright", "Coffee. You said {a}. I made it right. I didn't put four in. I wanted to. I didn't."],
		["laugh", "neutral", "Do you laugh loud? I need to know if I'm the loudest.", [
			["loud", "Louder than you", "LOUDER THAN ME. We'll see. We'll test it.", "laugh louder than me"],
			["giggle", "I giggle. Quietly", "A giggle! Small! Cute. I'll make it loud.", "giggle quietly"],
			["silent", "I don't make a sound. I just shake", "You shake! I'll hug you so I can feel it.", "laugh without a sound, shaking"]],
			"bright", "I made you laugh tonight. You said you {a}. I watched. You were right. I'm writing it to Nadir."],
		["letter", "neutral", "How do you sign off a letter?", [
			["love", "'Love,' and then my name", "'Love.' Simple. I like simple.", "with 'Love,' and then the name"],
			["cheers", "'Cheers'", "'Cheers'. Short. Nadir would like you. He signs one line.", "with 'Cheers'"],
			["doodle", "With a little drawing", "A drawing! What drawing? Draw one now.", "with a little drawing"]],
			"neutral", "I wrote to Nadir. I signed it {a}. Like you do. He'll know something's up. Something is up."],
		["arm", "bright", "Arm-wrestle. Would you?", [
			["yes", "Yes. I'll lose, but yes", "You'll lose. But you'll try. That's the good part.", "yes, even if you'd lose"],
			["no", "No. I'd cheat", "Cheat! How? Tell me. No, show me.", "no, you'd cheat"],
			["tickle", "Only if tickling counts", "TICKLING DOESN'T COUNT. ...Does it?", "only if tickling counts"]],
			"bright", "Rematch. You said {a}. I've been training. Not for you. For me. Mostly for you."],
		["still", "neutral", "Can you sit still? I'm learning. It's hard.", [
			["yes", "Yes. For hours", "Hours! Teach me. Slowly. I'll fidget.", "yes, for hours"],
			["no", "No. I wriggle", "Wriggle! Same! Let's wriggle together.", "no, you wriggle"],
			["sleep", "Only when I'm asleep", "Only asleep. Honest. Same.", "only when you're asleep"]],
			"neutral", "I sat still today. Ten minutes. I thought about you. You said {a}. I did it for both of us. It was horrible. It was good."],
		["bag", "bright", "If you named a punching bag, what would you call it?", [
			["monday", "Monday", "MONDAY. Hit it. Every week. Perfect.", "Monday"],
			["boss", "The Boss", "The Boss. Ha. I know a few.", "The Boss"],
			["dave", "Dave", "Dave. Poor Dave. He did nothing. That's why it's funny.", "Dave"]],
			"bright", "I named my bag {a}. Like you said. I've been hitting it. It's going well. Dave's not happy."],
		["cheer", "bright", "What would you shout from the side at a race?", [
			["go", "'GO ON!'", "GO ON! Good. Loud. Simple.", "'GO ON!'"],
			["name", "Their name, wrong", "Wrong name! I love it. They'd turn round.", "my name, but wrong"],
			["snack", "'THERE ARE SNACKS AT THE END'", "THERE ARE SNACKS AT THE END. Best motivation.", "'THERE ARE SNACKS AT THE END'"]],
			"bright", "I ran on the beach today. I shouted at myself like you said you would: {a}. I went faster. People looked. I didn't care."],
		["snack", "neutral", "What do you eat after training? Or after anything?", [
			["toast", "Toast. A stack", "A stack. Yes. Good.", "a stack of toast"],
			["fruit", "Fruit. Sensibly", "Sensibly. Ugh. Fine. Good.", "fruit, sensibly"],
			["cake", "Cake. I earned it", "Cake. You earned it. You always earn it.", "cake, earned"]],
			"bright", "After training I had {a}. Like you. Delia caught me. She's started leaving it out for me. I think that's because of you."],
		["sing", "neutral", "Do you sing loud? On a boat, maybe?", [
			["loud", "Loud and wrong", "Loud and wrong! My favourite kind.", "sing loud and wrong"],
			["quiet", "Quietly. Under my breath", "Under your breath. I'll lean in.", "sing quietly under your breath"],
			["never", "Never in front of anyone", "Never in front of anyone. Then sing behind me.", "never sing in front of anyone"]],
			"flustered", "I sang tonight. Loud. You said you {a}. I didn't care. I wanted you to hear."],
		["nap", "dozing", "Nap. Where? Gerald likes the pillow. I like the floor.", [
			["floor", "The floor. Like you", "The floor! Finally. A floor person.", "the floor, like me"],
			["bed", "A proper bed. Blankets", "Blankets. Soft. Fine. Soft is fine.", "a proper bed with blankets"],
			["anywhere", "Anywhere I sit down", "Anywhere! You're a pro. Respect.", "anywhere you sit down"]],
			"dozing", "I napped today. You said {a}. So I did. Gerald came too. It was the best nap. Don't tell anyone I napped."],
		["shoes", "neutral", "Last one. What shoes are you wearing? Right now. Show me.", [
			["boots", "Boots. Like yours", "Like mine! Good. We can kick things.", "boots, like mine"],
			["sandals", "Sandals. It's a holiday", "It's a holiday! Right. Fine. Sandals.", "sandals, because it's a holiday"],
			["none", "None. I'm barefoot", "Barefoot! I'll carry you over the hot sand.", "barefoot"]],
			"bright", "Shoes today: {a}. Like you. Mara on holiday. Look at me. Look at me go."],
	],
}
