---@meta _


register_duo({
	key = 'VolcanicEruption',

	StatLines = { 'SWuVolcanicEruptionStatDisplay' },
	ExtractValues = with_keyword_extracts({
		{ Key = 'SWuEruptionPerRound', ExtractAs = 'TooltipEruptionPerRound' },
		{ Key = 'SWuEruptionFireballs', ExtractAs = 'TooltipEruptionFireballs', SkipAutoExtract = true },
		{ Key = 'SWuEruptionRounds', ExtractAs = 'TooltipEruptionRounds', SkipAutoExtract = true },
		{ Key = 'SWuEruptionSize', ExtractAs = 'TooltipEruptionSize', Format = 'PercentDelta', SkipAutoExtract = true },
	}),

	ExtraFields = {
		SWuEruptionPerRound = mod.tuning.VolcanicEruption.RoundFireballs,
		SWuEruptionFireballs = mod.tuning.VolcanicEruption.RoundFireballs,
		SWuEruptionRounds = mod.tuning.VolcanicEruption.Rounds,
		SWuEruptionSize = mod.tuning.VolcanicEruption.SizeMultiplier,
	},
})


local function volcanic_eruption_held()
	return duo_on('VolcanicEruption') and duo_traits.VolcanicEruption ~= nil and game.HeroHasTrait(duo_traits.VolcanicEruption)
end


game.SWuVolcanicEruption = function()
	if not volcanic_eruption_held() then return nil end

	local tuning = mod.tuning.VolcanicEruption
	local rounds = nil
	local sizes = nil
	if type(tuning.Rounds) == 'number' and tuning.Rounds >= 1 then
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
		WallBounce = tuning.WallBounce,
		Graphic = tuning.FireballAnim,
	}
end

