---@meta _


register_duo({
	key = 'WarsongRally',

	StatLines = { 'SWuWarsongRallyStatDisplay' },
	ExtractValues = {
		{ Key = 'SWuRallyMaxDamage', ExtractAs = 'TooltipRallyMaxDamage', Format = 'PercentDelta' },
	},

	ExtraFields = {
		SWuRallyMaxDamage = 1 + mod.tuning.WarsongRally.MaxDamageBonus,
		SWuRallyDamage = 1,

		AddOutgoingDamageModifiers = {
			UseTraitValue = 'SWuRallyDamage',
			IsMultiplier = true,
		},
	},
})


local function warsong_rally_speeds(hero)
	return {
		Run = game.GetUnitDataValue({ Id = hero.ObjectId, Property = 'Speed' }),
		Sprint = game.GetWeaponDataValue({ Id = hero.ObjectId, WeaponName = 'WeaponSprint', Property = 'SelfVelocityCap' }),
	}
end


local WARSONG_RALLY_CLAMPED = { Run = 'SWuClampedRun', Sprint = 'SWuClampedSprint' }

function warsong_rally_clamp_snapshot(hero)
	local current = game.CurrentRun and game.CurrentRun.Hero
	if not hero or hero ~= current or not hero.ObjectId then return nil end
	return warsong_rally_speeds(hero)
end

function warsong_rally_clamp_record(hero, before)
	local state = game.SessionMapState
	if not before or not state then return end

	local after = warsong_rally_speeds(hero)
	for key, field in pairs(WARSONG_RALLY_CLAMPED) do
		local was, now = before[key], after[key]
		if type(was) == 'number' and type(now) == 'number' and now > 0 and was > now then
			state[field] = (state[field] or 1) * (was / now)
		end
	end
end


local warsongRallyBaseSpeed

local warsongRallyBonusAt

local warsongRallyBonus = 0


local function warsong_rally_current_speed(hero, key)
	if key == 'Sprint' then
		return game.GetWeaponDataValue({ Id = hero.ObjectId, WeaponName = 'WeaponSprint', Property = 'SelfVelocityCap' })
	end
	return game.GetUnitDataValue({ Id = hero.ObjectId, Property = 'Speed' })
end


local function warsong_rally_measure()
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero or not hero.ObjectId then return 0 end

	if not warsongRallyBaseSpeed then
		local base = game.GetBaseDataValue({ Type = 'Unit', Name = '_PlayerUnit', Property = 'Speed' })
		if type(base) ~= 'number' or base <= 0 then return 0 end
		warsongRallyBaseSpeed = base
	end

	local state = game.SessionMapState or {}
	local key = state.SprintActive and 'Sprint' or 'Run'
	local current = warsong_rally_current_speed(hero, key)
	if type(current) ~= 'number' then return 0 end

	current = current * (state[WARSONG_RALLY_CLAMPED[key]] or 1)
	return math.max(0, current / warsongRallyBaseSpeed - 1)
end


function warsong_rally_move_bonus()
	local now = game._worldTime
	if now ~= nil and now == warsongRallyBonusAt then return warsongRallyBonus end

	warsongRallyBonus = warsong_rally_measure()
	warsongRallyBonusAt = now
	return warsongRallyBonus
end


function warsong_rally_damage_bonus()
	local tuning = mod.tuning.WarsongRally
	local bonus = warsong_rally_move_bonus() * tuning.DamagePerSpeed
	if tuning.MaxDamageBonus then bonus = math.min(bonus, tuning.MaxDamageBonus) end
	return bonus
end


function warsong_rally_refresh(attacker)
	local trait = duo_traits.WarsongRally and game.GetHeroTrait(duo_traits.WarsongRally)
	if not trait then return end

	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not duo_on('WarsongRally') or not hero or attacker ~= hero then
		trait.SWuRallyDamage = 1
		return
	end

	trait.SWuRallyDamage = 1 + warsong_rally_damage_bonus()
end
