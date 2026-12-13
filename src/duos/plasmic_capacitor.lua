---@meta _


register_duo({
	key = 'PlasmicCapacitor',

	StatLines = { 'SWuPlasmicCapacitorBonusStatDisplay' },
	ExtractValues = with_keyword_extracts({
		{ Key = 'SWuPlasmaBonus', ExtractAs = 'TooltipPlasmaBonus', Format = 'Percent', IncludeSigns = true },
		{ Key = 'SWuArcDamage', ExtractAs = 'TooltipArcDamage', SkipAutoExtract = true },
		{ Key = 'SWuPlasmaCap', ExtractAs = 'TooltipPlasmaCap', SkipAutoExtract = true },
	}, 'Echo'),

	ExtraFields = {
		SWuPlasmaBonus = mod.tuning.PlasmicCapacitor.PlasmaBonus,
		SWuArcDamage = mod.tuning.PlasmicCapacitor.ArcDamage,
		SWuPlasmaCap = mod.tuning.PlasmicCapacitor.PlasmaCap,

		BloodDropMultiplier = 1 + mod.tuning.PlasmicCapacitor.PlasmaBonus,
	},
})


local function plasmic_capacitor_held()
	return duo_on('PlasmicCapacitor') and game.HeroHasTrait(duo_traits.PlasmicCapacitor)
end


function plasmic_capacitor_drop(enemy)
	if not plasmic_capacitor_held() then return end
	if not enemy or not enemy.ObjectId then return end

	game.thread(game.CreateBloodDrop, enemy, { Name = 'BloodDrop' })
	if game.RandomChance(mod.tuning.PlasmicCapacitor.SecondPlasmaChance) then
		game.thread(game.CreateBloodDrop, enemy, { Name = 'BloodDrop' })
	end
end


function plasmic_capacitor_ground_cap(base, unit, functionArgs)
	local data = functionArgs and functionArgs.Name == 'BloodDrop' and game.ConsumableData.BloodDrop
	if data then
		if mod.PlasmicCapacitorVanillaGroundCap == nil then
			mod.PlasmicCapacitorVanillaGroundCap = data.SpawnCap or 10
		end
		local vanilla = mod.PlasmicCapacitorVanillaGroundCap
		data.SpawnCap = plasmic_capacitor_held() and math.max(vanilla, mod.tuning.PlasmicCapacitor.GroundCap) or vanilla
	end
	return base(unit, functionArgs)
end


function plasmic_capacitor_blades()
	if not plasmic_capacitor_held() then return end

	local extra = math.floor(game.GetTotalHeroTraitValue('BloodDropMultiplier', { IsMultiplier = true })) - 1
	for _ = 1, extra do
		game.CheckGenerateAresSword()
	end
end


function plasmic_capacitor_update_speed(base, functionArgs, healthChange)
	local room = game.CurrentRun and game.CurrentRun.CurrentRoom
	local cap = mod.tuning.PlasmicCapacitor.PlasmaCap
	local count = room and room.BloodDropCount or 0
	if count <= cap or not plasmic_capacitor_held() then
		return base(functionArgs, healthChange)
	end

	room.BloodDropCount = cap
	base(functionArgs, healthChange)
	room.BloodDropCount = math.max(room.BloodDropCount or 0, count)
	room.BloodDropBonus = math.min(room.BloodDropBonus or 0, cap * game.ConsumableData.BloodDrop.SpeedBonus * 100)
end


function plasmic_capacitor_show_counter()
	if not duo_on('PlasmicCapacitor') then return end
	if not in_run() or not game.HeroHasTrait(duo_traits.PlasmicCapacitor) then return end
	game.SetupBloodDropDisplay()
end


function plasmic_capacitor_bolt()
	if not plasmic_capacitor_held() then return end

	local room = game.CurrentRun and game.CurrentRun.CurrentRoom
	if not room or (room.BloodDropCount or 0) <= mod.tuning.PlasmicCapacitor.PlasmaCap then return end

	local hero = game.CurrentRun.Hero
	if not hero then return end

	local targetId = (game.GetClosestIds({
		Id = hero.ObjectId,
		DestinationName = 'EnemyTeam',
		IgnoreInvulnerable = true,
		StopsProjectiles = true,
		IgnoreHomingIneligible = true,
		IgnoreSelf = true,
		Distance = mod.tuning.PlasmicCapacitor.BoltRange,
	}) or {})[1]
	if not targetId then return end

	local base = game.GetBaseDataValue({ Type = 'Projectile', Name = 'ProjectileZeusSpark', Property = 'Damage' })
	if type(base) ~= 'number' or base <= 0 then base = 30 end

	game.CreateProjectileFromUnit({
		Name = 'ProjectileZeusSpark',
		Id = hero.ObjectId,
		DestinationId = targetId,
		FireFromTarget = true,
		ProjectileCap = 5,
		DamageMultiplier = mod.tuning.PlasmicCapacitor.ArcDamage / base,
		DataProperties = duo_spark_properties(),
	})
end
