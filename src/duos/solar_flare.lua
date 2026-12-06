---@meta _


local RAPID = mod.tuning.SolarFlare.FlareProjectile


local SOLAR_FLARE_ALT = duo_alt('SolarFlare')
local SOLAR_FLARE_BONUS = SOLAR_FLARE_ALT or mod.tuning.SolarFlare.AllScorchBonus == true


local function solar_flare_main_lines()
	local lines = { 'SWuSolarFlareTickStatDisplay' }
	local extracts = { { Key = 'SWuScorchPerTick', ExtractAs = 'TooltipScorchPerTick' } }
	if SOLAR_FLARE_BONUS then
		table.insert(lines, 'SWuSolarFlareBonusStatDisplay')
		table.insert(extracts, { Key = 'SWuScorchBonus', ExtractAs = 'TooltipScorchBonus', Format = 'Percent' })
	end
	return lines, extracts
end


local MAIN_LINES, MAIN_EXTRACTS = solar_flare_main_lines()


register_duo({
	key = 'SolarFlare',

	StatLines = SOLAR_FLARE_ALT
		and { 'SWuSolarFlareStatDisplay', 'SWuSolarFlareScorchStatDisplay' }
		or MAIN_LINES,
	ExtractValues = with_keyword_extracts(SOLAR_FLARE_ALT and {
		{ Key = 'SWuScorchPerSecond', ExtractAs = 'TooltipScorchPerSecond' },
		{ Key = 'SWuScorchBonus', ExtractAs = 'TooltipScorchBonus', Format = 'Percent' },
	} or MAIN_EXTRACTS, 'Burn'),

	ExtraFields = SOLAR_FLARE_ALT and {
		SWuScorchPerSecond = mod.tuning.SolarFlare.Alt.PulseScorch / mod.tuning.SolarFlare.Alt.PulseInterval,
		SWuScorchBonus = mod.tuning.SolarFlare.ScorchBonus,

		SetupFunction = {
			Threaded = true,
			Name = _PLUGIN.guid .. '.SolarFlare',
			RepeatOnEncounterStart = true,
			Args = { Interval = mod.tuning.SolarFlare.Alt.PollInterval },
		},
	} or {
		SWuScorchPerTick = mod.tuning.SolarFlare.ScorchPerTick,
		SWuScorchBonus = mod.tuning.SolarFlare.ScorchBonus,

		OnProjectileArmFunction = {
			FunctionName = _PLUGIN.guid .. '.SolarFlareCastArmed',
		},
	},
})


local solarFlareFlares = {}


local function solar_flare_held()
	return duo_on('SolarFlare') and duo_traits.SolarFlare ~= nil and game.HeroHasTrait(duo_traits.SolarFlare)
end


local function solar_flare_flare_value(args, property, fallback)
	local changed = type(args.DataProperties) == 'table' and args.DataProperties[property]
	if type(changed) == 'number' and changed > 0 then return changed end

	local value = game.GetBaseDataValue({ Type = 'Projectile', Name = RAPID, Property = property })
	if type(value) == 'number' and value > 0 then return value end
	return fallback
end


local function solar_flare_area()
	local multiplier = 1
	for _, data in pairs(game.GetHeroTraitValues('CastProjectileModifiers')) do
		if type(data.AreaIncrease) == 'number' then
			multiplier = multiplier * data.AreaIncrease
		end
	end
	return multiplier
end


local function solar_flare_rings(hero, anchorId, start)
	local tuning = mod.tuning.SolarFlare
	local base = tuning.RingBaseRadius
	local ids = {}
	if type(base) ~= 'number' or base <= 0 then return ids end

	for _, name in ipairs({ tuning.RingProjectile, tuning.EdgeProjectile }) do
		local ringId = name and game.CreateProjectileFromUnit({
			Name = name,
			Id = hero.ObjectId,
			DestinationId = anchorId,
			FireFromTarget = true,
			DataProperties = { AttachToOwner = false },
		})
		if ringId then
			game.AttachProjectiles({ Ids = { ringId }, DestinationId = anchorId })
			game.SetDamageRadiusMultiplier({ Id = ringId, Fraction = start / base, Duration = 0 })
			table.insert(ids, ringId)
		end
	end
	return ids
end


local function solar_flare_burn(anchorId, radius)
	local stacks = mod.tuning.SolarFlare.ScorchPerTick
	if type(stacks) ~= 'number' or stacks <= 0 then return end

	local nearby = game.GetClosestIds({
		Id = anchorId,
		DestinationName = 'EnemyTeam',
		IgnoreInvulnerable = true,
		StopsProjectiles = true,
		IgnoreHomingIneligible = true,
		Distance = radius,
		ScaleY = mod.tuning.SolarFlare.CatchScaleY,
		PreciseCollision = true,
	})

	for _, foeId in pairs(nearby) do
		local unit = game.ActiveEnemies[foeId]
		if unit and not unit.IsDead and not duo_ignores(unit) then
			game.ApplyBurn(unit, { EffectName = 'BurnEffect', NumStacks = stacks }, nil)
		end
	end
end


local function solar_flare_burst(anchorId, radius)
	local tuning = mod.tuning.SolarFlare
	if not tuning.FlareFx or type(tuning.FlareFxParts) ~= 'table' then return end
	for index in ipairs(tuning.FlareFxParts) do
		game.CreateAnimation({ Name = tuning.FlareFx .. index, DestinationId = anchorId, ScaleRadius = radius })
	end
end


local function solar_flare_flash(anchorId, radius)
	local name = mod.tuning.SolarFlare.PulseFx
	if not name then return end
	game.CreateAnimation({ Name = name, DestinationId = anchorId, ScaleRadius = radius })
end


local function solar_flare_guard(hero, anchorId, radius)
	local tuning = mod.tuning.SolarFlare
	if not tuning.ProjectileGuard then return end

	game.CreateProjectileFromUnit({
		Name = tuning.GuardProjectile,
		Id = hero.ObjectId,
		DestinationId = anchorId,
		FireFromTarget = true,
		DataProperties = {
			AttachToOwner = false,
			DamageRadius = radius,
		},
	})
end


local solarFlareFiringEarly = false


function mod.SolarFlareCastArmed(triggerArgs)
	if SOLAR_FLARE_ALT or not mod.tuning.SolarFlare.EarlyFlare then return end
	if not solar_flare_held() or not hero_live() then return end
	if not triggerArgs or not triggerArgs.ProjectileId or not triggerArgs.LocationX or not triggerArgs.LocationY then return end

	local onArm = game.BoonEditFlaresOnArm
	if type(onArm) == 'function' and onArm() then return end

	local trait = game.GetHeroTrait('ApolloExCastBoon')
	local death = trait and trait.OnProjectileDeathFunction
	if not death or not death.Args then return end

	local session = game.SessionMapState
	session.SWuSolarFlareEarly = session.SWuSolarFlareEarly or {}
	if session.SWuSolarFlareEarly[triggerArgs.ProjectileId] then return end
	session.SWuSolarFlareEarly[triggerArgs.ProjectileId] = true

	local armed = {
		name = death.Args.ValidProjectileName,
		ProjectileId = triggerArgs.ProjectileId,
		WeaponName = triggerArgs.WeaponName or 'WeaponCast',
		LocationX = triggerArgs.LocationX,
		LocationY = triggerArgs.LocationY,
		Armed = true,
		Detonated = true,
	}

	solarFlareFiringEarly = true
	local ok, err = pcall(game.CheckArmedApolloCast, armed, death.Args)
	solarFlareFiringEarly = false
	if not ok then print('[' .. _PLUGIN.guid .. '] early Prominence Flare failed: ' .. tostring(err)) end
end


function solar_flare_fired_early(triggerArgs)
	if solarFlareFiringEarly or not triggerArgs or not triggerArgs.ProjectileId then return false end
	local early = game.SessionMapState and game.SessionMapState.SWuSolarFlareEarly
	return early ~= nil and early[triggerArgs.ProjectileId] == true
end


function solar_flare_prepare(args)
	if SOLAR_FLARE_ALT or type(args) ~= 'table' or args.Name ~= RAPID then return args end
	if not mod.tuning.SolarFlare.ScaleFlare or not mod.tuning.SolarFlare.FlareFx then return args end
	if not solar_flare_held() or not hero_live() then return args end
	if args.Id ~= game.CurrentRun.Hero.ObjectId then return args end

	args = game.ShallowCopyTable(args)
	args.DataProperties = type(args.DataProperties) == 'table' and game.ShallowCopyTable(args.DataProperties) or {}
	args.DataProperties.DetonateFx = 'null'
	return args
end


function solar_flare_spawned(args, id)
	if SOLAR_FLARE_ALT or not id or type(args) ~= 'table' or args.Name ~= RAPID then return end
	if not solar_flare_held() or not hero_live() then return end

	local hero = game.CurrentRun.Hero
	if args.Id ~= hero.ObjectId then return end

	local spot = args.DestinationId and game.GetLocation({ Id = args.DestinationId })
	if not spot then return end

	local tuning = mod.tuning.SolarFlare
	local modifier = type(args.BlastRadiusModifier) == 'number' and args.BlastRadiusModifier or 1
	local start = solar_flare_flare_value(args, 'DamageRadius', 500) * modifier
	local grow = (tuning.Expand or 1) * solar_flare_area()
	local expandTime = tuning.ExpandTime or 2
	local tick = solar_flare_flare_value(args, 'Fuse', 0.1334)
	local ticks = math.max(1, math.floor(solar_flare_flare_value(args, 'TotalFuse', 2) / tick + 0.0001))

	local anchorId = game.SpawnObstacle({ Name = 'InvisibleTarget', LocationX = spot.X, LocationY = spot.Y })
	local ringIds = solar_flare_rings(hero, anchorId, start)
	solarFlareFlares[id] = { Anchor = anchorId }

	local base = tuning.RingBaseRadius
	local every = math.max(1, math.floor(tuning.TicksPerPulse or 1))
	local step = tuning.PulseStepTime or 0
	local flareShare = grow > 1 and math.max((tuning.FlareExpand or grow) - 1, 0) / (grow - 1) or 0

	local function radius_at(seconds)
		local through = expandTime > 0 and math.min(seconds / expandTime, 1) or 1
		return start * (1 + (grow - 1) * through)
	end

	game.thread(function()
		local radius = start
		local flare = 1
		for count = 0, ticks - 1 do
			if count > 0 then game.wait(tick, game.RoomThreadName) end
			if not hero_live() or not solar_flare_held() then break end

			if count % every == 0 then
				radius = radius_at((count + every) * tick)
				for _, ringId in ipairs(ringIds) do
					game.SetDamageRadiusMultiplier({ Id = ringId, Fraction = radius / base, Duration = step })
				end
				if tuning.ScaleFlare then
					flare = 1 + (radius / start - 1) * flareShare
					game.SetDamageRadiusMultiplier({ Id = id, Fraction = flare, Duration = step })
					game.SetProjectileScale({ Id = id, Fraction = flare, Duration = step })
				end
				solar_flare_flash(anchorId, radius)
				solar_flare_guard(hero, anchorId, radius)
			end
			if tuning.ScaleFlare and tuning.FlareFx then
				solar_flare_burst(anchorId, (tuning.FlareFxRadius or 500) * modifier * flare)
			end
			solar_flare_burn(anchorId, radius)
		end

		solarFlareFlares[id] = nil
		if #ringIds > 0 then
			if tuning.EndFx then solar_flare_flash(anchorId, radius) end
			game.ExpireProjectiles({ ProjectileIds = ringIds })
		end
		game.Destroy({ Id = anchorId })
	end)
end


function solar_flare_attached(args)
	if SOLAR_FLARE_ALT or type(args) ~= 'table' or not args.DestinationId or type(args.Ids) ~= 'table' then return end

	for _, projectileId in ipairs(args.Ids) do
		local flare = solarFlareFlares[projectileId]
		if flare and flare.Anchor then
			game.Attach({ Id = flare.Anchor, DestinationId = args.DestinationId })
		end
	end
end


local solarFlareScorchCarry = 0

function solar_flare_scorch(stacks)
	if not duo_on('SolarFlare') or not SOLAR_FLARE_BONUS then return stacks end
	if type(stacks) ~= 'number' or stacks <= 0 then return stacks end
	if not duo_traits.SolarFlare or not game.HeroHasTrait(duo_traits.SolarFlare) then return stacks end

	local bonus = mod.tuning.SolarFlare.ScorchBonus
	if type(bonus) ~= 'number' or bonus <= 0 then return stacks end

	local raised = stacks * (1 + bonus) + solarFlareScorchCarry
	local whole = math.floor(raised)
	solarFlareScorchCarry = raised - whole

	return whole
end


local ALT_RING = mod.tuning.SolarFlare.Alt.RingProjectile

local solarFlareAltRingId = nil

local solarFlareAltHeld = 0


local solarFlareAltCarry = {}

local solarFlareAltUntilPulse = 0

local solarFlareAltPulses = 0



local function solar_flare_alt_raise_cap()
	if not mod.tuning.SolarFlare.Alt.LiftCeiling then return end

	local burn = game.EffectData and game.EffectData.BurnEffect
	if not burn then return end

	if mod.SolarFlareBaseCap == nil then
		mod.SolarFlareBaseCap = burn.MaxStacks
	end
	burn.MaxStacks = mod.tuning.SolarFlare.Alt.ScorchCap
end


local function solar_flare_alt_restore_cap()
	local burn = game.EffectData and game.EffectData.BurnEffect
	if not burn or mod.SolarFlareBaseCap == nil then return end
	burn.MaxStacks = mod.SolarFlareBaseCap
	mod.SolarFlareBaseCap = nil
end


local function solar_flare_alt_raise_ring()
	if solarFlareAltRingId then return false end

	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero then return false end

	solarFlareAltRingId = game.CreateProjectileFromUnit({
		Name = ALT_RING,
		Id = hero.ObjectId,
		DestinationId = hero.ObjectId,
		FireFromTarget = true,
		DataProperties = {
			AttachToOwner = true,
			DamageRadius = mod.tuning.SolarFlare.Alt.Radius,
		},
	})

	local tuning = mod.tuning.SolarFlare.Alt
	if solarFlareAltRingId and tuning.Expand and tuning.Expand > 1 then
		game.SetDamageRadiusMultiplier({
			Id = solarFlareAltRingId,
			Fraction = tuning.Expand,
			Duration = tuning.ExpandTime,
		})
	end

	solarFlareAltHeld = 0
	solar_flare_alt_raise_cap()
	solarFlareAltPulses = 0
	solarFlareAltUntilPulse = channel_hold(tuning.PulseDelay)
	return true
end


local function solar_flare_alt_drop_ring()
	solar_flare_alt_restore_cap()

	if not solarFlareAltRingId then return end
	game.ExpireProjectiles({ ProjectileIds = { solarFlareAltRingId } })
	solarFlareAltRingId = nil
	solarFlareAltHeld = 0
	solarFlareAltPulses = 0
	solarFlareAltCarry = {}
end


local function solar_flare_alt_expansion()
	local tuning = mod.tuning.SolarFlare.Alt
	if not tuning.Expand or tuning.Expand <= 1 then return 1 end
	if not tuning.ExpandTime or tuning.ExpandTime <= 0 then return tuning.Expand end

	local through = math.min(solarFlareAltHeld / tuning.ExpandTime, 1)
	return 1 + (tuning.Expand - 1) * through
end


local function solar_flare_alt_radius()
	return mod.tuning.SolarFlare.Alt.Radius * solar_flare_alt_expansion()
end


local function solar_flare_alt_caught(radius)
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero then return {} end

	local caught = {}
	local nearby = game.GetClosestIds({
		Id = hero.ObjectId,
		DestinationName = 'EnemyTeam',
		IgnoreInvulnerable = true,
		StopsProjectiles = true,
		IgnoreHomingIneligible = true,
		IgnoreSelf = true,
		Distance = radius,
		ScaleY = mod.tuning.SolarFlare.Alt.CatchScaleY,
		PreciseCollision = true,
	})

	for _, id in pairs(nearby) do
		local unit = game.ActiveEnemies[id]
		if unit and not unit.IsDead and not duo_ignores(unit) then
			table.insert(caught, unit)
		end
	end
	return caught
end


local function solar_flare_alt_guard(hero)
	if not hero or not mod.tuning.SolarFlare.Alt.ProjectileGuard then return end

	game.CreateProjectileFromUnit({
		Name = mod.tuning.SolarFlare.Alt.GuardProjectile,
		Id = hero.ObjectId,
		DestinationId = hero.ObjectId,
		FireFromTarget = true,
		DataProperties = {
			AttachToOwner = true,
			DamageRadius = solar_flare_alt_radius(),
		},
	})
end


local function solar_flare_alt_pulse(caught)
	local hero = game.CurrentRun and game.CurrentRun.Hero
	local tuning = mod.tuning.SolarFlare.Alt

	solar_flare_alt_guard(hero)

	if hero and tuning.PulseFx then
		local flare = { Name = tuning.PulseFx, DestinationId = hero.ObjectId }

		if tuning.PulseFxScalesByRadius then
			flare.ScaleRadius = solar_flare_alt_radius()
		else
			flare.Scale = solar_flare_alt_expansion()
		end

		game.CreateAnimation(flare)
	end

	local stacks = tuning.PulseScorch
	if solarFlareAltPulses == 0 and type(tuning.FirstPulseScorch) == 'number' then
		stacks = tuning.FirstPulseScorch
	end

	if type(stacks) ~= 'number' or stacks <= 0 then return end

	for _, unit in ipairs(caught) do
		game.ApplyBurn(unit, { EffectName = 'BurnEffect', NumStacks = stacks }, nil)
	end
end


local function solar_flare_alt_stoke(interval, caught)
	if not mod.tuning.SolarFlare.Alt.Stoke then return end

	local burn = game.EffectData.BurnEffect
	if not burn or not burn.DamagePerSecond then return end

	local perSecond = burn.DamagePerSecond * game.GetTotalHeroTraitValue('BurnDamageMultiplier', { IsMultiplier = true })
	local perTick = perSecond * interval * mod.tuning.SolarFlare.Alt.StokeMultiplier
	if perTick <= 0 then return end

	for _, unit in ipairs(caught) do
		if unit.ActiveEffects and unit.ActiveEffects.BurnEffect then
			local carried = (solarFlareAltCarry[unit.ObjectId] or 0) + perTick
			local stacks = math.floor(carried)
			solarFlareAltCarry[unit.ObjectId] = carried - stacks

			if stacks > 0 then
				game.ApplyBurn(unit, { EffectName = 'BurnEffect', NumStacks = stacks }, nil)
			end
		end
	end
end



function mod.SolarFlare(_hero, args)
	local interval = (args and args.Interval) or mod.tuning.SolarFlare.Alt.PollInterval
	local loop = duo_loop_claim(duo_traits.SolarFlare)
	if not loop then return end

	local last = game._worldTime

	while duo_running(duo_traits.SolarFlare) do
		local now = game._worldTime
		local elapsed = (now - last) * game._elapsedTimeMultiplier
		last = now

		if duo_on('SolarFlare') and channelling_omega() then
			if solar_flare_alt_raise_ring() then elapsed = 0 end
			solarFlareAltHeld = solarFlareAltHeld + elapsed

			local caught = solar_flare_alt_caught(solar_flare_alt_radius())

			solarFlareAltUntilPulse = solarFlareAltUntilPulse - elapsed
			if solarFlareAltUntilPulse <= 0 or (solarFlareAltPulses == 0 and omega_charged()) then
				solarFlareAltUntilPulse = math.min(solarFlareAltUntilPulse, 0) + channel_hold(mod.tuning.SolarFlare.Alt.PulseInterval)
				solar_flare_alt_pulse(caught)
				solarFlareAltPulses = solarFlareAltPulses + 1
			end

			solar_flare_alt_stoke(elapsed, caught)
		else
			solar_flare_alt_drop_ring()
		end

		game.wait(interval, loop)
	end

	solar_flare_alt_drop_ring()
end
