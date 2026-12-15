# When the game updates

Forever runs the retail client, so both Forever builds (1.60.x) and retail patches (12.x) can change the addon API. Look here when an addon breaks after an update, when an API does something else than Blizzard's code says, or before you start a new addon.

## What changed

- **Blizzard's UI code.** Run `scripts/sync-ui-source`. It downloads the latest Forever build into `.repos/wow-ui-source` and lists the files that changed. `Blizzard_APIDocumentationGenerated/` shows changes to functions, events and payloads, and Blizzard's own addons show how they adapted. The full history is [on GitHub](https://github.com/Gethe/wow-ui-source/commits/forever).
- **Warcraft Wiki's API change notes.** They say what was removed and what replaces it, which the code doesn't. There's a page per version: [1.60.1](https://warcraft.wiki.gg/wiki/Patch_1.60.1/API_changes) for Forever, and 12.1.5 and later for retail. The pages are long, so start with the newest builds.

## Why it changed

- [Blizzard's news](https://news.blizzard.com/en-us/world-of-warcraft) announces addon policy, such as which values are hidden from addons in combat.
- The [UI and Macro forum](https://us.forums.blizzard.com/en/wow/c/guides/ui-macro/35) has Blizzard's addon policy pinned at the top.
- The [game forums](https://eu.forums.blizzard.com/en/wow/) are where players report client bugs.
- Addon authors and Blizzard's UI engineers talk in the WoWUIDev Discord.

## Update the checker

`scripts/check` only knows the API its version of wowlua_ls was made with. If it disagrees with Blizzard's code, look for a [newer release](https://github.com/TradeSkillMaster/wowlua-ls/releases); the notes say when its API data was refreshed.

Change the version and checksum in [ci.yml](../.github/workflows/ci.yml) at the same time, then run `scripts/check`. A new version can find problems the old one missed.

## What to trust

When sources disagree, trust the game first, then Blizzard's code, then the Warcraft Wiki, then Blizzard's posts. Most "WoW Forever addons" guide sites aren't checked by anyone, so don't take API facts from them.
