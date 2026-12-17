---@meta _


tuning_override_keys = {
	{ 'PermafrostShield.DamageCap', 'Most damage from one hit' },

	{ 'BubblingCauldron.ChanceMultiplier', 'Froth chance multiplier' },

	{ 'BitterEnd.InflictMultiplier', 'Damage multiplier' },

	{ 'BlindingSmite.DazedMultiplier', 'Zeus damage multiplier on Dazed foes' },
	{ 'BlindingSmite.BoltDamage', 'Bolt damage' },
	{ 'BlindingSmite.MinBolts', 'Fewest bolts' },
	{ 'BlindingSmite.MaxBolts', 'Most bolts' },

	{ 'DifferentLeague.DodgeBonus', 'Dodge chance near foes' },
	{ 'DifferentLeague.CharmDuration', 'Charm seconds' },
	{ 'DifferentLeague.HeartthrobDamage', 'Alt: Heartthrob damage' },
	{ 'DifferentLeague.Radius', 'Nearby range' },

	{ 'ColdHearted.PowerPerSecond', 'Power per second a foe is Frozen' },
	{ 'ColdHearted.WeakExtend', 'Freeze seconds added per Weak' },

	{ 'BoilingBlood.HealPerPlasma', 'Health per Plasma' },
	{ 'BoilingBlood.DamagePerHit', 'Damage per hit taken' },
	{ 'BoilingBlood.MaxBonus', 'Most damage bonus' },
	{ 'BoilingBlood.HeinousAffront', 'Heinous Affront hits count' },

	{ 'SpontaneousCombustion.BlastMultiplier', 'Share of leftover Scorch dealt as blast damage' },
	{ 'SpontaneousCombustion.ReplaceCinderedRitual', "Becomes Hestia's Wrath boon in place of Cindered Ritual (Wrath of Olympus)" },

	{ 'ConvectiveVortex.ScorchPerRift', 'Scorch inflicted once per rift' },
	{ 'ConvectiveVortex.RiftScale', 'Blade Rift size multiplier' },

	{ 'BleedingHeart.BladeMultiplier', 'Blade damage as a multiple of the Wound damage' },
	{ 'BleedingHeart.WeakMultiplier', 'Damage multiplier on Weak foes' },

	{ 'ExplosiveSparks.Chance', 'Blast chance' },
	{ 'ExplosiveSparks.Damage', 'Blast damage' },

	{ 'GlacialAdvance.SwellChance', 'Ocean Swell chance' },
	{ 'GlacialAdvance.SwellDamage', 'Ocean Swell damage' },
	{ 'GlacialAdvance.BonusDamage', 'Alt: bonus damage of Poseidon splash' },

	{ 'KindledSpirit.DamagePerHealth', 'Scorch per Health restored' },
	{ 'KindledSpirit.HealOnHit', 'Health restored after a hit' },
	{ 'KindledSpirit.Radius', 'Nearby range' },

	{ 'VolcanicEruption.Rounds', 'Number of rounds' },
	{ 'VolcanicEruption.RoundFireballs', 'Fireballs per round' },
	{ 'VolcanicEruption.RoundDelay', 'Seconds between rounds' },
	{ 'VolcanicEruption.RoundOffset', 'Offset every other round by half a step' },
	{ 'VolcanicEruption.SizeMultiplier', 'Outermost fireball and fire puddle size multiplier (inner rounds scale from 1)' },
	{ 'VolcanicEruption.SpeedMultiplier', 'Speed multiplier for the last round (earlier rounds scale with their distance)' },
	{ 'VolcanicEruption.RangeMultiplier', 'Throw distance multiplier for the last round (first round at last / 2^(Rounds-1), the rest evenly spaced between)' },
	{ 'VolcanicEruption.BaseThrowDistance', 'Normal Volcanic Crown throw distance' },
	{ 'VolcanicEruption.WallBounce', 'Fireballs rebound off walls' },


	{ 'VolcanicRift.RiftDamage', 'Fissure damage' },
	{ 'VolcanicRift.FireballDamage', 'Fireball damage' },
	{ 'VolcanicRift.Fireballs', 'Fireballs per fissure' },
	{ 'VolcanicRift.PuddleDamage', 'Fire puddle damage per tick' },
	{ 'VolcanicRift.PuddleDuration', 'Fire puddle seconds' },
	{ 'VolcanicRift.RiftCooldown', 'Seconds between fissures' },

	{ 'LandMine.IgnoreOwnOmegaCast', "With BoonEdits' Seismic Hammer, Land Mine's own Omega Cast doesn't shorten its recharge" },

	{ 'NastyComeback.ReflectMultiplier', 'Damage returned (100 = 10000%)' },
	{ 'NastyComeback.ReflectCap', 'Most damage returned' },
	{ 'NastyComeback.HeinousAffront', 'Heinous Affront also returns damage' },

	{ 'GoldenRule.DamagePerGold', 'Damage per Gold held' },
	{ 'GoldenRule.MaxBonus', 'Most damage bonus' },
	{ 'GoldenRule.Interest', 'Interest per location' },

	{ 'SpitefulStrength.PrimeMana', 'Magick Primed on pickup' },
	{ 'SpitefulStrength.DamagePerPrimed', 'Damage at all Magick Primed' },
	{ 'SpitefulStrength.UnscaledMultiplier', 'Multiplier with no percent-damage boon' },

	{ 'FamilyTrade.Choices', 'Boons offered on pickup' },
	{ 'FamilyTrade.ExchangeLevelBonus', 'Extra Pom levels on Sacrifice boons' },
	{ 'FamilyTrade.MaxPerSlot', 'Most boons kept per slot' },

	{ 'BloodBorn.RaiseChance', 'Raise chance' },
	{ 'BloodBorn.MaxAlive', 'Most Shamblers at once' },
	{ 'BloodBorn.DamagePerKill', 'Damage per foe slain' },
	{ 'BloodBorn.MaxBonus', 'Most damage bonus' },
	{ 'BloodBorn.PerEncounter', 'Bonus resets each encounter' },
	{ 'BloodBorn.HeinousAffront', 'Heinous Affront hits count' },

	{ 'StormFront.ScaleMultiplier', 'Gust size multiplier' },
	{ 'StormFront.SparkDamage', 'Chain lightning damage' },
	{ 'StormFront.BlitzDamage', 'Alt: Blitz damage from Gusts' },
	{ 'StormFront.BlitzInterval', 'Alt: seconds between Blitz on the same foe' },

	{ 'PlasmicCapacitor.PlasmaBonus', 'Extra Plasma effect' },
	{ 'PlasmicCapacitor.PlasmaCap', 'Plasma cap before bursts' },
	{ 'PlasmicCapacitor.ArcDamage', 'Burst damage' },
	{ 'PlasmicCapacitor.BoltRange', 'Burst range' },
	{ 'PlasmicCapacitor.SecondPlasmaChance', 'Chance Blitz leaves a second Plasma' },
	{ 'PlasmicCapacitor.GroundCap', 'Most Plasma on the ground at once' },

	{ 'SolarEclipse.DarkSpeedPerDazed', 'Speed per Dazed foe' },
	{ 'SolarEclipse.DamageMultiplier', 'Damage multiplier while Dark' },
	{ 'SolarEclipse.Duration', 'Seconds of Dark' },
	{ 'SolarEclipse.Recharge', 'Recharge seconds' },

	{ 'WarsongRally.DamagePerSpeed', 'Damage per speed bonus' },
	{ 'WarsongRally.MaxDamageBonus', 'Most damage bonus' },

	{ 'WinterSolstice.SlowVariant', '"Long" or "Quick" time slow' },
	{ 'WinterSolstice.TimeSlow', 'Time slow strength' },
	{ 'WinterSolstice.FrostAmplifier', 'Alt: Root & slow potency multiplier' },
	{ 'WinterSolstice.SquallDamage', 'Squall damage per tick' },
	{ 'WinterSolstice.SlowCooldownEnabled', 'Time slow has a cooldown' },
	{ 'WinterSolstice.SlowCooldown', 'Seconds of that cooldown' },
	{ 'WinterSolstice.GustDamage', 'Alt: gust damage' },
	{ 'WinterSolstice.GustRadius', 'Alt: gust radius' },
	{ 'WinterSolstice.GustScale', 'Alt: gust visual size' },
	{ 'WinterSolstice.GustLinger', 'Alt: seconds the gust lingers after release' },

	{ 'SolarFlare.ScorchPerTick', 'Scorch to foes inside the ring on every Prominence Flare tick' },
	{ 'SolarFlare.AllScorchBonus', 'All Scorch you inflict gets the ScorchBonus below (the Alt always has it)' },
	{ 'SolarFlare.ScorchBonus', 'Extra Scorch from all sources' },
	{ 'SolarFlare.Expand', 'Ring growth multiplier (starts at the flare\'s edge)' },
	{ 'SolarFlare.EarlyFlare', 'Prominence Flare starts as soon as the Omega Cast lands instead of when it expires (Local Climate already does this)' },
	{ 'SolarFlare.ScaleFlare', 'Prominence Flare itself grows along with the ring' },
	{ 'SolarFlare.FlareFx', 'Name prefix for the flash replayed at the grown size on each flare tick (replaces the flare\'s own flash)' },
	{ 'SolarFlare.FlareFxParts', 'Prominence Flare flash pieces copied and replayed at the grown size' },
	{ 'SolarFlare.FlareFxRadius', 'Radius the flare flash art is drawn at by default (the flare\'s base size)' },
	{ 'SolarFlare.FlareExpand', 'Optional: cap Prominence Flare\'s own growth below the ring\'s (unset = matches the ring)' },
	{ 'SolarFlare.ExpandTime', 'Seconds for the ring to finish growing' },
	{ 'SolarFlare.ProjectileGuard', 'Each pulse destroys foes\' ranged shots inside the ring' },
	{ 'SolarFlare.RingFxBase', "Ring art: 'CastCircleInApollo' (Apollo Cast circle) or 'ApolloAoERingA' (Apollo blast ring)" },
	{ 'SolarFlare.RingFxAlpha', 'Ring fill opacity (0 to 1)' },
	{ 'SolarFlare.EdgeFxAlpha', 'Ring edge opacity (0 to 1)' },
	{ 'SolarFlare.EdgeFxBase', "Ring edge art ('CastCircleEdgeGlowApollo'); set to false for no separate edge" },
	{ 'SolarFlare.RingFxStartColor', 'Ring color at the start { red, green, blue } (sun orange)' },
	{ 'SolarFlare.RingFxEndColor', 'Ring color it shifts toward { red, green, blue } (gold)' },
	{ 'SolarFlare.PulseFxAlpha', 'Opacity of the circle flash on each flare tick (0 to 1)' },
	{ 'SolarFlare.TicksPerPulse', 'Prominence Flare ticks per pulse: the ring grows a step and flashes once per pulse (1 = every tick, 2 = every other tick)' },
	{ 'SolarFlare.PulseStepTime', 'Seconds each growth step takes (0 = instant jump)' },
	{ 'SolarFlare.EndFx', 'Finish the ring with a fading circle instead of cutting it off' },
	{ 'SolarFlare.Alt.FirstPulseScorch', 'Alt: Scorch on the first pulse' },
	{ 'SolarFlare.Alt.PulseScorch', 'Alt: Scorch per later pulse' },
	{ 'SolarFlare.Alt.PulseInterval', 'Alt: Seconds between pulses' },
	{ 'SolarFlare.Alt.Radius', 'Alt: Starting ring radius' },
	{ 'SolarFlare.Alt.Expand', 'Alt: Ring growth multiplier' },
	{ 'SolarFlare.Alt.ExpandTime', 'Alt: Seconds for the ring to finish growing' },
	{ 'SolarFlare.Alt.ProjectileGuard', 'Alt: Each pulse destroys foes\' ranged shots' },
	{ 'SolarFlare.RingFxArt', 'Per ring art: Radius = its size at scale 1 (raise if the ring overshoots the Scorch area), Loop = hold it on screen' },

	{ 'TectonicCycle.Interval', 'Seconds between repeats' },

	{ 'BurntOffering.FirstPurgeGold', 'Gold for the first purge' },
	{ 'BurntOffering.ManaPerGold', 'Max Magick per Gold' },
	{ 'BurntOffering.HealthPerGold', 'Max Health per Gold' },

	{ 'SacrosanctAlms.FirstPurgeGold', 'Gold for the first purge' },
	{ 'SacrosanctAlms.ManaPerGold', 'Max Magick per Gold' },
	{ 'SacrosanctAlms.HealthPerGold', 'Max Health per Gold' },

	{ 'GildedHook.DuplicateChance', 'Duplicate chance' },
	{ 'GildedHook.PickupReward', 'Extra Hammer or mystery boon on pickup' },
	{ 'GildedHook.MysteryBoonChance', 'Mystery boon instead of a Hammer' },

	{ 'IngeniousInvention.EncountersPerHammer', 'Encounters per Hammer' },

	{ 'RoyalBanquet.WastedRarityPomLevels', 'Pom levels Heroic boons gain instead of rarity' },
	{ 'RoyalBanquet.RarityOnPom', 'Boons also gain rarity on each Pom level' },

	{ 'OrbitalRing.DamagePerCast', 'Extra damage to foes in a Cast' },

	{ 'HotIron.ScorchPerDamage', 'Scorch on Glowing foes per damage from weapon strikes (1 = 100%)' },
	{ 'HotIron.Alt.MaxStacks', 'Alt: Most Glow stacks' },
	{ 'HotIron.Alt.PowerPerStack', 'Alt: Power per Glow stack' },

	{ 'LandMine.Recharge', 'Seconds to re-arm' },
	{ 'LandMine.OmegaCastManaCost', 'Magick spent' },
	{ 'LandMine.BlastDamage', 'Blast damage' },
	{ 'LandMine.BlastSize', 'Blast size multiplier' },

	{ 'EnergyOverflow.BonusRestore', 'Extra Magick restored' },
	{ 'EnergyOverflow.MaxMana', 'Highest Magick limit' },

	{ 'AirControl.BoltDamage', 'Bolt damage' },
	{ 'AirControl.InsideProjectileSpeed', 'Foe shot speed inside' },

	{ 'TippedScales.BaseFavor', 'Favor' },
	{ 'TippedScales.BoltDamage', 'Bolt damage' },
	{ 'TippedScales.BoltCooldown', 'Seconds between bolts' },

	{ 'DiscerningTaste.Rerolls', 'Rerolls on pickup' },

	{ 'FamilyReunion.LegendaryRarityBonus', 'Legendary offer bonus' },
	{ 'FamilyReunion.DuoRarityBonus', 'Duo offer bonus' },

	{ 'IntertwinedFate.SharePerHitched', 'Extra share per Hitched foe' },
	{ 'IntertwinedFate.MaxBonus', 'Most extra share' },
	{ 'IntertwinedFate.NearbyRadius', 'Nearby range' },

	{ 'RoomTemperature.ActiveFreezeBonusDamage', 'Extra fireball damage to Frozen foes (not during cooldown)' },
	{ 'RoomTemperature.ThawDuringFreezeOnly', 'Only thaw during Freeze, not its cooldown' },

	{ 'GentleCaress.CapArmor', 'Armor capped at Max Health' },

	{ 'Pandemonium.OfferChance', 'Offer chance' },
	{ 'Pandemonium.RarityBonus', 'Rarity bonus' },
	{ 'Pandemonium.DoubleBoonChance', 'Double boon chance' },
	{ 'Pandemonium.BlessingChance', 'Blessing chance' },

	{ 'Systems.ExtraBoonRewards', 'Extra boons in the location reward pool' },
}
