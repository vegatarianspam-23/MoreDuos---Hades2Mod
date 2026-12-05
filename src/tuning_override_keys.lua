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

	{ 'ColdHearted.Power', 'Power against Frozen foes' },
	{ 'ColdHearted.WeakExtend', 'Freeze seconds added per Weak' },

	{ 'BoilingBlood.HealPerPlasma', 'Health per Plasma' },
	{ 'BoilingBlood.DamagePerHit', 'Damage per hit taken' },
	{ 'BoilingBlood.MaxBonus', 'Most damage bonus' },
	{ 'BoilingBlood.HeinousAffront', 'Heinous Affront hits count' },

	{ 'ConvectiveVortex.ScorchPerHit', 'Scorch per rift hit' },
	{ 'ConvectiveVortex.DurationMultiplier', 'Rift duration multiplier' },

	{ 'BleedingHeart.BladeDamage', 'Blade damage' },
	{ 'BleedingHeart.WeakMultiplier', 'Damage multiplier on Weak foes' },

	{ 'ExplosiveSparks.Chance', 'Blast chance' },
	{ 'ExplosiveSparks.Damage', 'Blast damage' },

	{ 'GlacialAdvance.SwellChance', 'Ocean Swell chance' },
	{ 'GlacialAdvance.SwellDamage', 'Ocean Swell damage' },
	{ 'GlacialAdvance.BonusDamage', 'Alt: bonus damage of Poseidon splash' },

	{ 'KindledSpirit.DamagePerHealth', 'Scorch per Health restored' },
	{ 'KindledSpirit.HealOnHit', 'Health restored after a hit' },
	{ 'KindledSpirit.Radius', 'Nearby range' },

	{ 'SolarCorona.Pattern', "'Rounds' (3 rounds, no bounces) or 'Rings' (bouncing inner ring + far outer ring)" },
	{ 'SolarCorona.Rounds', 'Rounds: number of rounds' },
	{ 'SolarCorona.RoundFireballs', 'Rounds: fireballs per round' },
	{ 'SolarCorona.RoundDelay', 'Rounds: seconds between rounds' },
	{ 'SolarCorona.RoundOffset', 'Rounds: offset every other round by half a step' },
	{ 'SolarCorona.SizeMultiplier', 'Outermost fireball and fire puddle size multiplier (Rounds: inner rounds scale from 1; Rings: outer ring only)' },
	{ 'SolarCorona.SpeedMultiplier', 'Speed multiplier (Rounds: last round, earlier rounds scale with their distance; Rings: outer ring)' },
	{ 'SolarCorona.RangeMultiplier', 'Throw distance multiplier (Rounds: last round, first round at last / 2^(Rounds-1), the rest evenly spaced between; Rings: outer ring)' },
	{ 'SolarCorona.BaseThrowDistance', 'Normal Volcanic Crown throw distance' },
	{ 'SolarCorona.InnerFireballs', 'Rings: bouncing fireballs in the inner ring' },
	{ 'SolarCorona.BonusBounces', 'Rings: extra bounces for the inner ring' },
	{ 'SolarCorona.OuterFireballs', 'Rings: far-flying fireballs in the outer ring' },
	{ 'SolarCorona.WallBounce', 'Fireballs rebound off walls' },


	{ 'VolcanicRift.RiftDamage', 'Fissure damage' },
	{ 'VolcanicRift.FireballDamage', 'Fireball damage' },
	{ 'VolcanicRift.Fireballs', 'Fireballs per fissure' },
	{ 'VolcanicRift.PuddleDamage', 'Fire puddle damage per tick' },
	{ 'VolcanicRift.PuddleDuration', 'Fire puddle seconds' },
	{ 'VolcanicRift.RiftCooldown', 'Seconds between fissures' },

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

	{ 'SolarFlare.FirstPulseScorch', 'Scorch on the first pulse' },
	{ 'SolarFlare.PulseScorch', 'Scorch per later pulse' },
	{ 'SolarFlare.PulseInterval', 'Seconds between pulses' },
	{ 'SolarFlare.ScorchBonus', 'Extra Scorch from all sources' },
	{ 'SolarFlare.Radius', 'Starting ring radius' },
	{ 'SolarFlare.Expand', 'Ring growth multiplier' },
	{ 'SolarFlare.ProjectileGuard', 'Each pulse destroys foes\' ranged shots' },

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

	{ 'RoyalBanquet.PayHeroicPomLevels', 'Heroic boons cost Pom levels' },
	{ 'RoyalBanquet.HeroicPomLevels', 'Pom levels it costs' },

	{ 'OrbitalRing.DamagePerCast', 'Extra damage to foes in a Cast' },

	{ 'HotIron.MaxStacks', 'Most Glow stacks' },
	{ 'HotIron.PowerPerStack', 'Power per Glow stack' },
	{ 'HotIron.GlowMultiplier', 'Alt: damage multiplier vs Glow' },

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
