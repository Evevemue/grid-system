local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GridUtils = require(ReplicatedStorage.Shared.Modules.GridUtils)
local PlotsDefinitions = require(ReplicatedStorage.Shared.Modules.PlotsDefinitions)

local PlotServiceUtils = {}

type Grid2 = GridUtils.Grid2

function PlotServiceUtils.isCellUnlocked(gridPos: Grid2, unlockedPlots: { string }): boolean
	for _, plotId in unlockedPlots do
		local def = PlotsDefinitions.Definitions[plotId]

		if def and GridUtils.isCellInsideRectangle(gridPos, def.Origin, { X = 22, Z = 22 }) then
			return true
		end
	end

	return false
end

return PlotServiceUtils
