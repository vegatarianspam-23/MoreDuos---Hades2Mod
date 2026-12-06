---@meta _


local BLAST = mod.tuning.ExplosiveSparks.BlastProjectile

local HAMMER_BLAST = 'HephCastBlast'
local GLOW_BLASTS = { 'MassiveSlamBlast', 'HephSprintBlast', 'MassiveSlamBlastCast', 'HephLeapBlast' }
local GLOW_LOOKUP = game.ToLookup(GLOW_BLASTS)

local TRIGGERS = { HAMMER_BLAST }
for _, name in ipairs(GLOW_BLASTS) do table.insert(TRIGGERS, name) end


once('ExplosiveSparksBlast', function()
	duo_alias_projectile('MassiveSlamBlast', BLAST)
end)


register_duo({
	key = 'ExplosiveSparks',

	StatLines = { 'SWuExplosiveSparksStatDisplay', 'SWuExplosiveSparksDamageStatDisplay' },
	ExtractValues = with_keyword_extracts({
		{ Key = 'SWuSparkChance', ExtractAs = 'Chance', Format = 'LuckModifiedPercent', HideSigns = true },
		{ Key = 'SWuSparkDamage', ExtractAs = 'TooltipSparkDamage' },
	}, 'DelayedKnockback'),

	ExtraFields = {
		SWuSparkChance = mod.tuning.ExplosiveSparks.Chance,
		SWuSparkDamage = mod.tuning.ExplosiveSparks.Damage,

		OnProjectileDeathFunction = {
			ValidProjectiles = TRIGGERS,
			ValidProjectilesLookup = game.ToLookup(TRIGGERS),
			Name = _PLUGIN.guid .. '.ExplosiveSparks',
		},
	},
})


local function explosive_sparks_trigger(name)
	if name == HAMMER_BLAST then return true end
	if not GLOW_LOOKUP[name] or name == BLAST then return false end
	return game.HeroHasTrait('MassiveKnockupBoon')
end


function mod.ExplosiveSparks(triggerArgs)
	if not duo_on('ExplosiveSparks') then return end
	if not triggerArgs or not triggerArgs.ProjectileId then return end
	if not explosive_sparks_trigger(triggerArgs.name) then return end

	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero then return end

	local tuning = mod.tuning.ExplosiveSparks
	local luck = game.GetTotalHeroTraitValue('LuckMultiplier', { IsMultiplier = true })
	if not game.RandomChance(tuning.Chance * luck) then return end

	local x, y = triggerArgs.LocationX, triggerArgs.LocationY
	if not x or not y then return end

	local base = game.GetBaseDataValue({ Type = 'Projectile', Name = BLAST, Property = 'Damage' })
	if type(base) ~= 'number' or base <= 0 then base = 200 end

	local centerId = game.SpawnObstacle({ Name = 'BlankObstacle', LocationX = x, LocationY = y })
	game.CreateProjectileFromUnit({
		Name = BLAST,
		Id = hero.ObjectId,
		DestinationId = centerId,
		DamageMultiplier = tuning.Damage / base,
		FireFromTarget = true,
		CollideWithGroups = { 'EnemyTeam' },
	})
	game.CreateAnimation({ Name = 'HephMassiveHit', DestinationId = centerId })
	game.thread(game.DestroyOnDelay, { centerId }, 2)
end
