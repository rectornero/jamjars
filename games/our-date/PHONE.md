# Our Place: the phone

Owner: the thread "Expand Our Place into relationship stages". Code: `scripts/phone/`, `scripts/features/pocket.gd` (logic and save), `scripts/features/calls.gd`, `scripts/features/voices.gd`.

## What Nero asked (9 Dec 2026)

- 00:13: "Make the smartphone messages: group and direct, together with the calls. License-check against Mystic Messenger."
- 00:14: "The game turns vertical when in phone mode. It should be deep, and have many reply options that create long conversations that look like the character is actually typing. Make them as immersive as possible."
- 00:15: GPT Images for the chat UI too. 00:16: they also send you pictures. Voice messages maybe later (not built).

## How it works

- Opening the phone switches the window content to 720x1280 portrait (a windowed game also turns its window upright). Closing turns it back before `finished`.
- Messages: the crew's group chat (Pier Post), short notes (the older DMs), and deep chats. A deep chat is a tree in `data/chats.json`: each node's `say` plays as messages, then you pick a reply, which leads to the next node. A string is a message, `"~"` is typing that stops and starts again with nothing sent, and `{p, c}` is a photo with a caption. A node with no `opts` ends the chat. `{you}` is the player's name.
- After an evening, the person you spent it with sends the next unplayed chat for the stage you are at (getting to know, dating, together; see `scripts/features/stages.gd`). That chat replaces her short note for that evening.
- Typing: dots in a bubble and "typing…" under her name, for as long as the message would take her (`TYPING` in `phone.gd`). Aria stops and restarts on long messages, Mara sends bursts, Clem types fast, Delia types steadily. After you send, your message shows "Seen", then she starts typing. Your reply types itself into the input bar. A received message chirps in her keyboard voice. A tap or Space hurries the typing; nothing is skipped.
- No real clock: messages are dated by evening, nothing expires, nothing is missed, nothing is bought, and every reply helps a little (closeness +1).
- Calls tab: past late calls as transcripts, and voicemails.
- Art: `assets/phone/ui/wallpaper.png`, `assets/phone/ui/avatar_<id>.png`, `assets/phone/photos/<id>_<key>.png`. Until they exist, everything is drawn in code.

## Licence check: Mystic Messenger (Cheritz, 2016)

What Mystic Messenger is known for (fan wiki and reviews, not official documentation): chatrooms that open at real-world times and play as if live; missed chatrooms that can be bought back with Hourglasses (its currency); calls after chatrooms, and calls you place that cost Hourglasses; texts you can answer but not start; emails for inviting party guests; five routes over eleven days. Sources: [Chatroom Timings (fan wiki)](https://mystic-messenger.fandom.com/wiki/Chatroom_Timings), [a review](https://joelngwt.github.io/posts/game-reviews/mystic-messenger/2018-07-30-mystic-messenger.html), [Wikipedia](https://en.wikipedia.org/wiki/Mystic_Messenger). No Cheritz patent or trademark on these mechanics turned up in a quick search, which does not prove none exists.

| # | Ours | Mystic Messenger | Call |
|---|---|---|---|
| PH-001 | Chat bubbles, typing dots, read marks, reply choices | Same general phone-chat conventions | Generic interface conventions, used by every messaging app and many games. Our look is drawn by us: plum night, paper bubbles, our own fonts. Clear. |
| PH-002 | No real-time clock: chats arrive after in-game evenings and wait forever | Chatrooms open at real times and can be missed | Deliberately different (also studio rule: no time pressure). Clear. |
| PH-003 | No currency anywhere in the phone | Hourglasses buy missed chats and calls | Different. Clear. |
| PH-004 | Branching one-to-one deep chats with several replies | Group chatrooms with choices, and texts | Branching dialogue is a general game mechanic. Our scripts, characters and setting are our own. Clear. |
| PH-005 | Group chat of the crew | RFA group chatroom | Group chats are generic. Ours has no route-deciding choices, no timing. Clear. |
| PH-006 | Late calls ring at night, voicemail if you let it ring | Calls after chatrooms, calls you place for Hourglasses | Calls existed in Our Place before (calls.gd, v1.5). Different trigger, no cost. Clear. |
| PH-007 | Portrait phone mode inside a landscape game | The whole game is a phone app | Different. Clear. |
| PH-008 | Photos in messages (our art, GPT Images via the art desk) | Characters send selfies (their art) | A general feature; every picture is ours. Register each painted photo like other art desk files. Check when art lands. |
| PH-009 | Keyboard voices (Starchasers' own synth) | None of note | Ours. Clear. |

Never use: Mystic Messenger's names, characters, RFA, Hourglass, its chatroom layout with large round portraits beside each line, its UI art or its sound. Nothing here copies them.

## Mara's chats (21 Dec 2026, writing provisional)

Mara now has four deep chats at the dating stage and four at the together stage (`lovers` in the data), so the evenings after her first kiss and after your first night bring a chat each time before she goes back to short notes. They play in list order: dating `sitting_still`, `practice_hands` (an egg named Gerald the Fourth, practising gentle hands), `toast` (nine slices, Sir the toaster is innocent), `three_words` (Nadir wants three words about you); together `nadir_wrote_back`, `crab_story` (she fell asleep mid-story; the rules of us), `parcel` (Nadir sends you hand wraps in your size: "softer" underlined), `the_sign` (a motto for Gerald's Gym). The six new ones carry `"draft": "provisional ..."` in `data/chats.json` until Nero reads them. Test: `tests/mara_chats_test.gd`.

Photos waiting for paint (until then they show as a soft card in her colour): `mara_egg.png`, `mara_toast_row.png`, `mara_wraps.png`, `mara_gym_sign.png`. The briefs are the captions in `data/chats.json`.

## Not built yet

- Incoming late calls inside the vertical phone (they still ring full screen, in landscape).
- More deep chats for Delia and Clem at the dating and together stages (they have one each).
- Voice messages (Nero: "maybe in the future").
