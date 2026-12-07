# The Armoury: seed shop disguised as a weapons shop. Contrary Garden (Jam Jars). Lore thread, 2026-12-07. Teen-rated, original.
extends RefCounted

const DEALER = {
	"name": "Madam Kettlebrand",
	"title": "Quartermistress of the Armoury"
}

const GREET = [
	"Welcome to the Armoury. Mind the crates. Mind the other crates even more.",
	"Ah, a customer with dirt under the nails. From the war, I assume. Definitely from the war.",
	"Everything here is a weapon. If it looks like a leaf, that's camouflage.",
	"Keep your voice down and your horns up. The Inquiry walks this lane on Tuesdays.",
	"Fresh shipment of ammunition in. It came in damp soil. That's for freshness. Of the ammunition.",
	"I've sold blades to three warlords and a grandmother. The grandmother was the scariest. What can I do for you?"
]

# Dealer pitching your evolved plant to a collector as a weapon.
const SELL = {
	"daisy": [
		"The collector wants something small and fearsome. I give you the Daisy: a self-sacrificing grenade. Every time it falls, its friends get tougher.",
		"Look at those petals. Razors. Very round, very white razors.",
		"It's a war banner that plants itself. You stick it in the ground and it refuses to leave. Inspiring, terrifying."
	],
	"fern": [
		"A shadow-blade. Grows best beside a stone, like any good ambush.",
		"Curls up like a fist. Uncurls like a bad mood.",
		"Feel that frond. Serrated sulking. They'll never see it coming, because it's in the shade."
	],
	"thistle": [
		"A spiked wall that walks. Well, grows. Slowly. Menacingly.",
		"This one's spite with a stem. Defeat it and you go thirsty. Every general wants one.",
		"Don't hold it there. Or there. There's no good place to hold it. That's the point."
	],
	"rose": [
		"The duellist's rose. Drinks after every victory, like a proper champion.",
		"Red as a war banner and twice as rude. Comes with its own thorns, no sharpening needed.",
		"Collector's piece. A hundred duels and still thirsty. Do not sniff it. Sniffing voids the warranty."
	],
	"moss": [
		"A siege carpet. Lay it down and your enemy's floor becomes your floor.",
		"Soft? That's the trick. They relax. Then, a hundred years later, the moss has their castle.",
		"The quietest weapon in the shop. It swallowed a king once. Slowly, but it counts."
	],
	"nightshade": [
		"Venom bell. Lose to it and you lose twice. Very popular with retired champions.",
		"Purple means poison, and poison means respect. Don't lick it. People ask.",
		"Rings at dusk for whoever stands beside it. Excellent for doorways, ambushes and awkward dinners."
	]
}

const BUY = [
	"One crate of ammunition. Stamped, sealed, and absolutely not seeds.",
	"Excellent choice. Plant... I mean deploy them at dawn, when nobody's watching.",
	"That's live ammunition, that is. Keep it moist. For safety.",
	"Pleasure doing business. If anyone asks, you bought a hammer.",
	"Crate's yours. The receipt says 'pikes'. Keep the receipt.",
	"Handle with care. It's very, very dangerous. It might sprout."
]

const BROKE = [
	"Short on Mulch? Go sell a mace. You've got maces, haven't you. The leafy kind.",
	"No Mulch, no ammunition. The Armoury doesn't run on charm, or I'd be closed.",
	"Come back when your pockets are as heavy as your horns."
]

# Seeds of a species not yet unlocked.
const CONTRABAND = [
	"Those crates are sealed, friend. Prove you can handle the lighter stuff first. Grow something grand.",
	"Restricted ammunition. Not even I know what's inside, and I've sniffed it.",
	"That's the good stuff, and it's not for greenhorns. Come back with a final form and we'll talk."
]
