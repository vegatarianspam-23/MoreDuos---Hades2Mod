---@meta _


DUO_ROLES = {
	SWuAphroditeSupportTraits = { 'HealthRewardBonusBoon', 'FocusRawDamageBoon', 'HighHealthOffenseBoon' },
	SWuApolloSupportTraits = { 'ApolloCastAreaBoon', 'PerfectDamageBonusBoon', 'DoubleStrikeChanceBoon', 'ApolloExCastBoon' },
	SWuAresSupportTraits = { 'AresStatusDoubleDamageBoon', 'MissingHealthCritBoon', 'LowHealthLifestealBoon' },
	SWuDemeterSupportTraits = { 'ReserveManaHitShieldBoon', 'PlantHealthBoon', 'BoonGrowthBoon' },
	SWuFireballTraits = { 'CastProjectileBoon', 'FireballManaSpecialBoon', 'zerp-More_Dash_Boons-HestiaBlinkTrailBoon' },
	SWuGlowTraits = { 'MassiveKnockupBoon' },
	SWuHammerTraits = { 'HephaestusCastBoon' },
	SWuHephaestusArmorTraits = { 'HeavyArmorBoon', 'ArmorBoon', 'EncounterStartDefenseBuffBoon' },
	SWuHephaestusSupportTraits = { 'MassiveDamageBoon', 'ManaToHealthBoon', 'AntiArmorBoon' },
	SWuHeraSupportTraits = { 'BoonDecayBoon', 'CommonGlobalDamageBoon', 'DamageShareRetaliateBoon' },
	SWuHestiaSupportTraits = { 'BurnExplodeBoon', 'BurnArmorBoon', 'AloneDamageBoon' },
	SWuFirePuddleTraits = { 'HestiaSprintBoon', 'zerp-More_Dash_Boons-HestiaBlinkTrailBoon' },
	SWuVolcanicCrownTraits = {},
	SWuPoseidonSupportTraits = { 'DoubleRewardBoon', 'RoomRewardBonusBoon' },
	SWuPoseidonSupport2Traits = { 'EncounterStartOffenseBuffBoon', 'PoseidonExCastBoon', 'FocusDamageShaveBoon' },
	SWuSplashBonusTraits = { 'PoseidonWeaponBoon', 'PoseidonSpecialBoon' },
	SWuZeusSupportTraits = { 'BoltRetaliateBoon', 'ZeusManaBoltBoon', 'CastAnywhereBoon', 'FocusLightningBoon' },
	SWuAresRiftTraits = { 'AresExCastBoon', 'zerp-More_Dash_Boons-AresBlinkTrailBoon' },
	SWuHeraRiftTraits = { 'OmegaHeraProjectileBoon', 'zerp-More_Dash_Boons-HeraBlinkTrailBoon' },
	SWuOceanSwellTraits = { 'OmegaPoseidonProjectileBoon', 'zerp-More_Dash_Boons-PoseidonBlinkTrailBoon' },
	SWuZeusChainTraits = { 'FocusLightningBoon', 'zerp-More_Dash_Boons-ZeusBlinkTrailBoon' },
}

local function Group(name) return { Group = name } end


local function duo_group(name)
	game.LinkedTraitData[name] = game.LinkedTraitData[name] or {}
	return game.LinkedTraitData[name]
end


local function duo_resolve_groups(value)
	if type(value) ~= 'table' then return value end
	if value.Group then return duo_group(value.Group) end
	local out = {}
	for key, item in pairs(value) do out[key] = duo_resolve_groups(item) end
	return out
end


function duo_roles_ensure()
	for name, base in pairs(DUO_ROLES) do
		if game.LinkedTraitData[name] == nil then
			game.LinkedTraitData[name] = game.ShallowCopyTable(base)
		end
	end
end


function duo_offer_sets(key)
	local spec = duo_requirements[key]
	if not spec or not spec.OneFromEachSet then return nil end

	local counts = spec.Counts or {}
	local sets = {}

	local offered = spec.OneFromEachSet

	for _, set in ipairs(offered) do
		if set.Group then
			table.insert(sets, duo_group(set.Group))
		elseif not (set.SkipIf and set.SkipIf()) then
			local picks = {}
			for _, traitName in ipairs(set) do
				local data = game.TraitData[traitName]
				local group = counts[traitName] and game.LinkedTraitData[counts[traitName]]
				if not (data and data.IsDuoBoon and not spec.AllowDuos) and (not counts[traitName] or (group and game.Contains(group, traitName))) then
					table.insert(picks, traitName)
				end
			end
			table.insert(sets, picks)
		end
	end

	return sets
end


duo_roles_ensure()


duo_requirements = {
	PermafrostShield = {
		Gods = { 'Demeter', 'Hephaestus' },
		OneFromEachSet = {
			Group('SWuDemeterSupportTraits'),
			Group('SWuHephaestusArmorTraits'),
		}
	},

	BubblingCauldron = {
		Gods = { 'Hestia', 'Poseidon' },
		OneFromEachSet = {
			{ 'HestiaWeaponBoon', 'HestiaSpecialBoon', 'HestiaCastBoon' },
			{ 'PoseidonStatusBoon', 'PoseidonCastBoon' },
		}
	},

	BitterEnd = {
		Gods = { 'Ares', 'Demeter' },
		OneFromEachSet = {
			Group('SWuAresSupportTraits'),
			{ "SlowExAttackBoon", "CastAttachBoon", "RootDurationBoon" },
			{ "AresWeaponBoon", "AresSpecialBoon", "DemeterWeaponBoon", "DemeterSpecialBoon" },
		}
	},

	BlindingSmite = {
		Gods = { 'Apollo', 'Zeus' },
		OneFromEachSet = {
			Group('ApolloBlindTraits'),
			Group('SWuZeusSupportTraits'),
		},
	},

	DifferentLeague = {
		Gods = { 'Apollo', 'Aphrodite' },
		OneFromEachSet = {
			{ "AphroditeWeaponBoon", "AphroditeSpecialBoon", "AphroditeManaBoon" },
			Group('ApolloBlindTraits'),
		}
	},
	DifferentLeagueAlt = {
		Gods = { 'Apollo', 'Aphrodite' },
		OneFromEachSet = {
			{ "AphroditeWeaponBoon", "AphroditeSpecialBoon", "AphroditeManaBoon" },
			Group('ApolloBlindTraits'),
		}
	},

	ColdHearted = {
		Gods = { 'Aphrodite', 'Demeter' },
		OneFromEachSet = {
			{ "AphroditeCastBoon", "AphroditeSprintBoon", "AphroditeManaBoon", },
			Group('DemeterRootTraits'),
		},
	},

	GoldenRule = {
		Gods = { 'Hera', 'Poseidon' },
		OneFromEachSet = {
			Group('SWuPoseidonSupportTraits'),
			Group('SWuHeraSupportTraits')
		}
	},

	BoilingBlood = {
		Gods = { 'Ares', 'Hestia' },
		OneFromEachSet = {
			game.LinkedTraitData.AresBloodDropTraits,
			Group('SWuHestiaSupportTraits'),
		},
	},

	SpontaneousCombustion = {
		Gods = { 'Ares', 'Hestia' },
		OneFromEachSet = {
			Group('SWuAresSupportTraits'),
			Group('HestiaBurnTraits'),
		},
	},

	ConvectiveVortex = {
		Gods = { 'Ares', 'Hestia' },
		OneFromEachSet = {
			Group('SWuAresRiftTraits'),
			{ "HestiaWeaponBoon", "HestiaSpecialBoon", "HestiaCastBoon" },
		},
	},

	BleedingHeart = {
		Gods = { 'Ares', 'Aphrodite' },
		OneFromEachSet = {
			Group('AresRendTraits'),
			{ "AphroditeCastBoon", "AphroditeSprintBoon", "AphroditeManaBoon", },
			Group('AresSwordTraits'),
		},
	},

	ExplosiveSparks = {
		Gods = { 'Hephaestus', 'Zeus' },
		OneFromEachSet = {
			{ "ZeusWeaponBoon", "ZeusSpecialBoon", "ZeusCastBoon", "ZeusSprintBoon", "ZeusManaBoon" },
			Group('SWuGlowTraits'),
		},
	},

	GlacialAdvance = {
		Gods = { 'Poseidon', 'Demeter' },
		OneFromEachSet = {
			{ "PoseidonWeaponBoon", "PoseidonSpecialBoon", "PoseidonSprintBoon" },
			Group('SWuOceanSwellTraits'),
			{ "DemeterWeaponBoon", "DemeterSpecialBoon", "DemeterCastBoon", "DemeterSprintBoon", "DemeterManaBoon" },
		},
	},

	GlacialAdvanceAlt = {
		Gods = { 'Poseidon', 'Demeter' },
		OneFromEachSet = {
			Group('DemeterRootTraits'),
			Group('PoseidonSplashTraits'),
		},
	},

	KindledSpirit = {
		Gods = { 'Aphrodite', 'Hestia' },
		OneFromEachSet = {
			Group('SWuAphroditeSupportTraits'),
			Group('SWuHestiaSupportTraits'),
		}
	},

	RoomTemperature = {
		Gods = { 'Hestia', 'Demeter' },
		OneFromEachSet = {
			Group('DemeterRootTraits'),
			Group('SWuFireballTraits'),
		},
	},

	IntertwinedFate = {
		Gods = { 'Aphrodite', 'Hera' },
		OneFromEachSet = {
			{ "LinkedDeathDamageBoon", "DamageSharePotencyBoon", "SpawnCastDamageBoon" },
			{ "AphroditeWeaponBoon", "AphroditeSpecialBoon", "AphroditeManaBoon" },
		},
		Counts = { SpawnCastDamageBoon = 'HeraLinkTraits' },
	},

	NastyComeback = {
		Gods = { 'Hera', 'Hephaestus' },
		OneFromEachSet = {
			Group('HeraCoreTraits'),
			Group('HephaestusCoreTraits'),
		},
	},

	SpitefulStrength = {
		Gods = { 'Hera', 'Hephaestus' },
		OneFromEachSet = {
			Group('HeraCoreTraits'),
			Group('HephaestusCoreTraits'),
			{ "FocusDamageShaveBoon", "FocusLightningBoon", "FocusRawDamageBoon",
				"FocusCritBoon", "FocusSpecialDamageTrait", "FocusAttackDamageTrait", "FocusLastStandBoon", "ArmorBoon" },
		}
	},

	BloodBorn = {
		Gods = { 'Hera', 'Ares' },
		OneFromEachSet = {
			Group('SWuAresSupportTraits'),
			{ "DamageSharePotencyBoon", "LinkedDeathDamageBoon", "SpawnCastDamageBoon" },
		},
		Counts = { SpawnCastDamageBoon = 'HeraLinkTraits' },
	},

	RazorShoals = {
		Gods = { 'Ares', 'Poseidon' },
		OneFromEachSet = {
			{ "PoseidonCastBoon", "PoseidonStatusBoon" },
			{ "AresWeaponBoon", "AresSpecialBoon", }
		}
	},

	StormFront = {
		Gods = { 'Zeus', 'Demeter' },
		OneFromEachSet = {
			{ "CastNovaBoon", "DemeterSprintBoon" },
			Group('SWuZeusChainTraits'),
		},
	},

	StormFrontAlt = {
		Gods = { 'Zeus', 'Demeter' },
		OneFromEachSet = {
			{ "CastNovaBoon", "DemeterSprintBoon" },
			{ "ZeusWeaponBoon", "ZeusSpecialBoon" },
		},
	},

	PlasmicCapacitor = {
		Gods = { 'Ares', 'Zeus' },
		OneFromEachSet = {
			game.LinkedTraitData.AresBloodDropTraits,
			{ "ZeusWeaponBoon", "ZeusSpecialBoon" },
		},
	},

	SolarEclipse = {
		Gods = { 'Apollo', 'Ares' },
		OneFromEachSet = {
			Group('ApolloBlindTraits'),
			Group('SWuAresSupportTraits'),
		},
	},

	WarsongRally = {
		Gods = { 'Apollo', 'Ares' },
		OneFromEachSet = {
			Group('SWuApolloSupportTraits'),
			game.LinkedTraitData.AresBloodDropTraits,
		},
	},

	WinterSolstice = {
		Gods = { 'Apollo', 'Demeter' },
		OneFromEachSet = {
			{ "DemeterWeaponBoon", "DemeterSpecialBoon", "DemeterCastBoon", "DemeterSprintBoon", "DemeterManaBoon" },
			{ "ApolloWeaponBoon", "ApolloSpecialBoon", "ApolloCastBoon", "ApolloSprintBoon", "ApolloManaBoon" },
		}
	},

	WinterSolsticeAlt = {
		Gods = { 'Apollo', 'Demeter' },
		OneFromEachSet = {
			{ "DemeterWeaponBoon", "DemeterSpecialBoon", "DemeterCastBoon", "DemeterSprintBoon", "DemeterManaBoon" },
			{ "ApolloWeaponBoon", "ApolloSpecialBoon", "ApolloCastBoon", "ApolloSprintBoon", "ApolloManaBoon" },
		}
	},

	VolcanicEruption = {
		Gods = { 'Hephaestus', 'Hestia' },
		OneFromEachSet = {
			{ 'HephaestusWeaponBoon', 'HephaestusSpecialBoon' },
			Group('SWuVolcanicCrownTraits'),
		},
	},

	SolarFlare = {
		Gods = { 'Apollo', 'Hestia' },
		OneFromEachSet = {
			{ "HestiaWeaponBoon", "HestiaSpecialBoon", "HestiaCastBoon" },
			{ "ApolloExCastBoon" },
		},
	},

	SolarFlareAlt = {
		Gods = { 'Apollo', 'Hestia' },
		OneFromEachSet = {
			{ "HestiaWeaponBoon", "HestiaSpecialBoon", "HestiaCastBoon" },
			{ "ApolloWeaponBoon", "ApolloSpecialBoon", "ApolloCastBoon", "ApolloSprintBoon", "ApolloManaBoon" },
		},
	},

	TectonicCycle = {
		Gods = { 'Hephaestus', 'Poseidon' },
		OneFromEachSet = {
			{ "PoseidonWeaponBoon", "PoseidonSpecialBoon", "PoseidonCastBoon", "PoseidonSprintBoon", "PoseidonManaBoon" },
			Group('SWuHephaestusSupportTraits'),
			{ "EncounterStartDefenseBuffBoon", "EncounterStartOffenseBuffBoon" },
		},
	},

	BurntOffering = {
		Gods = { 'Hera', 'Hestia' },
		OneFromEachSet = {
			Group('SWuHeraSupportTraits'),
			Group('SWuHestiaSupportTraits'),
		},
	},

	SacrosanctAlms = {
		Gods = { 'Hermes', 'Hera' },
		OneFromEachSet = {
			Group('SWuHeraSupportTraits'),
			{ "MoneyMultiplierBoon", "RestockBoon" },
		},
	},

	GildedHook = {
		Gods = { 'Hermes', 'Poseidon' },
		OneFromEachSet = {
			{ "MoneyMultiplierBoon", "RestockBoon" },
		},
	},

	RoyalBanquet = {
		Gods = { 'Hera', 'Demeter' },
		OneFromEachSet = {
			Group('SWuHeraSupportTraits'),
			game.LinkedTraitData.DemeterCoreTraits,
		}
	},

	IngeniousInvention = {
		Gods = { 'Apollo', 'Hephaestus' },
		OneFromEachSet = {
			Group('SWuApolloSupportTraits'),
			Group('SWuHephaestusArmorTraits'),
		},
	},

	OrbitalRing = {
		Gods = { 'Apollo', 'Hera' },
		OneFromEachSet = {
			{ "DamageSharePotencyBoon", "LinkedDeathDamageBoon", "SpawnCastDamageBoon" },
			Group('SWuApolloSupportTraits'),
		},
		Counts = { SpawnCastDamageBoon = 'HeraLinkTraits' },
	},

	HotIron = {
		Gods = { 'Hephaestus', 'Hestia' },
		OneFromEachSet = {
			Group('SWuGlowTraits'),
			Group('HestiaBurnTraits'),
		},
	},
	HotIronAlt = {
		Gods = { 'Hephaestus', 'Hestia' },
		OneFromEachSet = {
			Group('SWuGlowTraits'),
			game.LinkedTraitData.HestiaCoreTraits,
		},
	},

	VolcanicRift = {
		Gods = { 'Hera', 'Hestia' },
		OneFromEachSet = {
			Group('SWuHeraRiftTraits'),
			Group('SWuFirePuddleTraits'),
		},
	},

	LandMine = {
		Gods = { 'Hephaestus', 'Ares' },
		OneFromEachSet = {
			Group('HephaestusMassiveTraits'),
			Group('SWuAresSupportTraits')
		}
	},

	EnergyOverflow = {
		Gods = { 'Apollo', 'Poseidon' },
		OneFromEachSet = {
			Group('SWuApolloSupportTraits'),
			Group('SWuPoseidonSupportTraits'),
		},
	},

	GentleCaress = {
		Gods = { 'Hephaestus', 'Aphrodite' },
		OneFromEachSet = {
			Group('SWuAphroditeSupportTraits'),
			Group('SWuHephaestusArmorTraits'),
		}
	},

	FamilyTrade = {
		Gods = { 'Hera', 'Zeus' },
		AllowDuos = true,
		OneFromEachSet = {
			{ "SuperSacrificeBoonZeus", "SuperSacrificeBoonHera" },
		},
	},

	FamilyReunion = {
		Gods = { 'Hera', 'Zeus' },
		OneFromEachSet = {
			Group('SWuHeraSupportTraits'),
			Group('SWuZeusSupportTraits'),
		},
	},

	AirControl = {
		Gods = { 'Hestia', 'Zeus' },
		OneFromEachSet = {
			Group('SWuZeusSupportTraits'),
			{ "HestiaCastBoon", "HestiaSprintBoon", "HestiaManaBoon" }
		}
	},

	WishingWell = {
		Gods = { 'Aphrodite', 'Poseidon' },
		OneFromEachSet = {
			Group('SWuPoseidonSupportTraits'),
			Group('SWuAphroditeSupportTraits')
		}
	},

	DiscerningTaste = {
		Gods = { 'Aphrodite', 'Zeus' },
		OneFromEachSet = {
			Group('SWuAphroditeSupportTraits'),
			Group('SWuZeusSupportTraits'),
			{ "DoorRerollMetaUpgrade", "PanelRerollMetaUpgrade", SkipIf = function() return mod.tuning.DiscerningTaste.IgnoreArcana == true end },
		}
	},

	TippedScales = {
		Gods = { 'Poseidon', 'Zeus' },
		OneFromEachSet = {
			Group('SWuPoseidonSupportTraits'),
			Group('SWuZeusSupportTraits')
		}
	},
}


canon_requirements = {
	StormSpawnBoon = {
		Set = { OneFromEachSet = {
			{ "ApolloCastAreaBoon", "PerfectDamageBonusBoon", "DoubleStrikeChanceBoon" },
			{ "DemeterSprintBoon", "CastNovaBoon" },
		} },
	},

	GoodStuffBoon = {
		Set = { OneFromEachSet = {
			Group('SWuPoseidonSupportTraits'),
			Group('SWuDemeterSupportTraits'),
		} },
	},

	MaxHealthDamageBoon = {
		Set = { OneFromEachSet = {
			Group('SWuAphroditeSupportTraits'),
			Group('SWuDemeterSupportTraits'),
		} },
	},

	KeepsakeLevelBoon = {
		Set = { OneFromEachSet = {
			Group('SWuDemeterSupportTraits'),
			{ "HeraWeaponBoon", "HeraSpecialBoon", "HeraCastBoon", "HeraSprintBoon", "HeraManaBoon" },
		} },
	},
}


function canon_sync_requirements()
	mod.CanonRequirementBase = mod.CanonRequirementBase or {}
	local base = mod.CanonRequirementBase

	for traitName, rework in pairs(canon_requirements) do
		if base[traitName] == nil then
			base[traitName] = game.TraitRequirements[traitName] or false
		end

		if config.enabled ~= false then
			game.TraitRequirements[traitName] = rework.Set and duo_resolve_groups(rework.Set) or nil
		else
			game.TraitRequirements[traitName] = base[traitName] or nil
		end
	end
end
