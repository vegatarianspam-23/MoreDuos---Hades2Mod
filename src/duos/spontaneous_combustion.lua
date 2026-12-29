---@meta _


local SCORCH = 'BurnEffect'
local NOVA = 'BurnNova'
local BLAST = mod.tuning.SpontaneousCombustion.BlastProjectile


once('SpontaneousCombustionBlast', function()
	duo_alias_projectile(NOVA, BLAST)
end)


register_duo({
	key = 'SpontaneousCombustion',

	StatLines = { 'SWuSpontaneousCombustionStatDisplay' },
	ExtractValues = with_keyword_extracts({
		{ Key = 'SWuCombustionBlast', ExtractAs = 'TooltipBlastShare', Format = 'Percent' },
	}, 'Burn'),

	ExtraFields = {
		SWuCombustionBlast = mod.tuning.SpontaneousCombustion.BlastMultiplier,
	},
})


local WRATH = WRATH_OF_OLYMPUS .. '-HestiaWrathBoon'
local WRATH_FIELDS = { 'OnDamageEnemyFunction', 'StatLines', 'ExtractValues', 'CustomTitle', 'CustomName', 'SWuCombustionBlast' }


local function spontaneous_combustion_wrath_on()
	if config.enabled == false or mod.tuning.SpontaneousCombustion.ReplaceCinderedRitual ~= true then return false end
	return duo_mod_present(WRATH_OF_OLYMPUS) and game.TraitData[WRATH] ~= nil
end


local function spontaneous_combustion_wrath_patch(trait, swapped, saved)
	if swapped then
		local duo = duo_traits.SpontaneousCombustion
		local data = duo and game.TraitData[duo]
		if not data then return end
		trait.OnDamageEnemyFunction = nil
		trait.StatLines = game.DeepCopyTable(data.StatLines)
		trait.ExtractValues = game.DeepCopyTable(data.ExtractValues)
		trait.CustomTitle = duo
		trait.CustomName = duo
		trait.SWuCombustionBlast = mod.tuning.SpontaneousCombustion.BlastMultiplier
		trait.SWuCombustionWrath = true
	elseif trait.SWuCombustionWrath then
		for _, field in ipairs(WRATH_FIELDS) do
			local value = saved[field]
			if type(value) == 'table' then value = game.DeepCopyTable(value) end
			trait[field] = value
		end
		trait.SWuCombustionWrath = nil
	end
end


function spontaneous_combustion_wrath_sync()
	local data = game.TraitData[WRATH]
	if not data then return end

	if not mod.SWuCombustionWrathSaved then
		local saved = {}
		for _, field in ipairs(WRATH_FIELDS) do
			local value = data[field]
			if type(value) == 'table' then value = game.DeepCopyTable(value) end
			saved[field] = value
		end
		mod.SWuCombustionWrathSaved = saved
	end

	local swapped = spontaneous_combustion_wrath_on()
	local saved = mod.SWuCombustionWrathSaved
	spontaneous_combustion_wrath_patch(data, swapped, saved)

	local hero = game.CurrentRun and game.CurrentRun.Hero
	for _, trait in ipairs(hero and hero.Traits or {}) do
		if trait.Name == WRATH then spontaneous_combustion_wrath_patch(trait, swapped, saved) end
	end
end


local function spontaneous_combustion_held()
	if not game.CurrentRun or not game.CurrentRun.Hero then return false end
	if duo_on('SpontaneousCombustion') and game.HeroHasTrait(duo_traits.SpontaneousCombustion) then return true end
	return spontaneous_combustion_wrath_on() and game.HeroHasTrait(WRATH) == true
end


function spontaneous_combustion_cap(victim, effectName, before)
	local effect = game.EffectData[effectName]
	local cap = effect and effect.MaxStacks
	local stacks = victim and victim.ActiveEffects and victim.ActiveEffects[effectName]
	if type(cap) ~= 'number' or type(stacks) ~= 'number' then return end

	cap = math.max(cap, before or 0)
	if stacks <= cap then return end
	if not spontaneous_combustion_wrath_on() or not game.HeroHasTrait(WRATH) then return end
	victim.ActiveEffects[effectName] = cap
end


function spontaneous_combustion_load(traitName)
	if traitName ~= nil and traitName ~= WRATH and traitName ~= duo_traits.SpontaneousCombustion then return end
	if traitName == nil and not spontaneous_combustion_held() then return end
	game.LoadPackages({ Name = mod.tuning.SpontaneousCombustion.CombustPackage })
end


local function spontaneous_combustion_life(victim)
	return (victim.Health or 0) + (victim.HealthBuffer or 0)
end


local function spontaneous_combustion_blast(hero, centerId, leftover)
	local tuning = mod.tuning.SpontaneousCombustion
	local damage = leftover * tuning.BlastMultiplier
	if damage < 1 then return end

	local base = game.GetBaseDataValue({ Type = 'Projectile', Name = BLAST, Property = 'Damage' })
	if type(base) ~= 'number' or base <= 0 then base = 60 end

	game.CreateProjectileFromUnit({
		Name = game.ProjectileData[BLAST] and BLAST or NOVA,
		Id = hero.ObjectId,
		DestinationId = centerId,
		DamageMultiplier = damage / base,
		FireFromTarget = true,
		ProjectileCap = tuning.ProjectileCap,
	})
end


local function spontaneous_combustion_boss(victim)
	return victim.IsBoss or victim.UseBossHealthBar or victim.Phases ~= nil
end


local function spontaneous_combustion_immunities()
	if not duo_mod_present('SWu-BoonEdits') then return mod.tuning.SpontaneousCombustion.ExecuteImmunities end
	local harvest = game.TraitData.InstantRootKill
	local args = harvest and harvest.OnDamageEnemyFunction and harvest.OnDamageEnemyFunction.FunctionArgs
	if args and args.ExecuteImmunities == nil then return {} end
	return mod.tuning.SpontaneousCombustion.ExecuteImmunities
end


local function spontaneous_combustion_executable(victim)
	if victim.Phases ~= nil and victim.CurrentPhase ~= victim.Phases then return false end
	local immune = spontaneous_combustion_immunities()[victim.Name]
	if immune and game.IsGameStateEligible(victim, immune) then return false end
	return true
end


local function spontaneous_combustion_execute(victim, hero)
	if victim.DeathAnimation ~= nil and not victim.ManualDeathAnimation
		and not victim.IgnoreChillKillDeathAnimation and not victim.IsPolymorphed then
		game.SetAnimation({ Name = victim.DeathAnimation, DestinationId = victim.ObjectId })
	end
	game.thread(game.Kill, victim, { ImpactAngle = 0, AttackerTable = hero, AttackerId = hero.ObjectId })
	if victim.UseBossHealthBar and game.CurrentRun.BossHealthBarRecord then
		game.CurrentRun.BossHealthBarRecord[victim.Name] = 0
	end
end


local function spontaneous_combustion_burst(victim)
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero or victim.IsDead or not victim.ObjectId then
		victim.SWuCombusting = nil
		return
	end

	local stacks = victim.ActiveEffects and victim.ActiveEffects[SCORCH]
	local life = spontaneous_combustion_life(victim)
	if type(stacks) ~= 'number' or life <= 0 or stacks <= life then
		victim.SWuCombusting = nil
		return
	end

	local centerId = game.SpawnObstacle({ Name = 'BlankObstacle', DestinationId = victim.ObjectId })
	game.CreateAnimation({ Name = mod.tuning.SpontaneousCombustion.CombustFx, DestinationId = victim.ObjectId })
	spontaneous_combustion_blast(hero, centerId, stacks - life)
	game.thread(game.DestroyOnDelay, { centerId }, 2)

	if victim.IsDead then return end
	duo_meter_record(BLAST, victim, victim.Health)
	spontaneous_combustion_execute(victim, hero)
end


function spontaneous_combustion_check(victim)
	if type(victim) ~= 'table' or victim.IsDead or victim.SWuCombusting or victim.CannotDieFromDamage then return end

	local stacks = victim.ActiveEffects and victim.ActiveEffects[SCORCH]
	if type(stacks) ~= 'number' or stacks <= 0 then return end
	if type(victim.Health) ~= 'number' or victim.Health <= 0 then return end
	if stacks <= spontaneous_combustion_life(victim) then return end

	if not spontaneous_combustion_held() or not duo_foe(victim) then return end
	if spontaneous_combustion_boss(victim) and not spontaneous_combustion_executable(victim) then return end

	victim.SWuCombusting = true
	game.thread(spontaneous_combustion_burst, victim)
end
