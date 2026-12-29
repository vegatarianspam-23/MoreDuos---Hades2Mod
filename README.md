# MoreDuos

A Hades II mod that adds 37 new Duo Boons, one for each pair in the base game. Every duo is independent and can be switched off on its own.

Please note: installing [the companion mod, BoonEdits](https://thunderstore.io/c/hades-ii/p/SWu/BoonEdits/) is highly recommended!

## Features

- New Duos across every Olympian pairing — see the Wiki tab for the full list.
- One toggle per duo in `ReturnOfModding/config/SWu-MoreDuosMod.cfg`. Nothing is all-or-nothing.

## Install

Install through a mod manager (Thunderstore or r2modman) to pull in dependencies.
To install by hand, drop the folder into `ReturnOfModding/plugins/` and make sure these are present:
Hell2Modding, ENVY, Chalk, ReLoad, SJSON, ModUtil, GodsAPI, Droppable Gods, HexReroll and MultiDressHelper.

## Configuration

The easiest way is in game: press **Insert** to open the Hell2Modding menu, and use the **MoreDuos** window (also under MoreDuos in the menu bar). Every duo has a checkbox, listed under both of its gods, and is saved as soon as you click it.

You can also edit `ReturnOfModding/config/SWu-MoreDuosMod.cfg` (created the first time you launch the game) with your mod manager's **Config editor** (Thunderstore Mod Manager or r2modman), or open the `.cfg` file directly.

MoreDuos needs Droppable Gods for some of its duos, but keeps Artemis, Athena, Dionysus and Hades out of regular boon rewards and shops by default. To let them appear, turn on their checkbox under **Experimental → Mod support** in the MoreDuos window, or set `DroppableGodRewards = true` under `Experimental` in the `.cfg`.

Don't edit the mod's `config.lua`: once the `.cfg` exists its values take priority, and `config.lua` is overwritten whenever the mod updates.

`Experimental` changes are off by default (includes limited support for Zagreus' Journey and Wrath of Olympus) -- enable at your own risk!

Be sure to relaunch the game each time you make changes to the config.

### Tuning overrides

To change the numbers behind a duo (chances, damage, durations), edit `ReturnOfModding/config/SWu-MoreDuosMod.tuning.lua`. The mod creates it the first time you launch the game, and updates never change or replace it. Every setting in the file starts inactive: its line begins with `--` and shows the default value and what it does. To change one, delete the `--` at the start of its line, set your own value, save the file and relaunch the game.

`SWu-MoreDuosMod.tuning.reference.lua`, next to it, is rewritten every launch with the current defaults, so you can find values added by later updates.

To check your changes, press **Insert** in game to open the Hell2Modding menu and expand **Tuning Overrides** in the **MoreDuos** window.

## Credits

Built on Hell2Modding, ENVY, and SGG_Modding's Chalk, ReLoad, SJSON and ModUtil. No game art and
no other modder's code is redistributed here.

- [Droppable Gods](https://github.com/excellent-ae/zannc-Droppable_Gods) and GodsAPI by zannc
  (GPL-3.0) supply Artemis, Athena, Dionysus and Hades for Family Reunion, Wishing Well and
  Pandemonium.
- [HexReroll](https://github.com/adi1998/HexReroll) by Aditya Gupta (MIT) supplies the Hex screen's
  reroll interface.
- [MultiDressHelper](https://github.com/adi1998/H2-MultiDressHelper) by Aditya Gupta (MIT) lets
  you hold more than one of Arachne's dresses at once, which Wishing Well can give you.
- [Reroll_Hammers](https://github.com/mozzarellathicc/reroll-hammers) by mozzarellathicc (MIT)
  showed how to enable Hammer rerolls.

Licences and full attribution are in
[CREDITS.md](https://github.com/vegatarianspam-23/MoreDuos---Hades2Mod/blob/main/CREDITS.md).

## Wiki

The full list of changes, offer requirements and experimental options lives on this mod's **Wiki** tab
on Thunderstore (also mirrored [on GitHub](https://github.com/vegatarianspam-23/MoreDuos---Hades2Mod/tree/main/wiki)).

## Bug Reports and Feedback

Please message @vegspam23 on discord for any issues or feedback with the mod!