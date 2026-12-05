---@meta _


register_duo({
	key = 'SolarCorona',

	StatLines = { 'SWuSolarCoronaStatDisplay' },
	ExtractValues = with_keyword_extracts({
		{ Key = 'SWuCoronaBonus', ExtractAs = 'TooltipCoronaBonus', Format = 'PercentDelta' },
		{ Key = 'SWuCoronaInner', ExtractAs = 'TooltipCoronaInner', SkipAutoExtract = true },
		{ Key = 'SWuCoronaBounces', ExtractAs = 'TooltipCoronaBounces', SkipAutoExtract = true },
		{ Key = 'SWuCoronaFireballs', ExtractAs = 'TooltipCoronaFireballs', SkipAutoExtract = true },
		{ Key = 'SWuCoronaRounds', ExtractAs = 'TooltipCoronaRounds', SkipAutoExtract = true },
		{ Key = 'SWuCoronaSize', ExtractAs = 'TooltipCoronaSize', Format = 'PercentDelta', SkipAutoExtract = true },
	}),

	ExtraFields = {
		SWuCoronaBonus = mod.tuning.SolarCorona.SpeedMultiplier,
		SWuCoronaInner = mod.tuning.SolarCorona.InnerFireballs,
		SWuCoronaBounces = mod.tuning.SolarCorona.BonusBounces,
		SWuCoronaFireballs = mod.tuning.SolarCorona.Pattern == 'Rounds' and mod.tuning.SolarCorona.RoundFireballs or mod.tuning.SolarCorona.OuterFireballs,
		SWuCoronaRounds = mod.tuning.SolarCorona.Rounds,
		SWuCoronaSize = mod.tuning.SolarCorona.SizeMultiplier,
	},
})


local function solar_corona_held()
	return duo_on('SolarCorona') and duo_traits.SolarCorona ~= nil and game.HeroHasTrait(duo_traits.SolarCorona)
end


game.SWuSolarCorona = function()
	if not solar_corona_held() then return nil end

	local tuning = mod.tuning.SolarCorona
	local rounds = nil
	local sizes = nil
	if tuning.Pattern == 'Rounds' and type(tuning.Rounds) == 'number' and tuning.Rounds >= 1 then
		rounds = {}
		sizes = {}
		local last = tuning.RangeMultiplier
		local first = last / 2 ^ (tuning.Rounds - 1)
		for i = 1, tuning.Rounds do
			local progress = tuning.Rounds == 1 and 1 or (i - 1) / (tuning.Rounds - 1)
			rounds[i] = first + (last - first) * progress
			sizes[i] = 1 + (tuning.SizeMultiplier - 1) * progress
		end
	end

	return {
		Rounds = rounds,
		RoundFireballs = tuning.RoundFireballs,
		RoundDelay = tuning.RoundDelay,
		RoundOffset = tuning.RoundOffset,
		ScaleSpeed = rounds ~= nil,
		Size = tuning.SizeMultiplier,
		RoundSizes = sizes,
		Speed = tuning.SpeedMultiplier,
		Reach = tuning.RangeMultiplier,
		BaseDistance = tuning.BaseThrowDistance,
		BonusBounces = tuning.BonusBounces,
		InnerFireballs = tuning.InnerFireballs,
		OuterFireballs = tuning.OuterFireballs,
		WallBounce = tuning.WallBounce,
		Graphic = tuning.FireballAnim,
	}
end

