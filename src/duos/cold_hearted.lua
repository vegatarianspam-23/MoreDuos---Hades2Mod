---@meta _


register_duo({
	key = 'ColdHearted',

	StatLines = { 'SWuColdHeartedPerSecondStatDisplay' },
	ExtractValues = with_keyword_extracts({
		{ Key = 'SWuColdHeartedPerSecond', ExtractAs = 'TooltipPerSecond', IncludeSigns = true },
		{ Key = 'SWuColdHeartedExtend', ExtractAs = 'TooltipExtend', SkipAutoExtract = true, DecimalPlaces = 1 },
	}, 'Root', 'Weak'),

	ExtraFields = {
		SWuColdHeartedPerSecond = mod.tuning.ColdHearted.PowerPerSecond,
		SWuColdHeartedExtend = mod.tuning.ColdHearted.WeakExtend,

		OnEffectApplyFunction = {
			FunctionName = _PLUGIN.guid .. '.ColdHeartedWeak',
			FunctionArgs = {},
		},
	},
})


function cold_hearted_power(attacker, victim, triggerArgs)
	if not duo_on('ColdHearted') then return 0 end
	if not triggerArgs or triggerArgs.EffectName then return 0 end
	if not victim or not victim.RootActive then return 0 end

	local hero = game.CurrentRun and game.CurrentRun.Hero
	if attacker ~= hero then return 0 end
	if not game.HeroHasTrait(duo_traits.ColdHearted) then return 0 end

	if not game.WeaponSetLookups.HeroPrimarySecondaryWeaponsLinked[triggerArgs.SourceWeapon] then
		return 0
	end

	local seconds = victim.SWuRootSince and math.max(math.ceil(game._worldTime - victim.SWuRootSince), 0) or 0
	return mod.tuning.ColdHearted.PowerPerSecond * seconds
end


function cold_hearted_root_started(victim)
	if victim then victim.SWuRootSince = game._worldTime end
end


local coldHeartedNames = {}

local function cold_hearted_root_names(victim)
	local names = coldHeartedNames
	for i = #names, 1, -1 do names[i] = nil end
	for name in pairs(victim.ActiveEffects or {}) do
		local data = game.EffectData[name]
		if data and data.EffectGroup == 'Root' then table.insert(names, name) end
	end
	return names
end


---@diagnostic disable-next-line: unused-local
function mod.ColdHeartedWeak(victim, _args, triggerArgs)
	if not duo_on('ColdHearted') then return end
	if not triggerArgs or triggerArgs.EffectName ~= 'WeakEffect' then return end
	if not victim or not victim.ObjectId or victim.IsDead or not victim.RootActive then return end
	if not game.HeroHasTrait(duo_traits.ColdHearted) then return end

	local names = cold_hearted_root_names(victim)
	if #names > 0 then
		game.ModifyEffect({ Id = victim.ObjectId, Names = names, AddTime = mod.tuning.ColdHearted.WeakExtend })
	end
end
