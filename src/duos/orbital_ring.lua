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


local function orbital_ring_familiar(triggerArgs)
	local familiar = game.MapState and game.MapState.FamiliarUnit
	if not familiar or not familiar.ObjectId or familiar.IsDead then return nil end
	if game.HeroHasTrait('StaffClearCastAspect') then return nil end
	if familiar.AIDisabled or familiar.IsJumping or familiar.PreparingForLeap or familiar.BurrowTransition then return nil end
	if not game.IsCombatEncounterActive(game.CurrentRun) then return nil end
	return familiar
end


local ophis_name = 'ModsNikkelMHadesBiomesSnakeFamiliar'


local function ophis_mod(familiar)
	if not familiar or familiar.Name ~= ophis_name then return nil end
	local ok, dracon = pcall(modutil.mod.Path.Get, 'NikkelM-Dracon_Familiar')
	if not ok or type(dracon) ~= 'table' then return nil end
	if not dracon.SnakeFamiliarStopAI or not dracon.SnakeFamiliarMoveToLocation or not dracon.SnakeFamiliarAttackPresentation then return nil end
	return dracon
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


local function ophis_surface(dracon, familiar, x, y)
	local anchorId = game.SpawnObstacle({ Name = 'InvisibleTarget', LocationX = x, LocationY = y })

	dracon.SnakeFamiliarStopAI(familiar)
	dracon.SnakeFamiliarMoveToLocation(familiar, { Id = anchorId, KeepAIAlive = true })
	game.Destroy({ Id = anchorId })

	if not familiar.Burrowed then
		local targetId = ophis_target(familiar)
		if targetId then
			dracon.SnakeFamiliarAttackPresentation(familiar, { TargetId = targetId })
			game.wait(game.RandomFloat(familiar.PostAttackBurrowDelayMin or 0, familiar.PostAttackBurrowDelayMax or 0), familiar.AIThreadName)
		end
	end

	familiar.SWuOrbitalRingBusyUntil = nil
	if not game.IsCombatEncounterActive(game.CurrentRun) then
		game.ReenableFamiliar(familiar)
	elseif familiar.Burrowed then
		game.ReenableFamiliar(familiar, { InitialDelay = familiar.InitialAttackDelay or 0.5 })
	else
		game.ReenableFamiliar(familiar, { InitialDelay = game.RandomFloat(familiar.AttackMinDuration or 0.5, familiar.AttackMaxDuration or 0.5) })
	end
end


---@diagnostic disable-next-line: unused-local
function mod.OrbitalRingPull(_weaponData, _args, triggerArgs)
	if not duo_on('OrbitalRing') then return end
	if not triggerArgs or not triggerArgs.ProjectileX or not triggerArgs.ProjectileY then return end
	if triggerArgs.UnitIdOverride and game.MapState.FamiliarUnit and triggerArgs.UnitIdOverride == game.MapState.FamiliarUnit.ObjectId then return end

	local familiar = orbital_ring_familiar(triggerArgs)

	local caught = {}
	for _, unit in pairs(game.ActiveEnemies or {}) do
		if unit ~= game.MapState.FamiliarUnit and orbital_ring_movable(unit) then
			table.insert(caught, unit)
		end
	end
	if familiar then
		local dracon = ophis_mod(familiar)
		if dracon then
			local now = game._worldTime or 0
			if not familiar.SWuOrbitalRingBusyUntil or now >= familiar.SWuOrbitalRingBusyUntil then
				familiar.SWuOrbitalRingBusyUntil = now + (familiar.AttackMinDuration or 4.5)
				game.thread(ophis_surface, dracon, familiar, triggerArgs.ProjectileX, triggerArgs.ProjectileY)
			end
		elseif familiar.Name ~= ophis_name then
			table.insert(caught, familiar)
		end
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
