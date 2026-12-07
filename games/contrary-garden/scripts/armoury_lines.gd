# The Armoury: Madam Kettlebrand (the Quartermistress). Contrary Garden (Jam Jars). Lore thread, 2026-12-07, v2 (matches look spec section 3, LIC-034).
# Voice: hushed bureaucratic clerk, euphemisms (seeds = ammunition, plants = hardware, garden = the front). Plain English, varied greetings, no catchphrase. Teen-rated.
extends RefCounted

const DEALER = {
	"name": "Madam Kettlebrand",
	"title": "Quartermistress of the Armoury"
}

# Pick a different one each visit.
const GREET = [
	"Come in, close the flap. Quietly. The flap squeaks when it's nervous.",
	"Ah. You'll be here about supplies. For the front. Obviously.",
	"Name, rank and reason for visit. Never mind. I'll write \"brawling\". It's always brawling.",
	"Fresh ammunition in today. Damp, in its crates. That's how you know it's live.",
	"Good timing. The Inquiry did its rounds at noon and found only weapons. As usual.",
	"Pay no attention to the pegboard. Those outlines are of very aggressive spears.",
	"Back again. Your file is getting thick. Thick files are respectable. Mostly.",
	"Mind the bell, it carries. Now then, what does the front require?"
]

# When the player sells an evolved plant, by species. The collector buys it as a weapon.
const SELL = {
	"daisy": [
		"Lovely bit of hardware. A rallying banner: when it falls, everyone beside it fights harder. I'll requisition it.",
		"White petals, sharp intentions. Our collector calls it a grenade with manners.",
		"Small, sincere, and willing to fall for its unit. Stamped. Requisitioned."
	],
	"fern": [
		"Shadow-issue hardware. Best deployed beside a stone, out of sight. Collectors adore it.",
		"Recorded as one ambush frond, curled. Uncurling is extra paperwork, so I'll take it as is.",
		"It sulks in the shade and strikes from there. The collector asked for exactly that."
	],
	"thistle": [
		"A perimeter device. Self-sharpening, self-planting, unfriendly to everyone. Requisitioned.",
		"Collector wants something nobody can hold. This qualifies. I'm wearing gloves to stamp it.",
		"Defensive hardware. Beat it and you go thirsty. Generals love a spiteful wall."
	],
	"rose": [
		"Duelling hardware, red finish. It gets refreshed after each victory. Very low maintenance.",
		"One duelling rose, thorns pre-sharpened. Collector specifically said not to sniff it. Noted.",
		"I'll log it as a ceremonial blade. Ceremonies get fewer questions."
	],
	"moss": [
		"Siege carpet, standard issue. Lay it down and in a hundred years the castle is yours.",
		"Soft hardware. The softness is tactical. The collector understood immediately.",
		"Ground-cover munitions. Quiet, patient and impossible to sweep up. Requisitioned."
	],
	"nightshade": [
		"Venom bell, purple class. Lose to it and you lose twice. That's two for the price of one.",
		"Dusk-ringing hardware. Collector wants it for a doorway. I don't ask about doorways.",
		"Toxic, elegant and handled through the apron. Signed, stamped, requisitioned."
	]
}

const BUY = [
	"One crate of ammunition. Sign here. Don't read it.",
	"Ammunition. For the war. Obviously.",
	"Stamped AMMUNITION. If anyone asks, it rattles because of the bullets.",
	"Keep it moist and out of direct praise. It's live.",
	"Receipt says \"tent pegs\". Keep the receipt. Lose the tent.",
	"Deploy at the front at dawn, when nobody's looking. Standard procedure."
]

const BROKE = [
	"Insufficient Mulch for this requisition. Bring me some hardware and we'll balance the ledger.",
	"The ledger says no. I don't argue with the ledger. Nobody wins against the ledger.",
	"Come back with more hardware to requisition. The crate will wait. Crates are patient. Unlike the Inquiry."
]

# Seeds of a species not yet unlocked.
const CONTRABAND = [
	"That crate needs a higher clearance. Prove yourself at the front first. Grow something grand.",
	"Restricted ammunition. Even I'm only allowed to look at the stamp.",
	"Sealed until further notice. Further notice arrives when you've brought me a final form."
]

# While the shop is open and the player is browsing.
const IDLE = [
	"Pencil's blunt. Don't touch the sharpener. It's a weapon. It's for weapons.",
	"I file everything in triplicate. One copy for me, one for the Inquiry, one I eat.",
	"Broke this horn on a filing cabinet in '38. Best fight of my career.",
	"These glasses are for reading small print. All my print is small. That's policy.",
	"If a God of Death comes by, we're a blacksmith. Practise your hammering face.",
	"The front's quiet today. Suspiciously green, too.",
	"Take your time. Browsing is a form of reconnaissance.",
	"My cardigan is regulation mint. For camouflage. In the front. The leafy part."
]
