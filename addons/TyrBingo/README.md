# TyrBingo

A 4×4 bingo card of things that happen while you play: loot a green, die from falling, catch 10 fish, buff another player, rest at a campfire. Squares fill in by themselves, and you get a banner, a sound and a chat message for each square, line and full card.

Each character has its own card. You get a new one every day, or only when you ask, if you prefer.

Drag the card to move it. Hover over a square to see what it wants and how far along you are. The gear opens the settings: show the card on login, new card every day, banners, sounds and chat messages.

If your game isn't in English, "Rest at a campfire" never fills in: the addon looks for the buff by its English name.

## Commands

| Command | What it does |
| --- | --- |
| `/tbingo` | Show or hide your card. |
| `/tbingo new` | Deal a new card now. Your current card is gone. |
| `/tbingo daily` | Get a new card every day. This is the default. |
| `/tbingo manual` | Keep your card until you ask for a new one. |

## Adding a square

1. Add it to the list in [Squares.lua](Squares.lua), with an `id` that no other square has. Each card takes 5 everyday, 4 mishap, 4 exploration and 3 fishing squares.
2. In [Triggers.lua](Triggers.lua), call `ns.advance("<id>")` when it happens. Use `ns.addDistinct("<id>", value)` to count different things, such as zones.

Don't rename or remove an `id` without a reason: a saved card that has it is replaced by a new one.
