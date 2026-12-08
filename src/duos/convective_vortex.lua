---@meta _


local RIFT = 'AresProjectile'
local BLOODY = 'BlinkTrailProjectileAres'


local function convective_vortex_covers(name)
	return name == RIFT or name == BLOODY
end


register_duo({
	key = 'ConvectiveVortex',

	StatLines = { 'SWuConvectiveVortexStatDisplay', 'SWuConvectiveVortexDurationStatDisplay' },
	ExtractValues = with_keyword_extracts({
		{ Key = 'SWuScorchPerRift', ExtractAs = 'TooltipScorchPerRift' },
		{ Key = 'SWuRiftDuration', ExtractAs = 'TooltipRiftDuration', Format = 'PercentDelta' },
	}, 'Burn', 'BladeRift'),

	ExtraFields = {
		SWuScorchPerRift = mod.tuning.ConvectiveVortex.ScorchPerRift,
		SWuRiftDuration = mod.tuning.ConvectiveVortex.DurationMultiplier,

		OnEnemyDamagedAction = {
			ValidProjectiles = { RIFT, BLOODY },
			ValidProjectilesLookup = game.ToLookup({ RIFT, BLOODY }),
			FunctionName = _PLUGIN.guid .. '.ConvectiveVortex',
		},
	},
})


local function convective_vortex_first_hit(victim, triggerArgs, now)
	local id = triggerArgs and triggerArgs.ProjectileId
	if id and triggerArgs.SourceProjectile == RIFT then
		victim.SWuConvectiveVortexRifts = victim.SWuConvectiveVortexRifts or {}
		if victim.SWuConvectiveVortexRifts[id] then return false end
		victim.SWuConvectiveVortexRifts[id] = true
		return true
	end
	return not victim.SWuConvectiveVortexUntil or victim.SWuConvectiveVortexUntil < now
end


function mod.ConvectiveVortex(victim, functionArgs, triggerArgs)
	if not duo_on('ConvectiveVortex') then return end
	if triggerArgs and triggerArgs.SourceProjectile and not convective_vortex_covers(triggerArgs.SourceProjectile) then return end
	if functionArgs and functionArgs.VictimWillBeAlive == false then return end
	if not victim or not victim.ObjectId or victim.IsDead or duo_ignores(victim) then return end

	local tuning = mod.tuning.ConvectiveVortex
	local now = game._worldTime or 0
	local first = convective_vortex_first_hit(victim, triggerArgs, now)
	victim.SWuConvectiveVortexUntil = now + tuning.InsideWindow

	if first then
		game.ApplyBurn(victim, { EffectName = 'BurnEffect', NumStacks = tuning.ScorchPerRift })
	end
end


function convective_vortex_reverse(victim, args)
	if not victim or not victim.SWuConvectiveVortexUntil then return end
	if victim.SWuConvectiveVortexUntil < (game._worldTime or 0) then return end
	if not args or type(args.Stacks) ~= 'number' or args.Stacks <= 0 then return end
	if not duo_on('ConvectiveVortex') then return end

	local effectName = args.EffectData and args.EffectData.Name
	local stacks = effectName and victim.ActiveEffects and victim.ActiveEffects[effectName]
	if type(stacks) ~= 'number' then return end

	victim.ActiveEffects[effectName] = stacks + 2 * args.Stacks
	args.StartingStacks = victim.ActiveEffects[effectName]
	args.Stacks = -args.Stacks
end


function convective_vortex_rift(args)
	if not args or not convective_vortex_covers(args.Name) then return args end
	if not duo_on('ConvectiveVortex') then return args end
	if not game.HeroHasTrait(duo_traits.ConvectiveVortex) then return args end

	local tuning = mod.tuning.ConvectiveVortex
	args.ThingProperties = game.MergeTables(args.ThingProperties, {
		Graphic = tuning.RiftFx.In,
		AttachedAnim = tuning.RiftFx.Shadow,
	})

	local lifetime = (args.DataProperties and args.DataProperties.TotalFuse)
		or game.GetBaseDataValue({ Type = 'Projectile', Name = args.Name, Property = 'TotalFuse' })
	if type(lifetime) == 'number' then
		args.DataProperties = game.ShallowCopyTable(args.DataProperties or {})
		args.DataProperties.TotalFuse = lifetime * tuning.DurationMultiplier
	end
	return args
end
