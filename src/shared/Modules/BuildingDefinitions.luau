local GridUtils = require(script.Parent.GridUtils)
type Grid2 = GridUtils.Grid2

local BuildingDefinitions = {}

export type BuildingCategory = "House" | "Shop" | "Factory"

export type BuildingDefinition = {
	Id: string,
	Name: string,
	Cost: number,
	Size: Grid2,
}

local Definitions: { [string]: BuildingDefinition } = {
	SmallHouse = { Id = "SmallHouse", Name = "Small House", Cost = 100, Size = { X = 1, Z = 1 } },
	MediumHouse = { Id = "MediumHouse", Name = "Medium House", Cost = 100, Size = { X = 2, Z = 2 } },
	SmallShop = { Id = "SmallShop", Name = "Small Shop", Cost = 100, Size = { X = 1, Z = 1 } },
	Road = { Id = "Road", Name = "Road", Cost = 20, Size = { X = 2, Z = 2 } },
}

BuildingDefinitions.Definitions = Definitions

return table.freeze(BuildingDefinitions)
