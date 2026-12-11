# Raid Check addon

A small WoW Forever addon that gets player names out of the game and into [raid-check.com](https://raid-check.com).

- **Copy name**: right-click a player name in chat (or in the raid, party, guild or target menus) and pick *Copy name*.
- **Export raid**: open the Raid tab of the Social window (default key **O**) and click *Export raid*. Every member of your raid or party is listed, one per line, in the exact format [Check PUG](https://raid-check.com/pug) expects. You can also type `/raidcheck`.

WoW does not let addons write to the clipboard, so both features open a small window with the text already selected: press **Ctrl+C** (Cmd+C on Mac) and the window closes by itself. Then paste into Check PUG.

The menu and button are translated into English, French, German, Spanish, Italian, Portuguese, Russian, Korean and Chinese (simplified and traditional).

## Install

1. Download `RaidCheck-x.y.z.zip` from the [latest release](../../releases/latest).
2. Unzip it into `World of Warcraft\_forever_\Interface\AddOns\`, so you end up with `...\AddOns\RaidCheck\RaidCheck.toc`.
3. Restart the game, or type `/reload`, and make sure *Raid Check* is ticked in the AddOns list on the character screen.

## Notes

- Built for WoW Forever (interface 16001, client 1.60.1).
- Names are exported as `First Last`. A member who is offline or whose name the game hides (some combat situations) is left out, and the chat tells you how many.
- No saved settings, no data sent anywhere.

## Releasing (maintainer)

Raise `## Version` in `RaidCheck/RaidCheck.toc` and push to `main`: the Release workflow builds `RaidCheck-x.y.z.zip` and publishes it as release `vx.y.z`.

## License

MIT
