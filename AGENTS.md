# WoW: Forever addons

Addons for World of Warcraft: Forever (client 1.60.x, `## Interface: 16001`). Forever runs the modern client: Lua 5.1, most of the retail 12.1.5 API, and Midnight's addon restrictions. Classic Era addons and pre-12.0 retail code don't carry over.

## Layout

- `addons/<Name>/`: one folder per addon, named Tyr plus what it does: `TyrFish`, `TyrVendor`, `TyrBingo`. The folder, the `<Name>.toc`, the main Lua file and the addon name match. Slash commands are short, like `/tfish`. The addon's `README.md` is for players: keep its commands and settings current. Each has a `.wowluarc.json` with `addonRoot` and the `forever` flavor; keep both keys if you edit it, since the nearest config replaces any parent's.
- `addons/!DevLog/`: development only. It records Lua errors, blocked actions, Lua warnings and `DevLog()` calls into SavedVariables for `scripts/log`. The `!` makes it load first. Never ship it or make a released addon depend on it.
- `template/`: what `scripts/new` copies. Addons log through a local `log(...)`, also `ns.log(...)` in addons with several files, which forwards to `DevLog` when it's installed.
- `.repos/wow-ui-source/`: Blizzard's UI source for the Forever client (gitignored).

The main `README.md` is for players too: what each addon does and how to install it. Setup, tools and anything else about the code goes in `CONTRIBUTING.md`.

## Scripts

The scripts that touch the game read `WOW_DIR`, its `_forever_` folder, from the environment or from `.env` (see `.env.example`).

- `scripts/new <What>`: create `addons/Tyr<What>` from the template and link it into the game. `scripts/new Mail` makes `TyrMail`.
- `scripts/check [path…]`: run `wowlua_ls check` on every addon, or on the paths given. Exits 1 on any finding.
- `scripts/link`: symlink `addons/*` into the game's AddOns folder and drop links to deleted addons.
- `scripts/log [--all] [Name]`: print what `!DevLog` recorded in the latest session, optionally for one addon.
- `scripts/sync-ui-source`: refresh `.repos/wow-ui-source` to Blizzard's latest Forever build.

## Check the API before using it

Your memory of the WoW API is wrong for this client. Before using a function, event, payload, widget method, mixin or template, find it in `.repos/wow-ui-source/Interface/AddOns/`:

- `Blizzard_APIDocumentationGenerated/` lists every `C_*` namespace, function, event and payload the client has.
- Blizzard's own addons show how things are used, and how they work around taint and secret values.

Web guides about Forever are mostly unverified. Trust the source and what the game reports over them. If the source and the game disagree, the game wins; say so in your summary.

When the game updates, or an API acts differently from the source, follow [docs/api-changes.md](docs/api-changes.md) to find what changed.

## Restrictions

- **Secret values.** In combat, encounters and PvP, many APIs return secret values (unit health, names, auras, cooldowns, threat and more). Store them, pass them on and hand them to widgets (`bar:SetValue(hp)`), but never compare them, do arithmetic on them, call methods on them or use them as table keys. That's a Lua error, and only under restrictions, so it won't show up in casual testing. Guard with `canaccessvalue`/`issecretvalue`. `scripts/check` reports these as `secret-*`; fix them, don't suppress them.
- **No combat log.** Registering `COMBAT_LOG_EVENT_UNFILTERED` or `COMBAT_LOG_EVENT` errors. `scripts/check` doesn't catch this one.
- **No addon messages to other players inside instances.**
- **GUIDs are obfuscated.**
- **Taint.** Protected functions can't be called from addon code in combat, and touching Blizzard secure frames or their tables spreads taint. It shows up as `blocked` in `scripts/log`. Hook with `hooksecurefunc` instead of replacing Blizzard functions.

## How to work

1. Make the change.
2. `scripts/check` must pass.
3. Ask the user to `/reload`, or to restart the game if you added an addon folder. You can't do either, and nothing on disk proves a reload happened: wait for the user to say so.
4. Run `scripts/log` to see the errors, blocked actions and `ns.log` output from that session. Log the state you need to see instead of guessing at it.
5. For anything visible, ask the user to check it in game or send a screenshot. A clean log doesn't mean it looks right.

## How the client loads addons

- The client lists addon folders at launch. A new addon folder needs a full restart; new files and TOC changes load on `/reload`.
- SavedVariables load when the addon loads and are written on `/reload`, logout or exit. Editing them while the game runs does nothing: the game overwrites them.
- `scripts/log` shows the session before the latest reload, since that's when the game wrote it.

## Style

- Lua 5.1, tabs. Start each file with `local addonName, ns = ...` and share code through `ns`.
- No globals beyond the TOC's SavedVariables, `SLASH_*` and `SlashCmdList` entries, and names XML needs. Use `local` for everything else.
- TOC files are named `<Name>.toc` with `## Interface: 16001`.
- Text players see is plain and specific.
