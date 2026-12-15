<p align="center"><img alt="The word wow beside a hearthstone wearing a crown that breaks into birds, with a yellow quest mark" src=".github/banner.png" width="1280"></p>

# WoW: Forever addons

Small addons for World of Warcraft: Forever. Each one does one job, and you can install any of them on its own.

<p align="center">
  <a href="https://github.com/tyrannyme/wow/actions/workflows/ci.yml"><picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/github/tyrannyme/wow/ci.svg?variant=outline&amp;size=sm&amp;font=geist&amp;mode=dark"><img alt="CI status" src="https://shieldcn.dev/github/tyrannyme/wow/ci.svg?variant=outline&amp;size=sm&amp;font=geist&amp;mode=light"></picture></a>
  <a href="#install"><picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/badge/interface-16001-3B82F6.svg?variant=secondary&amp;size=sm&amp;font=geist&amp;mode=dark"><img alt="Interface 16001" src="https://shieldcn.dev/badge/interface-16001-3B82F6.svg?variant=secondary&amp;size=sm&amp;font=geist&amp;mode=light"></picture></a>
  <a href="LICENSE"><picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/badge/license-MIT-71717A.svg?variant=secondary&amp;size=sm&amp;font=geist&amp;mode=dark"><img alt="MIT license" src="https://shieldcn.dev/badge/license-MIT-71717A.svg?variant=secondary&amp;size=sm&amp;font=geist&amp;mode=light"></picture></a>
</p>

## The addons

| Addon | What it does |
| --- | --- |
| [TyrFish](addons/TyrFish) | Fishing on one key. With a fishing pole equipped, <kbd>F</kbd> casts, then reels in the fish. The catch is looted for you. |
| [TyrVendor](addons/TyrVendor) | Open a vendor and it sells your grey items and repairs your gear, then tells you what it earned and spent. |
| [TyrBingo](addons/TyrBingo) | A bingo card of things that happen while you play: loot a green, die from falling, buff another player. Squares fill in by themselves, and there's a new card every day. |

Each addon's page has its commands and settings.

## Install

1. [Download this repository](https://github.com/tyrannyme/wow/archive/refs/heads/main.zip) and unpack it.
2. Copy the folders you want from `addons/` into `World of Warcraft/_forever_/Interface/AddOns/`.
3. Restart the game.

Leave out `!DevLog`. It's a tool for writing addons.

These are for Forever only (client 1.60.x). They don't work on retail or on the other Classic versions.

## Work on them

Addons are plain Lua, so there's nothing to build. The scripts are written for Linux and link this checkout into the game, so a `/reload` picks up your edits. They need:

- [wowlua_ls](https://github.com/TradeSkillMaster/wowlua-ls/releases), which checks the Lua against the game's API;
- LuaJIT, for `scripts/log`;
- the [GitHub CLI](https://cli.github.com), for `scripts/sync-ui-source`.

```sh
git clone https://github.com/tyrannyme/wow.git
cd wow
cp .env.example .env   # then set WOW_DIR to your _forever_ folder
scripts/link           # link every addon into the game
scripts/check          # check every addon
```

| Where | What's there |
| --- | --- |
| [`addons/`](addons) | One folder per addon, ready to copy into the game. |
| [`addons/!DevLog/`](addons/!DevLog) | Records errors and log lines while you test. `scripts/log` prints them. |
| [`template/`](template) | What a new addon starts as. |
| [`scripts/`](scripts) | Create, link and check addons, and read the log. |
| [`docs/api-changes.md`](docs/api-changes.md) | How to find out what a game update changed. |

To start a new addon, run `scripts/new Mail`. That creates `addons/TyrMail` from the template and links it into the game. Every addon is named Tyr plus what it does.

## Contributing and security

[CONTRIBUTING.md](CONTRIBUTING.md) says what fits, how to test and what a pull request needs. Report suspected vulnerabilities as [SECURITY.md](SECURITY.md) describes, not in a public issue.

## License

[MIT](LICENSE).

This project isn't affiliated with or endorsed by Blizzard Entertainment. World of Warcraft is a trademark of Blizzard Entertainment, Inc.
