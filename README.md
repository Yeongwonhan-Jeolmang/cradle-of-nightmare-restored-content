# Cradle of Nightmare: Restored Content

A mod for **Cradle of Nightmare** (RPG Maker VX Ace) that puts back content an update removed, exactly as it was in the **November 6 2026** build, into the **current** version of the game. Everything the current version changed since (its fixes, text corrections, new events and so on) stays as it is.

## What it restores

| What | Where |
|---|---|
| **Red Trial** side quest | The **Fairy Scale Powder** you get in the Deep Ice is a real item again (without the mod the game still gives it to you, as a blank item). Use it on the stubborn old sheep in the **Small Cemetery**: it falls asleep and lets you through to a small dream, where you find **Red Trial**, an outer layer that dresses Yue Qing in a red hood. Walking south takes you back. The sheep's "Trade" is back too. |
| **Dream of ■■■** | The **Battlegrounds** door that "wasn't locked properly" opens again, into the small crystal room behind it. |

## Install

Both ways start the same: copy this repository's [`Data`](Data) and [`Graphics`](Graphics) folders into the game folder (next to `Game.exe`). They **add** four files and replace nothing:

| File | What it is |
|---|---|
| `Data\Map450.rvdata2` | The dream with Red Trial, exactly as in the November 6 build |
| `Data\Map453.rvdata2` | "Dream of ■■■", exactly as in the November 6 build |
| `Data\RestoredContent.rvdata2` | What the script patches into the current game when it loads: the sheep and the passage (Small Cemetery), the door and the way in (Battlegrounds), the two items, and the few wall tiles around them |
| `Graphics\Characters\乐晴-蕾克.png` | Yue Qing's walking sprite in Red Trial (the top-left character on the sheet). The current game no longer has it; without it she'd be invisible while wearing the outfit |

Then add the script, one of two ways:

### Without the editor

1. **Back up the game's `Data\Scripts.rvdata2`.**
2. Copy this repository's [`Scripts.rvdata2`](Scripts.rvdata2) over it. It is the current version's own scripts with Restored Content added above **Main**, nothing else.
3. Start the game from `Game.exe`.

This replaces the whole scripts file, so it can't be combined with another ready-made `Scripts.rvdata2` (like the script pack's): to use both, add this mod with the editor instead.

### With the editor

1. Open the game in the **RPG Maker VX Ace** editor (double-click `Game.rvproj2` in the game folder) and open the **Script Editor** (F11).
2. Right-click **Main** → **Insert**, name the new slot `Restored Content`, and paste the whole of [`RestoredContent.rb`](RestoredContent.rb) into it.
3. Click **OK**, save (Ctrl+S) and start the game from `Game.exe`.

**Pictures and music:** apart from the Red Trial sprite above, the restored maps use the game's own `乐晴5`, `!Flame原版`, `!Crystal`, `!标记2`, `$铁自动门3` and `各区域默认素材小部件` characters, and the `甘茶-月の小舟` and `01_scared` music and `217161__taira-komori__horror_zone02` sound. If an update ever deletes one, that character or sound is simply missing.

## Uninstall

Leave the two restored maps first (a save made inside one of them can't be loaded without the mod). Then put your backed-up `Scripts.rvdata2` back (or delete the script's slot in the editor), and delete the four files. The two items read as blank again.

## Safety and game updates

The mod changes nothing the current game uses: the two maps (450 and 453), the two items and the two story flags it needs were all left empty by the update.

After a game update it checks again every time the game starts, and leaves out whatever the update has taken over or changed instead of overwriting it:

| If an update... | then |
|---|---|
| uses map 450 or 453 | that restored map stays out |
| uses item 367 or armor 423 | the whole Red Trial quest stays out (its events use those numbers) |
| changes the sheep's corner of the Small Cemetery | the sheep and the passage stay out |
| changes the Battlegrounds door | the door is left as the game has it |

So the game always runs as the update made it; at worst a restored part is missing until the mod is updated.

What an update can undo:

- **The script itself.** Updates usually ship a new `Data\Scripts.rvdata2`, which removes the script along with it. Add it again in the editor. The ready-made `Scripts.rvdata2` from this repository is built from version 3.0.0's scripts: **don't copy it over a newer version's** (it would put the old scripts back); wait for it to be rebuilt.
- **The four files**, if you install the update into a fresh folder: copy `Data` and `Graphics` in again.

## License

[MIT](LICENSE)
