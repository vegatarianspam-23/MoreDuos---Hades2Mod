---@meta _


register_duo({
	key = 'RoyalBanquet',

	StatLines = { 'SWuRoyalBanquetStatDisplay' },
	ExtractValues = {
		{ Key = 'SWuWastedRarityPomLevels', ExtractAs = 'TooltipWastedRarityPomLevels', IncludeSigns = true },
	},

	ExtraFields = {
		SWuWastedRarityPomLevels = mod.tuning.RoyalBanquet.WastedRarityPomLevels,

		AcquireFunctionName = _PLUGIN.guid .. '.RoyalBanquetAcquire',
	},
})


local PROPER_UPBRINGING = 'ElementalRarityUpgradeBoon'
local UNCOMMON_GRACE = 'CommonGlobalDamageBoon'


local function royal_banquet_settle_grace()
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero or not game.HeroHasTrait(UNCOMMON_GRACE) then return end

	game.CheckActivatedTraits(hero, { OnlyCheckTraitName = UNCOMMON_GRACE })
end


local function royal_banquet_upgradable(trait)
	if not trait or not trait.Rarity or not trait.RarityLevels then return false end
	local nextRarity = game.GetUpgradedRarity(trait.Rarity)
	return nextRarity ~= nil and trait.RarityLevels[nextRarity] ~= nil
end


local function royal_banquet_pom_heroic(traitName)
	local levels = mod.tuning.RoyalBanquet.WastedRarityPomLevels or 0
	if levels <= 0 then return end

	local trait = game.GetHeroTrait(traitName)
	if not trait or trait.Rarity ~= 'Heroic' or trait.BlockStacking then return end

	game.IncreaseTraitLevel(trait, levels)

	local run = game.CurrentRun
	local raised = game.GetHeroTrait(traitName)
	if run and raised then
		run.SWuRoyalBanquetBlessed = run.SWuRoyalBanquetBlessed or {}
		run.SWuRoyalBanquetBlessed[traitName] = raised.StackNum or 1
	end
end


local function royal_banquet_eligible(trait)
	return trait and trait.Name and trait.Rarity and not trait.BlockInRunRarify
		and game.IsGodTrait(trait.Name, { ForShop = true })
end


local function royal_banquet_upbringing_active()
	local trait = game.GetHeroTrait(PROPER_UPBRINGING)
	if not trait then return false end
	if trait.Activated then return true end

	local requirements = trait.ActivationRequirements
	return requirements ~= nil and game.IsGameStateEligible(trait, requirements)
end


local function royal_banquet_owed()
	local run = game.CurrentRun
	if not run then return {} end
	run.SWuRoyalBanquetUpbringingOwed = run.SWuRoyalBanquetUpbringingOwed or {}
	return run.SWuRoyalBanquetUpbringingOwed
end


local function royal_banquet_apply(traits)
	local upbringing = royal_banquet_upbringing_active()
	local owed = royal_banquet_owed()
	local raise = {}
	local toEpic = {}
	local heroic = {}
	for _, trait in ipairs(traits) do
		if trait.Rarity == 'Heroic' and not trait.BlockStacking then
			table.insert(heroic, trait.Name)
		elseif trait.Rarity == 'Common' and upbringing and trait.RarityLevels and trait.RarityLevels.Epic then
			table.insert(toEpic, trait)
		elseif royal_banquet_upgradable(trait) then
			if trait.Rarity == 'Common' then
				owed[trait.Name] = true
			end
			table.insert(raise, trait)
		end
	end

	mod.RoyalBanquetBlessing = true
	if not game.IsEmpty(toEpic) then
		game.AddRarityToTraits(nil, { ForceUpgrade = toEpic, TargetRarityName = 'Epic' })
	end
	if not game.IsEmpty(raise) then
		game.AddRarityToTraits(nil, { ForceUpgrade = raise })
	end
	for _, name in ipairs(heroic) do
		royal_banquet_pom_heroic(name)
	end
	mod.RoyalBanquetBlessing = nil
end


function royal_banquet_bless_traits(traits)
	game.waitUnmodified(0.1)

	local run = game.CurrentRun
	if not run then return end

	run.SWuRoyalBanquetBlessed = run.SWuRoyalBanquetBlessed or {}
	local blessed = run.SWuRoyalBanquetBlessed

	local live = {}
	for _, name in ipairs(traits) do
		local trait = game.GetHeroTrait(name)
		if trait then
			local level = trait.StackNum or 1
			local last = blessed[name]
			if last ~= nil and type(last) ~= 'number' then
				last = level
				blessed[name] = last
			end
			if last == nil or (mod.tuning.RoyalBanquet.RarityOnPom and level > last) then
				blessed[name] = level
				table.insert(live, trait)
			end
		end
	end
	if not game.IsEmpty(live) then
		royal_banquet_apply(live)
	end

	royal_banquet_settle_grace()
end


function royal_banquet_upbringing_upgraded(origTraitData)
	if not origTraitData or origTraitData.Name ~= PROPER_UPBRINGING then return end
	local run = game.CurrentRun
	if not run or not run.SWuRoyalBanquetUpbringingOwed then return end

	local owed = run.SWuRoyalBanquetUpbringingOwed
	run.SWuRoyalBanquetUpbringingOwed = {}
	if not duo_on('RoyalBanquet') or not game.HeroHasTrait(duo_traits.RoyalBanquet) then return end

	local raise = {}
	for name in pairs(owed) do
		local trait = game.GetHeroTrait(name)
		if royal_banquet_upgradable(trait) then
			table.insert(raise, trait)
		end
	end
	if game.IsEmpty(raise) then return end

	mod.RoyalBanquetBlessing = true
	game.AddRarityToTraits(nil, { ForceUpgrade = raise, Delay = 1.5 })
	mod.RoyalBanquetBlessing = nil
	royal_banquet_settle_grace()
end


function royal_banquet_bless(trait)
	if mod.RoyalBanquetBlessing then return end
	if not duo_on('RoyalBanquet') then return end
	if not game.CurrentRun or not game.CurrentRun.Hero then return end
	if not game.HeroHasTrait(duo_traits.RoyalBanquet) then return end

	if not trait or not trait.Name then return end

	if trait.Name == PROPER_UPBRINGING then return end

	if not royal_banquet_eligible(trait) then return end
	game.thread(royal_banquet_bless_traits, { trait.Name })
end


---@diagnostic disable-next-line: unused-local
function mod.RoyalBanquetAcquire(args, traitData)
	if not duo_on('RoyalBanquet') then return end

	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero then return end

	local names = {}
	for _, trait in ipairs(hero.Traits or {}) do
		if royal_banquet_eligible(trait) then
			table.insert(names, trait.Name)
		end
	end

	game.thread(royal_banquet_bless_traits, names)
end
