# Contributing

Bug fixes and small improvements are welcome. For a new addon or a bigger change, open an issue first so we can agree on it before you write it.

## What fits

- Fixes, especially for things that broke after a game update.
- Making an addon work in another language.
- New bingo squares. [TyrBingo's page](addons/TyrBingo/README.md#adding-a-square) says how to add one.
- New addons that do one job and need no setup.

Out of scope: anything that plays the game for you, big interface replacements, and other WoW versions.

## Setup

[The main README](README.md#work-on-them) has the tools you need and the commands to link the addons into your game.

## Names

Every addon is named Tyr plus what it does: `TyrFish`, `TyrVendor`, `TyrBingo`. Use the same name for the folder, the TOC, the main Lua file and the saved variable (`TyrFishDB`). Slash commands are short: `/t` plus what it does, like `/tfish`.

`scripts/new Mail` creates `addons/TyrMail` with all of that in place.

## Test a change

1. Run `scripts/check`. It must pass.
2. Type `/reload` in the game. Restart the game instead if you added an addon folder.
3. Use the addon, in combat too. Many API values are hidden from addons during combat, and that's where most errors come from.
4. Type `/reload` again so the game saves the log, then run `scripts/log`. It prints the errors, the blocked actions and your `ns.log()` lines.

The API isn't the same as in retail or in older Classic versions. Look functions and events up in Blizzard's own code before you use them: `scripts/sync-ui-source` downloads it. [AGENTS.md](AGENTS.md) lists the restrictions that catch people out.

## The checks

CI runs these on every pull request:

```sh
scripts/check                      # wowlua_ls on every addon
shellcheck scripts/{check,lib.sh,link,log,new,sync-ui-source}
```

It also creates an addon from the template and checks that. The versions CI uses are in [ci.yml](.github/workflows/ci.yml).

## Pull requests

Keep it to one change, and say:

- what it changes and why;
- what you tested in the game, and what you couldn't;
- for anything players see, a screenshot.

Update the addon's README if you change a command or a setting.

## Security

Don't open a public issue for a vulnerability. See [SECURITY.md](SECURITY.md).

## License

By contributing, you agree that your contributions are licensed under the [MIT license](LICENSE).
