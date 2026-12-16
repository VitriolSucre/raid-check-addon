# Raid Check addon

A small WoW Forever addon that exports your raid roster to [raid-check.com](https://raid-check.com).

Open the Raid tab of the Social window (default key **O**) and click *Export raid*, just below the window. Every member of your raid or party is listed, one per line, in the exact format [Check PUG](https://raid-check.com/pug) expects. You can also type `/raidcheck`.

To copy a single player's name, use the game's own *Copy Character Name* in the right-click menu. The LFG Forever addon's players list has no such entry, so Raid Check adds *Copy name* to that list's right-click menu, just under the player's name.

WoW does not let addons write to the clipboard, so *Export raid* opens a small window with the text already selected: press **Ctrl+C** (Cmd+C on Mac) and the window closes by itself. Then paste into Check PUG.

The button is translated into English, French, German, Spanish, Italian, Portuguese, Russian, Korean and Chinese (simplified and traditional).

## Install

**With CurseForge**: install [Raid Check on CurseForge](https://www.curseforge.com/wow/addons/raid-check-export) (set the CurseForge app to WoW Forever).

**By hand**:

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
