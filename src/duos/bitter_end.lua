---@meta _


register_duo({
	key = 'BitterEnd',

	StatLines = { 'SWuBitterEndStatDisplay' },
	ExtractValues = with_keyword_extracts({
		{
			Key = 'SWuInflictMultiplier',
			ExtractAs = 'TooltipInflictDamage',
			Format = 'PercentDelta',
		},
	}, 'Rend', 'Root'),

	ExtraFields = {
		SWuInflictMultiplier = mod.tuning.BitterEnd.InflictMultiplier,
	},
})


local function bitter_end_kind(effectName)
	if effectName == 'AresStatus' then return 'Rend' end
	local data = effectName and game.EffectData[effectName]
	if data and data.EffectGroup == 'Root' then return 'Root' end
	return nil
end


local bitterEndEffects = setmetatable({}, { __mode = 'k' })

local bitterEndBlocks = {}

local bitterEndLookups = setmetatable({}, { __mode = 'k' })


local function bitter_end_lookup(list)
	if not list then return nil end
	local lookup = bitterEndLookups[list]
	if not lookup then
		lookup = game.ToLookup(list)
		bitterEndLookups[list] = lookup
	end
	return lookup
end


local function bitter_end_add_effect(effects, effectName)
	local kind = bitter_end_kind(effectName)
	if kind then effects[effectName] = kind end
end


local function bitter_end_action_effects(action)
	local cached = bitterEndEffects[action]
	if cached then return cached end

	local effects = {}
	bitter_end_add_effect(effects, action.EffectName)
	for _, name in ipairs(action.EffectNames or {}) do
		bitter_end_add_effect(effects, name)
	end
	if action.FunctionName == 'ApplyRoot' and action.Args then
		bitter_end_add_effect(effects, action.Args.EffectName)
	end
	bitterEndEffects[action] = effects
	return effects
end


function bitter_end_track_block(args, blocked)
	local id = args and args.Id
	local name = args and args.Name
	if not id or not bitter_end_kind(name) then return end
	local blocks = bitterEndBlocks[id]
	if blocked then
		if not blocks then
			blocks = {}
			bitterEndBlocks[id] = blocks
		end
		blocks[name] = true
	elseif blocks then
		blocks[name] = nil
		if next(blocks) == nil then bitterEndBlocks[id] = nil end
	end
end


local function bitter_end_blocked(victim, effectName)
	local blocks = bitterEndBlocks[victim.ObjectId]
	if blocks and blocks[effectName] then return true end
	return victim.EffectBlocks ~= nil and game.Contains(victim.EffectBlocks, effectName)
end


local function bitter_end_action_hits(trait, action, triggerArgs)
	if action.ValidEffectName or action.Chance then return false end

	local weapon = triggerArgs.SourceWeapon
	local weapons = action.ValidWeaponsLookup or bitter_end_lookup(action.ValidWeapons)
	local validWeapon = weapons == nil or weapons[weapon] ~= nil
	if not validWeapon and trait.Slot then
		for _, shared in pairs((game.CurrentRun.Hero.HeroTraitValuesCache or {}).AddWeaponsToTraits or {}) do
			if shared.Slot == trait.Slot and (shared.WeaponName == weapon
				or (shared.WeaponNamesLookup and shared.WeaponNamesLookup[weapon])) then
				validWeapon = true
			end
		end
	end
	if not validWeapon then return false end

	local projectile = triggerArgs.SourceProjectile
	local projectiles = action.ValidProjectilesLookup or bitter_end_lookup(action.ValidProjectiles)
	if projectiles and not projectiles[projectile] then return false end
	if action.ExcludeProjectilesLookup and action.ExcludeProjectilesLookup[projectile] then return false end

	return true
end


local function bitter_end_afflicted(victim, kind)
	if kind == 'Rend' then return victim.ActiveEffects.AresStatus ~= nil end
	return game.HasEffectWithEffectGroup(victim, 'Root')
end


function bitter_end_applies(attacker, victim, triggerArgs)
	if not duo_on('BitterEnd') then return false end
	if not triggerArgs or triggerArgs.EffectName then return false end

	local hero = game.CurrentRun and game.CurrentRun.Hero
	if attacker ~= hero then return false end
	if not game.HeroHasTrait(duo_traits.BitterEnd) then return false end

	if not victim or not victim.TriggersOnDamageEffects or not victim.ActiveEffects then return false end

	if not game.WeaponSetLookups.HeroPrimarySecondaryWeaponsLinked[triggerArgs.SourceWeapon] then
		return false
	end

	for _, trait in ipairs(hero.Traits or {}) do
		local action = trait.OnEnemyDamagedAction
		if action and bitter_end_action_hits(trait, action, triggerArgs) then
			for effectName, kind in pairs(bitter_end_action_effects(action)) do
				if not bitter_end_afflicted(victim, kind) and not bitter_end_blocked(victim, effectName) then
					return true
				end
			end
		end
	end
	return false
end
