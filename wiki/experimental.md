# Experimental

***Warning: WIP, less tested, disabled by default***

Each entry can be switched on in the config, under `Experimental`.

## Duos

- **Apocalyptic Storm** (Zeus × Demeter) · `ApocalypticStorm` — Replaces Storm Front. Demeter's Gusts are 30% larger and inflict 80-damage Blitz on foes that don't already have it. Blitz can stack on foes inside Gusts, adding to the damage of the Blitz already on them. Setting off one Blitz sets off every Blitz-afflicted foe at once.
  - Arctic Gale, Frigid Rush
  - Heaven Strike, Heaven Flourish
- **Boiling Blood** (Ares × Hestia) · `BoilingBlood` — Plasma restores 1 Health on pickup. Deal 10% more damage for every hit you take this location, up to 100%.
  - Grisly Gain, Visceral Impact, Meat Grinder *(BoonEdits)*, Profuse Bleeding *(BoonEdits)*
  - Flash Fry, Hot Pot, Volcanic Crown *(Snuffed Candle without BoonEdits)*
- **Convective Vortex** (Ares × Hestia) · `ConvectiveVortex` — Your Blade Rifts are 50% larger and inflict 50 Scorch once on each foe they hit. Scorch on foes in the rift builds up instead of burning down.
  - Meat Grinder
  - Flame Strike, Flame Flourish, Smolder Ring
- **Spiteful Strength** (Hera × Hephaestus) · `SpitefulStrength` — Prime 60 Magick now. Your weapon strikes deal more damage for the share of your Magick that is Primed, up to +100% at all of it. Bonus is doubled for an Attack or Special with no percentage-damage boon on it (none, Zeus, Poseidon, Hestia, Hephaestus).
  - Sworn Strike, Sworn Flourish, Engagement Ring, Nexus Rush, Born Gain
  - Volcanic Strike, Volcanic Flourish, Anvil Ring, Smithy Rush, Tough Gain
  - High Surf, Static Shock, Secret Crush, Killing Stroke, Ingenious Strike, Ingenious Flourish, Stalwart Stand, Trusty Shield
- **Volcanic Eruption** (Hephaestus × Hestia) · `VolcanicEruption` — Volcanic Crown instead releases 3 rounds of 8 fireballs in quick succession, inner to outer, scaling up in size by 0%/25%/50% per ring.
  - Volcanic Strike, Volcanic Flourish
  - Volcanic Crown *(BoonEdits)*
- **Volcanic Rift** (Hera × Hestia) · `VolcanicRift` — Your Fine Line fissures erupt into fireballs that leave fire puddles.
  - Fine Line, Sworn Blink *(More Dash Boons)*
  - Heat Rush, Volcanic Crown *(BoonEdits)*, Flame Blink *(More Dash Boons)*
- **Warsong Rally** (Apollo × Ares) · `WarsongRally` — All damage you deal is increased by your bonus move speed (including Sprinting), up to 100%. 10% faster means 10% more damage.
  - Super Nova, Perfect Image, Extra Dose, Prominence Flare
  - Grisly Gain, Visceral Impact, Meat Grinder *(BoonEdits)*, Profuse Bleeding *(BoonEdits)*

## Alternate versions

Turning one of these on replaces the regular duo in the pool.

- **Different League Alt** (Apollo × Aphrodite) · `DifferentLeagueAlt` — +15% chance to Dodge attacks from nearby foes. Whenever you Dodge an attack, create a Heartthrob that deals 100 damage.
  - Flutter Strike, Flutter Flourish, Glamour Gain
  - Solar Ring, Blinding Rush, Dazzling Display, Light Smite, Prominence Flare *(BoonEdits)*
- **Glacial Advance Alt** (Poseidon × Demeter) · `GlacialAdvanceAlt` — Poseidon's splash effects Freeze foes and deal 30 more damage.
  - Ice Strike, Ice Flourish, Arctic Ring
  - Wave Strike, Wave Flourish, Breaker Rush *(BoonEdits)*
- **Hot Iron Alt** (Hephaestus × Hestia) · `HotIronAlt` — Your Glow can stack up to 5 times, each stack increasing the Glow multiplier and expiring on its own. Your weapon strikes gain +10 power for each stack of Glow on the foe.
  - Furnace Blast, Anvil Ring *(BoonEdits)*, Smithy Rush *(BoonEdits)*
  - Flame Strike, Flame Flourish, Smolder Ring, Heat Rush, Cardio Gain
- **Solar Flare Alt** (Apollo × Hestia) · `SolarFlareAlt` — While you channel an Omega move, a ring of fire expands around you, inflicting 90 Scorch every second and destroying foes' projectiles. Inflict 50% more Scorch from all sources.
  - Flame Strike, Flame Flourish, Smolder Ring
  - Nova Strike, Nova Flourish, Solar Ring, Blinding Rush, Lucid Gain
- **Winter Solstice Alt** (Apollo × Demeter) · `WinterSolsticeAlt` — Channelling Omega moves creates a large Gust that Chills foes, and your Freeze and Chill effects make foes 50% slower.
  - Ice Strike, Ice Flourish, Arctic Ring, Frigid Rush, Tranquil Gain
  - Nova Strike, Nova Flourish, Solar Ring, Blinding Rush, Lucid Gain

## Other Boons

- **Pandemonium** (Chaos Legendary) · `Pandemonium` — ???

## Mod support

- **HermesDuos** (`Experimental.HermesDuos`, needs Wistiti-HermesDuos installed)
  - **Sacrosanct Alms** (Hermes × Hera) — New Effect: Burnt Offering's effect on a Hermes duo: give up a boon now for 500 bonus Gold, and for the rest of the night you may purge rewards for more. Gain 20% of any Gold gained this way as Max Magick and Health.
  - **Gilded Hook** (Hermes × Poseidon) — New Effect: Whenever you take a boon or a Hammer, or use an Anvil of Fates, 35% chance it is duplicated. Granting a mystery boon or a Hammer on pickup is off by default (`GildedHook.PickupReward` in tuning).
  - **Burnt Offering** is replaced with **Volcanic Rift** as the Hera x Hestia boon.
- **Droppable Gods** (`Experimental.DroppableGodRewards`) — Artemis, Athena, Dionysus and Hades appear as regular boon rewards and in shops.
- **Wrath of Olympus** (needs Wistiti-WrathOfOlympus installed)
  - While it is installed, **Boiling Blood** replaces **Spontaneous Combustion** as the Ares × Hestia duo by default.
