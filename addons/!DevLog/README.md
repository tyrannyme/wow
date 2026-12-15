# !DevLog

A tool for writing addons. It records Lua errors, blocked actions, Lua warnings and whatever your addon sends to `DevLog()`, and saves them where [`scripts/log`](../../scripts/log) can print them. If you only want to play with the addons, you don't need it.

The `!` makes it load before the others, so it sees their errors too.

## Commands

| Command | What it does |
| --- | --- |
| `/devlog` | Show how much is recorded. |
| `/devlog clear` | Empty the log. It keeps the latest 1,000 entries otherwise. |
