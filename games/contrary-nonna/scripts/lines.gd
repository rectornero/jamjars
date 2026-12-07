extends RefCounted
## Nonna Ines's lines. Warm, proud, a little salty. Teen-friendly. Picked at random by situation.

const INTRO := {
	"mon": "Where did I put my glasses... never mind. I can see the cards fine. Deal, tesoro.",
	"tue": "Eat first, then cards. No, cards first. The minestrone can wait, it's minestrone.",
	"wed": "Teo, sit behind your cousin and be quiet. Nobody likes a commentator.",
	"thu": "The lucky cardigan is on. Your grandfather never beat me in this cardigan. Not once.",
	"fri": "My hands are a bit stiff tonight. Don't you dare go easy on me.",
	"sat": "Pia! Sit, sit. Watch how it's done. My grandchild is very good, you'll see. But I'm better.",
	"sun": "Eighty-one years old and still undefeated in this kitchen. Mostly. Deal.",
}

const SHE_TAKES_BIG := [
	"Ha! Into the tin with that one.",
	"Thank you very much. Your grandfather used to make that face too.",
	"Did you see that, eh? Did you see?",
	"Eleven points. I'm counting, don't think I'm not counting.",
	"That's how we played in the old days. Hard.",
	"Into my apron. Thank you, tesoro.",
	"The Ace comes home to Nonna. As it should.",
	"Write that down, somebody. No, I'll remember it.",
	"Sixty years of practice, tesoro. Sixty.",
]
const SHE_TAKES_SMALL := [
	"Mine.",
	"I'll take it. Crumbs are still biscuits.",
	"Little by little, tesoro.",
	"Every point counts in this house.",
	"Small fish make a good soup.",
	"I'll put it with the others.",
	"Thank you, I collect those.",
	"A crumb for the old lady.",
]
const YOU_TAKE := [
	"Oh, you sly thing.",
	"Fine. Enjoy it while it lasts.",
	"Lucky. Pure luck.",
	"Hm. Your mother taught you that one.",
	"Take it, take it. I'm being generous today.",
	"Hm! Don't get used to it.",
	"Well played. I hate it. Well played.",
	"You've been practising. With whom?",
	"Fine, fine. The night is long.",
	"Your grandfather took tricks like that. Then he lost anyway.",
]
const EYEBROW_1 := [
	"...Hm.",
	"Interesting card.",
	"Are you tired, tesoro?",
	"You're very quiet tonight.",
	"Mm-hm.",
	"Funny card to play, that.",
	"Is your hand sweaty? Your hand looks sweaty.",
]
const EYEBROW_2 := [
	"You had something better than that. I know you did.",
	"Look at me. Look at me. ...Play.",
	"Teo, did you see that? No? Hm.",
	"Your grandfather did that once. He was sleeping on the sofa for a week.",
	"I've seen better play from the cat next door.",
	"You're up to something. I can smell it, like burnt garlic.",
	"Tesoro. Tesoro. What was that?",
	"Your mother did that once, in 1994. We don't talk about 1994.",
]
const EYEBROW_3 := [
	"If I find out you're being nice to me...",
	"One more card like that and the biscuits go back in the cupboard.",
	"My eyebrow is up, tesoro. You know what my eyebrow means.",
	"I am counting. I am always counting.",
	"Don't you dare feel sorry for an old woman.",
	"If this is charity, I'll throw the deck at you.",
]
const STORIES := [
	"When I was your age we played for chestnuts. I won a whole sack once. Ate them all. Sick for two days.",
	"Pia cheats at Scopa, you know. Everyone knows. Nobody says anything. That's friendship.",
	"Your grandfather proposed during a game like this. He played his Ace of Cups and asked. I took the Ace. Then I said yes.",
	"The radio said rain tomorrow. The radio always says rain. One day it will be right and we'll all be very surprised.",
	"Do you have a sweetheart? Don't answer. Play. Answer later.",
	"This table is older than your father. It has seen weddings, funerals and one very bad lasagne.",
	"I don't trust that new baker. His bread is too soft. Bread should fight back a little.",
	"When you were small you ate the Knight of Coins. Just a corner. We still play with it. Look, there.",
	"The doctor says I should rest more. I told him: I rest between hands.",
	"Your cousin Teo wants to be an influencer. I told him: influence the dishes.",
	"Never lend money to a man with clean shoes. That's all the advice you need in life.",
	"Every Sunday for sixty years, cards after lunch. You don't stop a good thing.",
	"In 1962 I beat the mayor at Briscola. He gave me a parking permit. I don't drive.",
	"My sister Rosa used to hide Aces in her sleeves. She wore short sleeves in the end. Different woman.",
	"The secret to a good ragù is time. The secret to a good game is also time. And cheating, but don't tell anyone.",
	"Your grandfather couldn't cook, couldn't sing, couldn't dance. But he could shuffle. Look how I shuffle. He taught me.",
	"When the lights went out in the storm of '78, we played by candlelight. I won that too.",
	"Signora Pia thinks she's a better cook. Her gnocchi bounce. Gnocchi should not bounce.",
	"I had a suitor before your grandfather. He let me win. I married your grandfather.",
	"Television now is all cooking shows. People watch food instead of eating it. Madness.",
	"The priest plays Scopa on Thursdays. He says God doesn't mind. God has never played him.",
	"My first job was in a button factory. I still can't throw a button away. Look in the tin. Buttons.",
	"Your cousin Teo phoned me with the camera on. I saw his ceiling for twenty minutes. Lovely ceiling.",
	"I keep the good biscuits in the bread bin. Nobody looks in the bread bin.",
]
const LAST_CARDS := [
	"No more cards to draw. Now we find out who's clever.",
	"Last cards, tesoro. Eyes on the table.",
	"The deck is done. Count with me. ...No, count on your own.",
]
const TRUMP_WIN := [
	"Trump! Never forget the trump.",
	"That's what the trump is for, tesoro.",
	"A little trump, a big smile.",
]
const CALMER := [
	"Ah, that's more like it.",
	"There's my grandchild.",
	"Good. Now you're playing.",
]
const CAUGHT := [
	"Are you letting me win? ARE YOU LETTING ME WIN? In my own kitchen?",
	"I may be old but I'm not a fool. Put the cards down. We'll play again when you mean it.",
	"Enough! I'd rather lose to the cat than win like this.",
]
const RESULT := {
	"perfect": [
		"Did you see that? By a whisker! I'm telling the whole street.",
		"A real game! You almost had me. Almost. Have a biscuit. Have two.",
		"That's how you play cards. That's how your grandfather played. Close, and in the end, I win.",
		"My heart is pounding. Is that good? It's good. Again on Sunday.",
	],
	"lovely": [
		"Good game, tesoro. You're getting better. Not better than me, but better.",
		"I won! Of course I won. Same time tomorrow?",
		"A proper evening. Take the leftover minestrone, it's in the yellow pot.",
	],
	"easy": [
		"I won, but... you were somewhere else tonight. Are you in love?",
		"Too easy. You play like your uncle Franco, and he plays like a tram.",
		"I won by a mile. Next time bring your brain, not just your face.",
	],
	"draw": [
		"Sixty each. Nobody wins, nobody sleeps. Again tomorrow.",
	],
	"won": [
		"Well. Well, well. Congratulations. ...The biscuits are on the top shelf now.",
		"You won. I'm very happy for you. Very. Go home.",
		"Congratulations. I'll tell Pia it was your birthday. It wasn't. I'll tell her anyway.",
	],
	"caught": [
		"Pity points! In this house! Shame on you, and take a biscuit for the road.",
	],
}


static func pick(arr: Array, rng: RandomNumberGenerator) -> String:
	return arr[rng.randi_range(0, arr.size() - 1)]


## Evening guests and twists: lines that only appear on their evening.
const GUESTS := {
	"wed": [
		["teo", "Nonna, I think they're-"],
		["nonna", "Shush, Teo. Commentators sit quietly."],
		["teo", "I'm just saying, that card was... interesting."],
		["teo", "Can I play next? I'd actually try to win."],
		["nonna", "Teo, if you're bored, dry the glasses."],
	],
	"sat": [
		["pia", "She's very good, your nonna. She told me so herself."],
		["nonna", "Pia, write it down. I want a record."],
		["pia", "In my day we let our grandparents win. Openly. It was polite."],
		["nonna", "Pia cheats at Scopa. Watch your pockets, tesoro."],
		["pia", "Ines, your eyebrow is doing the thing."],
	],
	"sun": [
		["nonna", "Eighty-one candles. The fire brigade has been notified."],
		["nonna", "Best present? A real game. Remember that."],
		["nonna", "Your aunt sent a card. Printed. Not even her handwriting."],
	],
	"fri": [
		["nonna", "These cards are slippery tonight. Somebody waxed them."],
		["nonna", "Which one did I play? ...Never mind, I know which one."],
	],
	"thu": [
		["nonna", "The cardigan has never lost. Not to your grandfather, not to the priest."],
	],
	"mon": [
		["nonna", "Is that a King or a Knight? ...It's a King. I knew that."],
	],
}
const PIA_GASP := [
	"Madonna! Did you see that card, Ines?",
	"I'm writing that down. Underlined.",
	"In my day that was called a present, not a card.",
	"Ines, check your purse. Something is fishy.",
	"Oh, how generous. Very, very generous.",
]

const NAMES := {"nonna": "", "teo": "Teo: ", "pia": "Pia: "}
