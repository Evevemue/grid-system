local RS = game:GetService("ReplicatedStorage")
local GridUtils = require(RS.Shared:WaitForChild("Modules"):WaitForChild("GridUtils"))
local BuildingDefinitions = require(RS.Shared:WaitForChild("Modules"):WaitForChild("BuildingDefinitions"))

type Grid2 = GridUtils.Grid2

local Building = {}
Building.__index = Building

export type Building = typeof(setmetatable(
	{} :: {
		model: Model,
		buildingType: string,
		gridPos: Grid2,
		rotation: number,
	},
	Building
))

function Building.new(model: Model, buildingType: string, gridPos: Grid2, rotation: number): Building
	local self = setmetatable({
		model = model,
		buildingType = buildingType,
		gridPos = gridPos,
		rotation = rotation,
	}, Building)

	return self
end

function Building.getOccupiedCells(self: Building): { Grid2 }
	local def = BuildingDefinitions.Definitions[self.buildingType]
	return GridUtils.getOccupiedCells(self.gridPos, def.Size)
end

function Building.remove(self: Building): ()
	self.model:Destroy()
end

return Building
