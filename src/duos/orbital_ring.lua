---@meta _


register_duo({
	key = 'OrbitalRing',

	StatLines = { 'SWuOrbitalRingStatDisplay' },
	ExtractValues = with_keyword_extracts({
		{ Key = 'SWuDamagePerCast', ExtractAs = 'TooltipPerCast', Format = 'Percent' },
	}, 'Link'),

	ExtraFields = {
		SWuDamagePerCast = mod.tuning.OrbitalRing.DamagePerCast,
		SWuOrbitalRingMultiplier = 1,

		AddOutgoingDamageModifiers = {
			UseTraitValue = 'SWuOrbitalRingMultiplier',
			IsMultiplier = true,
		},

		OnWeaponFiredFunctions = {
			ValidWeapons = game.WeaponSets.HeroNonPhysicalWeapons,
			ValidWeaponsLookup = game.ToLookup(game.WeaponSets.HeroNonPhysicalWeapons),
			FunctionName = _PLUGIN.guid .. '.OrbitalRingPull',
			ExcludeLinked = true,
		},

		OnProjectileCreationFunction = {
			ValidProjectiles = { 'ProjectileCast' },
			ValidProjectilesLookup = game.ToLookup({ 'ProjectileCast' }),
			Name = _PLUGIN.guid .. '.OrbitalRingLaid',
		},
	},
})


local function orbital_ring_movable(unit)
	if not unit or not unit.ObjectId or unit.IsDead then return false end

	if is_allied_summon(unit) then return true end

	if unit.IsBoss or unit.UseBossHealthBar then return false end
	if unit.ImmuneToPolymorph or unit.ImmobileRaise then return false end
	if duo_ignores(unit) then return false end

	return unit.ActiveEffects ~= nil and unit.ActiveEffects.DamageShareEffect ~= nil
end


local ophis_name = 'ModsNikkelMHadesBiomesSnakeFamiliar'


local function is_ophis(familiar)
	if not familiar then return false end
	if familiar.Name == ophis_name then return true end
	for _, option in ipairs(familiar.AIOptions or {}) do
		if type(option) == 'string' and option:find('SnakeFamiliarAI', 1, true) then return true end
	end
	return false
end


local function orbital_ring_debug(message)
	print('[' .. _PLUGIN.guid .. '] OrbitalRing t=' .. tostring(game._worldTime) .. ': ' .. message)
end


local function orbital_ring_familiar(triggerArgs)
	local familiar = game.MapState and game.MapState.FamiliarUnit
	if not familiar or not familiar.ObjectId or familiar.IsDead then
		orbital_ring_debug('no familiar')
		return nil
	end
	orbital_ring_debug('familiar ' .. tostring(familiar.Name) .. ' ophis=' .. tostring(is_ophis(familiar)) .. ' AIDisabled=' .. tostring(familiar.AIDisabled) .. ' Burrowed=' .. tostring(familiar.Burrowed) .. ' BurrowTransition=' .. tostring(familiar.BurrowTransition) .. ' Linked=' .. tostring(familiar.Linked))
	if familiar.AIDisabled and not familiar.SWuOrbitalRingSequence then return nil end
	if familiar.IsJumping or familiar.PreparingForLeap then return nil end
	if familiar.BurrowTransition and not is_ophis(familiar) then return nil end
	return familiar
end


local function ophis_target(familiar)
	local eligible = {}
	for id, enemy in pairs(game.ShallowCopyTable(game.ActiveEnemies or {})) do
		if not enemy.IsDead and (enemy.RequiredKill or enemy.FamiliarTarget) and not game.IsInvulnerable({ Id = enemy.ObjectId }) then
			table.insert(eligible, id)
		end
	end
	if game.IsEmpty(eligible) then return nil end

	local targetId = game.GetClosest({
		Id = familiar.ObjectId,
		DestinationIds = eligible,
		Distance = familiar.TargetSearchDistance,
		IgnoreHomingIneligible = true,
		IgnoreSelf = true,
	})
	if not targetId or targetId <= 0 then return nil end
	return targetId
end


local function ophis_pull(familiar, x, y)
	local hidden = familiar.Burrowed or familiar.BurrowTransition == 'Burrowing'

	local anchorId = game.SpawnObstacle({ Name = 'InvisibleTarget', LocationX = x, LocationY = y })
	game.Teleport({ Id = familiar.ObjectId, DestinationId = anchorId })
	game.Stop({ Id = familiar.ObjectId })
	game.thread(game.DestroyOnDelay, { anchorId }, 1)
	local landed = game.GetLocation({ Id = familiar.ObjectId })
	orbital_ring_debug('Ophis teleported to X=' .. tostring(landed and landed.X) .. ' Y=' .. tostring(landed and landed.Y) .. ' ring X=' .. tostring(x) .. ' Y=' .. tostring(y))

	game.SetAnimation({ Name = familiar.IdleAnimation, DestinationId = familiar.ObjectId })
	game.SetAlpha({ Id = familiar.ObjectId, Fraction = 1.0 })
	familiar.Burrowed = false
	familiar.BurrowTransition = nil
	familiar.DisableAIWhenReady = true
	familiar.AIDisabled = true
	familiar.AIBehavior = nil
	orbital_ring_debug('Ophis state set')
	game.FamiliarTeleportPresentation(familiar)
	orbital_ring_debug('Ophis presentation done')
	game.killTaggedThreads(familiar.AIThreadName)
	orbital_ring_debug('Ophis AI threads killed')

	return hidden
end


local ophis_tag = 'SWuOrbitalRingOphis'


local function ophis_restore(familiar, delay)
	familiar.SWuOrbitalRingSequence = nil
	if familiar.Burrowed or familiar.BurrowTransition then
		game.SetAnimation({ Name = familiar.IdleAnimation, DestinationId = familiar.ObjectId })
		game.SetAlpha({ Id = familiar.ObjectId, Fraction = 1.0 })
		familiar.Burrowed = false
		familiar.BurrowTransition = nil
	end
	familiar.AIDisabled = true
	familiar.AIBehavior = nil
	if not game.IsCombatEncounterActive(game.CurrentRun) then
		game.ReenableFamiliar(familiar)
	else
		game.ReenableFamiliar(familiar, { InitialDelay = delay })
	end
end


local function ophis_deadline(familiar, seconds)
	familiar.SWuOrbitalRingDeadline = (game._worldTime or 0) + seconds + 1
end


local function ophis_failsafe(familiar, sequence)
	while familiar.SWuOrbitalRingSequence == sequence do
		if (game._worldTime or 0) > (familiar.SWuOrbitalRingDeadline or 0) then
			orbital_ring_debug('Ophis failsafe restore')
			ophis_restore(familiar, familiar.InitialAttackDelay or 0.5)
			return
		end
		game.wait(0.5, ophis_tag .. 'Failsafe')
	end
end


local function ophis_attack(familiar, targetId, sequence)
	game.Stop({ Id = familiar.ObjectId })
	game.AngleTowardTarget({ Id = familiar.ObjectId, DestinationId = targetId })
	game.SetAnimation({ Name = familiar.PreAttackAnimation, DestinationId = familiar.ObjectId })
	game.wait(familiar.PreAttackDuration or 0.33, ophis_tag .. sequence)
	if familiar.SWuOrbitalRingSequence ~= sequence then return false end

	game.SetAnimation({ Name = familiar.TripleFireAnimation, DestinationId = familiar.ObjectId })
	local count = familiar.DartCount or 3
	local interval = familiar.ProjectileInterval or 0.25
	local projectile = familiar.Using and familiar.Using.Projectile
	for dart = 1, count do
		game.AngleTowardTarget({ Id = familiar.ObjectId, DestinationId = targetId })
		local projectileId = game.CreateProjectileFromUnit({ Name = projectile, Id = familiar.ObjectId, DestinationId = targetId })
		orbital_ring_debug('Ophis dart ' .. dart .. ' ' .. tostring(projectile) .. ' id=' .. tostring(projectileId))
		if dart < count then
			game.wait(interval, ophis_tag .. sequence)
			if familiar.SWuOrbitalRingSequence ~= sequence then return false end
		end
	end

	game.wait(math.max(0, (familiar.FireDuration or 0.77) - (count - 1) * interval), ophis_tag .. sequence)
	if familiar.SWuOrbitalRingSequence ~= sequence then return false end
	game.SetAnimation({ Name = familiar.PostAttackAnimation, DestinationId = familiar.ObjectId })
	game.wait(familiar.PostAttackDuration or 1.25, ophis_tag .. sequence)
	return familiar.SWuOrbitalRingSequence == sequence
end


local function ophis_surface(familiar, sequence)
	local targetId = ophis_target(familiar)
	if not targetId then
		orbital_ring_debug('Ophis has no target')
	else
		ophis_deadline(familiar, (familiar.PreAttackDuration or 0.33) + (familiar.FireDuration or 0.77) + (familiar.PostAttackDuration or 1.25) + 3)
		orbital_ring_debug('Ophis attacking ' .. tostring(targetId))
		if not ophis_attack(familiar, targetId, sequence) then
			orbital_ring_debug('Ophis attack cut off')
			return
		end
		orbital_ring_debug('Ophis fired')
	end

	local linger = game.RandomFloat(familiar.PostAttackBurrowDelayMin or 0, familiar.PostAttackBurrowDelayMax or 0)
	ophis_deadline(familiar, linger)
	game.wait(linger, ophis_tag .. sequence)
	if familiar.SWuOrbitalRingSequence ~= sequence then return end
	orbital_ring_debug('Ophis back to normal')
	ophis_restore(familiar, game.RandomFloat(familiar.AttackMinDuration or 0.5, familiar.AttackMaxDuration or 0.5))
end


---@diagnostic disable-next-line: unused-local
function mod.OrbitalRingPull(_weaponData, _args, triggerArgs)
	if not duo_on('OrbitalRing') then return end
	orbital_ring_debug('pull fired, X=' .. tostring(triggerArgs and triggerArgs.ProjectileX) .. ' override=' .. tostring(triggerArgs and triggerArgs.UnitIdOverride))
	if not triggerArgs or not triggerArgs.ProjectileX or not triggerArgs.ProjectileY then return end
	if triggerArgs.UnitIdOverride and game.MapState.FamiliarUnit and triggerArgs.UnitIdOverride == game.MapState.FamiliarUnit.ObjectId then return end

	local familiar = orbital_ring_familiar(triggerArgs)

	local caught = {}
	for _, unit in pairs(game.ActiveEnemies or {}) do
		if unit ~= game.MapState.FamiliarUnit and orbital_ring_movable(unit) then
			table.insert(caught, unit)
		end
	end
	orbital_ring_debug('caught ' .. #caught)

	if familiar and is_ophis(familiar) then
		if familiar.SWuOrbitalRingSequence then
			game.killTaggedThreads(ophis_tag .. familiar.SWuOrbitalRingSequence)
		end
		familiar.SWuOrbitalRingCounter = (familiar.SWuOrbitalRingCounter or 0) + 1
		local sequence = familiar.SWuOrbitalRingCounter
		familiar.SWuOrbitalRingSequence = sequence
		local hidden = ophis_pull(familiar, triggerArgs.ProjectileX, triggerArgs.ProjectileY)
		ophis_deadline(familiar, 1)
		orbital_ring_debug('Ophis pulled, hidden=' .. tostring(hidden))
		game.thread(ophis_failsafe, familiar, sequence)
		game.thread(ophis_surface, familiar, sequence)
	elseif familiar then
		table.insert(caught, familiar)
	end
	if game.IsEmpty(caught) then return end

	local circleId = game.SpawnObstacle({
		Name = 'InvisibleTarget',
		LocationX = triggerArgs.ProjectileX,
		LocationY = triggerArgs.ProjectileY,
	})

	local scatter = mod.tuning.OrbitalRing.Scatter
	for index, unit in ipairs(caught) do
		local offset = game.CalcOffset(math.rad(index * (360 / #caught)), scatter)

		if unit == familiar then
			local hidden = unit.Burrowed or unit.Burrowing
			game.Stop({ Id = unit.ObjectId })
			if not hidden then game.FamiliarTeleportPresentation(unit) end
			game.Teleport({
				Id = unit.ObjectId,
				DestinationId = circleId,
				OffsetX = offset.X,
				OffsetY = offset.Y,
			})
			if not hidden then game.FamiliarTeleportPresentation(unit) end
		else
			game.TeleportSummonPresentation(unit.ObjectId)
			game.Teleport({
				Id = unit.ObjectId,
				DestinationId = circleId,
				OffsetX = offset.X,
				OffsetY = offset.Y,
			})
			game.TeleportSummonPresentation(unit.ObjectId)
		end
	end

	game.DestroyOnDelay({ circleId }, 1)
end


---@diagnostic disable-next-line: unused-local
function mod.OrbitalRingLaid(triggerArgs, _args)
	if not duo_on('OrbitalRing') then return end
	if not triggerArgs or not triggerArgs.ProjectileId then return end

	game.SessionMapState.SWuOrbitalRings = game.SessionMapState.SWuOrbitalRings or {}
	game.SessionMapState.SWuOrbitalRings[triggerArgs.ProjectileId] = true
end


local function orbital_ring_casts_holding(victim)
	local rings = game.SessionMapState and game.SessionMapState.SWuOrbitalRings
	if not rings or not victim or not victim.ObjectId then return 0 end

	local count = 0
	local spot
	for projectileId in pairs(rings) do
		if not game.ProjectileExists({ Id = projectileId }) then
			rings[projectileId] = nil
		else
			local location = game.GetLocation({ IsProjectile = true, Id = projectileId })
			local radius = game.GetProjectileProperty({ ProjectileId = projectileId, Property = 'ModifiedDamageRadius' })
			spot = spot or game.GetLocation({ Id = victim.ObjectId })

			if location and radius and spot then
				local dx, dy = spot.X - location.X, spot.Y - location.Y
				if dx * dx + dy * dy <= radius * radius then
					count = count + 1
				end
			end
		end
	end

	return count
end


local function orbital_ring_multiplier(victim)
	if not duo_on('OrbitalRing') then return 1 end
	if not game.HeroHasTrait(duo_traits.OrbitalRing) then return 1 end
	if not victim or duo_ignores(victim) then return 1 end

	if not victim.ActiveEffects or not victim.ActiveEffects.ImpactSlow then return 1 end

	local casts = orbital_ring_casts_holding(victim)
	if casts <= 0 then return 1 end

	return 1 + casts * mod.tuning.OrbitalRing.DamagePerCast
end


function orbital_ring_refresh(attacker, victim)
	local trait = duo_traits.OrbitalRing and game.GetHeroTrait(duo_traits.OrbitalRing)
	if not trait then return end

	local hero = game.CurrentRun and game.CurrentRun.Hero
	trait.SWuOrbitalRingMultiplier = (hero and attacker == hero) and orbital_ring_multiplier(victim) or 1
end
