---@meta _


blessing_text = {
	SWuPandemoniumBlessing = {
		DisplayName = 'Pandemonium',
		Description = 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor ' ..
			'incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis ' ..
			'nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. ' ..
			'Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu ' ..
			'fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in ' ..
			'culpa qui officia deserunt mollit anim id est laborum.',
		CombatText = {
			SWuPandemoniumDoubleBoon = '{#CombatTextHighlightFormat}Pandemonium{#Prev}!',
		},
	},

	SWuPandemoniumBlessing_Complete = {
		Description = 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor ' ..
			'incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis ' ..
			'nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. ' ..
			'Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu ' ..
			'fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in ' ..
			'culpa qui officia deserunt mollit anim id est laborum.',
	},

	SWuPandemoniumBlessing_FlavorText = {
		DisplayName = 'All of them at once, then. Why not?',
	},
}


local function wishing_well_ally_list()
	local names = { 'Artemis', 'Athena', 'Dionysus', 'Hades' }
	local tuning = mod.tuning.WishingWell
	local allies = { tuning.FieldAllies or {} }
	if config.Experimental and config.Experimental.ZagreusJourney == true then
		table.insert(allies, tuning.ZagreusAllies or {})
	end
	for _, list in ipairs(allies) do
		for _, ally in ipairs(list) do
			table.insert(names, ally.Name)
		end
	end

	local bold = {}
	for index, name in ipairs(names) do
		bold[index] = '{#BoldFormatGraft}' .. name .. '{#Prev}'
	end
	if #bold < 2 then return bold[1] or '' end
	return table.concat(bold, ', ', 1, #bold - 1) .. ' or ' .. bold[#bold]
end


duo_text = {
	PermafrostShield = {
		Name = 'Permafrost Shield',
		Description = 'You cannot take more than a limited amount of damage from any single hit.',
		CombatText = {
			SWuPermafrostShield_CombatText = '{#CombatTextHighlightFormat}Permafrost Shield',
		},
		StatLines = {
			SWuPermafrostShieldStatDisplay = { Name = 'Damage Limit per Hit:', Index = 1 },
		},
	},

	BubblingCauldron = {
		Name = 'Bubbling Cauldron',
		Description = 'Your {$Keywords.KnockbackAmplify} effects are more likely to occur, and can occur ' ..
			'more often against {$Keywords.Burn}-afflicted foes.',
		StatLines = {
			SWuBubblingCauldronChanceStatDisplay = { Name = 'Bonus {$Keywords.KnockbackAmplify} Chance:', Index = 1 },
			SWuBubblingCauldronStatDisplay = { Name = 'Recharge Time vs. {$Keywords.Burn}:', Index = 2, Suffix = ' Sec.' },
		},
	},

	BitterEnd = {
		Name = 'Bitter End',
		Description = 'Your {$Keywords.WeaponSet} strikes deal more damage whenever they inflict ' ..
			'{$Keywords.Rend} or {$Keywords.Root}.',
		StatLines = {
			SWuBitterEndStatDisplay = { Name = 'Bonus Damage:', Index = 1 },
		},
	},

	BlindingSmite = {
		Name = 'Blinding Smite',
		Description = 'Whenever a {$Keywords.Blind}-afflicted foe misses you, it is struck by ' ..
			'{#BoldFormatGraft}{$TooltipData.ExtractData.TooltipMinBolts}-' ..
			'{$TooltipData.ExtractData.TooltipMaxBolts} {#Prev}lightning bolts.',
		StatLines = {
			SWuBlindingSmiteBoltStatDisplay = { Name = 'Bolt Damage:', Index = 1 },
			SWuBlindingSmiteStatDisplay = { Name = 'Lightning Damage vs. {$Keywords.Blind}:', Index = 2 },
		},
	},

	DifferentLeague = {
		Name = 'Different League',
		Description = (mod.tuning.DifferentLeague.DodgeScaling
				and 'You have a greater chance to {$Keywords.Dodge} attacks from nearby foes. ' or '') ..
			(mod.tuning.DifferentLeague.AvoidDamage
				and 'You deal more damage to each foe based on your chance to avoid its attacks. ' or '') ..
			'Whenever you {$Keywords.Dodge} an attack, inflict {$Keywords.Charm} on the attacker for ' ..
			'{#BoldFormatGraft}{$TooltipData.ExtractData.TooltipCharmDuration} Sec.{#Prev}',
		StatLines = {
			SWuDifferentLeagueDodgeStatDisplay = { Name = 'Bonus {$Keywords.Dodge} Chance vs. Nearby Foes:', Index = 1 },
		},
	},
	DifferentLeagueAlt = {
		Name = 'Different League Alt',
		Description = (mod.tuning.DifferentLeague.DodgeScaling
				and 'You have a greater chance to {$Keywords.Dodge} attacks from nearby foes. ' or '') ..
			(mod.tuning.DifferentLeague.AvoidDamage
				and 'You deal more damage to each foe based on your chance to avoid its attacks. ' or '') ..
			'Whenever you {$Keywords.Dodge} an attack, create a {$Keywords.HeartBurst}.',
		StatLines = {
			SWuDifferentLeagueDodgeStatDisplay = { Name = 'Bonus {$Keywords.Dodge} Chance vs. Nearby Foes:', Index = 1 },
		},
	},

	ColdHearted = {
		Name = 'Cold Hearted',
		Description = 'Your {$Keywords.WeaponSet} strikes grow in {$Keywords.BaseDamage} against ' ..
			'{$Keywords.Root}-afflicted foes. Each {$Keywords.Weak} you inflict on them makes your ' ..
			'{$Keywords.Root} last {#BoldFormatGraft}+{$TooltipData.ExtractData.TooltipExtend} Sec. {#Prev}longer.',
		StatLines = {
			SWuColdHeartedPerSecondStatDisplay = { Name = 'Bonus Power per Second of {$Keywords.Root}:', Index = 1 },
		},
	},

	GoldenRule = {
		Name = 'Golden Rule',
		Description = 'You deal more damage for every {!Icons.Currency} you have, up to {#BoldFormatGraft}' ..
			'{$TooltipData.ExtractData.TooltipMaxBonus}%{#Prev}. After you exit a ' ..
			'{$Keywords.RoomAlt}, earn interest on it.',
		StatLines = {
			SWuGoldenRuleStatDisplay = { Name = 'Bonus Damage per Gold:', Index = 1 },
		},
	},

	BoilingBlood = {
		Name = 'Boiling Blood',
		Description = 'Whenever you collect {!Icons.BloodDropIcon}, restore {!Icons.Health}. You deal more ' ..
			'damage for every hit you take this {$Keywords.RoomAlt}, up to {#BoldFormatGraft}' ..
			'{$TooltipData.ExtractData.TooltipMaxBonus}%{#Prev}.',
		StatLines = {
			SWuBoilingBloodHealStatDisplay = { Name = 'Life Restored per Plasma:', Index = 1 },
			SWuBoilingBloodHitStatDisplay = { Name = 'Bonus Damage per Hit Taken:', Index = 2 },
		},
	},

	SpontaneousCombustion = {
		Name = 'Spontaneous Combustion',
		Description = 'Foes with more {$Keywords.Burn} than remaining health are slain at once. Any ' ..
			'leftover {$Keywords.Burn} is dealt as damage in a blast around them.',
		StatLines = {
			SWuSpontaneousCombustionStatDisplay = { Name = 'Leftover {$Keywords.Burn} Dealt as Damage:', Index = 1 },
		},
	},

	ConvectiveVortex = {
		Name = 'Convective Vortex',
		Description = 'Your {$Keywords.CastEX} is larger and {$Keywords.Burn} on foes inside it builds up instead of burning down.',
		StatLines = {
			SWuConvectiveVortexStatDisplay = { Name = '{$Keywords.Burn} per Rift:', Index = 1 },
			SWuConvectiveVortexSizeStatDisplay = { Name = 'Bonus {$Keywords.BladeRift} Size:', Index = 2 },
		},
	},

	BleedingHeart = {
		Name = 'Bleeding Heart',
		Description = 'Whenever you inflict {$Keywords.Rend} on a {$Keywords.Weak}-afflicted foe, create a ' ..
			'falling blade over it that deals damage equal to the {$Keywords.Rend} damage. Your falling blades ' ..
			'from {#BoldFormatGraft}Ares {#Prev}deal more damage to {$Keywords.Weak}-afflicted foes.',
		StatLines = {
			SWuBleedingHeartStatDisplay = { Name = 'Blade Damage:', Index = 1, Suffix = ' of {$Keywords.Rend}' },
			SWuBleedingHeartWeakStatDisplay = { Name = 'Blade Damage vs. {$Keywords.Weak}:', Index = 2 },
		},
	},

	ExplosiveSparks = {
		Name = 'Explosive Sparks',
		Description = 'Your effects from {#BoldFormatGraft}Hephaestus {#Prev} that inflict ' ..
			'{$Keywords.DelayedKnockback} may cause a blast where they land.',
		StatLines = {
			SWuExplosiveSparksStatDisplay = { Name = 'Blast Chance:', Index = 1 },
			SWuExplosiveSparksDamageStatDisplay = { Name = 'Blast Damage:', Index = 2 },
		},
	},

	GlacialAdvance = {
		Name = 'Glacial Advance',
		Description = 'Your {#BoldFormatGraft}Ocean Swells {#Prev}inflict {$Keywords.SlowField} on foes, ' ..
			'and might be fired whenever your splash effects hit foes.',
		StatLines = {
			SWuGlacialAdvanceChanceStatDisplay = { Name = 'Ocean Swell Chance:', Index = 1 },
		},
	},
	GlacialAdvanceAlt = {
		Name = 'Glacial Advance Alt',
		Description = 'Your splash effects from {#BoldFormatGraft}Poseidon {#Prev}inflict ' ..
			'{$Keywords.Root} and deal more damage.',
		StatLines = {
			SWuGlacialAdvanceStatDisplay = { Name = 'Bonus Wave Damage:', Index = 1 },
		},
	},

	KindledSpirit = {
		Name = 'Kindled Spirit',
		Description = 'Whenever you restore {!Icons.Health}, inflict {$Keywords.Burn} on nearby foes for ' ..
			'each point restored. After you take damage, restore some {!Icons.Health}.',
		StatLines = {
			SWuKindledSpiritStatDisplay = { Name = '{$Keywords.Burn} per Life Restored:', Index = 1 },
			SWuKindledSpiritHealStatDisplay = { Name = 'Life Restored per Hit:', Index = 2 },
		},
	},

	RoomTemperature = {
		Name = 'Room Temperature',
		Description = 'Your fireball effects from {#BoldFormatGraft}Hestia {#Prev}deal more damage to ' ..
			'{$Keywords.Root}-afflicted foes, and ' ..
			(mod.tuning.RoomTemperature.ClearFreeze and 'clear' or 'shorten') ..
			' their {$Keywords.Root} so you can inflict it again.',
		StatLines = {
			SWuRoomTemperatureDamageStatDisplay = { Name = 'Bonus Damage vs. {$Keywords.Root}:', Index = 1 },
		},
	},

	IntertwinedFate = {
		Name = 'Intertwined Fate',
		Description = (not mod.tuning.IntertwinedFate.NearbyOnly and
				'All foes are afflicted with {$Keywords.Link}. ' or
				mod.tuning.IntertwinedFate.Ripple and
				'Foes nearby to you and other {$Keywords.Link} afflicted foes are also afflicted with {$Keywords.Link}.' or
				'Nearby foes are afflicted with {$Keywords.Link}. ') ..
			'{$Keywords.Link} shares more damage for each {$Keywords.Link}-afflicted foe.',
		StatLines = {
			SWuIntertwinedFateStatDisplay = { Name = 'Bonus {$Keywords.Link} Damage per Hitched Foe:', Index = 1 },
		},
	},
	SpitefulStrength = {
		Name = 'Spiteful Strength',
		Description = 'Your {$Keywords.AttackSet} and ' ..
			'{$Keywords.SpecialSet} deal more damage the more of your {!Icons.Mana} is Primed.' ..
			'The bonus is doubled if no {$Keywords.GodBoonNoTooltip} already boosts its damage.',
		StatLines = {
			SWuSpitefulStrengthManaStatDisplay = { Name = 'Magick Primed:', Index = 1 },
			SWuSpitefulStrengthDamageStatDisplay = { Name = 'Bonus Damage at Full Prime:', Index = 2 },
		},
	},

	FamilyTrade = {
		Name = 'Family Trade',
		Description = '{$Keywords.TraitExchangeAlt} are offered whenever possible, and choosing one keeps ' ..
			'the {$Keywords.GodBoonNoTooltip} it would replace. Choose from ' ..
			'{#BoldFormatGraft}{$TooltipData.ExtractData.TooltipChoices} {#Prev}{$Keywords.GodBoonPlural} now, ' ..
			'{$Keywords.TraitExchangeAlt} first.',
		StatLines = {
			SWuFamilyTradeLevelsStatDisplay = { Name = 'Bonus {$Keywords.PomLevel} on Sacrifice:', Index = 1 },
		},
	},

	BloodBorn = {
		Name = 'Blood Born',
		Description = (mod.tuning.BloodBorn.RingSummon
				and 'Whenever a foe is slain, '
				or 'Whenever you take damage or slay a foe, you may raise ') ..
			(mod.tuning.BloodBorn.Hitch and '{$Keywords.Link}-afflicted ' or '') ..
			(mod.tuning.BloodBorn.RingSummon and 'Shamblers rise to take its place. ' or 'Shamblers. ') ..
			'You deal more damage for every foe slain this ' ..
			(mod.tuning.BloodBorn.PerEncounter and '{$Keywords.EncounterAlt}' or '{$Keywords.RoomAlt}') ..
			', Shamblers included, up to {#BoldFormatGraft}{$TooltipData.ExtractData.TooltipMaxBonus}%{#Prev}.',
		StatLines = {
			SWuBloodBornStatDisplay = { Name = 'Bonus Damage per Slain Foe:', Index = 1 },
			SWuBloodBornRaiseStatDisplay = { Name = 'Chance to Raise Shamblers:', Index = 2 },
		},
	},

	RazorShoals = {
		Name = 'Razor Shoals',
		Description = 'You can inflict {$Keywords.Rend} again sooner on {$Keywords.KnockbackAmplify}-afflicted foes.',
		StatLines = {
			SWuRazorShoalsStatDisplay = { Name = '{$Keywords.Rend} Ready After:', Index = 1, Suffix = ' Sec.' },
		},
	},

	StormFront = {
		Name = 'Storm Front',
		Description = 'Your {$Keywords.SlowField} effects from {#BoldFormatGraft}Demeter {#Prev}are larger ' ..
			'and emit chain-lightning whenever they deal damage.',
		StatLines = {
			SWuStormFrontSizeStatDisplay = { Name = 'Bonus {$Keywords.SlowField} Size:', Index = 1 },
		},
	},
	StormFrontAlt = {
		Name = 'Storm Front Alt',
		Description = 'Your {$Keywords.SlowField} effects from {#BoldFormatGraft}Demeter {#Prev}are larger ' ..
			'and rapidly inflict {$Keywords.Echo}, which goes off on {#ItalicFormat}all {#Prev}afflicted foes at once.',
		StatLines = {
			SWuStormFrontAltStatDisplay = { Name = '{$Keywords.Echo} Damage:', Index = 1 },
			SWuStormFrontAltSizeStatDisplay = { Name = 'Bonus {$Keywords.SlowField} Size:', Index = 2 },
		},
	},

	PlasmicCapacitor = {
		Name = 'Plasmic Capacitor',
		Description = 'After your {$Keywords.Echo} effects activate, foes spill {!Icons.BloodDropIcon}, sometimes twice. ' ..
			'Your {!Icons.BloodDropIcon} is more effective, and any excess you collect emits chain-lightning.',
		StatLines = {
			SWuPlasmicCapacitorBonusStatDisplay = { Name = 'Bonus Plasma Effectiveness:', Index = 1 },
		},
	},

	SolarEclipse = {
		Name = 'Solar Eclipse',
		Description = 'You move and strike faster for each {$Keywords.Blind}-afflicted foe. While they all ' ..
			'are, go {$Keywords.Invisible} and deal more damage for a few seconds.',
		StatLines = {
			SWuSolarEclipseStatDisplay = { Name = 'Damage While {$Keywords.Invisible}:', Index = 1 },
			SWuSolarEclipseSpeedStatDisplay = { Name = 'Bonus Speed per Foe:', Index = 2 },
		},
		CombatText = {
			SWuSolarEclipse_CombatText = '{#CombatTextHighlightFormat}Solar Eclipse',
		},
	},
	WarsongRally = {
		Name = 'Warsong Rally',
		Description = 'All damage you deal is increased by your bonus movement and sprint speed.',
		StatLines = {
			SWuWarsongRallyStatDisplay = { Name = 'Max Bonus Damage:', Index = 1 },
		},
	},

	WinterSolstice = {
		Name = 'Winter Solstice',
		Description = mod.tuning.WinterSolstice.SlowVariant == 'Quick'
			and 'While you {$Keywords.HoldNoTooltip} your {$Keywords.Omega}, slow down time. Surrounding foes are rapidly ' ..
				'damaged and afflicted by {$Keywords.SlowField}.'
			or 'While you {$Keywords.HoldNoTooltip} your {$Keywords.Omega}, surrounding foes are rapidly ' ..
				'damaged and afflicted by {$Keywords.SlowField}. Hold your channel for longer to slow down time.',
		StatLines = {
			SWuWinterSolsticeStatDisplay = {
				Name = mod.tuning.WinterSolstice.SlowVariant == 'Quick' and 'Slowdown Duration:'
					or 'Extra Hold Time and Slowdown Duration:',
				Index = 1,
				Suffix = ' Sec.',
			},
		},
	},
	VolcanicEruption = {
		Name = 'Volcanic Eruption',
		Description = 'After your {$Keywords.CastEX} expires, it instead releases rounds of extra fireballs in quick succession. ',
		StatLines = {
			SWuVolcanicEruptionStatDisplay = {
				Name = 'Rounds of Extra Fireballs:',
				Index = 1,
			},
		},
	},
	VolcanicRift = {
		Name = 'Volcanic Rift',
		Description = (mod.tuning.VolcanicRift.SprintTrail
			and ('Your {$Keywords.Sprint} draws a fissure that erupts into fireballs, leaving fire puddles that deal ' ..
				'{#BoldFormatGraft}{$TooltipData.ExtractData.TooltipPuddleDamage} {#Prev}damage every ' ..
				'{#BoldFormatGraft}{$TooltipData.ExtractData.TooltipPuddleInterval} Sec.{#Prev}')
			or 'Your fissures from {#BoldFormatGraft}Hera {#Prev}erupt into fireballs that leave burning fire puddles.')
			.. (mod.tuning.VolcanicRift.PuddlesScorch
				and ' All fire puddles inflict {$Keywords.Burn} equal to the damage they deal.' or ''),
		StatLines = {
			SWuVolcanicRiftStatDisplay = mod.tuning.VolcanicRift.SprintTrail
				and { Name = 'Rift Damage:', Index = 1 } or nil,
			SWuVolcanicRiftFireballStatDisplay = {
				Name = 'Fireball Damage:', Index = mod.tuning.VolcanicRift.SprintTrail and 2 or 1,
			},
		},
	},
	NastyComeback = {
		Name = 'Nasty Comeback',
		Description = 'After you take damage from an attack, inflict {$Keywords.Link} on all foes and deal damage ' ..
			'back to your attacker.',
		StatLines = {
			SWuNastyComebackStatDisplay = { Name = 'Damage Returned:', Index = 1 },
		},
	},
	WinterSolsticeAlt = {
		Name = 'Winter Solstice Alt',
		Description = 'While you {$Keywords.HoldNoTooltip} your {$Keywords.Omega}, ' ..
			'a large {$Keywords.SlowField} forms where you stand.' ..
			' Your {$Keywords.Root} and other slowing effects are more potent.',
		StatLines = {
			SWuWinterSolsticeAltFrostStatDisplay = { Name = '{$Keywords.Root} & Slow Potency:', Index = 1 },
		},
	},

	SolarFlare = {
		Name = 'Solar Flare',
		Description = 'Your {$Keywords.CastEX} expands rapidly, inflicting {$Keywords.Burn} on foes inside' ..
			(mod.tuning.SolarFlare.ProjectileGuard and ' and destroying foes\' ranged shots' or '') ..
			(mod.tuning.SolarFlare.AllScorchBonus and '. Any {$Keywords.Burn} you inflict is stronger.' or '.'),
		StatLines = {
			SWuSolarFlareTickStatDisplay = { Name = '{$Keywords.Burn} per Tick:', Index = 1 },
			SWuSolarFlareBonusStatDisplay = { Name = 'Bonus {$Keywords.Burn} Inflicted:', Index = 2 },
		},
	},

	SolarFlareAlt = {
		Name = 'Solar Flare Alt',
		Description = 'While you {$Keywords.HoldNoTooltip} your {$Keywords.Omega}, a ring of fire expands ' ..
			'around you, rapidly inflicting {$Keywords.Burn}' ..
			(mod.tuning.SolarFlare.Alt.ProjectileGuard and ' and destroying foes\' ranged shots with each pulse' or '') ..
			'. All {$Keywords.Burn} you inflict is stronger.',
		StatLines = {
			SWuSolarFlareStatDisplay = { Name = '{$Keywords.Burn} per Sec.:', Index = 1 },
			SWuSolarFlareScorchStatDisplay = { Name = 'Bonus {$Keywords.Burn} Inflicted:', Index = 2 },
		},
	},

	TectonicCycle = {
		Name = 'Tectonic Cycle',
		Description = 'Your effects that occur at the start of each {$Keywords.EncounterAlt} periodically ' ..
			'occur again.',
		StatLines = {
			SWuTectonicCycleStatDisplay = { Name = 'Cycle Interval:', Index = 1, Suffix = ' Sec.' },
		},
		CombatText = {
			SWuTectonicCycle_CombatText = '{#CombatTextHighlightFormat}Tectonic Cycle',
		},
	},

	BurntOffering = {
		Name = 'Burnt Offering',
		Description = 'For the rest of this night, you may purge rewards for {!Icons.Currency}, ' ..
			'{!Icons.ManaUp} and {!Icons.HealthUp}. Give up a ' ..
			'{$Keywords.GodBoonNoTooltip} now for bonus {!Icons.Currency}.',
		StatLines = {
			SWuBurntOfferingGoldStatDisplay = { Name = 'First-Offering Bonus Gold:', Index = 1 },
			SWuBurntOfferingPurgesStatDisplay = { Name = 'Purges per {$Keywords.Biome}:', Index = 2 },
		},
	},

	SacrosanctAlms = {
		Name = 'Sacrosanct Alms',
		Description = 'For the rest of this night, you may purge rewards for {!Icons.Currency}, ' ..
			'{!Icons.ManaUp} and {!Icons.HealthUp}. Give up a ' ..
			'{$Keywords.GodBoonNoTooltip} now for bonus {!Icons.Currency}.',
		StatLines = {
			SWuSacrosanctAlmsGoldStatDisplay = { Name = 'First-Offering Bonus Gold:', Index = 1 },
			SWuSacrosanctAlmsPurgesStatDisplay = { Name = 'Purges per {$Keywords.Biome}:', Index = 2 },
		},
	},

	GildedHook = {
		Name = 'Gilded Hook',
		Description = 'Whenever you take a {$Keywords.GodBoon} or {!Icons.Hammer}, a copy may appear.' ..
			(mod.tuning.GildedHook.PickupReward and ' Take a random one now.' or ''),
		StatLines = {
			SWuGildedHookStatDisplay = { Name = 'Duplicate Chance:', Index = 1 },
		},
		CombatText = {
			SWuGildedHookReward = '{#CombatTextHighlightFormat}Gilded Hook{#Prev}!',
		},
	},

	RoyalBanquet = {
		Name = 'Royal Banquet',
		Description = 'Your {$Keywords.GodBoonPlural} gain rarity this night' ..
			(mod.tuning.RoyalBanquet.RarityOnPom and ', and again whenever they gain {$Keywords.PomLevel}. ' or '. ') ..
			'{#BoldFormatGraft}Heroic {#Prev}Boons gain {$Keywords.PomLevel} instead.',
		StatLines = {
			SWuRoyalBanquetStatDisplay = { Name = 'Bonus Lv. for {#BoldFormatGraft}Heroic {#Prev}Boons:', Index = 1 },
		},
	},

	IngeniousInvention = {
		Name = 'Ingenious Invention',
		Description = 'Gain a random {!Icons.RandomHammer} upgrade now, and another every few ' ..
			'{$Keywords.EncounterPlural}.',
		StatLines = {
			SWuIngeniousInventionStatDisplay = { Name = '{$Keywords.EncounterPlural} per Upgrade:', Index = 1 },
		},
	},

	OrbitalRing = {
		Name = 'Orbital Ring',
		Description = 'When you {$Keywords.Cast}, move every {$Keywords.Link}-afflicted foe ' ..
			'into the binding circle. Foes caught in your {$Keywords.CastSet} take more damage.',
		StatLines = {
			SWuOrbitalRingStatDisplay = { Name = 'Damage to Foes in Cast:', Index = 1 },
		},
	},

	HotIron = {
		Name = 'Hot Iron',
		Description = 'Your {$Keywords.WeaponSet} strikes inflict {$Keywords.Burn} on foes with ' ..
			'{$Keywords.DelayedKnockback}.',
		StatLines = {
			SWuHotIronScorchStatDisplay = { Name = 'Weapon Damage as {$Keywords.Burn}:', Index = 1 },
		},
	},
	HotIronAlt = {
		Name = 'Hot Iron Alt',
		Description = 'Your {$Keywords.DelayedKnockback} can stack on foes, and they take more damage from ' ..
			'your {$Keywords.WeaponSet} strikes for each stack.',
		StatLines = {
			SWuHotIronPowerStatDisplay = { Name = 'Bonus Power per Stack:', Index = 1 },
		},
	},

	LandMine = {
		Name = 'Land Mine',
		Description = 'When a foe enters your {$Keywords.CastSet}, use {!Icons.Mana} to turn it into your ' ..
			'{$Keywords.CastEX}, then cause a blast that deals ' ..
			'{#BoldFormatGraft}{$TooltipData.ExtractData.TooltipBlastDamage} {#Prev}damage in the area.',
		StatLines = {
			SWuLandMineManaStatDisplay = mod.tuning.LandMine.UseFixedManaCost
				and { Name = 'Magick Cost:', Index = 1 } or nil,
			SWuLandMineFuseStatDisplay = not mod.tuning.LandMine.UseFixedManaCost
				and { Name = 'Blast After:', Index = 1, Suffix = ' Sec.' } or nil,
			SWuLandMineRechargeStatDisplay = { Name = 'Recharge Time:', Index = 2, Suffix = ' Sec.' },
		},
		CombatText = {
			SWuLandMine_CombatText = '{#CombatTextHighlightFormat}Land Mine',
		},
	},

	EnergyOverflow = {
		Name = 'Energy Overflow',
		Description = 'You restore more {!Icons.Mana}. Any you restore past your limit raises it for the ' ..
			'rest of the {$Keywords.RoomAlt}.',
		StatLines = {
			SWuEnergyOverflowStatDisplay = { Name = 'Bonus Magick Restoration:', Index = 1 },
			SWuEnergyOverflowCapStatDisplay = { Name = 'Max Magick:', Index = 2 },
		},
	},

	GentleCaress = {
		Name = 'Gentle Caress',
		Description = 'Any {!Icons.Health} you restore past your limit becomes {!Icons.ArmorTotal}' ..
			(mod.tuning.GentleCaress.CapArmor and ', up to a cap' or '') .. '. ' ..
			'The first time you take damage each {$Keywords.EncounterAlt}, restore that much {!Icons.Health} instead.',
		CombatText = {
			SWuGentleCaress_CombatText = '{#CombatTextHighlightFormat}Gentle Caress{#Prev}!',
		},
		StatLines = mod.tuning.GentleCaress.CapArmor and {
			SWuGentleCaressStatDisplay = { Name = 'Minimum Armor Cap:', Index = 1 },
		} or nil,
	},

	FamilyReunion = {
		Name = 'Family Reunion',
		Description = 'Gain a {$Keywords.GodBoonNoTooltip} from each Olympian you have not chosen any from ' ..
			'this night. Any {$Keywords.GodBoonPlural} you find are more likely to include ' ..
			'{$Keywords.Legendary} or {$Keywords.Duo} blessings.',
		StatLines = {
			SWuFamilyReunionLegendaryStatDisplay = { Name = 'Bonus Legendary & Duo Chance:', Index = 1 },
		},
	},

	AirControl = {
		Name = 'Air Control',
		Description = 'Foes\' ranged shots are slowed and destroyed by your {$Keywords.CastSet} ' ..
			'and your {$Keywords.Sprint}. ' ..
			'Foes whose shots are destroyed are struck by lightning.',
		StatLines = {
			SWuAirControlStatDisplay = { Name = 'Bolt Damage:', Index = 1 },
		},
	},

	WishingWell = {
		Name = 'Wishing Well',
		Description = 'Whenever you use a {$Keywords.Fountain}, choose a {$Keywords.GodBoonNoTooltip} from a random ' ..
			'{$Keywords.SWuWishingWellAlly}. {$Keywords.Fountain} rooms are marked and offered once per {$Keywords.Biome}. Visit one now.',
		Keywords = {
			SWuWishingWellAlly = {
				DisplayName = 'Ally',
				Description = 'One of ' .. wishing_well_ally_list() .. '.',
			},
		},
		StatLines = {
			SWuWishingWellStatDisplay = { Name = '{$Keywords.Fountain} Chance per {$Keywords.Biome}:', Index = 1 },
		},
	},

	DiscerningTaste = {
		Name = 'Discerning Taste',
		Description = 'You can alter most choices, and the first time you alter each is free. ' ..
			'Gain some {!Icons.ReRollAlt} now.',
		StatLines = {
			SWuDiscerningTasteStatDisplay = { Name = 'Rerolls Granted:', Index = 1 },
		},
	},

	TippedScales = {
		Name = 'Tipped Scales',
		Description = 'Gain some {$Keywords.SWuFavor}. Whenever a chance-based effect fails to occur, a bolt of ' ..
			'lightning strikes a random nearby foe.',
		Keywords = {
			SWuFavor = {
				DisplayName = 'Favor',
				Description = 'Added to the chance of each of your chance-based effects.',
			},
		},
		StatLines = {
			SWuTippedScalesBaseStatDisplay = { Name = 'Favor:', Index = 1 },
			SWuTippedScalesBoltStatDisplay = { Name = 'Lightning Damage:', Index = 2 },
		},
	},
}
