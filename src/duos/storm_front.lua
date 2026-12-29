---@meta _


local ENLARGED = mod.tuning.StormFront.Enlarged

local APOCALYPTIC_STORM = duo_alt('StormFront')

local STORMS = {}
for original, copy in pairs(ENLARGED) do
	table.insert(STORMS, original)
	table.insert(STORMS, copy)
	duo_alias_projectile(original, copy)

	local sources = game.ScreenData.RunClear.DamageSourceMap
	sources[copy] = sources[copy] or sources[original]
end
table.insert(STORMS, 'DemeterOmegaStorm')


register_duo({
	key = 'StormFront',

	StatLines = APOCALYPTIC_STORM
		and { 'SWuApocalypticStormStatDisplay' }
		or { 'SWuStormFrontSizeStatDisplay' },
	ExtractValues = with_keyword_extracts({
		APOCALYPTIC_STORM
			and { Key = 'SWuBlitzDamage', ExtractAs = 'TooltipBlitzDamage' }
			or { Key = 'SWuStormSize', ExtractAs = 'TooltipStormSize', Format = 'PercentDelta' },
	}, 'Echo', 'SlowField'),

	ExtraFields = {
		SWuBlitzDamage = APOCALYPTIC_STORM and mod.tuning.ApocalypticStorm.BlitzDamage or nil,
		SWuStormSize = not APOCALYPTIC_STORM and mod.tuning.StormFront.ScaleMultiplier or nil,

		OnEnemyDamagedAction = {
			ValidProjectiles = STORMS,
			ValidProjectilesLookup = game.ToLookup(STORMS),
			FunctionName = _PLUGIN.guid .. '.StormFront',
		},
	},
})


local function storm_front_spark(victim)
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero then return end

	local base = game.GetBaseDataValue({ Type = 'Projectile', Name = 'ProjectileZeusSpark', Property = 'Damage' })
	if type(base) ~= 'number' or base <= 0 then base = 30 end

	game.CreateProjectileFromUnit({
		Name = 'ProjectileZeusSpark',
		Id = hero.ObjectId,
		DestinationId = victim.ObjectId,
		FireFromTarget = true,
		ProjectileCap = 5,
		DamageMultiplier = mod.tuning.StormFront.SparkDamage / base,
		DataProperties = duo_spark_properties(),
	})
end


---@diagnostic disable-next-line: unused-local
function mod.StormFront(victim, _args, _triggerArgs)
	if not duo_on('StormFront') then return end
	if not victim or not victim.ObjectId or victim.IsDead then return end

	if APOCALYPTIC_STORM then
		if game.IsEmpty(victim.ActiveEchoes) then
			duo_apply_blitz(victim, mod.tuning.ApocalypticStorm.BlitzDamage)
		end
		return
	end

	if game.CheckCooldown('SWuStormFrontSpark' .. victim.ObjectId, mod.tuning.StormFront.SparkInterval) then
		storm_front_spark(victim)
	end
end


local function storm_front_enlarging(name)
	if not duo_on('StormFront') then return false end
	if not name or not ENLARGED[name] then return false end
	return game.HeroHasTrait(duo_traits.StormFront)
end


function storm_front_enlarge(args)
	if not storm_front_enlarging(args and args.Name) then return args end

	args = game.ShallowCopyTable(args)
	args.Name = ENLARGED[args.Name]
	return args
end


function storm_front_cyclone_args(args)
	if not args or not args.TargetProjectileNames then return args end

	local names = game.ShallowCopyTable(args.TargetProjectileNames)
	table.insert(names, mod.tuning.WinterSolstice.GustProjectile)
	for original, copy in pairs(ENLARGED) do
		if game.Contains(names, original) then table.insert(names, copy) end
	end

	args = game.ShallowCopyTable(args)
	args.TargetProjectileNames = names
	return args
end


local function apocalyptic_storm_active()
	return APOCALYPTIC_STORM and duo_on('StormFront') and game.HeroHasTrait(duo_traits.StormFront)
end


local function apocalyptic_storm_pending(echo)
	return echo ~= nil and (echo.Amount or 0) < (echo.Threshold or 0)
end


local function apocalyptic_storm_in_gust(id)
	return not game.IsEmpty(game.GetInProjectilesBlast({
		Id = id,
		DestinationNames = STORMS,
		UseDamageRadius = true,
		ReturnFirst = true,
	}))
end


function apocalyptic_storm_stack(args)
	if not args or args.EffectName ~= 'DamageEchoEffect' or not args.DestinationId then return end
	if not apocalyptic_storm_active() then return end

	local foe = (game.ActiveEnemies or {})[args.DestinationId]
	foe = foe and foe.DamageSurrogate or foe
	if not foe or foe.IsDead then return end

	local echo = foe.ActiveEchoes and foe.ActiveEchoes[args.EffectName]
	if not apocalyptic_storm_pending(echo) or not apocalyptic_storm_in_gust(args.DestinationId) then return end

	echo.Payoff = (echo.Payoff or 1) + (args.DataProperties and args.DataProperties.Modifier or 1)
end


function apocalyptic_storm_spread(enemy, effectName, additive)
	if game.SWuBlitzSpreading or not apocalyptic_storm_active() then return end
	if not enemy or enemy.IsDead or not game.IsEmpty(enemy.InvulnerableFlags) then return end

	game.SWuBlitzSpreading = true

	for _, foe in pairs(game.ShallowCopyTable(game.ActiveEnemies or {})) do
		local echo = foe ~= enemy and not foe.IsDead and game.IsEmpty(foe.InvulnerableFlags)
			and foe.ActiveEchoes and foe.ActiveEchoes[effectName] or nil
		if apocalyptic_storm_pending(echo) then
			echo.Amount = echo.Threshold
			pcall(game.DamageEchoTrigger, foe, effectName, echo.Payoff, additive, echo.Cooldown)
		end
	end

	game.SWuBlitzSpreading = false
end
