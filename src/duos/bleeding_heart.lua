---@meta _


local BLADES = {
	'ProjectileAresSwordWake',
	'ProjectileAresSwordCast',
	'ProjectileAresSwordEx',
	'ProjectileAresSwordGenerated',
}


register_duo({
	key = 'BleedingHeart',

	StatLines = { 'SWuBleedingHeartWeakStatDisplay' },
	ExtractValues = with_keyword_extracts({
		{ Key = 'SWuWeakMultiplier', ExtractAs = 'TooltipWeakDamage', Format = 'PercentDelta' },
	}, 'Rend', 'Weak'),

	ExtraFields = {
		SWuWeakMultiplier = mod.tuning.BleedingHeart.WeakMultiplier,

		AddOutgoingDamageModifiers = {
			ValidProjectiles = BLADES,
			ValidProjectilesLookup = game.ToLookup(BLADES),
			ValidActiveEffects = { 'WeakEffect' },
			ValidWeaponMultiplier = mod.tuning.BleedingHeart.WeakMultiplier,
		},
	},
})


local function rend_multiplier(attacker)
	local multiplier = 1 + game.GetTotalHeroTraitValue('MissingEffectDamageIncreasePerUniqueGod') * (attacker.UniqueGodCount or 0)
	for _, data in ipairs(game.GetHeroTraitValues('ActivatedMissingEffectDamageIncrease')) do
		local trait = game.HeroHasTrait(data.TraitName) and game.GetHeroTrait(data.TraitName)
		if trait and trait.Activated then multiplier = multiplier + data.Amount end
	end
	return multiplier
end


local function rend_modifier_valid(modifierData, attacker, victim, triggerArgs)
	local validWeapon = modifierData.ValidWeaponsLookup == nil or
		(modifierData.ValidWeaponsLookup[triggerArgs.SourceWeapon] ~= nil and triggerArgs.EffectName == nil)
	if not validWeapon and modifierData.ConditionalBaseDamageValidWeapons then
		for _, conditionalData in ipairs(modifierData.ConditionalBaseDamageValidWeapons) do
			if conditionalData.TraitName and game.HeroHasTrait(conditionalData.TraitName) then
				if triggerArgs.SourceWeapon == conditionalData.WeaponName then
					validWeapon = true
					break
				end
				if conditionalData.AttackerIsSummon and game.Contains(game.MapState.SpellSummons, attacker) then
					validWeapon = true
					break
				end
			end
		end
	end
	if not validWeapon then return false end

	if modifierData.ValidProjectilesLookup ~= nil and not (triggerArgs.SourceProjectile and
		modifierData.ValidProjectilesLookup[triggerArgs.SourceProjectile] ~= nil and triggerArgs.EffectName == nil) then
		return false
	end
	if modifierData.ValidActiveEffects ~= nil and not (victim.ActiveEffects and
		game.ContainsAnyKey(victim.ActiveEffects, modifierData.ValidActiveEffects)) then
		return false
	end
	if modifierData.ValidSelfEffect ~= nil and not (attacker.ActiveEffects and attacker.ActiveEffects[modifierData.ValidSelfEffect]) then
		return false
	end
	return true
end


local function wound_fallback(hero)
	local base = game.EffectData.AresStatus and game.EffectData.AresStatus.BonusBaseDamageOnInflict or 50
	return (base + game.GetTotalHeroTraitValue('MissingEffectDamageIncrement')) * rend_multiplier(hero)
end


function bleeding_heart_record(attacker, victim, triggerArgs)
	if not duo_on('BleedingHeart') then return end
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero or attacker ~= hero or not triggerArgs then return end
	if not victim or not victim.ObjectId or not victim.TriggersOnHitEffects then return end
	if not victim.ActiveEffects or victim.ActiveEffects.AresStatus then return end
	if not game.HeroHasTrait(duo_traits.BleedingHeart) then return end

	local wound = 0
	for _, modifierData in ipairs(attacker.OutgoingDamageModifiers or {}) do
		if modifierData.MissingEffectDamage and modifierData.MissingEffectName == 'AresStatus' and
			rend_modifier_valid(modifierData, attacker, victim, triggerArgs) then
			wound = wound + modifierData.MissingEffectDamage + game.GetTotalHeroTraitValue('MissingEffectDamageIncrement')
		end
	end
	if wound <= 0 then return end
	wound = wound * rend_multiplier(attacker)

	local weaponData = triggerArgs.SourceWeapon and game.WeaponData[triggerArgs.SourceWeapon]
	if weaponData and weaponData.BaseDamageBonusMultiplier then
		wound = wound * game.GetTotalHeroTraitValue(weaponData.BaseDamageBonusMultiplier)
	end

	if wound <= 0 then return end

	local entry = {}
	triggerArgs.SWuBleedingHeartWound = entry
	local wounds = game.SessionMapState.SWuBleedingHeartWounds or {}
	game.SessionMapState.SWuBleedingHeartWounds = wounds
	wounds[victim.ObjectId] = entry
end


function bleeding_heart_blade(triggerArgs)
	if not duo_on('BleedingHeart') then return end
	if not game.HeroHasTrait(duo_traits.BleedingHeart) then return end
	if not triggerArgs or triggerArgs.Reapplied then return end

	local hero = game.CurrentRun and game.CurrentRun.Hero
	local victim = triggerArgs.Victim
	if not hero or not victim or not victim.ObjectId then return end

	local wounds = game.SessionMapState.SWuBleedingHeartWounds
	local entry = wounds and wounds[victim.ObjectId]
	if wounds then wounds[victim.ObjectId] = nil end

	if victim.IsDead then return end
	if not victim.ActiveEffects or not victim.ActiveEffects.WeakEffect then return end

	entry = entry or {}
	entry.Fallback = wound_fallback(hero)

	local bladeId = game.CreateProjectileFromUnit({
		Name = mod.tuning.BleedingHeart.Blade,
		Id = hero.ObjectId,
		DestinationId = victim.ObjectId,
		FireFromTarget = true,
	})

	if bladeId then
		local blades = game.SessionMapState.SWuBleedingHeartBlades or {}
		game.SessionMapState.SWuBleedingHeartBlades = blades
		blades[bladeId] = entry
	end
end


local function blade_damage(entry, victim)
	local tuning = mod.tuning.BleedingHeart
	local wound = entry.Damage
	if type(wound) ~= 'number' or wound <= 0 then wound = entry.Fallback or wound_fallback(game.CurrentRun.Hero) end
	local damage = wound * tuning.BladeMultiplier
	if victim.ActiveEffects and victim.ActiveEffects.WeakEffect then
		damage = damage * tuning.WeakMultiplier
	end
	return math.max(1, game.round(damage))
end


function bleeding_heart_damage(base, victim, triggerArgs)
	local blades = game.SessionMapState.SWuBleedingHeartBlades
	local projectileId = triggerArgs and triggerArgs.ProjectileId
	local entry = blades and projectileId and blades[projectileId]
	if not entry then
		local result = base(victim, triggerArgs)
		local wound = triggerArgs and triggerArgs.SWuBleedingHeartWound
		if wound and not wound.Damage and type(triggerArgs.DamageAmount) == 'number' then
			wound.Damage = triggerArgs.DamageAmount
		end
		return result
	end

	if victim and not triggerArgs.PureDamage then
		triggerArgs.DamageAmount = blade_damage(entry, victim)
		triggerArgs.IgnoreFutureModifiers = true
	end

	local blade = mod.tuning.BleedingHeart.Blade
	local states = { game.CurrentRun, game.GameState }
	local before = {}
	for i, state in ipairs(states) do
		local record = state and state.DamageDealtByHeroRecord
		before[i] = record and record[blade] or 0
	end

	local result = base(victim, triggerArgs)

	local source = mod.tuning.BleedingHeart.MeterSource
	for i, state in ipairs(states) do
		local record = state and state.DamageDealtByHeroRecord
		local dealt = record and (record[blade] or 0) - before[i] or 0
		if dealt > 0 then
			record[blade] = record[blade] - dealt
			if record[blade] <= 0 then record[blade] = nil end
			record[source] = (record[source] or 0) + dealt
		end
	end

	return result
end
